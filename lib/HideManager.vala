//
//  Copyright (C) 2011-2012 Robert Dyer, Michal Hruby, Rico Tzschichholz
//  Copyright (C) 2026-2027 Sergio Melas
//
//  This file is part of WayPlank.
//
//  WayPlank is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  WayPlank is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

namespace Plank
{
	/**
	 * Handles checking if a dock should hide or not.
	 */
	public class HideManager : GLib.Object
	{
		// a delay between window changes and updating our data
		// this allows window animations to occur, which might change
		// the results of our update
		const uint UPDATE_TIMEOUT = 200U;
		const uint PRESSURE_REVEAL_TIMEOUT = 50U;
		const int PRESSURE_REVEAL_SIZE = 8;
		
		weak DockController? _controller = null;
		public weak DockController controller {
			private get { return _controller; }
			construct { _controller = value; }
		}
		bool is_cleaned_up = false;
		
		/**
		 * If the dock is currently hidden.
		 */
		public bool Hidden { get; private set; default = true; }
		
		/**
		 * If hiding the dock is currently disabled
		 */
		public bool Disabled { get; private set; default = false; }
		
		/**
		 * If the dock is currently hovered by the mouse cursor.
		 */
		public bool Hovered { get; private set; default = false; }

		/**
		 * If an active fullscreen window is currently intersecting the dock.
		 */
		public bool FullscreenInhibit { get; private set; default = false; }
		
		uint hide_timer_id = 0U;
		uint unhide_timer_id = 0U;
		uint prefs_changed_timer_id = 0U;
		uint pressure_reveal_timer_id = 0U;
		uint interaction_sync_idle_id = 0U;
		bool syncing_interaction = false;
		bool pressure_reveal_active = false;
		bool pointer_inside = false;
		
		bool pointer_update = true;
		bool window_intersect = false;
		bool active_window_intersect = false;
		bool active_application_intersect = false;
		bool active_maximized_window_intersect = false;
		bool dialog_windows_intersect = false;
		Gee.HashMap<string, bool> child_pid_cache = new Gee.HashMap<string, bool> ();
		
		public bool unhide_pending ()
		{
			return unhide_timer_id > 0U;
		}
		
		/**
		 * Creates a new instance of a HideManager, which handles
		 * checking if a dock should hide or not.
		 *
		 * @param controller the {@link DockController} to manage hiding for
		 */
		public HideManager (DockController controller)
		{
			GLib.Object (controller : controller);
		}
		
		construct
		{
			controller.prefs.notify.connect (prefs_changed);
		}
		
		/**
		 * Initializes the hide manager. Call after the DockWindow is constructed.
		 */
		// LIFECYCLE SYMMETRY GUARD:
		// Prevents disconnecting unattached handlers in ~HideManager () if destruction occurs
		// before initialize () completes, avoiding GLib critical assertions.
		bool is_initialized = false;

		public void initialize ()
			requires (controller.window != null)
		{
			unowned DockWindow window = controller.window;

			window.enter_notify_event.connect (handle_enter_notify_event);
			window.leave_notify_event.connect (handle_leave_notify_event);
			Hal.Windows.state_changed.connect (window_state_changed);
			if (Hal.Capabilities.supports_pressure_reveal)
				pressure_reveal_timer_id = GLib.Timeout.add (PRESSURE_REVEAL_TIMEOUT, pressure_reveal_tick);
			is_initialized = true;
			update_window_intersect ();
		}

		public void refresh_visibility ()
		{
			update_hovered_with_coords (-1, -1);
			update_window_intersect ();
			update_hidden ();
		}
		
