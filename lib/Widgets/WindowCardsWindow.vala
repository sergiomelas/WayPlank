//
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
	 * Floating Cairo window cards popup window for multi-window applications.
	 * Positioned above or beside the dock using exact surgical tooltip/menu coordinates,
	 * completely preserving dock HAL stability while adopting the fork's pill card aesthetics.
	 */
	public class WindowCardsWindow : Gtk.Window
	{
		const int GAP = 4;
		const int CARD_WIDTH = 204;
		const int CARD_HEIGHT = 148;
		public const uint DISMISS_DELAY = 450U;

		weak DockController? _controller = null;
		public weak DockController controller {
			get { return _controller; }
			construct { _controller = value; }
		}
		bool is_window_cleaned_up = false;
		public ApplicationDockItem? TargetItem { get; protected set; default = null; }

		Gtk.Box main_box;
		Gtk.Box cards_box;
		Gtk.ScrolledWindow scrolled;

		uint dismiss_timer_id = 0U;
		bool pointer_inside = false;
		Gtk.CssProvider? css_provider = null;
		unowned Gdk.Screen? css_screen = null;

		bool has_last_pos = false;
		int last_center_x = -1;
		int last_center_y = -1;
		int last_pos_w = -1;
		int last_pos_h = -1;
		Gtk.PositionType last_pos_edge = Gtk.PositionType.BOTTOM;
		int last_thickness = -1;
		double smooth_scroll_dx = 0.0;
		double smooth_scroll_dy = 0.0;
		uint32 last_scroll_time = 0U;
		ulong theme_changed_id = 0UL;

		static Pango.FontDescription? cached_font_title = null;
		static Pango.FontDescription? cached_font_sub = null;

		public WindowCardsWindow (DockController controller)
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
			Hal.Shell.init_popup_surface (this, PopupSurfaceKind.PREVIEW_CARDS);

			unowned Gdk.Screen screen = get_screen ();
			var visual = screen.get_rgba_visual ();
			if (visual != null)
				set_visual (visual);

			get_style_context ().add_class ("wayplank-window-cards");

			main_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 4);
			main_box.margin = 6;
			add (main_box);

			scrolled = new Gtk.ScrolledWindow (null, null);
			scrolled.set_shadow_type (Gtk.ShadowType.NONE);
			scrolled.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.NEVER);
			scrolled.set_propagate_natural_width (true);
			scrolled.set_propagate_natural_height (true);
			scrolled.set_max_content_width (980);
			main_box.pack_start (scrolled, true, true, 0);

			cards_box = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6);
			scrolled.add (cards_box);

			apply_theme_style ();

			add_events (
				Gdk.EventMask.ENTER_NOTIFY_MASK |
				Gdk.EventMask.LEAVE_NOTIFY_MASK |
				Gdk.EventMask.POINTER_MOTION_MASK |
				Gdk.EventMask.SCROLL_MASK
			);

			enter_notify_event.connect (on_enter);
			leave_notify_event.connect (on_leave);
			motion_notify_event.connect (() => {
				pointer_inside = true;
				cancel_dismiss_timer ();
				return false;
			});
			scroll_event.connect (on_scroll);

			hide.connect (() => {
				has_last_pos = false;
				cancel_dismiss_timer ();
				cancel_position_timers ();
			});
			unmap.connect (() => {
				has_last_pos = false;
			});

			WindowManager.get_default ().windows_refreshed.connect (on_windows_refreshed);
			WindowManager.get_default ().captions_updated.connect (on_captions_updated);
			theme_changed_id = SystemTheme.get_default ().theme_changed.connect (on_system_theme_changed);
		}

		void on_system_theme_changed (bool is_dark)
		{
			queue_draw ();
			if (cards_box != null) {
				foreach (var child in cards_box.get_children ())
					child.queue_draw ();
			}
		}

		void remove_theme_style ()
		{
			if (css_provider != null) {
				unowned Gdk.Screen? screen = css_screen ?? get_screen () ?? Gdk.Screen.get_default ();
				if (screen != null)
					Gtk.StyleContext.remove_provider_for_screen (screen, css_provider);
				css_provider = null;
				css_screen = null;
			}
		}

		void clear_cards ()
		{
			if (cards_box == null)
				return;
			foreach (var child in cards_box.get_children ())
				child.destroy ();
		}

		void cleanup_window_resources ()
		{
			if (is_window_cleaned_up)
				return;
			is_window_cleaned_up = true;
			has_last_pos = false;
			cancel_dismiss_timer ();
			cancel_position_timers ();
			WindowManager.get_default ().windows_refreshed.disconnect (on_windows_refreshed);
			WindowManager.get_default ().captions_updated.disconnect (on_captions_updated);
			if (theme_changed_id != 0UL) {
				SystemTheme.get_default ().disconnect (theme_changed_id);
				theme_changed_id = 0UL;
			}
			remove_theme_style ();
			_controller = null;
		}

		public override void destroy ()
		{
			cleanup_window_resources ();
			clear_cards ();
			base.destroy ();
		}

		~WindowCardsWindow ()
		{
			cleanup_window_resources ();
		}

		void cancel_position_timers ()
		{
			Hal.Shell.cancel_popup_sync (this);
		}

		void schedule_popup_sync ()
		{
			if (TargetItem == null || !TargetItem.is_valid () || !get_visible ())
				return;
			var display = get_display ();
			var monitor = (display != null) ? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor) : null;
			unowned PositionManager pm = controller.position_manager;
			var val = pm.get_draw_value_for_item (TargetItem);
			Hal.Shell.sync_popup_after_show (
				this, PopupSurfaceKind.PREVIEW_CARDS, monitor, pm.Position,
				(int) Math.round (val.center.x), (int) Math.round (val.center.y),
				pm.get_visual_thickness_for_item (TargetItem), GAP
			);
		}

		bool on_scroll (Gdk.EventScroll event)
		{
			if (TargetItem == null)
				return false;

			bool forward = false;
			if (event.direction == Gdk.ScrollDirection.UP || event.direction == Gdk.ScrollDirection.RIGHT) {
				forward = true;
			} else if (event.direction == Gdk.ScrollDirection.DOWN || event.direction == Gdk.ScrollDirection.LEFT) {
				forward = false;
			} else if (event.direction == Gdk.ScrollDirection.SMOOTH) {
				double raw_dx = 0.0, raw_dy = 0.0;
				if (!event.get_scroll_deltas (out raw_dx, out raw_dy)) {
					raw_dx = event.delta_x;
					raw_dy = event.delta_y;
				}
				if (raw_dx == 0.0 && raw_dy == 0.0)
					return Gdk.EVENT_STOP;
				if (event.time - last_scroll_time > 400U) {
					smooth_scroll_dx = 0.0;
					smooth_scroll_dy = 0.0;
				}
				last_scroll_time = event.time;
				smooth_scroll_dx += raw_dx;
				smooth_scroll_dy += raw_dy;

				if (smooth_scroll_dy <= -0.7) {
					forward = true;
					smooth_scroll_dx = 0.0;
					smooth_scroll_dy = 0.0;
				} else if (smooth_scroll_dy >= 0.7) {
					forward = false;
					smooth_scroll_dx = 0.0;
					smooth_scroll_dy = 0.0;
				} else if (smooth_scroll_dx <= -0.7) {
					forward = false;
					smooth_scroll_dx = 0.0;
					smooth_scroll_dy = 0.0;
				} else if (smooth_scroll_dx >= 0.7) {
					forward = true;
					smooth_scroll_dx = 0.0;
					smooth_scroll_dy = 0.0;
				} else {
					return Gdk.EVENT_STOP;
				}
			} else {
				return Gdk.EVENT_STOP;
			}

			string? uuid;
			if (WindowManager.get_default ().cycle_window (TargetItem.Launcher, forward, out uuid)) {
				Hal.Windows.perform_window_action (uuid, WindowAction.ACTIVATE);
			}
			return Gdk.EVENT_STOP;
		}

		void on_captions_updated ()
		{
			if (!get_visible () || TargetItem == null || cards_box == null)
				return;
			cards_box.queue_draw ();
		}

		void on_windows_refreshed ()
		{
			if (!get_visible () || TargetItem == null)
				return;

			var windows = WindowManager.get_default ().matching_windows (TargetItem.Launcher);
			if (windows.size == 0) {
				close_cards ();
				return;
			}

			// If window count changed, rebuild cards
			if (windows.size != cards_box.get_children ().length ()) {
				populate_cards ();
				update_position (true);
				schedule_popup_sync ();
			} else {
				// Re-draw all cards to shift active cyan highlight
				cards_box.queue_draw ();
			}
		}

		void apply_theme_style ()
		{
			if (css_provider != null)
				return;

			css_provider = new Gtk.CssProvider ();
			try {
				css_provider.load_from_data (
					"window.wayplank-window-cards {\n" +
					"    background-color: transparent;\n" +
					"}\n" +
					".wayplank-card-eb {\n" +
					"    border-radius: 8px;\n" +
					"    background-color: transparent;\n" +
					"}\n"
				);
				css_screen = get_screen () ?? Gdk.Screen.get_default ();
				if (css_screen != null) {
					Gtk.StyleContext.add_provider_for_screen (
						css_screen, css_provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
					);
				}
			} catch (GLib.Error e) {
				warning ("WindowCardsWindow css error: %s", e.message);
			}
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

			double radius = 10.0;
			double line_width = 1.0;

			// Draw rounded cornered popup rectangle matching menu aesthetics
			Theme.draw_rounded_rect (cr,
				line_width / 2.0, line_width / 2.0,
				width - line_width, height - line_width,
				radius, radius, line_width);

			// Background & border adapting to active system Light/Dark theme
			bool dark = SystemTheme.get_default ().is_dark;
			if (dark) {
				cr.set_source_rgba (20.0 / 255.0, 22.0 / 255.0, 30.0 / 255.0, 0.96);
			} else {
				cr.set_source_rgba (245.0 / 255.0, 246.0 / 255.0, 250.0 / 255.0, 0.96);
			}
			cr.fill_preserve ();

			if (dark) {
				cr.set_source_rgba (1.0, 1.0, 1.0, 0.15);
			} else {
				cr.set_source_rgba (0.0, 0.0, 0.0, 0.14);
			}
			cr.set_line_width (line_width);
			cr.stroke ();

			cr.restore ();

			return base.draw (cr);
		}

		public void show_for_item (ApplicationDockItem item)
		{
			TargetItem = item;
			pointer_inside = false;
			smooth_scroll_dx = 0.0;
			smooth_scroll_dy = 0.0;
			cancel_dismiss_timer ();
			cancel_position_timers ();

			populate_cards ();
			show_all ();

			var display = get_display ();
			var monitor = (display != null) ? PositionManager.get_monitor_for_plug_name (display, controller.prefs.Monitor) : null;
			Hal.Shell.set_surface_monitor (this, monitor);

			update_position (true);
			schedule_popup_sync ();
		}

		public void close_cards ()
		{
			cancel_dismiss_timer ();
			cancel_position_timers ();
			has_last_pos = false;
			pointer_inside = false;
			hide ();
			clear_cards ();
			TargetItem = null;
			if (controller != null) {
				controller.check_collapse_after_interaction (this);
				if (controller.hide_manager != null)
					controller.hide_manager.schedule_interaction_sync ();
			}
		}

		static string clean_window_caption (string caption, string app_text)
		{
			var trimmed = caption.strip ();
			if (trimmed.length == 0)
				return app_text;

			var suffixes = new string[] {
				" — " + app_text,
				" - " + app_text,
				" — " + app_text.down (),
				" - " + app_text.down ()
			};
			foreach (var suffix in suffixes) {
				if (trimmed.has_suffix (suffix)) {
					var sub = trimmed.substring (0, trimmed.length - suffix.length).strip ();
					if (sub.length > 0)
						return sub;
				}
			}
			return trimmed;
		}

		void populate_cards ()
		{
			clear_cards ();

			if (TargetItem == null)
				return;

			var windows = WindowManager.get_default ().matching_windows (TargetItem.Launcher);
			if (windows.size == 0) {
				close_cards ();
				return;
			}

			// Sort windows: Active first, then by Caption
			var sorted = new Gee.ArrayList<WindowInfo> ();
			sorted.add_all (windows);
			sorted.sort ((a, b) => {
				if (a.Active && !b.Active) return -1;
				if (!a.Active && b.Active) return 1;
				return GLib.strcmp (a.Caption, b.Caption);
			});

			foreach (var win in sorted) {
				var card = create_card_widget (win);
				cards_box.pack_start (card, false, false, 0);
			}

			cards_box.show_all ();
		}

		static void apply_card_aspect_size (Gtk.EventBox eb, Gtk.DrawingArea da, Gdk.Pixbuf pix)
		{
			int pw = int.max (106, int.min (190, pix.get_width ()));
			int ph = int.max (76, int.min (160, pix.get_height ()));
			int cw = pw + 14;
			int ch = ph + 44;
			int cur_w = 0, cur_h = 0;
			eb.get_size_request (out cur_w, out cur_h);
			if (cur_w != cw || cur_h != ch) {
				eb.set_size_request (cw, ch);
				da.set_size_request (cw, ch);
			}
		}

		Gtk.Widget create_card_widget (WindowInfo win)
		{
			var eb = new Gtk.EventBox ();
			eb.set_visible_window (true);
			eb.set_above_child (true);
			eb.set_valign (Gtk.Align.CENTER);
			eb.set_size_request (CARD_WIDTH, CARD_HEIGHT);
			eb.get_style_context ().add_class ("wayplank-card-eb");
			eb.add_events (
				Gdk.EventMask.BUTTON_PRESS_MASK |
				Gdk.EventMask.ENTER_NOTIFY_MASK |
				Gdk.EventMask.LEAVE_NOTIFY_MASK |
				Gdk.EventMask.POINTER_MOTION_MASK
			);

			eb.realize.connect (() => {
				if (eb.get_window () != null)
					eb.get_window ().set_cursor (new Gdk.Cursor.for_display (eb.get_display (), Gdk.CursorType.HAND2));
			});

			bool is_card_hovered = false;
			bool is_close_hovered = false;

			int icon_px = 16;
			int icon_large_px = 44;
			Gdk.Pixbuf? app_icon = null;
			Gdk.Pixbuf? app_icon_large = null;
			if (TargetItem != null && TargetItem.Icon != "") {
				app_icon = DrawingService.load_icon (TargetItem.Icon, icon_px, icon_px);
				app_icon_large = DrawingService.load_icon (TargetItem.Icon, icon_large_px, icon_large_px);
			}
			if (app_icon == null && win.DesktopFileName != "") {
				app_icon = DrawingService.load_icon (win.DesktopFileName, icon_px, icon_px);
				app_icon_large = DrawingService.load_icon (win.DesktopFileName, icon_large_px, icon_large_px);
			}
			if (app_icon == null && win.ResourceClass != "") {
				app_icon = DrawingService.load_icon (win.ResourceClass, icon_px, icon_px);
				app_icon_large = DrawingService.load_icon (win.ResourceClass, icon_large_px, icon_large_px);
			}
			if (app_icon == null) {
				app_icon = DrawingService.load_icon ("application-x-executable", icon_px, icon_px);
				app_icon_large = DrawingService.load_icon ("application-x-executable", icon_large_px, icon_large_px);
			}

			var da = new Gtk.DrawingArea ();
			da.set_size_request (CARD_WIDTH, CARD_HEIGHT);

			string app_text = (TargetItem != null) ? TargetItem.Text : _("Application");
			string cleaned_caption = clean_window_caption (win.Caption, app_text);

			int max_prev_w = 190;
			int max_prev_h = 160;

			Gdk.Pixbuf? thumb_pixbuf = Hal.Thumbnails.get_cached (win.Id);
			if (thumb_pixbuf != null)
				apply_card_aspect_size (eb, da, thumb_pixbuf);

			if (thumb_pixbuf == null || Hal.Thumbnails.is_stale (win.Id)) {
				GLib.WeakRef self_ref = GLib.WeakRef (this);
				GLib.WeakRef eb_ref = GLib.WeakRef (eb);
				GLib.WeakRef da_ref = GLib.WeakRef (da);
				Hal.Thumbnails.request_thumbnail (win.Id, max_prev_w, max_prev_h, (pix) => {
					if (pix != null) {
						thumb_pixbuf = pix;
						var self_win = (WindowCardsWindow?) self_ref.get ();
						var eb_widget = (Gtk.EventBox?) eb_ref.get ();
						var da_widget = (Gtk.DrawingArea?) da_ref.get ();
						if (eb_widget != null && da_widget != null)
							apply_card_aspect_size (eb_widget, da_widget, pix);
						if (da_widget != null && da_widget.get_realized ())
							da_widget.queue_draw ();
						if (self_win != null && self_win.get_visible ()) {
							self_win.update_position (true);
							self_win.schedule_popup_sync ();
							self_win.cards_box.queue_draw ();
							self_win.queue_draw ();
						}
					}
				});
			}

			da.draw.connect ((cr) => {
				int w = da.get_allocated_width ();
				int h = da.get_allocated_height ();
				if (w <= 0 || h <= 0)
					return false;

				cr.save ();

				double card_x = 2.0;
				double card_y = 2.0;
				double card_w = w - 4.0;
				double card_h = h - 4.0;
				double card_r = 7.0;

				// 1. Outer rounded card capsule base
				Theme.draw_rounded_rect (cr, card_x, card_y, card_w, card_h, card_r, card_r, 0.0);

				bool is_win_active = false;
				bool demands_attn = false;
				string draw_caption = cleaned_caption;
				if (TargetItem != null) {
					var cur_windows = WindowManager.get_default ().matching_windows (TargetItem.Launcher);
					foreach (var win_item in cur_windows) {
						if (win_item.Id == win.Id) {
							is_win_active = win_item.Active;
							demands_attn = win_item.DemandsAttention;
							if (win_item.Caption != null && win_item.Caption.length > 0)
								draw_caption = clean_window_caption (win_item.Caption, app_text);
							break;
						}
					}
				}

				bool dark = SystemTheme.get_default ().is_dark;

				if (dark) {
					if (is_card_hovered) {
						cr.set_source_rgba (36.0 / 255.0, 42.0 / 255.0, 56.0 / 255.0, 0.98);
					} else if (is_win_active) {
						cr.set_source_rgba (32.0 / 255.0, 44.0 / 255.0, 64.0 / 255.0, 0.96);
					} else {
						cr.set_source_rgba (28.0 / 255.0, 32.0 / 255.0, 42.0 / 255.0, 0.94);
					}
				} else {
					if (is_card_hovered) {
						cr.set_source_rgba (232.0 / 255.0, 238.0 / 255.0, 248.0 / 255.0, 0.98);
					} else if (is_win_active) {
						cr.set_source_rgba (236.0 / 255.0, 243.0 / 255.0, 253.0 / 255.0, 0.97);
					} else {
						cr.set_source_rgba (255.0 / 255.0, 255.0 / 255.0, 255.0 / 255.0, 0.95);
					}
				}
				cr.fill_preserve ();

				// 2. Delicate hairline border: warm amber/orange on hover or cyan active border
				if (is_card_hovered) {
					cr.set_source_rgba (249.0 / 255.0, 115.0 / 255.0, 22.0 / 255.0, 0.80);
					cr.set_line_width (1.5);
				} else if (is_win_active) {
					cr.set_source_rgba (60.0 / 255.0, 150.0 / 255.0, 255.0 / 255.0, 0.95);
					cr.set_line_width (2.0);
				} else if (demands_attn) {
					cr.set_source_rgba (255.0 / 255.0, 165.0 / 255.0, 0.0, 0.85);
					cr.set_line_width (1.5);
				} else {
					if (dark)
						cr.set_source_rgba (1.0, 1.0, 1.0, 0.12);
					else
						cr.set_source_rgba (0.0, 0.0, 0.0, 0.12);
					cr.set_line_width (1.0);
				}
				cr.stroke ();

				// 3. Preview viewport
				double prev_x = card_x + 5.0;
				double prev_y = card_y + 5.0;
				double prev_w_d = card_w - 10.0;
				double prev_h_d = double.max (60.0, card_h - 40.0);
				double prev_r = 5.0;

				cr.save ();
				Theme.draw_rounded_rect (cr, prev_x, prev_y, prev_w_d, prev_h_d, prev_r, prev_r, 0.0);
				cr.clip ();

				var current_thumb = (thumb_pixbuf != null) ? thumb_pixbuf : Hal.Thumbnails.get_cached (win.Id);
				if (current_thumb != null) {
					if (dark)
						cr.set_source_rgba (16.0 / 255.0, 20.0 / 255.0, 28.0 / 255.0, 0.92);
					else
						cr.set_source_rgba (228.0 / 255.0, 231.0 / 255.0, 238.0 / 255.0, 0.92);
					cr.fill ();
					double tx = prev_x + (prev_w_d - current_thumb.get_width ()) / 2.0;
					double ty = prev_y + (prev_h_d - current_thumb.get_height ()) / 2.0;
					Gdk.cairo_set_source_pixbuf (cr, current_thumb, tx, ty);
					cr.paint ();
				} else {
					// Graceful Fallback for minimized or non-captured windows
					if (dark)
						cr.set_source_rgba (16.0 / 255.0, 20.0 / 255.0, 28.0 / 255.0, 0.92);
					else
						cr.set_source_rgba (228.0 / 255.0, 231.0 / 255.0, 238.0 / 255.0, 0.92);
					cr.fill ();

					double center_x = prev_x + prev_w_d / 2.0;
					double center_y = prev_y + prev_h_d / 2.0;

					cr.arc (center_x, center_y, 26.0, 0, 2 * Math.PI);
					if (dark)
						cr.set_source_rgba (1.0, 1.0, 1.0, 0.06);
					else
						cr.set_source_rgba (0.0, 0.0, 0.0, 0.05);
					cr.fill ();

					if (app_icon_large != null) {
						cr.save ();
						Gdk.cairo_set_source_pixbuf (cr, app_icon_large,
							center_x - icon_large_px / 2.0,
							center_y - icon_large_px / 2.0);
						cr.paint ();
						cr.restore ();
					}

					if (win.Minimized) {
						if (cached_font_title == null)
							cached_font_title = Pango.FontDescription.from_string ("Sans 7.5");
						var layout_min = Pango.cairo_create_layout (cr);
						layout_min.set_font_description (cached_font_title);
						layout_min.set_text (_("Minimized"), -1);
						if (dark)
							cr.set_source_rgba (148.0 / 255.0, 163.0 / 255.0, 184.0 / 255.0, 0.85);
						else
							cr.set_source_rgba (71.0 / 255.0, 85.0 / 255.0, 105.0 / 255.0, 0.90);
						cr.move_to (center_x - 22.0, center_y + 24.0);
						Pango.cairo_show_layout (cr, layout_min);
					}
				}
				cr.restore ();

				// Inner border around preview viewport
				Theme.draw_rounded_rect (cr, prev_x, prev_y, prev_w_d, prev_h_d, prev_r, prev_r, 0.0);
				if (dark)
					cr.set_source_rgba (1.0, 1.0, 1.0, 0.08);
				else
					cr.set_source_rgba (0.0, 0.0, 0.0, 0.08);
				cr.set_line_width (1.0);
				cr.stroke ();

				// 4. Bottom strip with mini icon and caption
				double header_y = prev_y + prev_h_d + 3.0;
				double header_h = card_h - (prev_h_d + 8.0);

				if (app_icon != null) {
					cr.save ();
					Gdk.cairo_set_source_pixbuf (cr, app_icon,
						card_x + 7.0,
						header_y + (header_h - icon_px) / 2.0);
					cr.paint ();
					cr.restore ();
				}

				double text_x = card_x + 7.0 + icon_px + 6.0;
				double text_w = (card_x + card_w - 24.0) - text_x;
				if (text_w > 15) {
					if (cached_font_sub == null)
						cached_font_sub = Pango.FontDescription.from_string ("Sans Bold 8.5");

					var layout_sub = Pango.cairo_create_layout (cr);
					layout_sub.set_font_description (cached_font_sub);
					layout_sub.set_text (draw_caption, -1);
					layout_sub.set_width ((int) (text_w * Pango.SCALE));
					layout_sub.set_ellipsize (Pango.EllipsizeMode.END);

					if (dark)
						cr.set_source_rgba (248.0 / 255.0, 250.0 / 255.0, 252.0 / 255.0, 0.95);
					else
						cr.set_source_rgba (28.0 / 255.0, 28.0 / 255.0, 30.0 / 255.0, 0.95);
					cr.move_to (text_x, header_y + (header_h - 13.0) / 2.0);
					Pango.cairo_show_layout (cr, layout_sub);
				}

				// 5. Close cross on bottom right
				double close_x = card_x + card_w - 13.0;
				double close_y = header_y + header_h / 2.0;
				double cr_size = 4.0;
				if (is_close_hovered) {
					cr.arc (close_x, close_y, 9.0, 0, 2 * Math.PI);
					cr.set_source_rgba (239.0 / 255.0, 68.0 / 255.0, 68.0 / 255.0, 0.35);
					cr.fill ();

					cr.set_source_rgba (255.0 / 255.0, 90.0 / 255.0, 90.0 / 255.0, 1.0);
					cr.set_line_width (2.0);
				} else if (is_card_hovered) {
					if (dark)
						cr.set_source_rgba (1.0, 1.0, 1.0, 0.70);
					else
						cr.set_source_rgba (28.0 / 255.0, 28.0 / 255.0, 30.0 / 255.0, 0.72);
					cr.set_line_width (1.5);
				} else {
					if (dark)
						cr.set_source_rgba (1.0, 1.0, 1.0, 0.35);
					else
						cr.set_source_rgba (28.0 / 255.0, 28.0 / 255.0, 30.0 / 255.0, 0.38);
					cr.set_line_width (1.5);
				}
				cr.move_to (close_x - cr_size, close_y - cr_size);
				cr.line_to (close_x + cr_size, close_y + cr_size);
				cr.move_to (close_x + cr_size, close_y - cr_size);
				cr.line_to (close_x - cr_size, close_y + cr_size);
				cr.stroke ();

				cr.restore ();
				return true;
			});

			eb.add (da);

			eb.motion_notify_event.connect ((event) => {
				pointer_inside = true;
				cancel_dismiss_timer ();
				int alloc_w = da.get_allocated_width ();
				int alloc_h = da.get_allocated_height ();
				if (alloc_w <= 0) alloc_w = CARD_WIDTH;
				if (alloc_h <= 0) alloc_h = CARD_HEIGHT;
				double close_x = alloc_w - 15.0;
				double close_y = alloc_h - 18.0;
				bool close_hover = (Math.hypot (event.x - close_x, event.y - close_y) <= 13.0);
				if (close_hover != is_close_hovered) {
					is_close_hovered = close_hover;
					da.queue_draw ();
				}
				return false;
			});

			eb.enter_notify_event.connect (() => {
				is_card_hovered = true;
				pointer_inside = true;
				cancel_dismiss_timer ();
				da.queue_draw ();
				return false;
			});

			eb.leave_notify_event.connect (() => {
				is_card_hovered = false;
				is_close_hovered = false;
				da.queue_draw ();
				return false;
			});

			eb.scroll_event.connect (on_scroll);

			eb.button_press_event.connect ((event) => {
				int alloc_w = da.get_allocated_width ();
				int alloc_h = da.get_allocated_height ();
				if (alloc_w <= 0) alloc_w = CARD_WIDTH;
				if (alloc_h <= 0) alloc_h = CARD_HEIGHT;
				double close_x = alloc_w - 15.0;
				double close_y = alloc_h - 18.0;
				bool is_close_click = (Math.hypot (event.x - close_x, event.y - close_y) <= 13.0);

				if ((event.button == Gdk.BUTTON_PRIMARY && is_close_click) || event.button == Gdk.BUTTON_MIDDLE) {
					Hal.Windows.perform_window_action (win.Id, WindowAction.CLOSE);
					eb.destroy ();
					if (cards_box.get_children ().length () == 0) {
						close_cards ();
					} else {
						update_position ();
					}
					return Gdk.EVENT_STOP;
				} else if (event.button == Gdk.BUTTON_PRIMARY) {
					Hal.Windows.perform_window_action (win.Id, WindowAction.ACTIVATE);
					close_cards ();
					return Gdk.EVENT_STOP;
				}
				return Gdk.EVENT_PROPAGATE;
			});

			return eb;
		}

		/**
		 * Positions the window cards using exact coordinates derived from PositionManager,
		 * identical to FolderMenuWindow and HoverWindow.
		 */
		public void update_position (bool force = false)
		{
			if (TargetItem == null || !TargetItem.is_valid () || !get_visible ())
				return;

			unowned PositionManager pm = controller.position_manager;
			var val = pm.get_draw_value_for_item (TargetItem);

			var children = cards_box.get_children ();
			int n_cards = (int) children.length ();
			int sum_w = 0;
			int max_card_h = 0;
			if (n_cards <= 0) {
				sum_w = CARD_WIDTH;
				max_card_h = CARD_HEIGHT;
			} else {
				foreach (var child in children) {
					int cw = CARD_WIDTH, ch = CARD_HEIGHT;
					child.get_size_request (out cw, out ch);
					if (cw <= 0) cw = CARD_WIDTH;
					if (ch <= 0) ch = CARD_HEIGHT;
					sum_w += cw;
					if (ch > max_card_h)
						max_card_h = ch;
				}
			}
			int expected_w = 12 + sum_w + (n_cards > 1 ? (n_cards - 1) * 6 : 0);
			if (expected_w > 980)
				expected_w = 980;
			int fallback_h = max_card_h + 12;

			Gtk.Requisition req;
			get_preferred_size (null, out req);
			int width = req.width > 0 ? req.width : expected_w;
			int height = req.height > 0 ? req.height : fallback_h;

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
				this, PopupSurfaceKind.PREVIEW_CARDS, monitor, pm.Position,
				center_x, center_y, width, height, visual_thickness, GAP
			);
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
			cancel_dismiss_timer ();
			dismiss_timer_id = Timeout.add (delay_ms, () => {
				dismiss_timer_id = 0U;
				if (!pointer_inside) {
					close_cards ();
				}
				return false;
			});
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
				schedule_dismiss (DISMISS_DELAY);
			}
			return false;
		}

		public void on_dock_hover (DockItem? hovered_item)
		{
			if (!get_visible () || TargetItem == null)
				return;

			if (hovered_item == TargetItem) {
				cancel_dismiss_timer ();
				update_position ();
				return;
			}

			// If another dock item is actively hovered, dismiss immediately
			if (hovered_item != null) {
				close_cards ();
				return;
			}

			if (!pointer_inside) {
				schedule_dismiss (DISMISS_DELAY);
			}
		}

		public void on_dock_leave ()
		{
			if (!get_visible ())
				return;

			if (!pointer_inside)
				schedule_dismiss (DISMISS_DELAY);
		}
	}
}
