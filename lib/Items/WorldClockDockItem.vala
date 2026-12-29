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
	 * Pure Zone 1 World Clock docklet (docklet://worldclock).
	 * Renders a live Cairo globe icon (respecting custom Change Icon... overrides),
	 * shows live multi-timezone hover tooltips, and opens the interactive World Map window.
	 */
	public class WorldClockDockItem : DockItem
	{
		public const string ICON_NAMES = "worldclock;;preferences-system-time-world;;globe;;preferences-system-time";

		uint timer_id = 0;
		string last_rendered_minute = "";
		bool cleaned_up = false;

		public WorldClockDockItem ()
		{
			GLib.Object (Prefs: new DockItemPreferences ());
		}

		public WorldClockDockItem.with_dockitem_file (GLib.File file)
		{
			GLib.Object (Prefs: new DockItemPreferences.with_file (file));
		}

		construct
		{
			Text = _("World Clock");
			Icon = ICON_NAMES;
			Button = PopupButton.RIGHT;

			refresh_tooltip_and_icon (true);
			notify["IsAttached"].connect (on_attached_changed);
			WorldClockConfig.get_default ().changed.connect (on_config_changed);
			start_timer ();
		}

		~WorldClockDockItem ()
		{
			teardown ();
		}

		public override void cleanup ()
		{
			teardown ();
			base.cleanup ();
		}

		public override void @delete ()
		{
			teardown ();
			base.@delete ();
		}

		void teardown ()
		{
			stop_timer ();
			if (!cleaned_up) {
				cleaned_up = true;
				notify["IsAttached"].disconnect (on_attached_changed);
				WorldClockConfig.get_default ().changed.disconnect (on_config_changed);
			}
		}

		void on_attached_changed ()
		{
			if (IsAttached)
				refresh_tooltip_and_icon (false);
		}

		void on_config_changed ()
		{
			refresh_tooltip_and_icon (true);
		}

		void start_timer ()
		{
			if (timer_id != 0)
				return;
			timer_id = Timeout.add_seconds (30, on_timer_tick);
		}

		void stop_timer ()
		{
			if (timer_id != 0) {
				Source.remove (timer_id);
				timer_id = 0;
			}
		}

		bool on_timer_tick ()
		{
			if (!IsAttached)
				return true;
			refresh_tooltip_and_icon (false);
			return true;
		}

		public override bool is_valid ()
		{
			return true;
		}

		void refresh_tooltip_and_icon (bool force_redraw)
		{
			var cfg = WorldClockConfig.get_default ();
			var now_utc = new DateTime.now_utc ();
			var now_local = new DateTime.now_local ();

			var sb = new StringBuilder ();
			sb.append (_("World Clock"));
			if (cfg.selected_ids.size == 0) {
				sb.append ("\n");
				sb.append (_("Click to open world map"));
			} else {
				int shown = 0;
				foreach (string cid in cfg.selected_ids) {
					var city = WorldClockConfig.find_city (cid);
					if (city == null)
						continue;
					var dt = now_utc.to_timezone (WorldClockConfig.resolve_timezone (city));
					sb.append ("\n");
					sb.append_printf ("%s: %s (%s)", city.name, cfg.format_time (dt), WorldClockConfig.format_utc_offset (dt));
					shown++;
					if (shown >= 6)
						break;
				}
			}
			Text = sb.str;

			string minute_key = now_local.format ("%Y-%m-%d %H:%M");
			if (force_redraw || minute_key != last_rendered_minute) {
				last_rendered_minute = minute_key;
				reset_icon_buffer ();
			}
		}

		protected override void draw_icon (Surface surface)
		{
			// Honor user custom icon override from 'Change Icon...'
			if (Prefs != null && Prefs.CustomIcon != "") {
				base.draw_icon (surface);
				return;
			}

			unowned Cairo.Context cr = surface.Context;
			double w = surface.Width;
			double h = surface.Height;
			double cx = w / 2.0;
			double cy = h / 2.0;
			double r = (double.min (w, h) / 2.0) * 0.88;

			cr.save ();

			// Outer atmospheric rim
			var rim_pat = new Cairo.Pattern.linear (cx - r, cy - r, cx + r, cy + r);
			rim_pat.add_color_stop_rgba (0.0, 0.56, 0.80, 0.98, 0.85);
			rim_pat.add_color_stop_rgba (1.0, 0.05, 0.16, 0.34, 0.85);
			cr.set_source (rim_pat);
			cr.arc (cx, cy, r + w * 0.025, 0, 2.0 * Math.PI);
			cr.fill ();

			// Clip to globe sphere
			cr.arc (cx, cy, r, 0, 2.0 * Math.PI);
			cr.clip ();

			// Ocean gradient
			var ocean = new Cairo.Pattern.radial (cx - r * 0.25, cy - r * 0.25, r * 0.1, cx, cy, r * 1.15);
			ocean.add_color_stop_rgb (0.0, 0.24, 0.58, 0.96);
			ocean.add_color_stop_rgb (0.7, 0.11, 0.36, 0.72);
			ocean.add_color_stop_rgb (1.0, 0.06, 0.20, 0.44);
			cr.set_source (ocean);
			cr.paint ();

			// Subtle latitude & longitude grid
			cr.set_line_width (double.max (1.0, w * 0.018));
			cr.set_source_rgba (1.0, 1.0, 1.0, 0.22);
			cr.save ();
			cr.translate (cx, cy);
			cr.scale (0.48, 1.0);
			cr.arc (0, 0, r, 0, 2.0 * Math.PI);
			cr.restore ();
			cr.stroke ();

			cr.move_to (cx, cy - r);
			cr.line_to (cx, cy + r);
			cr.move_to (cx - r, cy);
			cr.line_to (cx + r, cy);
			cr.stroke ();

			// Stylized crisp continents
			cr.set_source_rgba (0.37, 0.82, 0.55, 0.92);
			// Americas
			cr.new_sub_path ();
			cr.move_to (cx - r * 0.72, cy - r * 0.58);
			cr.line_to (cx - r * 0.34, cy - r * 0.62);
			cr.line_to (cx - r * 0.22, cy - r * 0.36);
			cr.line_to (cx - r * 0.42, cy - r * 0.14);
			cr.line_to (cx - r * 0.24, cy + r * 0.16);
			cr.line_to (cx - r * 0.34, cy + r * 0.62);
			cr.line_to (cx - r * 0.54, cy + r * 0.52);
			cr.line_to (cx - r * 0.62, cy + r * 0.06);
			cr.line_to (cx - r * 0.78, cy - r * 0.24);
			cr.close_path ();
			// Europe & Africa
			cr.new_sub_path ();
			cr.move_to (cx - r * 0.06, cy - r * 0.58);
			cr.line_to (cx + r * 0.34, cy - r * 0.56);
			cr.line_to (cx + r * 0.38, cy - r * 0.30);
			cr.line_to (cx + r * 0.12, cy - r * 0.20);
			cr.line_to (cx + r * 0.38, cy - r * 0.04);
			cr.line_to (cx + r * 0.46, cy + r * 0.24);
			cr.line_to (cx + r * 0.24, cy + r * 0.62);
			cr.line_to (cx + r * 0.06, cy + r * 0.34);
			cr.line_to (cx - r * 0.04, cy - r * 0.04);
			cr.close_path ();
			// Asia & Oceania
			cr.new_sub_path ();
			cr.move_to (cx + r * 0.36, cy - r * 0.52);
			cr.line_to (cx + r * 0.86, cy - r * 0.44);
			cr.line_to (cx + r * 0.88, cy - r * 0.04);
			cr.line_to (cx + r * 0.58, cy + r * 0.06);
			cr.line_to (cx + r * 0.40, cy - r * 0.18);
			cr.close_path ();
			cr.new_sub_path ();
			cr.move_to (cx + r * 0.56, cy + r * 0.24);
			cr.line_to (cx + r * 0.86, cy + r * 0.30);
			cr.line_to (cx + r * 0.80, cy + r * 0.56);
			cr.line_to (cx + r * 0.54, cy + r * 0.48);
			cr.close_path ();
			cr.fill ();

			// Live day/night terminator arc shifted by current UTC hour
			var now_utc = new DateTime.now_utc ();
			double frac = (now_utc.get_hour () + now_utc.get_minute () / 60.0) / 24.0;
			double shift = Math.sin (frac * 2.0 * Math.PI) * r * 0.42;
			cr.new_path ();
			cr.move_to (cx + shift, cy - r - 2.0);
			cr.curve_to (cx + shift + r * 0.42, cy - r * 0.35, cx + shift + r * 0.42, cy + r * 0.35, cx + shift, cy + r + 2.0);
			cr.line_to (cx + r + 2.0, cy + r + 2.0);
			cr.line_to (cx + r + 2.0, cy - r - 2.0);
			cr.close_path ();
			cr.set_source_rgba (0.02, 0.07, 0.18, 0.36);
			cr.fill ();

			cr.restore ();

			// Crisp mini clock badge bottom-right showing local hour/minute
			double bx = cx + r * 0.54;
			double by = cy + r * 0.54;
			double br = r * 0.40;
			var now_local = new DateTime.now_local ();

			cr.set_source_rgb (0.12, 0.14, 0.18);
			cr.arc (bx, by, br + w * 0.028, 0, 2.0 * Math.PI);
			cr.fill_preserve ();
			cr.set_source_rgb (1.0, 1.0, 1.0);
			cr.set_line_width (double.max (1.2, w * 0.032));
			cr.stroke ();

			cr.set_source_rgb (0.97, 0.98, 0.99);
			cr.arc (bx, by, br * 0.84, 0, 2.0 * Math.PI);
			cr.fill ();

			cr.set_line_cap (Cairo.LineCap.ROUND);
			double h_ang = (((now_local.get_hour () % 12) + now_local.get_minute () / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0;
			double m_ang = (now_local.get_minute () / 60.0) * 2.0 * Math.PI - Math.PI / 2.0;

			cr.set_source_rgb (0.12, 0.14, 0.18);
			cr.set_line_width (double.max (1.4, w * 0.036));
			cr.move_to (bx, by);
			cr.line_to (bx + Math.cos (h_ang) * (br * 0.48), by + Math.sin (h_ang) * (br * 0.48));
			cr.stroke ();

			cr.set_source_rgb (0.92, 0.48, 0.14);
			cr.set_line_width (double.max (1.1, w * 0.028));
			cr.move_to (bx, by);
			cr.line_to (bx + Math.cos (m_ang) * (br * 0.68), by + Math.sin (m_ang) * (br * 0.68));
			cr.stroke ();

			cr.set_source_rgb (0.12, 0.14, 0.18);
			cr.arc (bx, by, double.max (1.0, w * 0.026), 0, 2.0 * Math.PI);
			cr.fill ();
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.LEFT) {
				WorldClockWindow.toggle_world_clock ();
				return AnimationType.BOUNCE;
			}
			return AnimationType.NONE;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();
			var cfg = WorldClockConfig.get_default ();
			var now_utc = new DateTime.now_utc ();

			// Quick list of configured world clocks (click copies time)
			foreach (string cid in cfg.selected_ids) {
				var city = WorldClockConfig.find_city (cid);
				if (city == null)
					continue;
				var dt = now_utc.to_timezone (WorldClockConfig.resolve_timezone (city));
				string label = "%s — %s (%s)".printf (city.name, cfg.format_time (dt), WorldClockConfig.format_utc_offset (dt));
				var mi = new Gtk.MenuItem.with_label (label);
				string copy_text = "%s: %s %s (%s)".printf (
					city.name, dt.format ("%Y-%m-%d"), cfg.format_time (dt), WorldClockConfig.format_utc_offset (dt)
				);
				mi.activate.connect (() => {
					var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
					cb.set_text (copy_text, -1);
				});
				items.add (mi);
			}

			if (items.size > 0)
				items.add (new Gtk.SeparatorMenuItem ());

			var open_item = create_menu_item (_("Open World Clock & Map..."), "worldclock", true);
			open_item.activate.connect (() => {
				WorldClockWindow.show_world_clock ();
			});
			items.add (open_item);

			var chk_24h = new Gtk.CheckMenuItem.with_label (_("24-Hour Format"));
			chk_24h.active = cfg.use_24h;
			chk_24h.toggled.connect (() => {
				cfg.set_use_24h_and_save (chk_24h.active);
			});
			items.add (chk_24h);

			var chk_sec = new Gtk.CheckMenuItem.with_label (_("Show Seconds"));
			chk_sec.active = cfg.show_seconds;
			chk_sec.toggled.connect (() => {
				cfg.set_show_seconds_and_save (chk_sec.active);
			});
			items.add (chk_sec);

			if (!is_dock_locked ()) {
				items.add (new Gtk.SeparatorMenuItem ());
				var remove_item = create_menu_item (_("_Remove from Dock"), "edit-delete", true);
				remove_item.activate.connect (() => {
					this.@delete ();
				});
				items.add (remove_item);
			}
			return items;
		}
	}
}