		public void cleanup ()
		{
			if (is_cleaned_up)
				return;
			is_cleaned_up = true;

			if (controller != null) {
				if (controller.prefs != null)
					controller.prefs.notify.disconnect (prefs_changed);
				
				if (is_initialized && controller.window != null) {
					unowned DockWindow window = controller.window;
					window.enter_notify_event.disconnect (handle_enter_notify_event);
					window.leave_notify_event.disconnect (handle_leave_notify_event);
				}
			}
			
			if (is_initialized) {
				Hal.Windows.state_changed.disconnect (window_state_changed);
				is_initialized = false;
			}
			if (pressure_reveal_timer_id > 0U) {
				Source.remove (pressure_reveal_timer_id);
				pressure_reveal_timer_id = 0U;
			}
			
			stop_timers ();
			child_pid_cache.clear ();
			_controller = null;
		}

		~HideManager ()
		{
			cleanup ();
		}
		
		bool compute_disabled ()
		{
			if (is_cleaned_up || controller == null || controller.window == null)
				return false;
			unowned DockWindow window = controller.window;
			unowned DragManager? drag_manager = controller.drag_manager;
			return (window.menu_is_visible ()
				|| (controller.folder_menu != null && controller.folder_menu.get_visible ())
				|| (controller.tray_popup != null && controller.tray_popup.get_visible ())
				|| (controller.window_cards != null && controller.window_cards.get_visible ())
				|| (drag_manager != null && (drag_manager.InternalDragActive || drag_manager.ExternalDragActive || drag_manager.RemovalActive || drag_manager.PinAnimationActive))
				|| AbstractMain.is_about_open
				|| (controller.renderer != null && controller.renderer.easter_egg_active));
		}

		public void sync_disabled_now ()
		{
			if (is_cleaned_up || controller == null || controller.window == null)
				return;
			if (controller.window.menu_is_visible ())
				pointer_inside = false;
			var disabled = compute_disabled ();
			if (Disabled != disabled) {
				Disabled = disabled;
				update_hidden ();
			}
		}

		public void schedule_interaction_sync ()
		{
			if (is_cleaned_up || controller == null || syncing_interaction)
				return;
			if (interaction_sync_idle_id > 0U)
				return;
			// Give the display server one short roundtrip (~40 ms) to deliver pointer enter
			// after popup dismissal so HideDelay == 0 never hides the dock under a stationary cursor.
			interaction_sync_idle_id = GLib.Timeout.add (40, () => {
				interaction_sync_idle_id = 0U;
				if (is_cleaned_up || controller == null || controller.window == null)
					return GLib.Source.REMOVE;

				syncing_interaction = true;
				bool cleared_hover = false;
				freeze_notify ();
				bool update_needed = false;
				if (!pointer_inside) {
					cleared_hover = true;
					if (Hovered) {
						Hovered = false;
						update_needed = true;
					}
					controller.window.update_hovered (-1, -1);
				}
				var disabled = compute_disabled ();
				if (Disabled != disabled) {
					Disabled = disabled;
					update_needed = true;
				}
				if (update_needed)
					update_window_intersect ();
				else
					update_hidden ();
				thaw_notify ();
				if (cleared_hover) {
					if (controller.renderer != null)
						controller.renderer.animated_draw ();
					controller.check_collapse_after_interaction ();
				}
				syncing_interaction = false;
				return GLib.Source.REMOVE;
			});
		}

		/**
		 * Checks to see if the dock is being hovered by the mouse cursor.
		 */
		public void update_hovered ()
		{
			if (is_cleaned_up || controller == null || controller.window == null)
				return;
			if (!pointer_inside) {
				update_hovered_with_coords (-1, -1);
				return;
			}

			unowned DockWindow window = controller.window;
			
			// get current mouse pointer location
			int x = -1, y = -1;
			var gdk_win = window.get_window ();
			if (gdk_win != null) {
				var seat = window.get_display ().get_default_seat ();
				var pointer = seat != null ? seat.get_pointer () : null;
				if (pointer != null)
					gdk_win.get_device_position (pointer, out x, out y, null);
			}
			
			update_hovered_with_coords (x, y);
		}
		
