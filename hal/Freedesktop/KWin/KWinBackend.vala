//
//  Copyright (C) 2026 Sergio Melas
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
	 * Adapter between the neutral WindowBackend contract and KWinBridge.
	 */
	public class KWinBackend : GLib.Object, WindowBackend
	{
		public KWinBackend ()
		{
			KWinBridge.get_default ().state_changed.connect (forward_state_changed);
			KWinBridge.get_default ().bridge_reconnected.connect (forward_bridge_reconnected);
		}
		
		~KWinBackend ()
		{
			KWinBridge.get_default ().state_changed.disconnect (forward_state_changed);
			KWinBridge.get_default ().bridge_reconnected.disconnect (forward_bridge_reconnected);
		}

		bool has_reserve_state = false;
		bool last_reserve_enabled = false;
		int last_reserve_thickness = 0;
		Gtk.PositionType last_reserve_pos = Gtk.PositionType.BOTTOM;

		void forward_bridge_reconnected ()
		{
			if (has_reserve_state)
				KWinBridge.set_reserve_space (last_reserve_enabled, last_reserve_thickness, last_reserve_pos);
			bridge_reconnected ();
		}
		
		void forward_state_changed ()
		{
			int nx, ny;
			if (KWinBridge.get_primary_panel_monitor (out nx, out ny)) {
				bool changed = !has_cached_primary || nx != cached_primary_x || ny != cached_primary_y;
				cached_primary_x = nx;
				cached_primary_y = ny;
				has_cached_primary = true;
				if (changed) {
					primary_monitor_changed ();
				}
			}
			state_changed ();
		}
		
		public bool start ()
		{
			KWinBridge.start ();
			return true;
		}
		
		public void cleanup ()
		{
			KWinBridge.cleanup ();
		}

		public bool has_state ()
		{
			return KWinBridge.has_window_state ();
		}

		public void register_dbus (DBusConnection connection, string object_path) throws GLib.IOError
		{
			KWinBridge.register_dbus (connection, object_path);
		}
		
		public Gee.ArrayList<WindowInfo> get_windows ()
		{
			return KWinBridge.get_window_infos ();
		}
		
		public bool queue_command (string target, string action)
		{
			KWinBridge.queue_command (target, action);
			return true;
		}
		
		public bool any_window_intersects (Gdk.Rectangle rect)
		{
			return KWinBridge.any_window_intersects (rect);
		}
		
		public bool active_window_intersects (Gdk.Rectangle rect)
		{
			return KWinBridge.active_window_intersects (rect);
		}
		
		public bool maximized_window_intersects (Gdk.Rectangle rect)
		{
			return KWinBridge.maximized_window_intersects (rect);
		}

		public bool fullscreen_window_intersects (Gdk.Rectangle rect)
		{
			return KWinBridge.fullscreen_window_intersects (rect);
		}

		public void handle_system_resume ()
		{
			KWinBridge.handle_system_resume ();
		}

		public override void set_reserve_space (bool enabled, int thickness, Gtk.PositionType position)
		{
			if (has_reserve_state
				&& enabled == last_reserve_enabled
				&& thickness == last_reserve_thickness
				&& position == last_reserve_pos)
				return;

			has_reserve_state = true;
			last_reserve_enabled = enabled;
			last_reserve_thickness = thickness;
			last_reserve_pos = position;
			KWinBridge.set_reserve_space (enabled, thickness, position);
		}

		Gee.HashMap<string, bool> floating_cache = new Gee.HashMap<string, bool> ();
		Gee.HashMap<string, int64?> floating_cache_time = new Gee.HashMap<string, int64?> ();
		Gee.HashSet<string> floating_in_flight = new Gee.HashSet<string> ();

		int64 last_primary_query_time = 0;
		bool primary_probe_in_flight = false;
		bool has_cached_primary = false;
		int cached_primary_x = 0;
		int cached_primary_y = 0;

		public override bool get_primary_monitor_geometry (out int x, out int y, out int width, out int height)
		{
			x = 0; y = 0; width = 0; height = 0;
			int kx, ky;
			if (KWinBridge.get_primary_panel_monitor (out kx, out ky)) {
				cached_primary_x = kx;
				cached_primary_y = ky;
				has_cached_primary = true;
				x = kx;
				y = ky;
				return true;
			}

			int64 now = GLib.get_monotonic_time () / 1000000;
			bool cache_fresh = (last_primary_query_time > 0 && (now - last_primary_query_time) < 10);
			if (!cache_fresh && !primary_probe_in_flight) {
				last_primary_query_time = now;
				var bus = DbusBroker.get_default ().get_session_bus ();
				if (bus != null) {
					primary_probe_in_flight = true;
					var script = """
						var res = "";
						if (typeof screenGeometry === "function") {
							var sg = null;
							if (panels().length > 0 && panels()[0].screen !== undefined && panels()[0].screen >= 0) {
								sg = screenGeometry(panels()[0].screen);
							}
							if (!sg || sg.width <= 0) {
								sg = screenGeometry(0);
							}
							if (sg && sg.width > 0) {
								res = Math.round(sg.x) + "," + Math.round(sg.y);
							}
						}
						print(res);
					""";
					bus.call.begin (
						"org.kde.plasmashell",
						"/PlasmaShell",
						"org.kde.PlasmaShell",
						"evaluateScript",
						new Variant ("(s)", script),
						new VariantType ("(s)"),
						DBusCallFlags.NO_AUTO_START,
						250,
						null,
						(obj, async_res) => {
							primary_probe_in_flight = false;
							try {
								var res = bus.call.end (async_res);
								string val;
								res.get ("(s)", out val);
								if (val != null) {
									var parts = val.strip ().split (",");
									if (parts.length == 2) {
										int nx = int.parse (parts[0]);
										int ny = int.parse (parts[1]);
										bool changed = (!has_cached_primary || cached_primary_x != nx || cached_primary_y != ny);
										cached_primary_x = nx;
										cached_primary_y = ny;
										has_cached_primary = true;
										if (changed)
											primary_monitor_changed ();
									}
								}
							} catch (Error e) { }
						}
					);
				}
			}

			if (has_cached_primary) {
				x = cached_primary_x;
				y = cached_primary_y;
				return true;
			}
			return false;
		}

		public bool is_top_panel_floating_configured (Gdk.Rectangle mon_geom = Gdk.Rectangle ())
		{
			string key = "%d,%d,%d".printf (mon_geom.x, mon_geom.y, mon_geom.width);
			bool cached_val = floating_cache.has_key (key) ? floating_cache.get (key) : true;
			int64 now = GLib.get_monotonic_time () / 1000000;
			int64? cached_t = floating_cache_time.has_key (key) ? floating_cache_time.get (key) : null;
			int64 last_t = (cached_t != null) ? cached_t : 0;
			if (last_t > 0 && (now - last_t) < 10)
				return cached_val;

			floating_cache_time.set (key, now);
			if (!floating_in_flight.contains (key)) {
				var bus = DbusBroker.get_default ().get_session_bus ();
				if (bus != null) {
					floating_in_flight.add (key);
					var script = """
						var res = false;
						for (var i = 0; i < panels().length; i++) {
							var p = panels()[i];
							if (p.location === "top") {
								if (%d > 0 && typeof screenGeometry === "function" && p.screen !== undefined) {
									var sg = screenGeometry(p.screen);
									if (sg && (sg.x !== %d || sg.y !== %d))
										continue;
								}
								res = (p.floating === true);
								break;
							}
						}
						print(res);
					""".printf (mon_geom.width, mon_geom.x, mon_geom.y);
					bus.call.begin (
						"org.kde.plasmashell",
						"/PlasmaShell",
						"org.kde.PlasmaShell",
						"evaluateScript",
						new Variant ("(s)", script),
						new VariantType ("(s)"),
						DBusCallFlags.NO_AUTO_START,
						250,
						null,
						(obj, async_res) => {
							floating_in_flight.remove (key);
							try {
								var res = bus.call.end (async_res);
								string val;
								res.get ("(s)", out val);
								if (val != null) {
									bool nv = (val.strip () == "true");
									bool prev = floating_cache.has_key (key) ? floating_cache.get (key) : true;
									floating_cache.set (key, nv);
									if (nv != prev)
										state_changed ();
								}
							} catch (Error e) { }
						}
					);
				}
			}

			return cached_val;
		}

		public override void invalidate_panel_cache ()
		{
			floating_cache_time.clear ();
			last_primary_query_time = 0;
		}

		public override int get_top_panel_floating_offset (Gdk.Rectangle mon_geom = Gdk.Rectangle ())
		{
			if (is_top_panel_floating_configured (mon_geom)) {
				if (!KWinBridge.has_maximized_window_on_current_desktop (mon_geom)) {
					return 8;
				}
			}
			return 0;
		}
	}
}
