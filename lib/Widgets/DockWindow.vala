//
//  Copyright (C) 2011-2012 Robert Dyer, Michal Hruby, Rico Tzschichholz
//  Copyright (C) 2026-2027 Sergio Melas
//  Copyright (C) 2026 史有虎 (IFtiger-hu)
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
	 * The main window for all docks.
	 */
	public class DockWindow : CompositedWindow
	{
		const uint LONG_PRESS_TIME = 750U;
		const uint HOVER_DELAY_TIME = 200U;

		/**
		 * The controller for this dock.
		 */
		weak DockController? _controller = null;
		public weak DockController controller {
			private get { return _controller; }
			construct { _controller = value; }
		}
		bool is_window_cleaned_up = false;

		/**
		 * The currently hovered item (if any).
		 */
		public DockItem? HoveredItem { get; private set; }

		/**
		 * The currently hovered item-provider (if any).
		 */
		public DockItemProvider? HoveredItemProvider { get; private set; }

		/**
		 * The item which "received" the button-pressed signal (if any).
		 */
		DockItem? ClickedItem { get; private set; default = null; }

		/**
		 * The popup menu for this dock.
		 */
		Gtk.Menu? menu;
		Gee.ArrayList<Gtk.MenuItem>? menu_items;
		Gee.ArrayList<Gtk.Menu> stale_menus = new Gee.ArrayList<Gtk.Menu> ();
		uint stale_menu_destroy_id = 0U;

		uint hover_reposition_timer_id = 0U;
		uint popup_reposition_idle_id = 0U;
		uint post_map_input_mask_idle_id = 0U;
		uint icon_size_excl_timer_id = 0U;

		uint long_press_timer_id = 0U;
		bool long_press_active = false;
		uint long_press_button = 0U;
		bool drag_button_pressed = false;
		int drag_press_x = 0;
		int drag_press_y = 0;
		DockItem? drag_candidate_item = null;

		double smooth_scroll_dy = 0.0;
		double smooth_scroll_dx = 0.0;
		uint32 last_scroll_time = 0U;
		int window_position_retry = 0;
		Gdk.Event? last_button_event = null;

		Gdk.Monitor? tracked_monitor = null;
		ulong monitor_workarea_handler_id = 0UL;

		/**
		 * Creates a new dock window.
		 */
		public DockWindow (DockController controller)
		{
			GLib.Object (controller: controller, type: Gtk.WindowType.TOPLEVEL);
		}

		construct
		{
			// Agnostic shell surface initialization
			Hal.Shell.init_dock_surface (this);
			update_exclusive_zone ();
			update_shell_dock_monitor ();
			update_shell_dock_geometry ();
			Hal.Windows.state_changed.connect (on_compositor_state_changed);

			realize.connect (() => {
				input_rect = { -1, -1, -1, -1 };
				set_input_mask ();
			});
			notify["scale-factor"].connect (on_scale_factor_changed);
			unmap.connect (() => {
				cancel_long_press ();
				disarm_drag_candidate ();
				dismiss_menu (true);
				input_rect = { -1, -1, -1, -1 };
				if (popup_reposition_idle_id > 0U) {
					GLib.Source.remove (popup_reposition_idle_id);
					popup_reposition_idle_id = 0U;
				}
				if (post_map_input_mask_idle_id > 0U) {
					GLib.Source.remove (post_map_input_mask_idle_id);
					post_map_input_mask_idle_id = 0U;
				}
			});

			// Track position setting changes
			controller.prefs.notify["Position"].connect (on_position_changed);
			controller.prefs.notify["HideMode"].connect (on_reserve_space_changed);
			controller.prefs.notify["ReserveSpace"].connect (on_reserve_space_changed);
			controller.prefs.notify["ZoomEnabled"].connect (on_reserve_space_changed);
			controller.prefs.notify["IconSize"].connect (on_icon_size_changed);

			// Native RGBA visual setup for Wayland transparency
			var visual = get_screen ().get_rgba_visual ();
			if (visual != null)
				set_visual (visual);

			set_app_paintable (true);
			stick ();

			accept_focus = false;
			can_focus = false;
			focus_on_map = false;

			add_events (Gdk.EventMask.BUTTON_PRESS_MASK |
						Gdk.EventMask.BUTTON_RELEASE_MASK |
						Gdk.EventMask.ENTER_NOTIFY_MASK |
						Gdk.EventMask.LEAVE_NOTIFY_MASK |
						Gdk.EventMask.POINTER_MOTION_MASK |
						Gdk.EventMask.SCROLL_MASK |
						Gdk.EventMask.STRUCTURE_MASK);

			update_exclusive_zone ();
		}

		void on_compositor_state_changed ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			var display = get_display ();
			var monitor = (display != null) ? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor) : null;
			bool needs_refresh = false;
			Hal.Shell.handle_compositor_state_changed (this, monitor, controller.prefs.Position, out needs_refresh);
			if (needs_refresh)
				update_size_and_position ();
		}

		void on_icon_size_changed ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			if (icon_size_excl_timer_id > 0U)
				GLib.Source.remove (icon_size_excl_timer_id);
			icon_size_excl_timer_id = GLib.Timeout.add (150, () => {
				icon_size_excl_timer_id = 0U;
				if (!is_window_cleaned_up)
					update_exclusive_zone ();
				return GLib.Source.REMOVE;
			});
		}

		void on_reserve_space_changed ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			update_exclusive_zone ();
			update_size_and_position ();
		}

		void on_position_changed ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			update_shell_dock_geometry ();
			if (controller.renderer != null && controller.renderer.theme != null && controller.position_manager != null)
				controller.position_manager.update (controller.renderer.theme);
			update_exclusive_zone ();
			update_size_and_position ();
		}

		bool excl_initialized = false;
		bool last_excl_reserve = false;
		int last_excl_thickness = -1;
		Gtk.PositionType last_excl_pos = Gtk.PositionType.BOTTOM;

		void update_exclusive_zone ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null || controller.position_manager == null)
				return;
			bool reserve = controller.prefs.ReserveSpace && controller.prefs.HideMode == HideType.NONE && !controller.prefs.ZoomEnabled;
			int thickness = controller.position_manager.get_visual_thickness ();

			if (reserve && thickness <= 0)
				return;

			int eff_thickness = reserve ? thickness : 0;
			var pos = controller.prefs.Position;
			if (excl_initialized
				&& reserve == last_excl_reserve
				&& eff_thickness == last_excl_thickness
				&& pos == last_excl_pos) {
				return;
			}
			excl_initialized = true;
			last_excl_reserve = reserve;
			last_excl_thickness = eff_thickness;
			last_excl_pos = pos;

			Hal.Shell.update_exclusive_zone (this, reserve, thickness, pos);
		}

		public void cancel_long_press ()
		{
			if (long_press_timer_id > 0U) {
				GLib.Source.remove (long_press_timer_id);
				long_press_timer_id = 0U;
			}
			long_press_active = false;
			long_press_button = 0;
		}

		public void disarm_drag_candidate ()
		{
			drag_button_pressed = false;
			drag_candidate_item = null;
		}

		void cleanup_window_resources ()
		{
			if (is_window_cleaned_up)
				return;
			is_window_cleaned_up = true;

			cancel_long_press ();
			disarm_drag_candidate ();
			Hal.Windows.state_changed.disconnect (on_compositor_state_changed);
			notify["scale-factor"].disconnect (on_scale_factor_changed);
			if (tracked_monitor != null) {
				if (monitor_workarea_handler_id != 0UL) {
					tracked_monitor.disconnect (monitor_workarea_handler_id);
					monitor_workarea_handler_id = 0UL;
				}
				tracked_monitor = null;
			}
			if (controller != null && controller.prefs != null) {
				controller.prefs.notify["Position"].disconnect (on_position_changed);
				controller.prefs.notify["HideMode"].disconnect (on_reserve_space_changed);
				controller.prefs.notify["ReserveSpace"].disconnect (on_reserve_space_changed);
				controller.prefs.notify["ZoomEnabled"].disconnect (on_reserve_space_changed);
				controller.prefs.notify["IconSize"].disconnect (on_icon_size_changed);
				Hal.Shell.update_exclusive_zone (this, false, 0, controller.prefs.Position);
			}
			if (icon_size_excl_timer_id > 0U) {
				GLib.Source.remove (icon_size_excl_timer_id);
				icon_size_excl_timer_id = 0U;
			}

			dismiss_menu (true);
			flush_stale_menus ();

			if (hover_reposition_timer_id > 0U) {
				GLib.Source.remove (hover_reposition_timer_id);
				hover_reposition_timer_id = 0U;
			}
			if (popup_reposition_idle_id > 0U) {
				GLib.Source.remove (popup_reposition_idle_id);
				popup_reposition_idle_id = 0U;
			}
			if (post_map_input_mask_idle_id > 0U) {
				GLib.Source.remove (post_map_input_mask_idle_id);
				post_map_input_mask_idle_id = 0U;
			}
			if (HoveredItem != null)
				HoveredItem.notify["Text"].disconnect (on_hovered_item_text_changed);
			ClickedItem = null;
			HoveredItem = null;
			HoveredItemProvider = null;
			_controller = null;
		}

		public override void destroy ()
		{
			cleanup_window_resources ();
			base.destroy ();
		}

		~DockWindow ()
		{
			cleanup_window_resources ();
		}

		void update_shell_dock_geometry ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			var display = get_display ();
			var monitor = (display != null) ? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor) : null;
			if (Hal.Shell.update_dock_anchors (this, monitor, controller.prefs.Position))
				queue_draw ();
		}

		public void update_shell_dock_monitor ()
		{
			if (is_window_cleaned_up || controller == null || controller.prefs == null)
				return;
			var display = get_display ();
			if (display == null)
				return;

			var monitor = PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor);
			if (monitor == null)
				return;

			bool monitor_switched = false;
			bool needs_refresh = false;
			Hal.Shell.sync_dock_monitor (this, monitor, out monitor_switched, out needs_refresh);
			if (!needs_refresh)
				return;

			if (monitor != tracked_monitor) {
				if (tracked_monitor != null && monitor_workarea_handler_id != 0UL) {
					tracked_monitor.disconnect (monitor_workarea_handler_id);
					monitor_workarea_handler_id = 0UL;
				}
				tracked_monitor = monitor;
				if (tracked_monitor != null) {
					monitor_workarea_handler_id = tracked_monitor.notify["workarea"].connect (() => {
						Hal.Shell.invalidate_panel_cache ();
						update_shell_dock_geometry ();
					});
				}
			}

			if (monitor_switched) {
				if (controller.renderer != null)
					controller.renderer.reset_buffers ();
				update_exclusive_zone ();
				update_shell_dock_geometry ();
			}

			update_size_and_position ();
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool button_press_event (Gdk.EventButton event)
		{
			if (AbstractMain.stop_easter_egg_if_running ())
				return Gdk.EVENT_STOP;

			if (menu_is_visible ())
				return Gdk.EVENT_PROPAGATE;

			if (controller.folder_menu.get_visible ()) {
				if (HoveredItem != controller.folder_menu.TargetItem)
					controller.folder_menu.close_menu ();
			}

			if (controller.tray_popup.get_visible ()) {
				if (HoveredItem != controller.tray_popup.TargetItem)
					controller.tray_popup.close_menu ();
			}

			if (controller.window_cards.get_visible ()) {
				if (HoveredItem != controller.window_cards.TargetItem)
					controller.window_cards.close_cards ();
			}

			if (controller.hide_manager.Hidden)
				return Gdk.EVENT_STOP;

			if (controller.drag_manager.InternalDragActive)
				controller.drag_manager.cancel_stale_internal_drag_if_released (event.state);

			if (controller.drag_manager.InternalDragActive) {
				ClickedItem = null;
				return Gdk.EVENT_STOP;
			}

			if (HoveredItem == null)
				update_hovered ((int) event.x, (int) event.y);

			ClickedItem = HoveredItem;
			last_button_event = ((Gdk.Event) event).copy ();

			var button = PopupButton.from_event_button (event);
			if (button != PopupButton.LEFT && show_menu (HoveredItem, button, event.state, (int) event.x, (int) event.y, (Gdk.Event) event)) {
				ClickedItem = null;
				return Gdk.EVENT_STOP;
			}

			cancel_long_press ();
			disarm_drag_candidate ();

			if (event.button == Gdk.BUTTON_PRIMARY) {
				long_press_active = false;
				long_press_button = event.button;
				drag_press_x = (int) event.x;
				drag_press_y = (int) event.y;
				Gdk.ModifierType ev_state = event.state;
				int ex = (int) event.x;
				int ey = (int) event.y;

				long_press_timer_id = Timeout.add (LONG_PRESS_TIME, () => {
					long_press_timer_id = 0U;
					if (is_window_cleaned_up || controller == null || !get_mapped () || controller.hide_manager.Hidden || menu_is_visible ())
						return false;
					if (controller.drag_manager.InternalDragActive || controller.drag_manager.ExternalDragActive)
						return false;
					var gdk_win = get_window ();
					var display = get_display ();
					var seat = (display != null) ? display.get_default_seat () : null;
					var pointer = (seat != null) ? seat.get_pointer () : null;
					if (gdk_win == null || pointer == null)
						return false;
					int lx = 0, ly = 0;
					Gdk.ModifierType mask = 0;
					gdk_win.get_device_position (pointer, out lx, out ly, out mask);
					if ((mask & Gdk.ModifierType.BUTTON1_MASK) == 0)
						return false;
					if ((lx - drag_press_x).abs () > 8 || (ly - drag_press_y).abs () > 8)
						return false;
					long_press_active = true;
					disarm_drag_candidate ();
					if (HoveredItem != null)
						show_menu (HoveredItem, PopupButton.RIGHT, ev_state, ex, ey, null);
					return false;
				});

				if (controller.drag_manager.is_item_draggable (HoveredItem)) {
					drag_button_pressed = true;
					drag_candidate_item = HoveredItem;
				}
			}

			return Gdk.EVENT_PROPAGATE;
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool button_release_event (Gdk.EventButton event)
		{
			disarm_drag_candidate ();

			if (controller.hide_manager.Hidden)
				return Gdk.EVENT_STOP;

			if (long_press_timer_id > 0U) {
				Source.remove (long_press_timer_id);
				long_press_timer_id = 0U;
			}

			if (long_press_active && long_press_button == event.button) {
				long_press_active = false;
				long_press_button = 0;
				ClickedItem = null;
				return Gdk.EVENT_STOP;
			}

			if (controller.drag_manager.InternalDragActive) {
				ClickedItem = null;
				return Gdk.EVENT_STOP;
			}

			if (HoveredItem != null && ClickedItem == null && menu_is_visible ())
				dismiss_menu ();

			if (event.button != Gdk.BUTTON_SECONDARY
				&& ClickedItem != null && HoveredItem == ClickedItem && !menu_is_visible ()) {
				controller.hover.hide ();
				var button = PopupButton.from_event_button (event);

				// Accordion expander (Tray, Docklets, or Smart Pinned Apps): click toggles expand / collapse
				if (button == PopupButton.LEFT && ClickedItem is PinnedExpanderDockItem && controller.app_provider != null) {
					var expander = (PinnedExpanderDockItem) ClickedItem;
					if (expander.IsTrayExpander) {
						if (!controller.app_provider.tray_expanded) {
							suppress_tray_hover_open = false;
							controller.app_provider.expand_tray ();
						} else {
							if (!controller.prefs.AccordionClickToExpand)
								suppress_tray_hover_open = true;
							controller.app_provider.collapse_tray ();
						}
					} else if (expander.IsDockletExpander) {
						if (!controller.app_provider.docklets_expanded) {
							suppress_docklets_hover_open = false;
							controller.app_provider.expand_docklets (true);
						} else {
							if (!controller.prefs.AccordionClickToExpand)
								suppress_docklets_hover_open = true;
							controller.app_provider.collapse_docklets (true);
						}
					} else {
						if (!controller.app_provider.pinned_expanded) {
							suppress_pinned_hover_open = false;
							controller.app_provider.expand_pinned (true);
						} else {
							if (!controller.prefs.AccordionClickToExpand)
								suppress_pinned_hover_open = true;
							controller.app_provider.collapse_pinned (true);
						}
					}
					ClickedItem = null;
					return Gdk.EVENT_STOP;
				}

				if (button == PopupButton.LEFT && ClickedItem is FileDockItem && ((FileDockItem) ClickedItem).is_directory ()) {
					if (controller.folder_menu.get_visible () && controller.folder_menu.TargetItem == ClickedItem) {
						controller.folder_menu.close_menu ();
					} else {
						if (ClickedItem.Launcher != null && ClickedItem.Launcher != "")
							AppUsageService.get_default ().note_item_launch (ClickedItem);
						controller.folder_menu.show_for_item ((FileDockItem) ClickedItem);
						ClickedItem.clicked (button, event.state, event.time);
					}
					ClickedItem = null;
					return Gdk.EVENT_STOP;
				}

				if (button == PopupButton.LEFT && ClickedItem is TrayMosaicDockItem) {
					if (controller.tray_popup.get_visible () && controller.tray_popup.TargetItem == ClickedItem) {
						controller.tray_popup.close_menu ();
					} else {
						controller.tray_popup.show_for_item ((TrayMosaicDockItem) ClickedItem);
						ClickedItem.clicked (button, event.state, event.time);
					}
					ClickedItem = null;
					return Gdk.EVENT_STOP;
				}

				// Plank-style Applications docklet, multi-drive Ejector, and menu-only Tray items open
				// their menu on left-click release (so dragging still works). Pass the current
				// GDK_BUTTON_RELEASE event so GtkMenuShell stays in click-to-select mode.
				if (button == PopupButton.LEFT
					&& (ClickedItem is ApplicationsDockItem
						|| (ClickedItem is EjectorDockItem && ClickedItem.has_menu_for_button (button))
						|| (ClickedItem is TrayDockItem && ((TrayDockItem) ClickedItem).opens_menu_on_click ()))) {
					show_menu (ClickedItem, button, event.state, (int) event.x, (int) event.y, (Gdk.Event) event);
					ClickedItem = null;
					return Gdk.EVENT_STOP;
				}

				bool has_ctrl = (event.state & Gdk.ModifierType.CONTROL_MASK) != 0;
				bool has_shift = (event.state & Gdk.ModifierType.SHIFT_MASK) != 0;
				if (button == PopupButton.LEFT && !has_ctrl && !has_shift && ClickedItem is ApplicationDockItem) {
					var app_item = (ApplicationDockItem) ClickedItem;
					unowned DefaultApplicationDockItemProvider? provider = (app_item.Container as DefaultApplicationDockItemProvider);
					var show_cards = (provider != null ? provider.Prefs.ShowWindowCards : true);
					var win_count = WindowManager.get_default ().window_count_for_app (app_item.Launcher);
					if (show_cards && win_count > 1) {
						if (controller.window_cards.get_visible () && controller.window_cards.TargetItem == ClickedItem) {
							controller.window_cards.close_cards ();
						} else {
							controller.window_cards.show_for_item (app_item);
						}
						ClickedItem = null;
						return Gdk.EVENT_STOP;
					}
				}
				if (controller.window_cards.get_visible ())
					controller.window_cards.close_cards ();
				if (!(HoveredItem is ApplicationDockItem)
					&& !(HoveredItem is TrashDockItem)
					&& !(HoveredItem is PreferencesDockItem)
					&& !(HoveredItem is SeparatorDockItem)
					&& !(HoveredItem is PinnedExpanderDockItem)
					&& !(HoveredItem is PlaceholderDockItem)
					&& !(HoveredItem is TrayDockItem)
					&& HoveredItem.Launcher != null && HoveredItem.Launcher != "") {
					AppUsageService.get_default ().note_item_launch (HoveredItem);
				}
				HoveredItem.clicked (button, event.state, event.time);
			}

			ClickedItem = null;

			return Gdk.EVENT_PROPAGATE;
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool leave_notify_event (Gdk.EventCrossing event)
		{
			if ((bool) event.send_event)
				return Gdk.EVENT_PROPAGATE;

			if (controller.drag_manager.InternalDragActive || controller.drag_manager.ExternalDragActive)
				return Gdk.EVENT_PROPAGATE;

			if (event.detail == Gdk.NotifyType.INFERIOR)
				return Gdk.EVENT_PROPAGATE;

			if (event.mode != Gdk.CrossingMode.NORMAL) {
				if ((event.mode == Gdk.CrossingMode.GRAB || event.mode == Gdk.CrossingMode.GTK_GRAB)
					&& !menu_is_visible () && !controller.is_interaction_active ()) {
					controller.hide_manager.schedule_interaction_sync ();
				}
				return Gdk.EVENT_PROPAGATE;
			}

			cancel_long_press ();
			if ((event.state & Gdk.ModifierType.BUTTON1_MASK) == 0)
				disarm_drag_candidate ();

			if (controller.folder_menu.get_visible ())
				controller.folder_menu.on_dock_leave ();

			if (controller.tray_popup.get_visible ())
				controller.tray_popup.on_dock_leave ();

			if (controller.window_cards.get_visible ())
				controller.window_cards.on_dock_leave ();

			if (!menu_is_visible ()) {
				ClickedItem = null;
				suppress_docklets_hover_open = false;
				suppress_pinned_hover_open = false;
				suppress_tray_hover_open = false;
				set_hovered_provider (null);
				set_hovered (null);
				controller.hide_manager.update_hovered_with_coords (-1, -1);
				if (controller.is_interaction_active ()) {
					if (controller.app_provider != null)
						controller.app_provider.cancel_collapse_timer ();
				} else {
					if (controller.app_provider != null && controller.app_provider.is_accordion_enabled () && !controller.prefs.AccordionClickToExpand) {
						controller.app_provider.schedule_collapse_docklets (controller.prefs.AccordionDelay);
					}
				}
			} else
				controller.hover.hide ();

			return Gdk.EVENT_PROPAGATE;
		}

		bool is_in_docklet_zone (int x, int y)
		{
			if (controller.app_provider == null)
				return false;

			unowned PositionManager pm = controller.position_manager;
			var cursor_rect = pm.get_cursor_region ();
			if (pm.is_horizontal_dock ()) {
				if (y < cursor_rect.y - 10 || y >= cursor_rect.y + cursor_rect.height + 10)
					return false;
			} else {
				if (x < cursor_rect.x - 10 || x >= cursor_rect.x + cursor_rect.width + 10)
					return false;
			}

			int min_coord = int.MAX;
			int max_coord = int.MIN;
			bool found_docklet = false;

			foreach (var item in controller.VisibleItems) {
				if (controller.app_provider.is_accordion_docklet (item)
					|| (item is PinnedExpanderDockItem && ((PinnedExpanderDockItem) item).IsDockletExpander)) {
					var rect = pm.get_hover_region_for_element (item);
					if (pm.is_horizontal_dock ()) {
						min_coord = int.min (min_coord, rect.x);
						max_coord = int.max (max_coord, rect.x + rect.width);
					} else {
						min_coord = int.min (min_coord, rect.y);
						max_coord = int.max (max_coord, rect.y + rect.height);
					}
					found_docklet = true;
				}
			}

			if (!found_docklet)
				return false;

			// Add a comfortable margin for hover stability
			min_coord -= 8;
			max_coord += 8;

			if (pm.is_horizontal_dock ()) {
				return (x >= min_coord && x <= max_coord);
			} else {
				return (y >= min_coord && y <= max_coord);
			}
		}

		bool suppress_docklets_hover_open = false;
		bool suppress_pinned_hover_open = false;
		bool suppress_tray_hover_open = false;

		public bool is_hovering_docklets (int x, int y)
		{
			if (HoveredItem != null && controller.app_provider != null
				&& (controller.app_provider.is_accordion_docklet (HoveredItem)
					|| (HoveredItem is PinnedExpanderDockItem && ((PinnedExpanderDockItem) HoveredItem).IsDockletExpander)))
				return true;
			return is_in_docklet_zone (x, y);
		}

		bool is_in_tray_zone (int x, int y)
		{
			if (controller.app_provider == null)
				return false;

			unowned PositionManager pm = controller.position_manager;
			var cursor_rect = pm.get_cursor_region ();
			if (pm.is_horizontal_dock ()) {
				if (y < cursor_rect.y - 10 || y >= cursor_rect.y + cursor_rect.height + 10)
					return false;
			} else {
				if (x < cursor_rect.x - 10 || x >= cursor_rect.x + cursor_rect.width + 10)
					return false;
			}

			int min_coord = int.MAX;
			int max_coord = int.MIN;
			bool found_tray = false;

			foreach (var item in controller.VisibleItems) {
				if ((item is TrayDockItem)
					|| (item is PinnedExpanderDockItem && ((PinnedExpanderDockItem) item).IsTrayExpander)) {
					var rect = pm.get_hover_region_for_element (item);
					if (pm.is_horizontal_dock ()) {
						min_coord = int.min (min_coord, rect.x);
						max_coord = int.max (max_coord, rect.x + rect.width);
					} else {
						min_coord = int.min (min_coord, rect.y);
						max_coord = int.max (max_coord, rect.y + rect.height);
					}
					found_tray = true;
				}
			}

			if (!found_tray)
				return false;

			min_coord -= 8;
			max_coord += 8;

			if (pm.is_horizontal_dock ())
				return (x >= min_coord && x <= max_coord);
			return (y >= min_coord && y <= max_coord);
		}

		public bool is_hovering_tray (int x, int y)
		{
			if (HoveredItem != null
				&& ((HoveredItem is TrayDockItem)
					|| (HoveredItem is PinnedExpanderDockItem && ((PinnedExpanderDockItem) HoveredItem).IsTrayExpander)))
				return true;
			return is_in_tray_zone (x, y);
		}

		bool is_hovering_pinned ()
		{
			if (HoveredItem == null || controller.app_provider == null)
				return false;
			if (HoveredItem is PinnedExpanderDockItem
				&& !((PinnedExpanderDockItem) HoveredItem).IsDockletExpander
				&& !((PinnedExpanderDockItem) HoveredItem).IsTrayExpander)
				return true;
			return controller.app_provider.is_accordion_candidate (HoveredItem);
		}

		public override bool enter_notify_event (Gdk.EventCrossing event)
		{
			if (event.detail == Gdk.NotifyType.INFERIOR || event.mode != Gdk.CrossingMode.NORMAL)
				return Gdk.EVENT_PROPAGATE;

			if (drag_button_pressed && (event.state & Gdk.ModifierType.BUTTON1_MASK) == 0)
				disarm_drag_candidate ();
			if (controller.drag_manager.InternalDragActive && (event.state & Gdk.ModifierType.BUTTON1_MASK) == 0)
				controller.drag_manager.cancel_stale_internal_drag_if_released (event.state);

			if (controller.folder_menu.get_visible ())
				controller.folder_menu.cancel_dismiss_timer ();

			if (controller.tray_popup.get_visible ())
				controller.tray_popup.cancel_dismiss_timer ();

			if (controller.window_cards.get_visible ())
				controller.window_cards.cancel_dismiss_timer ();

			controller.renderer.update_local_cursor ((int) event.x, (int) event.y);
			update_hovered ((int) event.x, (int) event.y);
			controller.hide_manager.update_hovered_with_coords ((int) event.x, (int) event.y);

			if (!controller.drag_manager.InternalDragActive && !controller.drag_manager.ExternalDragActive) {
				if (!controller.hide_manager.Hovered) {
					if (controller.is_interaction_active ()) {
						if (controller.app_provider != null)
							controller.app_provider.cancel_collapse_timer ();
					} else if (controller.app_provider != null
						&& controller.app_provider.is_accordion_enabled ()
						&& !controller.prefs.AccordionClickToExpand) {
						controller.app_provider.schedule_collapse_docklets (controller.prefs.AccordionDelay);
					}
				} else {
					bool over_docklets = is_hovering_docklets ((int) event.x, (int) event.y);
					if (!over_docklets)
						suppress_docklets_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_docklets_accordion_enabled ()) {
						if (controller.app_provider.docklets_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_docklets && !suppress_docklets_hover_open) {
							controller.app_provider.expand_docklets ();
						}
					}

					// Smart Pinned Accordion: hovering any item in the group or the expander expands it (unless "Click to Expand")
					bool over_pinned = is_hovering_pinned ();
					if (!over_pinned)
						suppress_pinned_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_pinned_accordion_enabled ()) {
						if (controller.app_provider.pinned_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_pinned && !suppress_pinned_hover_open) {
							controller.app_provider.expand_pinned ();
						}
					}

					// Dedicated System Tray group: hovering the visible icon or tray expander expands it (unless "Click to Expand")
					bool over_tray = is_hovering_tray ((int) event.x, (int) event.y);
					if (!over_tray)
						suppress_tray_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_tray_accordion_enabled ()) {
						if (controller.app_provider.tray_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_tray && !suppress_tray_hover_open) {
							controller.app_provider.expand_tray ();
						}
					}
				}
			}

			controller.renderer.animated_draw ();

			return Gdk.EVENT_PROPAGATE;
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool motion_notify_event (Gdk.EventMotion event)
		{
			if (menu_is_visible ())
				return Gdk.EVENT_STOP;

			if (drag_button_pressed) {
				if ((event.state & Gdk.ModifierType.BUTTON1_MASK) == 0
					|| menu_is_visible ()
					|| long_press_active
					|| controller.drag_manager.InternalDragActive
					|| controller.drag_manager.ExternalDragActive
					|| !controller.drag_manager.is_item_draggable (drag_candidate_item)) {
					disarm_drag_candidate ();
				} else if (Gtk.drag_check_threshold (this, drag_press_x, drag_press_y, (int) event.x, (int) event.y)) {
					var item_to_drag = drag_candidate_item;
					int sx = drag_press_x;
					int sy = drag_press_y;
					disarm_drag_candidate ();
					cancel_long_press ();
					ClickedItem = null;
					controller.drag_manager.start_drag (this, item_to_drag, event, sx, sy);
					return Gdk.EVENT_STOP;
				}
			}

			if (long_press_timer_id > 0U
				&& (((int) event.x - drag_press_x).abs () > 4 || ((int) event.y - drag_press_y).abs () > 4))
				cancel_long_press ();

			controller.renderer.update_local_cursor ((int) event.x, (int) event.y);
			update_hovered ((int) event.x, (int) event.y);
			controller.hide_manager.update_hovered_with_coords ((int) event.x, (int) event.y);

			if (!controller.drag_manager.InternalDragActive && !controller.drag_manager.ExternalDragActive) {
				if (!controller.hide_manager.Hovered) {
					if (controller.is_interaction_active ()) {
						if (controller.app_provider != null)
							controller.app_provider.cancel_collapse_timer ();
					} else if (controller.app_provider != null
						&& controller.app_provider.is_accordion_enabled ()
						&& !controller.prefs.AccordionClickToExpand) {
						controller.app_provider.schedule_collapse_docklets (controller.prefs.AccordionDelay);
					}
				} else {
					bool over_docklets = is_hovering_docklets ((int) event.x, (int) event.y);
					if (!over_docklets)
						suppress_docklets_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_docklets_accordion_enabled ()) {
						if (controller.app_provider.docklets_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_docklets && !suppress_docklets_hover_open) {
							controller.app_provider.expand_docklets ();
						}
					}

					// Smart Pinned Accordion: hovering any item in the group or the expander expands it (unless "Click to Expand")
					bool over_pinned = is_hovering_pinned ();
					if (!over_pinned)
						suppress_pinned_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_pinned_accordion_enabled ()) {
						if (controller.app_provider.pinned_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_pinned && !suppress_pinned_hover_open) {
							controller.app_provider.expand_pinned ();
						}
					}

					// Dedicated System Tray group: hovering the visible icon or tray expander expands it (unless "Click to Expand")
					bool over_tray = is_hovering_tray ((int) event.x, (int) event.y);
					if (!over_tray)
						suppress_tray_hover_open = false;
					if (controller.app_provider != null && controller.app_provider.is_tray_accordion_enabled ()) {
						if (controller.app_provider.tray_expanded) {
							if (!controller.app_provider.has_drag_expansion ())
								controller.app_provider.cancel_collapse_timer ();
						} else if (!controller.prefs.AccordionClickToExpand && over_tray && !suppress_tray_hover_open) {
							controller.app_provider.expand_tray ();
						}
					}
				}
			}

			if (controller.folder_menu.get_visible ())
				controller.folder_menu.on_dock_hover (HoveredItem);

			if (controller.tray_popup.get_visible ())
				controller.tray_popup.on_dock_hover (HoveredItem);

			if (controller.window_cards.get_visible ())
				controller.window_cards.on_dock_hover (HoveredItem);
			
			return Gdk.EVENT_STOP;
		}

		/**
		 * {@inheritDoc}
		 */
		public override void drag_begin (Gdk.DragContext context)
		{
			cancel_long_press ();
			disarm_drag_candidate ();
			ClickedItem = null;
		}

		string? last_scroll_usage_launcher = null;
		int64 last_scroll_usage_time = 0;

		/**
		 * {@inheritDoc}
		 */
		public override bool scroll_event (Gdk.EventScroll event)
		{
			if (controller.hide_manager.Hidden)
				return Gdk.EVENT_STOP;

			if (controller.drag_manager.InternalDragActive)
				controller.drag_manager.cancel_stale_internal_drag_if_released (event.state);

			if (controller.drag_manager.InternalDragActive) {
				ClickedItem = null;
				return Gdk.EVENT_STOP;
			}

			// Retain accordion expansion during wheel scrolling
			if (controller.app_provider != null && controller.app_provider.is_any_expanded ()) {
				controller.app_provider.cancel_collapse_timer ();
			}

			Gdk.ScrollDirection direction = event.direction;
			double raw_dx = 0.0, raw_dy = 0.0;
			bool has_deltas = (direction == Gdk.ScrollDirection.SMOOTH && event.get_scroll_deltas (out raw_dx, out raw_dy));

			if (direction == Gdk.ScrollDirection.SMOOTH) {
				if (has_deltas) {
					if (event.time - last_scroll_time > 400U) {
						smooth_scroll_dx = 0.0;
						smooth_scroll_dy = 0.0;
					}
					last_scroll_time = event.time;

					smooth_scroll_dx += raw_dx;
					smooth_scroll_dy += raw_dy;

					if (smooth_scroll_dy <= -0.7) {
						direction = Gdk.ScrollDirection.UP;
						smooth_scroll_dy = 0.0;
						smooth_scroll_dx = 0.0;
					} else if (smooth_scroll_dy >= 0.7) {
						direction = Gdk.ScrollDirection.DOWN;
						smooth_scroll_dy = 0.0;
						smooth_scroll_dx = 0.0;
					} else if (smooth_scroll_dx <= -0.7) {
						direction = Gdk.ScrollDirection.LEFT;
						smooth_scroll_dy = 0.0;
						smooth_scroll_dx = 0.0;
					} else if (smooth_scroll_dx >= 0.7) {
						direction = Gdk.ScrollDirection.RIGHT;
						smooth_scroll_dy = 0.0;
						smooth_scroll_dx = 0.0;
					} else {
						if (controller.position_manager.max_scroll_offset > 0.0 && !item_captures_scroll (HoveredItem)) {
							double d = (Math.fabs (raw_dx) > Math.fabs (raw_dy)) ? raw_dx : raw_dy;
							if (Math.fabs (d) > 0.02) {
								controller.position_manager.scroll_by (d * 50.0);
								return Gdk.EVENT_STOP;
							}
						}
						return Gdk.EVENT_STOP;
					}
				} else {
					return Gdk.EVENT_STOP;
				}
			} else if ((uint) direction >= 4) {
				return Gdk.EVENT_STOP;
			}

			if ((event.state & Gdk.ModifierType.CONTROL_MASK) != 0) {
				if (direction == Gdk.ScrollDirection.UP)
					controller.prefs.increase_icon_size ();
				else if (direction == Gdk.ScrollDirection.DOWN)
					controller.prefs.decrease_icon_size ();

				return Gdk.EVENT_STOP;
			}

			// =====================================================================
			// Dock Overflow Smooth Scrolling (Fork Integration by 史有虎 / IFtiger-hu)
			// =====================================================================
			if (controller.position_manager.max_scroll_offset > 0.0 && !item_captures_scroll (HoveredItem)) {
				if (direction == Gdk.ScrollDirection.LEFT || direction == Gdk.ScrollDirection.UP) {
					controller.position_manager.scroll_by (-80.0);
					return Gdk.EVENT_STOP;
				} else if (direction == Gdk.ScrollDirection.RIGHT || direction == Gdk.ScrollDirection.DOWN) {
					controller.position_manager.scroll_by (80.0);
					return Gdk.EVENT_STOP;
				}
			}

			if (HoveredItem != null) {
				if ((HoveredItem is VolumeDockItem || HoveredItem is BrightnessDockItem || HoveredItem is MprisDockItem)
					&& HoveredItem.Launcher != null && HoveredItem.Launcher != "") {
					int64 now_us = GLib.get_monotonic_time ();
					if (last_scroll_usage_launcher != HoveredItem.Launcher || (now_us - last_scroll_usage_time) >= 3000000) {
						last_scroll_usage_launcher = HoveredItem.Launcher;
						last_scroll_usage_time = now_us;
						AppUsageService.get_default ().note_item_launch (HoveredItem);
					}
				}
				controller.hover.hide ();
				HoveredItem.scrolled (direction, event.state, event.time);
				controller.renderer.animated_draw ();
			}

			return Gdk.EVENT_STOP;
		}

		bool item_captures_scroll (DockItem? item)
		{
			if (item == null)
				return false;
			if (item is VolumeDockItem || item is BrightnessDockItem || item is MprisDockItem)
				return true;
			if (item is ApplicationDockItem)
				return WindowManager.get_default ().window_count_for_app (((ApplicationDockItem) item).Launcher) > 1;
			return false;
		}

		void on_scale_factor_changed ()
		{
			if (is_window_cleaned_up || controller == null || !get_mapped ())
				return;
			input_rect = { -1, -1, -1, -1 };
			set_input_mask ();
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool configure_event (Gdk.EventConfigure event)
		{
			var win_rect = controller.position_manager.get_dock_window_region ();
			var needs_update = (win_rect.width != event.width || win_rect.height != event.height);

			if (needs_update) {
				if (++window_position_retry < 3) {
					update_size_and_position ();
				}
			} else {
				window_position_retry = 0;
			}

			var res = base.configure_event (event);
			if (get_mapped () && !is_window_cleaned_up && controller != null) {
				input_rect = { -1, -1, -1, -1 };
				set_input_mask ();
			}
			return res;
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool draw (Cairo.Context cr)
		{
			if (AbstractMain.is_screenshot_concealed) {
				cr.save ();
				cr.set_operator (Cairo.Operator.CLEAR);
				cr.paint ();
				cr.restore ();
				return Gdk.EVENT_STOP;
			}

			controller.renderer.draw (cr, controller.renderer.frame_time);

			if (popup_reposition_idle_id == 0U
				&& (controller.folder_menu.get_visible () || controller.tray_popup.get_visible () || controller.window_cards.get_visible ())) {
				popup_reposition_idle_id = GLib.Idle.add (() => {
					popup_reposition_idle_id = 0U;
					if (is_window_cleaned_up || controller == null)
						return GLib.Source.REMOVE;
					if (controller.folder_menu != null && controller.folder_menu.get_visible ())
						controller.folder_menu.update_position ();
					if (controller.tray_popup != null && controller.tray_popup.get_visible ())
						controller.tray_popup.update_position ();
					if (controller.window_cards != null && controller.window_cards.get_visible ())
						controller.window_cards.update_position ();
					return GLib.Source.REMOVE;
				});
			}

			return Gdk.EVENT_STOP;
		}

		/**
		 * {@inheritDoc}
		 */
		public override bool map_event (Gdk.EventAny event)
		{
			input_rect = { -1, -1, -1, -1 };
			set_input_mask ();
			if (post_map_input_mask_idle_id > 0U) {
				GLib.Source.remove (post_map_input_mask_idle_id);
				post_map_input_mask_idle_id = 0U;
			}
			// Re-apply input mask once after initial compositor configure/first-frame commit
			// so Wayland surfaces (especially GNOME Mutter with static ReserveSpace) never
			// retain a full-surface default input region above the dock (Issue #48).
			post_map_input_mask_idle_id = GLib.Idle.add (() => {
				post_map_input_mask_idle_id = 0U;
				if (is_window_cleaned_up || controller == null || !get_mapped ())
					return GLib.Source.REMOVE;
				input_rect = { -1, -1, -1, -1 };
				set_input_mask ();
				return GLib.Source.REMOVE;
			});
			// Trigger an immediate frame draw upon mapping to prevent waiting for a click
			controller.renderer.animated_draw ();
			return base.map_event (event);
		}

		void set_hovered_provider (DockItemProvider? provider)
		{
			if (HoveredItemProvider == provider)
				return;

			HoveredItemProvider = provider;
		}

		string format_hovered_tooltip_text ()
		{
			if (HoveredItem == null || HoveredItem.Text == null || HoveredItem.Text == "")
				return "";
			string tooltip_text = HoveredItem.Text;
			if (!controller.prefs.CategorizeItems) {
				if (HoveredItem is FileDockItem) {
					tooltip_text = "%s • %s".printf (HoveredItem.Text, _("Folder"));
				} else if (HoveredItem is TransientDockItem) {
					tooltip_text = "%s • %s".printf (HoveredItem.Text, _("Running"));
				} else if ((HoveredItem is PlankDockItem || (HoveredItem.Prefs != null && HoveredItem.Prefs.Launcher.has_prefix ("docklet://"))) && !(HoveredItem is TrashDockItem)) {
					tooltip_text = "%s • %s".printf (HoveredItem.Text, _("Docklet"));
				}
			}
			return tooltip_text;
		}

		void present_hovered_tooltip ()
		{
			if (is_window_cleaned_up || controller == null || !get_mapped ()
				|| controller.hide_manager.Hidden
				|| controller.hide_manager.FullscreenInhibit) {
				if (controller != null && controller.hover != null)
					controller.hover.hide ();
				return;
			}

			if (HoveredItem == null
				|| HoveredItem is SeparatorDockItem
				|| !controller.prefs.TooltipsEnabled
				|| controller.drag_manager.InternalDragActive
				|| controller.drag_manager.ExternalDragActive)
				return;

			if (menu_is_visible () || controller.folder_menu.get_visible () || controller.tray_popup.get_visible () || controller.window_cards.get_visible ()) {
				controller.hover.hide ();
				return;
			}

			string? tooltip_text = format_hovered_tooltip_text ();
			if (tooltip_text == null || tooltip_text == "") {
				controller.hover.hide ();
				return;
			}

			unowned HoverWindow hover = controller.hover;
			int x, y;
			hover.set_text (tooltip_text);
			controller.position_manager.get_hover_position (HoveredItem, out x, out y);
			var dock_region = controller.position_manager.get_dock_window_region ();
			var dock_span = controller.position_manager.is_horizontal_dock () ? dock_region.height : dock_region.width;
			var dock_thickness = Hal.Shell.resolve_tooltip_dock_thickness (
				controller.position_manager.get_visual_thickness (), dock_span);
			var monitor = PositionManager.get_monitor_for_plug_name (get_display (), controller.prefs.Monitor);
			hover.show_at (x, y, controller.position_manager.Position, dock_thickness, monitor);
		}

		void on_hovered_item_text_changed ()
		{
			if (HoveredItem != null && controller.hover.get_visible ())
				present_hovered_tooltip ();
		}

		void set_hovered (DockItem? item)
		{
			if (HoveredItem == item)
				return;

			if (HoveredItem != null) {
				HoveredItem.notify["Text"].disconnect (on_hovered_item_text_changed);
				HoveredItem.hovered ();
			}

			if (item != null) {
				item.notify["Text"].connect (on_hovered_item_text_changed);
				item.hovered ();
			}

			HoveredItem = item;

			if (controller.prefs.ZoomEnabled) {
				set_input_mask ();
			}

			if (hover_reposition_timer_id > 0U) {
				Source.remove (hover_reposition_timer_id);
				hover_reposition_timer_id = 0U;
			}

			if (controller.drag_manager.ExternalDragActive)
				return;

			controller.hover.hide ();

			if (HoveredItem == null
				|| HoveredItem is SeparatorDockItem
				|| !controller.prefs.TooltipsEnabled
				|| controller.drag_manager.InternalDragActive)
				return;

			hover_reposition_timer_id = GLib.Timeout.add (HOVER_DELAY_TIME, () => {
				hover_reposition_timer_id = 0U;
				if (HoveredItem == null)
					return false;
				present_hovered_tooltip ();
				return false;
			});
		}

		public bool update_hovered (int x, int y)
		{
			if (controller.hide_manager.Hidden) {
				set_hovered_provider (null);
				set_hovered (null);
				return false;
			}

			unowned PositionManager position_manager = controller.position_manager;
			unowned DockItem? drag_item = controller.drag_manager.DragItem;
			Gdk.Rectangle rect;

			bool drag_active = (controller.drag_manager.ExternalDragActive || controller.drag_manager.InternalDragActive);
			bool is_horiz = position_manager.is_horizontal_dock ();

			rect = position_manager.get_cursor_region ();
			if (y < rect.y || y >= rect.y + rect.height || x < rect.x || x >= rect.x + rect.width) {
				set_hovered_provider (null);
				set_hovered (null);
				return false;
			}

			bool found_hovered_provider = false;
			unowned DockItem? item = null;
			unowned DockItemProvider? provider = null;

			foreach (var element in controller.VisibleElements) {
				item = (element as DockItem);
				if (item != null) {
					rect = position_manager.get_hover_region_for_element (item);
					bool matches = false;
					if (drag_active) {
						if (is_horiz) {
							matches = (x >= rect.x && x < rect.x + rect.width && y >= 0 && y < position_manager.DockHeight);
						} else {
							matches = (y >= rect.y && y < rect.y + rect.height && x >= 0 && x < position_manager.DockWidth);
						}
					} else {
						matches = (y >= rect.y && y < rect.y + rect.height && x >= rect.x && x < rect.x + rect.width);
					}
					if (!matches)
						continue;

					if (drag_item == item)
						break;

					set_hovered_provider (null);
					set_hovered (item as DockItem);
					return true;
				}

				provider = (element as DockItemProvider);
				if (provider == null)
					continue;

				rect = position_manager.get_hover_region_for_element (provider);
				bool matches_prov = false;
				if (drag_active) {
					if (is_horiz) {
						matches_prov = (x >= rect.x && x < rect.x + rect.width && y >= 0 && y < position_manager.DockHeight);
					} else {
						matches_prov = (y >= rect.y && y < rect.y + rect.height && x >= 0 && x < position_manager.DockWidth);
					}
				} else {
					matches_prov = (y >= rect.y && y < rect.y + rect.height && x >= rect.x && x < rect.x + rect.width);
				}
				if (!matches_prov)
					continue;

				set_hovered_provider (provider);
				found_hovered_provider = true;

				unowned DockItem? best_el2 = null;
				double best_dist = double.MAX;

				foreach (var element2 in provider.VisibleElements) {
					rect = position_manager.get_hover_region_for_element (element2);
					bool matches_el2 = false;
					if (drag_active) {
						if (is_horiz) {
							matches_el2 = (x >= rect.x && x < rect.x + rect.width && y >= 0 && y < position_manager.DockHeight);
						} else {
							matches_el2 = (y >= rect.y && y < rect.y + rect.height && x >= 0 && x < position_manager.DockWidth);
						}
					} else {
						matches_el2 = (y >= rect.y && y < rect.y + rect.height && x >= rect.x && x < rect.x + rect.width);
					}
					if (!matches_el2)
						continue;

					double center_coord = is_horiz ? (rect.x + rect.width / 2.0) : (rect.y + rect.height / 2.0);
					double cursor_coord = is_horiz ? (double) x : (double) y;
					double dist = Math.fabs (cursor_coord - center_coord);
					if (dist < best_dist) {
						best_dist = dist;
						best_el2 = element2 as DockItem;
					}
				}

				if (best_el2 != null) {
					if (drag_item == best_el2)
						break;
					set_hovered (best_el2);
					return true;
				}
			}

			if (!found_hovered_provider)
				set_hovered_provider (null);
			set_hovered (null);
			return false;
		}

		public void update_size_and_position ()
		{
			unowned PositionManager position_manager = controller.position_manager;

			update_shell_dock_geometry ();

			var win_rect = position_manager.get_dock_window_region ();
			if (win_rect.width <= 0 || win_rect.height <= 0)
				return;

			int width_current, height_current;
			get_size_request (out width_current, out height_current);
			var needs_resize = (win_rect.width != width_current || win_rect.height != height_current);

			if (needs_resize || width_current <= 0) {
				Logger.verbose ("DockWindow.set_size_request (width = %i, height = %i)", win_rect.width, win_rect.height);
				set_size_request (win_rect.width, win_rect.height);
				resize (win_rect.width, win_rect.height);
				if (controller.renderer != null)
					controller.renderer.reset_buffers ();

				update_icon_regions ();
				input_rect = { -1, -1, -1, -1 };
				set_input_mask ();
				set_hovered_provider (null);
				set_hovered (null);
				update_exclusive_zone ();
			} else {
				set_input_mask ();
			}

			Hal.Shell.commit_dock_geometry (this, win_rect);
		}

		public void update_icon_regions ()
		{
			Logger.verbose ("DockWindow.update_icon_regions ()");
		}

		public void update_icon_region (ApplicationDockItem appitem)
		{
			Logger.verbose ("DockWindow.update_icon_region ('%s')", appitem.Text);
		}

		public bool menu_is_visible ()
		{
			return (menu != null && menu.get_visible ());
		}

		bool show_menu (DockItem? item, PopupButton button, Gdk.ModifierType state, int event_x, int event_y, Gdk.Event? trigger_event)
		{
			dismiss_menu (true);

			var gdk_win = get_window ();
			if (gdk_win == null || !get_mapped () || controller.hide_manager.Hidden)
				return false;

			if (controller.folder_menu.get_visible ())
				controller.folder_menu.close_menu ();

			if (controller.tray_popup.get_visible ())
				controller.tray_popup.close_menu ();

			if (controller.window_cards.get_visible ())
				controller.window_cards.close_cards ();

			menu_items = null;
			Gtk.MenuPositionFunc? position_func = null;
			message ("DockWindow: show_menu mapped_button=%u item=%s", (uint) button, item != null ? item.Text : "null");

			bool has_ctrl = (state & Gdk.ModifierType.CONTROL_MASK) != 0;
			bool has_alt = (state & Gdk.ModifierType.MOD1_MASK) != 0;
			bool has_shift = (state & Gdk.ModifierType.SHIFT_MASK) != 0;
			bool is_debug_combo = (has_ctrl && has_alt && has_shift);
			bool is_plain_ctrl = (has_ctrl && !has_alt && !has_shift);

			if ((button & PopupButton.RIGHT) != 0
				&& (item == null || item is SeparatorDockItem || item is PinnedExpanderDockItem || item is PlaceholderDockItem || is_plain_ctrl)) {
				menu_items = new Gee.ArrayList<Gtk.MenuItem> ();
				PreferencesDockItem.append_full_system_menu (controller, menu_items);
				if (is_debug_combo)
					menu_items.add_all (get_dock_debug_menu_items (controller));
				set_hovered_provider (null);
				set_hovered (null);
			} else if (item != null && item.is_valid () && item.has_menu_for_button (button)) {
				if ((button & PopupButton.RIGHT) != 0
					&& DefaultApplicationDockItemProvider.is_docklet_element (item)
					&& !(item is PreferencesDockItem)
					&& item.Launcher != null && item.Launcher != "") {
					AppUsageService.get_default ().note_item_launch (item);
				}
				menu_items = item.get_menu_items_for_button (button);
				bool can_keep_visible = (controller.app_provider != null
					&& ((controller.app_provider.is_pinned_accordion_enabled () && controller.app_provider.is_accordion_candidate (item))
						|| (controller.app_provider.is_docklets_accordion_enabled () && controller.app_provider.is_accordion_docklet (item))));
				if ((button & PopupButton.RIGHT) != 0
					&& controller.app_provider != null
					&& !controller.prefs.LockItems
					&& can_keep_visible
					&& !(item is ApplicationDockItem)
					&& item.Prefs != null) {
					if (menu_items.size > 0)
						menu_items.add (new Gtk.SeparatorMenuItem ());
					var keep_item = new Gtk.CheckMenuItem.with_mnemonic (_("Keep Always _Visible"));
					keep_item.active = item.Prefs.KeepVisible;
					var item_ref = GLib.WeakRef (item);
					keep_item.activate.connect (() => {
						var target = (DockItem?) item_ref.get ();
						if (target != null && target.Prefs != null)
							target.Prefs.KeepVisible = !target.Prefs.KeepVisible;
					});
					menu_items.add (keep_item);
				}
				if (is_debug_combo)
					menu_items.add_all (get_item_debug_menu_items (item));
				position_func = (Gtk.MenuPositionFunc) position_menu;

				if ((button & PopupButton.RIGHT) != 0 && !(item is PreferencesDockItem) && !(item is PlankDockItem)) {
					int access = controller.prefs.SystemMenuAccess;
					if (access == 4 && controller.name != "dock1")
						access = 1;
					if (access == 3) {
						PreferencesDockItem.append_full_system_menu (controller, menu_items);
					} else if (access == 2) {
						bool is_docklet = DefaultApplicationDockItemProvider.is_docklet_element (item) || (item is TrashDockItem) || (item is TrayDockItem);
						if (is_docklet) {
							PreferencesDockItem.append_full_system_menu (controller, menu_items);
						} else {
							bool has_docklets = false;
							foreach (var it in controller.Items) {
								if (DefaultApplicationDockItemProvider.is_docklet_element (it) || (it is TrashDockItem) || (it is TrayDockItem)) {
									has_docklets = true;
									break;
								}
							}
							if (!has_docklets) {
								PreferencesDockItem.append_full_system_menu (controller, menu_items);
							}
						}
					} else if (access == 1) {
						bool is_docklet = DefaultApplicationDockItemProvider.is_docklet_element (item) || (item is TrashDockItem) || (item is TrayDockItem);
						if (is_docklet) {
							PreferencesDockItem.append_full_system_menu (controller, menu_items);
						}
					} else {
						bool is_docklet = DefaultApplicationDockItemProvider.is_docklet_element (item) || (item is TrashDockItem) || (item is TrayDockItem);
						if (is_docklet) {
							var docklets_item = PreferencesDockItem.create_docklets_submenu_item (controller);
							if (docklets_item != null) {
								if (menu_items.size > 0)
									menu_items.add (new Gtk.SeparatorMenuItem ());
								menu_items.add (docklets_item);
							}
						}
						append_global_preferences_and_quit (menu_items);
					}
				}
			}

			if (menu_items == null || menu_items.size == 0)
				return false;

			menu = new Gtk.Menu ();
			menu.attach_to_widget (this, null);
			menu.show.connect (on_menu_show);
			menu.hide.connect (on_menu_hide);
			menu.cancel.connect (on_menu_cancel);
			menu.selection_done.connect (on_menu_selection_done);
			menu.grab_broken_event.connect (on_menu_grab_broken);

			var iterator = menu_items.bidir_list_iterator ();
			if (controller.prefs.Position == Gtk.PositionType.TOP && button != PopupButton.LEFT) {
				iterator.last ();
				do {
					var menu_item = iterator.get ();
					menu_item.show_all ();
					menu.append (menu_item);
				} while (iterator.previous ());
			} else {
				iterator.first ();
				do {
					var menu_item = iterator.get ();
					menu_item.show_all ();
					menu.append (menu_item);
				} while (iterator.next ());
			}

			Gdk.Gravity widget_anchor = Gdk.Gravity.NORTH;
			Gdk.Gravity menu_anchor = Gdk.Gravity.SOUTH;
			Gdk.Rectangle rect = Gdk.Rectangle ();
			var win_rect = controller.position_manager.get_dock_window_region ();
			int win_w = int.max (1, win_rect.width);
			int win_h = int.max (1, win_rect.height);

			int center_x = event_x;
			int center_y = event_y;
			if (item != null) {
				controller.position_manager.get_hover_position (item, out center_x, out center_y);
			}
			center_x = center_x.clamp (0, win_w - 1);
			center_y = center_y.clamp (0, win_h - 1);

			switch (controller.prefs.Position) {
			case Gtk.PositionType.TOP:
				widget_anchor = Gdk.Gravity.SOUTH;
				menu_anchor = Gdk.Gravity.NORTH;
				rect = Gdk.Rectangle () { x = center_x, y = win_h, width = 1, height = 1 };
				break;
			case Gtk.PositionType.LEFT:
				widget_anchor = Gdk.Gravity.EAST;
				menu_anchor = Gdk.Gravity.WEST;
				rect = Gdk.Rectangle () { x = win_w, y = center_y, width = 1, height = 1 };
				break;
			case Gtk.PositionType.RIGHT:
				widget_anchor = Gdk.Gravity.WEST;
				menu_anchor = Gdk.Gravity.EAST;
				rect = Gdk.Rectangle () { x = 0, y = center_y, width = 1, height = 1 };
				break;
			case Gtk.PositionType.BOTTOM:
			default:
				widget_anchor = Gdk.Gravity.NORTH;
				menu_anchor = Gdk.Gravity.SOUTH;
				rect = Gdk.Rectangle () { x = center_x, y = 0, width = 1, height = 1 };
				break;
			}

			var trigger = trigger_event != null ? trigger_event : last_button_event;
			menu.popup_at_rect (gdk_win, rect, widget_anchor, menu_anchor, trigger);

			return true;
		}

		void append_global_preferences_and_quit (Gee.ArrayList<Gtk.MenuItem> items)
		{
			items.add (new Gtk.SeparatorMenuItem ());

			var shortcuts_item = DockElement.create_menu_item (_("_Shortcuts & Gestures..."), "help-browser;;help-contents", true);
			shortcuts_item.activate.connect (() => {
				Application.get_default ().activate_action ("shortcuts", null);
			});
			items.add (shortcuts_item);

			var pref_item = DockElement.create_menu_item (_("_Preferences..."), "preferences-system", true);
			var ctrl_ref = GLib.WeakRef (controller);
			pref_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController);
				else
					Application.get_default ().activate_action ("preferences", null);
			});
			items.add (pref_item);

			var quit_item = DockElement.create_menu_item (_("_Quit"), "application-exit", true);
			quit_item.activate.connect (() => {
				Application.get_default ().activate_action ("quit", null);
			});
			items.add (quit_item);
		}

		static void open_debug_file (File? file)
		{
			if (file == null || file.get_path () == null || !file.query_exists ())
				return;

			if (file.query_file_type (FileQueryInfoFlags.NONE, null) == FileType.DIRECTORY) {
				System.get_default ().open (file);
				return;
			}

			string editor_launcher = Hal.Apps.get_default_app_for_role (DefaultAppRole.TEXT_EDITOR);
			if (editor_launcher != "" && Hal.Apps.launch_app (editor_launcher, { file.get_uri () }))
				return;

			System.get_default ().open (file);
		}

		static Gee.ArrayList<Gtk.MenuItem> get_dock_debug_menu_items (DockController controller)
		{
			var debug_items = new Gee.ArrayList<Gtk.MenuItem> ();

			debug_items.add (new Gtk.SeparatorMenuItem ());

			var dev_item = new Gtk.MenuItem.with_mnemonic (_("Developer _Tools"));
			var dev_submenu = new Gtk.Menu ();
			dev_item.set_submenu (dev_submenu);

			Gtk.MenuItem menu_item;

			var config_folder = controller.config_folder;
			menu_item = new Gtk.MenuItem.with_mnemonic (_("Open config folder"));
			menu_item.activate.connect (() => {
				open_debug_file (config_folder);
			});
			menu_item.sensitive = (config_folder != null && config_folder.get_path () != null && config_folder.query_exists ());
			dev_submenu.append (menu_item);

			File? theme_file = (controller.renderer != null && controller.renderer.theme != null)
				? controller.renderer.theme.get_backing_file () : null;
			menu_item = new Gtk.MenuItem.with_mnemonic (_("Open current theme file"));
			menu_item.activate.connect (() => {
				open_debug_file (theme_file);
			});
			menu_item.sensitive = (theme_file != null && theme_file.get_path () != null && theme_file.query_exists ());
			dev_submenu.append (menu_item);

			menu_item = new Gtk.MenuItem.with_mnemonic (_("Print app usage ranking"));
			menu_item.activate.connect (() => {
				print ("Smart Pinned Accordion — usage ranking (score = frecency, 2-week half-life):\n%s",
					AppUsageService.get_default ().describe_top (20));
			});
			dev_submenu.append (menu_item);

			dev_submenu.show_all ();
			debug_items.add (dev_item);

			return debug_items;
		}

		static Gee.ArrayList<Gtk.MenuItem> get_item_debug_menu_items (DockItem item)
		{
			var debug_items = new Gee.ArrayList<Gtk.MenuItem> ();

			debug_items.add (new Gtk.SeparatorMenuItem ());

			var dev_item = new Gtk.MenuItem.with_mnemonic (_("Developer _Tools"));
			var dev_submenu = new Gtk.Menu ();
			dev_item.set_submenu (dev_submenu);

			Gtk.MenuItem menu_item;

			var dock_item_file = item.Prefs.get_backing_file ();
			menu_item = new Gtk.MenuItem.with_mnemonic (_("Print info to stdout"));
			menu_item.activate.connect (() => {
				print ("DockItemFile: '%s'\nText = '%s'\nIcon = '%s'\nLauncher = '%s'\nCustomIcon = '%s'\nBrowserProfile = '%s'\nKeepVisible = %s\n",
					dock_item_file != null ? dock_item_file.get_uri () : "",
					item.Text, item.Icon, item.Launcher,
					item.Prefs.CustomIcon, item.Prefs.BrowserProfile,
					item.Prefs.KeepVisible ? "true" : "false");
			});
			dev_submenu.append (menu_item);

			menu_item = new Gtk.MenuItem.with_mnemonic (_("Open dockitem file"));
			menu_item.activate.connect (() => {
				open_debug_file (dock_item_file);
			});
			menu_item.sensitive = (dock_item_file != null && dock_item_file.get_path () != null && dock_item_file.query_exists ());
			dev_submenu.append (menu_item);

			File? launcher_file = (item.Launcher != null && item.Launcher.has_prefix ("file://"))
				? File.new_for_uri (item.Launcher) : null;
			menu_item = new Gtk.MenuItem.with_mnemonic (_("Open launcher file"));
			menu_item.activate.connect (() => {
				open_debug_file (launcher_file);
			});
			menu_item.sensitive = (launcher_file != null && launcher_file.get_path () != null && launcher_file.query_exists ());
			dev_submenu.append (menu_item);

			menu_item = new Gtk.MenuItem.with_mnemonic (_("Print usage score"));
			menu_item.activate.connect (() => {
				print ("%s\n", AppUsageService.get_default ().describe_item (item));
			});
			menu_item.sensitive = (item.Launcher != null && item.Launcher != "" && !(item is SeparatorDockItem) && !(item is PinnedExpanderDockItem));
			dev_submenu.append (menu_item);

			dev_submenu.show_all ();
			debug_items.add (dev_item);

			return debug_items;
		}

		void destroy_menu_widget (Gtk.Menu m)
		{
			if (m.get_visible ())
				m.popdown ();
			m.deactivate ();
			foreach (var w in m.get_children ())
				m.remove (w);
			if (m.get_attach_widget () != null)
				m.detach ();
			m.destroy ();
		}

		void flush_stale_menus ()
		{
			if (stale_menu_destroy_id > 0U) {
				GLib.Source.remove (stale_menu_destroy_id);
				stale_menu_destroy_id = 0U;
			}
			while (stale_menus.size > 0) {
				var m = stale_menus.remove_at (0);
				destroy_menu_widget (m);
			}
		}

		void finalize_menu_dismiss ()
		{
			if (is_window_cleaned_up || controller == null)
				return;
			update_icon_regions ();
			unowned HideManager hide_manager = controller.hide_manager;
			hide_manager.schedule_interaction_sync ();

			controller.check_collapse_after_interaction ();

			ClickedItem = null;
			menu_items = null;
		}

		void dismiss_menu (bool immediate = false)
		{
			if (menu == null)
				return;

			var old_menu = menu;
			menu = null;

			old_menu.show.disconnect (on_menu_show);
			old_menu.hide.disconnect (on_menu_hide);
			old_menu.cancel.disconnect (on_menu_cancel);
			old_menu.selection_done.disconnect (on_menu_selection_done);
			old_menu.grab_broken_event.disconnect (on_menu_grab_broken);

			if (old_menu.get_visible ())
				old_menu.popdown ();
			old_menu.deactivate ();

			if (immediate) {
				destroy_menu_widget (old_menu);
				finalize_menu_dismiss ();
				return;
			}

			if (!stale_menus.contains (old_menu))
				stale_menus.add (old_menu);
			if (stale_menu_destroy_id == 0U) {
				stale_menu_destroy_id = GLib.Idle.add (() => {
					stale_menu_destroy_id = 0U;
					flush_stale_menus ();
					return GLib.Source.REMOVE;
				});
			}

			finalize_menu_dismiss ();
		}

		void on_menu_cancel ()
		{
			dismiss_menu (false);
		}

		void on_menu_selection_done ()
		{
			dismiss_menu (false);
		}

		bool on_menu_grab_broken (Gdk.EventGrabBroken event)
		{
			if (event.implicit)
				return false;
			if (menu != null) {
				foreach (var w in menu.get_children ()) {
					var mi = w as Gtk.MenuItem;
					if (mi != null) {
						var sub = mi.get_submenu () as Gtk.Menu;
						if (sub != null && sub.get_visible ())
							return false;
					}
				}
			}
			if (event.grab_window == null)
				dismiss_menu (false);
			return false;
		}

		void on_menu_hide ()
		{
			dismiss_menu (false);
		}

		void on_menu_show ()
		{
			update_icon_regions ();
			controller.hover.hide ();
			controller.hide_manager.sync_disabled_now ();
			if (controller.app_provider != null)
				controller.app_provider.cancel_collapse_timer ();
			controller.renderer.animated_draw ();
		}

		[CCode (instance_pos = -1)]
		void position_menu (Gtk.Menu menu, ref int x, ref int y, out bool push_in)
		{
			Gtk.Requisition requisition;
			menu.get_preferred_size (null, out requisition);
			controller.position_manager.get_menu_position (HoveredItem, requisition, out x, out y);
			push_in = false;
		}

		Gdk.Rectangle input_rect = { 0, 0, 0, 0 };

		public void set_input_mask ()
		{
			var window = get_window ();
			if (window == null || !get_mapped ()) {
				input_rect = { -1, -1, -1, -1 };
				return;
			}

			var cursor_region = controller.position_manager.get_cursor_region ();
			if (cursor_region.x == input_rect.x &&
			    cursor_region.y == input_rect.y &&
			    cursor_region.width == input_rect.width &&
			    cursor_region.height == input_rect.height) {
				return;
			}
			input_rect = cursor_region;

			if (cursor_region.width <= 0 || cursor_region.height <= 0) {
				Hal.Shell.apply_input_region (this, new Cairo.Region ());
				return;
			}

			Cairo.RectangleInt region_rect = {
				cursor_region.x,
				cursor_region.y,
				cursor_region.width,
				cursor_region.height
			};
			Hal.Shell.apply_input_region (this, new Cairo.Region.rectangle (region_rect));
		}
	}
}