		/**
		 * Checks to see if the dock is being hovered by the mouse cursor.
		 *
		 * @param x the x coordinate of the pointer relative to the dock window
		 * @param y the y coordinate of the pointer relative to the dock window
		 */
		public void update_hovered_with_coords (int x, int y)
		{
			if (is_cleaned_up || controller == null || controller.window == null)
				return;
			unowned PositionManager position_manager = controller.position_manager;
			
			freeze_notify ();
			
			bool update_needed = false;
			
			// compute rect of the window
			var dock_rect = position_manager.get_cursor_region ();
			
			// use the dock rect and cursor location to determine if dock is hovered
			var hovered = (x >= dock_rect.x && x < dock_rect.x + dock_rect.width
				&& y >= dock_rect.y && y < dock_rect.y + dock_rect.height);
			pointer_inside = hovered;
			
			if (Hovered != hovered) {
				Hovered = hovered;
				update_needed = true;
			}
			
			// disable hiding if menu is visible, folder menu is visible, drags are active, destruction handshake is running, or About / Easter Egg is active
			var disabled = compute_disabled ();
			if (Disabled != disabled) {
				Disabled = disabled;
				update_needed = true;
			}
			
			if (update_needed)
				update_hidden ();
			
			thaw_notify ();
		}
		
		void prefs_changed (Object prefs, ParamSpec prop)
		{
			switch (prop.name) {
			case "HideMode":
			case "Position":
				if (prefs_changed_timer_id > 0U) {
					GLib.Source.remove (prefs_changed_timer_id);
					prefs_changed_timer_id = 0U;
				}
				
				prefs_changed_timer_id = GLib.Timeout.add (UPDATE_TIMEOUT, () => {
					prefs_changed_timer_id = 0U;
					update_window_intersect ();
					return false;
				});
				break;
			case "PressureReveal":
				controller.window.set_input_mask ();
				update_hidden ();
				break;
			default:
				// Nothing important for us changed
				break;
			}
		}
		
		public HideType get_effective_hide_mode ()
		{
			var mode = controller.prefs.HideMode;
			if (mode != HideType.NONE && !Hal.Capabilities.supports_hide_mode (mode))
				return Hal.Capabilities.fallback_hide_mode;
			return mode;
		}

		bool pressure_reveal_tick ()
		{
			if (!Hal.Capabilities.supports_pressure_reveal)
				return false;

			if (!controller.prefs.PressureReveal || get_effective_hide_mode () == HideType.NONE || !Hidden) {
				if (pressure_reveal_active) {
					pressure_reveal_active = false;
					update_hidden ();
				}
				return true;
			}

			var display = controller.window.get_display ();
			var seat = display != null ? display.get_default_seat () : null;
			var device = seat != null ? seat.get_pointer () : null;
			if (device == null)
				return true;

			int pointer_x, pointer_y;
			device.get_position (null, out pointer_x, out pointer_y);
			var monitor = display.get_monitor_at_point (pointer_x, pointer_y);
			if (monitor == null)
				return true;

			var geometry = monitor.get_geometry ();
			bool at_edge;
			switch (controller.prefs.Position) {
			case Gtk.PositionType.TOP:
				at_edge = pointer_y <= geometry.y + PRESSURE_REVEAL_SIZE;
				break;
			case Gtk.PositionType.LEFT:
				at_edge = pointer_x <= geometry.x + PRESSURE_REVEAL_SIZE;
				break;
			case Gtk.PositionType.RIGHT:
				at_edge = pointer_x >= geometry.x + geometry.width - PRESSURE_REVEAL_SIZE;
				break;
			default:
				at_edge = pointer_y >= geometry.y + geometry.height - PRESSURE_REVEAL_SIZE;
				break;
			}

			if (at_edge != pressure_reveal_active) {
				pressure_reveal_active = at_edge;
				update_hidden ();
			}
			return true;
		}

		public void wake_up ()
		{
			pointer_update = false;
			show ();
			update_window_intersect ();
		}

