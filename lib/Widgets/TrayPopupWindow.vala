//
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
	 * Floating vertical-row System Tray popup anchored to a TrayMosaicDockItem
	 * (Option B). Reuses the FolderMenuWindow surface contract (PopupSurfaceKind.FOLDER_MENU)
	 * so popup positioning works across all target platforms with zero HAL edits.
	 */
	public class TrayPopupWindow : Gtk.Window
	{
		const int GAP = 4;
		const int ICON_SIZE = 22;
		const int MAX_HEIGHT = 420;
		const int MIN_WIDTH = 220;
		public const uint DISMISS_DELAY = 450U;

		weak DockController? _controller = null;
		public weak DockController controller {
			get { return _controller; }
			construct { _controller = value; }
		}
		bool is_window_cleaned_up = false;
		public TrayMosaicDockItem? TargetItem { get; protected set; default = null; }

		Gtk.Box main_box;
		Gtk.Box items_box;
		Gtk.ScrolledWindow scrolled;

		uint dismiss_timer_id = 0U;
		ulong theme_changed_id = 0UL;
		bool pointer_inside = false;
		bool context_menu_active = false;
		Gtk.Menu? active_context_menu = null;
		Gee.ArrayList<Gtk.Menu> stale_context_menus = new Gee.ArrayList<Gtk.Menu> ();
		uint stale_context_menu_idle_id = 0U;
		uint deferred_close_idle_id = 0U;

		bool has_last_pos = false;
		int last_center_x = -1;
		int last_center_y = -1;
		int last_pos_w = -1;
		int last_pos_h = -1;
		Gtk.PositionType last_pos_edge = Gtk.PositionType.BOTTOM;
		int last_thickness = -1;

		public TrayPopupWindow (DockController controller)
		{
			GLib.Object (
				type: Gtk.WindowType.TOPLEVEL,
				controller: controller
			);
		}

		construct
		{
			decorated = false;
			app_paintable = true;
			resizable = false;
			accept_focus = false;
			can_focus = false;
			Hal.Shell.init_popup_surface (this, PopupSurfaceKind.FOLDER_MENU);

			unowned Gdk.Screen screen = get_screen ();
			var visual = screen.get_rgba_visual ();
			if (visual != null)
				set_visual (visual);

			get_style_context ().add_class ("wayplank-folder-menu");

			main_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 4);
			main_box.margin = 8;
			add (main_box);

			scrolled = new Gtk.ScrolledWindow (null, null);
			scrolled.set_shadow_type (Gtk.ShadowType.NONE);
			scrolled.set_policy (Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC);
			scrolled.set_propagate_natural_width (true);
			scrolled.set_propagate_natural_height (true);
			scrolled.set_max_content_height (MAX_HEIGHT);
			scrolled.set_min_content_width (MIN_WIDTH);
			main_box.pack_start (scrolled, true, true, 0);

			items_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 2);
			scrolled.add (items_box);

			add_events (
				Gdk.EventMask.ENTER_NOTIFY_MASK |
				Gdk.EventMask.LEAVE_NOTIFY_MASK |
				Gdk.EventMask.POINTER_MOTION_MASK
			);

			enter_notify_event.connect (on_enter);
			leave_notify_event.connect (on_leave);

			hide.connect (() => {
				has_last_pos = false;
				cancel_dismiss_timer ();
				cancel_position_timer ();
				dismiss_context_menu (true);
			});
			unmap.connect (() => {
				has_last_pos = false;
				dismiss_context_menu (true);
			});

			theme_changed_id = SystemTheme.get_default ().theme_changed.connect (on_system_theme_changed);
		}

		void on_system_theme_changed (bool is_dark)
		{
			refresh_if_visible ();
			queue_draw ();
		}

		void cancel_position_timer ()
		{
			Hal.Shell.cancel_popup_sync (this);
		}

		bool on_enter (Gdk.EventCrossing event)
		{
			pointer_inside = true;
			cancel_dismiss_timer ();
			return false;
		}

		bool on_leave (Gdk.EventCrossing event)
		{
			if (event.detail != Gdk.NotifyType.INFERIOR) {
				pointer_inside = false;
				if (!context_menu_active)
					schedule_dismiss (DISMISS_DELAY);
			}
			return false;
		}

		public void cancel_dismiss_timer ()
		{
			if (dismiss_timer_id > 0U) {
				Source.remove (dismiss_timer_id);
				dismiss_timer_id = 0U;
			}
		}

		public void schedule_dismiss (uint delay_ms = DISMISS_DELAY)
		{
			if (context_menu_active)
				return;
			cancel_dismiss_timer ();
			dismiss_timer_id = Timeout.add (delay_ms, () => {
				dismiss_timer_id = 0U;
				if (!pointer_inside && !context_menu_active)
					close_menu ();
				return false;
			});
		}

		public void on_dock_hover (DockItem? hovered_item)
		{
			if (!get_visible () || TargetItem == null || context_menu_active)
				return;

			if (hovered_item == TargetItem) {
				cancel_dismiss_timer ();
				update_position ();
				return;
			}

			if (hovered_item != null) {
				close_menu ();
				return;
			}

			if (!pointer_inside && !context_menu_active)
				schedule_dismiss (DISMISS_DELAY);
		}

		public void on_dock_leave ()
		{
			if (!get_visible () || context_menu_active)
				return;
			if (!pointer_inside && !context_menu_active)
				schedule_dismiss (DISMISS_DELAY);
		}

		void clear_items ()
		{
			if (items_box == null)
				return;
			foreach (var w in items_box.get_children ())
				w.destroy ();
		}

		void destroy_context_menu_widget (Gtk.Menu m)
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

		void flush_stale_context_menus ()
		{
			if (stale_context_menu_idle_id > 0U) {
				GLib.Source.remove (stale_context_menu_idle_id);
				stale_context_menu_idle_id = 0U;
			}
			while (stale_context_menus.size > 0) {
				var m = stale_context_menus.remove_at (0);
				destroy_context_menu_widget (m);
			}
		}

		void dismiss_context_menu (bool immediate = false)
		{
			context_menu_active = false;
			if (active_context_menu == null)
				return;

			var old_menu = active_context_menu;
			active_context_menu = null;

			if (old_menu.get_visible ())
				old_menu.popdown ();
			old_menu.deactivate ();

			if (immediate) {
				destroy_context_menu_widget (old_menu);
				return;
			}

			if (!stale_context_menus.contains (old_menu))
				stale_context_menus.add (old_menu);
			if (stale_context_menu_idle_id == 0U) {
				stale_context_menu_idle_id = GLib.Idle.add (() => {
					stale_context_menu_idle_id = 0U;
					flush_stale_context_menus ();
					return GLib.Source.REMOVE;
				});
			}
		}

		void schedule_close_menu_after_action ()
		{
			dismiss_context_menu (false);
			if (deferred_close_idle_id > 0U)
				return;
			deferred_close_idle_id = GLib.Idle.add (() => {
				deferred_close_idle_id = 0U;
				if (!is_window_cleaned_up)
					close_menu (true);
				return GLib.Source.REMOVE;
			});
		}

		void cleanup_window_resources ()
		{
			if (is_window_cleaned_up)
				return;
			is_window_cleaned_up = true;
			has_last_pos = false;
			if (theme_changed_id != 0UL) {
				var sys_theme = SystemTheme.get_default ();
				if (GLib.SignalHandler.is_connected (sys_theme, theme_changed_id))
					sys_theme.disconnect (theme_changed_id);
				theme_changed_id = 0UL;
			}
			cancel_dismiss_timer ();
			cancel_position_timer ();
			if (deferred_close_idle_id > 0U) {
				GLib.Source.remove (deferred_close_idle_id);
				deferred_close_idle_id = 0U;
			}
			dismiss_context_menu (true);
			flush_stale_context_menus ();
			_controller = null;
		}

		public override void destroy ()
		{
			cleanup_window_resources ();
			clear_items ();
			base.destroy ();
		}

		~TrayPopupWindow ()
		{
			cleanup_window_resources ();
		}

		public override bool draw (Cairo.Context cr)
		{
			var width = get_allocated_width ();
			var height = get_allocated_height ();
			if (width <= 0 || height <= 0)
				return base.draw (cr);

			cr.save ();
			cr.set_operator (Cairo.Operator.CLEAR);
			cr.paint ();
			cr.restore ();

			cr.save ();

			double radius = 7.0;
			double line_width = 1.0;

			Theme.draw_rounded_rect (cr,
				line_width / 2.0, line_width / 2.0,
				width - line_width, height - line_width,
				radius, radius, line_width);

			bool dark = SystemTheme.get_default ().is_dark;
			if (dark)
				cr.set_source_rgba (28.0 / 255.0, 28.0 / 255.0, 30.0 / 255.0, 0.95);
			else
				cr.set_source_rgba (248.0 / 255.0, 249.0 / 255.0, 251.0 / 255.0, 0.96);
			cr.fill_preserve ();

			if (dark)
				cr.set_source_rgba (1.0, 1.0, 1.0, 0.18);
			else
				cr.set_source_rgba (0.0, 0.0, 0.0, 0.14);
			cr.set_line_width (line_width);
			cr.stroke ();

			cr.restore ();

			return base.draw (cr);
		}

		public void show_for_item (TrayMosaicDockItem item)
		{
			TargetItem = item;
			pointer_inside = false;
			cancel_dismiss_timer ();
			cancel_position_timer ();

			populate_items ();
			show_all ();

			var display = get_display ();
			var monitor = (display != null && controller != null)
				? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor)
				: null;
			Hal.Shell.set_surface_monitor (this, monitor);

			update_position (true);
			if (TargetItem != null && controller != null) {
				unowned PositionManager pm = controller.position_manager;
				var val = pm.get_draw_value_for_item (TargetItem);
				Hal.Shell.sync_popup_after_show (
					this, PopupSurfaceKind.FOLDER_MENU, monitor, pm.Position,
					(int) Math.round (val.center.x), (int) Math.round (val.center.y),
					pm.get_visual_thickness_for_item (TargetItem), GAP
				);
			}
			if (controller != null && controller.hide_manager != null)
				controller.hide_manager.sync_disabled_now ();
		}

		public void refresh_if_visible ()
		{
			if (!get_visible () || TargetItem == null || context_menu_active)
				return;
			double saved_scroll = 0.0;
			var vadj = (scrolled != null) ? scrolled.get_vadjustment () : null;
			if (vadj != null)
				saved_scroll = vadj.value;
			populate_items ();
			show_all ();
			if (vadj != null && saved_scroll > 0.0) {
				double max_val = double.max (0.0, vadj.upper - vadj.page_size);
				vadj.value = saved_scroll.clamp (0.0, max_val);
			}
			update_position (true);
		}

		public void close_menu (bool force = false)
		{
			if (!force && context_menu_active)
				return;
			if (deferred_close_idle_id > 0U) {
				GLib.Source.remove (deferred_close_idle_id);
				deferred_close_idle_id = 0U;
			}
			cancel_dismiss_timer ();
			cancel_position_timer ();
			dismiss_context_menu (true);
			flush_stale_context_menus ();
			has_last_pos = false;
			context_menu_active = false;
			pointer_inside = false;
			hide ();
			clear_items ();
			TargetItem = null;
			if (controller != null) {
				controller.check_collapse_after_interaction (this);
				if (controller.hide_manager != null)
					controller.hide_manager.schedule_interaction_sync ();
			}
		}

		void populate_items ()
		{
			clear_items ();

			var header = new Gtk.Label (_("System Tray"));
			header.get_style_context ().add_class ("folder-menu-header");
			header.set_xalign (0.0f);
			items_box.pack_start (header, false, false, 0);

			var sep = new Gtk.Separator (Gtk.Orientation.HORIZONTAL);
			items_box.pack_start (sep, false, false, 2);

			var keys = Hal.Tray.list_items ();
			if (keys.size == 0) {
				var empty_lbl = new Gtk.Label (_("No active tray icons"));
				empty_lbl.get_style_context ().add_class ("folder-menu-header");
				items_box.pack_start (empty_lbl, false, false, 8);
				items_box.show_all ();
				return;
			}

			// Sort NeedsAttention items first while preserving natural order among peers
			var ordered = new Gee.ArrayList<string> ();
			foreach (var k in keys) {
				var info = Hal.Tray.get_item (k);
				if (info != null && info.status == "NeedsAttention")
					ordered.add (k);
			}
			foreach (var k in keys) {
				if (!ordered.contains (k))
					ordered.add (k);
			}

			bool dark = SystemTheme.get_default ().is_dark;
			int scale = get_scale_factor ();
			if (scale < 1)
				scale = 1;

			foreach (var tray_key in ordered) {
				var info = Hal.Tray.get_item (tray_key);
				if (info == null)
					continue;

				bool attention = (info.status == "NeedsAttention");
				string label_text = TrayDockItem.resolve_label_for_info (info);

				var eb = new Gtk.EventBox ();
				eb.get_style_context ().add_class ("folder-menu-item");
				eb.add_events (
					Gdk.EventMask.ENTER_NOTIFY_MASK |
					Gdk.EventMask.LEAVE_NOTIFY_MASK |
					Gdk.EventMask.BUTTON_PRESS_MASK |
					Gdk.EventMask.SCROLL_MASK
				);

				eb.enter_notify_event.connect (() => {
					eb.set_state_flags (Gtk.StateFlags.PRELIGHT, false);
					eb.get_style_context ().add_class ("hovered");
					cancel_dismiss_timer ();
					pointer_inside = true;
					return false;
				});
				eb.leave_notify_event.connect (() => {
					eb.unset_state_flags (Gtk.StateFlags.PRELIGHT);
					eb.get_style_context ().remove_class ("hovered");
					return false;
				});
				eb.realize.connect (() => {
					if (eb.get_window () != null)
						eb.get_window ().set_cursor (new Gdk.Cursor.for_display (eb.get_display (), Gdk.CursorType.HAND2));
				});

				var row = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
				var pb = TrayDockItem.resolve_pixbuf_for_key (tray_key, ICON_SIZE * scale, dark);
				Gtk.Image img;
				if (pb != null) {
					var surf = Gdk.cairo_surface_create_from_pixbuf (pb, scale, get_window ());
					img = new Gtk.Image.from_surface (surf);
				} else {
					img = new Gtk.Image.from_icon_name ("image-missing", Gtk.IconSize.MENU);
				}
				row.pack_start (img, false, false, 0);

				var lbl = new Gtk.Label (label_text);
				lbl.get_style_context ().add_class ("folder-menu-label");
				lbl.set_xalign (0.0f);
				lbl.set_ellipsize (Pango.EllipsizeMode.END);
				lbl.set_max_width_chars (30);
				if (attention)
					lbl.set_markup ("<b>%s</b>".printf (Markup.escape_text (label_text)));
				row.pack_start (lbl, true, true, 0);

				if (attention) {
					var dot = new Gtk.Label ("●");
					dot.set_markup ("<span foreground='#f59e0b'>●</span>");
					row.pack_end (dot, false, false, 0);
				}

				eb.add (row);

				string key_cap = tray_key;
				bool opens_menu = (info.item_is_menu && info.has_menu);
				eb.button_press_event.connect ((event) => {
					if (event.button == Gdk.BUTTON_PRIMARY) {
						if (opens_menu) {
							open_row_context_menu (key_cap, event);
						} else {
							Hal.Tray.activate (key_cap);
							schedule_close_menu_after_action ();
						}
						return true;
					} else if (event.button == Gdk.BUTTON_MIDDLE) {
						Hal.Tray.secondary_activate (key_cap);
						schedule_close_menu_after_action ();
						return true;
					} else if (event.button == Gdk.BUTTON_SECONDARY) {
						open_row_context_menu (key_cap, event);
						return true;
					}
					return false;
				});

				eb.scroll_event.connect ((event) => {
					switch (event.direction) {
					case Gdk.ScrollDirection.UP:
						Hal.Tray.scroll (key_cap, 1, false);
						return true;
					case Gdk.ScrollDirection.DOWN:
						Hal.Tray.scroll (key_cap, -1, false);
						return true;
					case Gdk.ScrollDirection.LEFT:
						Hal.Tray.scroll (key_cap, -1, true);
						return true;
					case Gdk.ScrollDirection.RIGHT:
						Hal.Tray.scroll (key_cap, 1, true);
						return true;
					default:
						return false;
					}
				});

				items_box.pack_start (eb, false, false, 0);
			}

			items_box.show_all ();
		}

		void open_row_context_menu (string tray_key, Gdk.EventButton event)
		{
			dismiss_context_menu (true);

			var menu_items = TrayDockItem.build_menu_items_for_key (tray_key, () => {
				schedule_close_menu_after_action ();
			});
			if (menu_items.size == 0) {
				var open_item = DockElement.create_menu_item (_("_Open"), "document-open", true);
				open_item.activate.connect (() => {
					Hal.Tray.activate (tray_key);
					schedule_close_menu_after_action ();
				});
				menu_items.add (open_item);
			}

			var menu = new Gtk.Menu ();
			foreach (var mi in menu_items)
				menu.append (mi);

			context_menu_active = true;
			active_context_menu = menu;
			cancel_dismiss_timer ();

			menu.deactivate.connect (() => {
				if (active_context_menu == menu)
					dismiss_context_menu (false);
				if (!pointer_inside)
					schedule_dismiss (DISMISS_DELAY);
			});

			menu.show_all ();
			menu.popup_at_pointer ((Gdk.Event) event);
		}

		public void update_position (bool force = false)
		{
			if (TargetItem == null || !TargetItem.is_valid () || !get_visible () || controller == null)
				return;

			unowned PositionManager pm = controller.position_manager;
			var val = pm.get_draw_value_for_item (TargetItem);

			Gtk.Requisition req;
			get_preferred_size (null, out req);
			int width = req.width > 0 ? req.width : MIN_WIDTH;
			int height = req.height > 0 ? req.height : 80;

			var display = get_display ();
			var monitor = (display != null) ? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor) : null;

			int center_x = (int) Math.round (val.center.x);
			int center_y = (int) Math.round (val.center.y);
			int visual_thickness = pm.get_visual_thickness_for_item (TargetItem);

			if (!force && has_last_pos
				&& center_x == last_center_x
				&& center_y == last_center_y
				&& width == last_pos_w
				&& height == last_pos_h
				&& pm.Position == last_pos_edge
				&& visual_thickness == last_thickness) {
				return;
			}
			has_last_pos = true;
			last_center_x = center_x;
			last_center_y = center_y;
			last_pos_w = width;
			last_pos_h = height;
			last_pos_edge = pm.Position;
			last_thickness = visual_thickness;

			Hal.Shell.position_popup_surface (
				this, PopupSurfaceKind.FOLDER_MENU, monitor, pm.Position,
				center_x, center_y, width, height, visual_thickness, GAP
			);
		}
	}
}
