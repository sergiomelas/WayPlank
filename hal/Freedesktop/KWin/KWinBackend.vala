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

		class DockReserveState {
			public bool enabled;
			public int thickness;
			public Gtk.PositionType position;
			public Gdk.Rectangle mon_geom;

			public DockReserveState (bool enabled, int thickness, Gtk.PositionType position, Gdk.Rectangle mon_geom)
			{
				this.enabled = enabled;
				this.thickness = thickness;
				this.position = position;
				this.mon_geom = mon_geom;
			}
		}

		Gee.HashMap<string, DockReserveState> reserve_states = new Gee.HashMap<string, DockReserveState> ();

		void forward_bridge_reconnected ()
		{
			// KWinBridge.reload_script() / schedule_reload_retry() already replay active reserves
			// directly from KWinBridge.reserve_states before emitting bridge_reconnected().
			bridge_reconnected ();
		}
		
		void forward_state_changed ()
		{
			int nx, ny, nw, nh;
			if (KWinBridge.get_primary_panel_monitor_geometry (out nx, out ny, out nw, out nh)) {
				int rw, rh;
				resolve_gdk_aligned_size (nx, ny, nw, nh, out rw, out rh);
				bool changed = !has_cached_primary
					|| nx != cached_primary_x || ny != cached_primary_y
					|| rw != cached_primary_w || rh != cached_primary_h;
				cached_primary_x = nx;
				cached_primary_y = ny;
				cached_primary_w = rw;
				cached_primary_h = rh;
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
			reserve_states.clear ();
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
			return KWinBridge.queue_command (target, action);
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
			set_reserve_space_for_monitor ("default", Gdk.Rectangle (), enabled, thickness, position);
		}

		public override void set_reserve_space_for (string dock_key, bool enabled, int thickness, Gtk.PositionType position)
		{
			set_reserve_space_for_monitor (dock_key, Gdk.Rectangle (), enabled, thickness, position);
		}

		public override void set_reserve_space_for_monitor (string dock_key, Gdk.Rectangle mon_geom, bool enabled, int thickness, Gtk.PositionType position)
		{
			string key = (dock_key != "") ? dock_key : "default";
			var existing = reserve_states.get (key);
			if (existing != null
				&& enabled == existing.enabled
				&& thickness == existing.thickness
				&& position == existing.position
				&& mon_geom.x == existing.mon_geom.x
				&& mon_geom.y == existing.mon_geom.y
				&& mon_geom.width == existing.mon_geom.width
				&& mon_geom.height == existing.mon_geom.height)
				return;

			reserve_states.set (key, new DockReserveState (enabled, thickness, position, mon_geom));
			KWinBridge.set_reserve_space_for_monitor (key, mon_geom, enabled, thickness, position);
		}

		public override void release_dock_surface (string dock_key)
		{
			string key = (dock_key != "") ? dock_key : "default";
			reserve_states.unset (key);
			KWinBridge.release_reserve_space_for (key);
		}

		Gee.HashMap<string, bool> floating_cache = new Gee.HashMap<string, bool> ();
		Gee.HashMap<string, int64?> floating_cache_time = new Gee.HashMap<string, int64?> ();
		Gee.HashSet<string> floating_in_flight = new Gee.HashSet<string> ();

		int64 last_primary_query_time = 0;
		bool primary_probe_in_flight = false;
		bool has_cached_primary = false;
		int cached_primary_x = 0;
		int cached_primary_y = 0;
		int cached_primary_w = 0;
		int cached_primary_h = 0;

		static void resolve_gdk_aligned_size (int px, int py, int kw, int kh, out int rw, out int rh)
		{
			rw = kw;
			rh = kh;
			var display = Gdk.Display.get_default ();
			if (display == null)
				return;

			int fallback_w = 0;
			int fallback_h = 0;
			int n_mon = display.get_n_monitors ();
			for (int i = 0; i < n_mon; i++) {
				var mon = display.get_monitor (i);
				if (mon == null)
					continue;
				var g = mon.get_geometry ();
				if (g.x == px && g.y == py) {
					if (kw > 0 && kh > 0 && g.width == kw && g.height == kh) {
						rw = kw;
						rh = kh;
						return;
					}
					if (fallback_w == 0 && g.width > 0 && g.height > 0) {
						fallback_w = g.width;
						fallback_h = g.height;
					}
				}
			}
			// Under fractional scaling (e.g. 125%/150%), align reported dimensions to
			// GDK logical monitor geometry so Zone 1 PositionManager matches reliably.
			if (fallback_w > 0 && fallback_h > 0) {
				rw = fallback_w;
				rh = fallback_h;
			}
		}

		public override bool get_primary_monitor_geometry (out int x, out int y, out int width, out int height)
		{
			x = 0; y = 0; width = 0; height = 0;
			int kx, ky, kw, kh;
			if (KWinBridge.get_primary_panel_monitor_geometry (out kx, out ky, out kw, out kh)) {
				int rw, rh;
				resolve_gdk_aligned_size (kx, ky, kw, kh, out rw, out rh);
				cached_primary_x = kx;
				cached_primary_y = ky;
				cached_primary_w = rw;
				cached_primary_h = rh;
				has_cached_primary = true;
				x = kx;
				y = ky;
				width = rw;
				height = rh;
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
								res = Math.round(sg.x) + "," + Math.round(sg.y) + "," + Math.round(sg.width) + "," + Math.round(sg.height);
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
									if (parts.length >= 2) {
										int nx = int.parse (parts[0]);
										int ny = int.parse (parts[1]);
										int nw = (parts.length >= 4) ? int.parse (parts[2]) : 0;
										int nh = (parts.length >= 4) ? int.parse (parts[3]) : 0;
										int rw, rh;
										resolve_gdk_aligned_size (nx, ny, nw, nh, out rw, out rh);
										bool changed = (!has_cached_primary
											|| cached_primary_x != nx || cached_primary_y != ny
											|| cached_primary_w != rw || cached_primary_h != rh);
										cached_primary_x = nx;
										cached_primary_y = ny;
										cached_primary_w = rw;
										cached_primary_h = rh;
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
				width = cached_primary_w;
				height = cached_primary_h;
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