		void update_hidden ()
		{
			var live_disabled = compute_disabled ();
			if (Disabled != live_disabled)
				Disabled = live_disabled;

			if (Disabled || AbstractMain.is_about_open || (controller.renderer != null && controller.renderer.easter_egg_active)) {
				if (hide_timer_id > 0U) {
					GLib.Source.remove (hide_timer_id);
					hide_timer_id = 0U;
				}
				if (unhide_timer_id > 0U) {
					GLib.Source.remove (unhide_timer_id);
					unhide_timer_id = 0U;
				}
				if (Hidden) {
					Hidden = false;
					if (controller.window != null)
						controller.window.set_input_mask ();
				}
				return;
			}

			if (FullscreenInhibit) {
				hide ();
				pointer_update = true;
				return;
			}
			
			switch (get_effective_hide_mode ()) {
			default:
			case HideType.NONE:
				show ();
				break;
			
			case HideType.INTELLIGENT:
				if (Hovered || pressure_reveal_active || !active_application_intersect)
					show ();
				else
					hide ();
				break;
			
			case HideType.AUTO:
				if (Hovered || pressure_reveal_active)
					show ();
				else
					hide ();
				break;
			
			case HideType.DODGE_MAXIMIZED:
				if (Hovered || pressure_reveal_active || !(active_maximized_window_intersect || dialog_windows_intersect))
					show ();
				else
					hide ();
				break;
			
			case HideType.WINDOW_DODGE:
				if (Hovered || pressure_reveal_active || !window_intersect)
					show ();
				else
					hide ();
				break;
			
			case HideType.DODGE_ACTIVE:
				if (Hovered || pressure_reveal_active || !active_window_intersect)
					show ();
				else
					hide ();
				break;
			}
			pointer_update = true;
		}
		
		void hide ()
		{
			if (Disabled) {
				if (hide_timer_id > 0U) {
					GLib.Source.remove (hide_timer_id);
					hide_timer_id = 0U;
				}
				return;
			}

			if (unhide_timer_id > 0U) {
				GLib.Source.remove (unhide_timer_id);
				unhide_timer_id = 0U;
			}
			
			if (Hidden)
				return;
			
			if (FullscreenInhibit || controller.prefs.HideDelay == 0U) {
				if (hide_timer_id > 0U) {
					GLib.Source.remove (hide_timer_id);
					hide_timer_id = 0U;
				}
				if (!Hidden) {
					Hidden = true;
					controller.window.set_input_mask ();
				}
				return;
			}
			
			if (hide_timer_id > 0U)
				return;
			
			hide_timer_id = GLib.Timeout.add (controller.prefs.HideDelay, () => {
				hide_timer_id = 0U;
				if (!Hidden && !Disabled) {
					Hidden = true;
					controller.window.set_input_mask ();
				}
				return false;
			});
		}

		void show ()
		{
			if (hide_timer_id > 0U) {
				GLib.Source.remove (hide_timer_id);
				hide_timer_id = 0U;
			}
			
			if (!Hidden)
				return;
			
			if (!pointer_update || controller.prefs.UnhideDelay == 0U) {
				if (Hidden) {
					Hidden = false;
					controller.window.set_input_mask ();
				}
				return;
			}
			
			if (unhide_timer_id > 0U)
				return;
			
			unhide_timer_id = GLib.Timeout.add (controller.prefs.UnhideDelay, () => {
				unhide_timer_id = 0U;
				if (Hidden) {
					Hidden = false;
					controller.window.set_input_mask ();
				}
				return false;
			});
		}
		
		[CCode (instance_pos = -1)]
		bool handle_enter_notify_event (Gtk.Widget widget, Gdk.EventCrossing event)
		{
			if (event.detail == Gdk.NotifyType.INFERIOR || event.mode != Gdk.CrossingMode.NORMAL)
				return Gdk.EVENT_PROPAGATE;

			pointer_inside = true;
			if (interaction_sync_idle_id > 0U) {
				GLib.Source.remove (interaction_sync_idle_id);
				interaction_sync_idle_id = 0U;
				sync_disabled_now ();
			}
			if (!Hovered)
				update_hovered_with_coords ((int) event.x, (int) event.y);
			
			return Hidden;
		}
		
		[CCode (instance_pos = -1)]
		bool handle_leave_notify_event (Gtk.Widget widget, Gdk.EventCrossing event)
		{
			if (event.detail == Gdk.NotifyType.INFERIOR)
				return Gdk.EVENT_PROPAGATE;

			if (event.mode == Gdk.CrossingMode.GRAB || event.mode == Gdk.CrossingMode.GTK_GRAB) {
				// A menu/drag grab took pointer ownership: clear pointer_inside so
				// interaction close can immediately hide if no NORMAL enter arrives,
				// while keeping current Hovered/zoom smooth until the popup closes.
				pointer_inside = false;
				return Gdk.EVENT_PROPAGATE;
			}

			if (event.mode != Gdk.CrossingMode.NORMAL)
				return Gdk.EVENT_PROPAGATE;

			pointer_inside = false;
			if (Hovered)
				update_hovered_with_coords (-1, -1);
			
			return Gdk.EVENT_PROPAGATE;
		}
		
		//
		// intelligent hiding code
		//
		
		bool is_process_child_of (int parent_pid, int child_pid)
		{
			string key = "%d:%d".printf (parent_pid, child_pid);
			if (child_pid_cache.has_key (key))
				return child_pid_cache.get (key);

			bool found = false;
			var snap = Hal.Apps.inspect_process (parent_pid, true);
			foreach (int cpid in snap.child_pids) {
				if (cpid == child_pid) {
					found = true;
					break;
				}
			}

			if (child_pid_cache.size > 256)
				child_pid_cache.clear ();
			child_pid_cache.set (key, found);
			return found;
		}

		bool active_family_intersects (Gdk.Rectangle dock_rect, bool whole_app)
		{
			var windows = Hal.Windows.get_windows ();
			if (windows.size == 0) {
				if (child_pid_cache.size > 0)
					child_pid_cache.clear ();
				return Hal.Windows.active_window_intersects (dock_rect);
			}

			var active_wins = new Gee.ArrayList<WindowInfo> ();
			bool any_active_dialog = false;
			foreach (var w in windows) {
				if (!w.Active || w.Minimized || !w.CurrentDesktop)
					continue;
				if (w.IsDialog)
					any_active_dialog = true;
				if (w.Geometry.width > 0 && w.Geometry.height > 0
					&& w.Geometry.intersect (dock_rect, null))
					return true;
				active_wins.add (w);
			}

			if (!any_active_dialog && child_pid_cache.size > 0)
				child_pid_cache.clear ();

			if (active_wins.size == 0)
				return Hal.Windows.active_window_intersects (dock_rect);

			foreach (var aw in active_wins) {
				if (!whole_app && !aw.IsDialog)
					continue;

				foreach (var w in windows) {
					if (w == aw || w.Minimized || !w.CurrentDesktop)
						continue;
					if (w.Geometry.width <= 0 || w.Geometry.height <= 0
						|| !w.Geometry.intersect (dock_rect, null))
						continue;

					if (aw.Pid > 0 && w.Pid == aw.Pid)
						return true;

					if (whole_app && aw.ApplicationId != "" && w.ApplicationId != ""
						&& aw.ApplicationId.ascii_casecmp (w.ApplicationId) == 0)
						return true;

					if (aw.IsDialog && aw.Pid > 0 && w.Pid > 0 && w.Pid != aw.Pid) {
						if (is_process_child_of (w.Pid, aw.Pid))
							return true;
					}
				}
			}

			return false;
		}

		bool own_atlas_window_intersects (Gdk.Rectangle dock_rect, bool only_active, bool only_maximized)
		{
			Gtk.Window?[] wins = { WeatherMapWindow.active_instance, WorldClockWindow.active_instance };
			var display = Gdk.Display.get_default ();
			var dock_mon = (display != null)
				? display.get_monitor_at_point (dock_rect.x + dock_rect.width / 2, dock_rect.y + dock_rect.height / 2)
				: null;

			foreach (unowned Gtk.Window? win in wins) {
				if (win == null || !win.get_visible ())
					continue;
				var gdk_win = win.get_window ();
				bool is_max = win.is_maximized;
				if (gdk_win != null) {
					var st = gdk_win.get_state ();
					if ((st & Gdk.WindowState.ICONIFIED) != 0)
						continue;
					if ((st & Gdk.WindowState.MAXIMIZED) != 0)
						is_max = true;
					if (display != null && dock_mon != null) {
						var win_mon = display.get_monitor_at_window (gdk_win);
						if (win_mon != null && win_mon != dock_mon)
							continue;
					}
				}
				if (only_active && !(win.is_active || win.has_toplevel_focus))
					continue;
				if (only_maximized && !is_max)
					continue;
				if (is_max)
					return true;

				int wx = 0, wy = 0, ww = 0, wh = 0;
				win.get_position (out wx, out wy);
				win.get_size (out ww, out wh);
				if (wx != 0 || wy != 0) {
					Gdk.Rectangle wr = { wx, wy, ww, wh };
					if (wr.intersect (dock_rect, null))
						return true;
				}
			}
			return false;
		}

		public void notify_own_window_state_changed ()
		{
			if (is_cleaned_up || controller == null || controller.window == null)
				return;
			update_window_intersect ();
		}

		void update_window_intersect ()
		{
			var dock_rect = controller.position_manager.get_static_dock_region ();
			var new_fullscreen_inhibit = Hal.Windows.fullscreen_window_intersects (dock_rect);
			bool fs_changed = (FullscreenInhibit != new_fullscreen_inhibit);
			FullscreenInhibit = new_fullscreen_inhibit;
			if (FullscreenInhibit) {
				Hovered = false;
				pressure_reveal_active = false;
			} else {
				switch (get_effective_hide_mode ()) {
				case HideType.INTELLIGENT:
					active_application_intersect = active_family_intersects (dock_rect, true)
						|| own_atlas_window_intersects (dock_rect, true, false);
					active_window_intersect = active_application_intersect;
					break;
				case HideType.DODGE_ACTIVE:
					active_window_intersect = active_family_intersects (dock_rect, false)
						|| own_atlas_window_intersects (dock_rect, true, false);
					active_application_intersect = active_window_intersect;
					break;
				case HideType.DODGE_MAXIMIZED:
					active_maximized_window_intersect = Hal.Windows.maximized_window_intersects (dock_rect)
						|| own_atlas_window_intersects (dock_rect, false, true);
					break;
				case HideType.WINDOW_DODGE:
					window_intersect = Hal.Windows.any_window_intersects (dock_rect)
						|| own_atlas_window_intersects (dock_rect, false, false);
					break;
				default:
					break;
				}
			}
			dialog_windows_intersect = false;
			pointer_update = false;
			update_hidden ();
			if (fs_changed && controller.window != null) {
				controller.window.set_input_mask ();
			}
		}

		void window_state_changed ()
		{
			update_window_intersect ();
		}
		
		void stop_timers ()
		{
			if (prefs_changed_timer_id > 0U) {
				GLib.Source.remove (prefs_changed_timer_id);
				prefs_changed_timer_id = 0U;
			}
			
			if (hide_timer_id > 0U) {
				GLib.Source.remove (hide_timer_id);
				hide_timer_id = 0U;
			}
			
			if (unhide_timer_id > 0U) {
				GLib.Source.remove (unhide_timer_id);
				unhide_timer_id = 0U;
			}

			if (interaction_sync_idle_id > 0U) {
				GLib.Source.remove (interaction_sync_idle_id);
				interaction_sync_idle_id = 0U;
			}
		}
		
	}
}
