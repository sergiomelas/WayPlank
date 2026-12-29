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
	public class WorldCity : GLib.Object
	{
		public string id;
		public string name;
		public string country;
		public double lat;
		public double lon;
		public string iana_id;
		public string win_tz_id;
		public int32 std_offset_sec;
		public bool featured;
		public bool is_custom;

		public WorldCity (string id, string name, string country, double lat, double lon,
			string iana_id, string win_tz_id, int32 std_offset_sec, bool featured = false, bool is_custom = false)
		{
			this.id = id;
			this.name = name;
			this.country = country;
			this.lat = lat;
			this.lon = lon;
			this.iana_id = iana_id;
			this.win_tz_id = win_tz_id;
			this.std_offset_sec = std_offset_sec;
			this.featured = featured;
			this.is_custom = is_custom;
		}
	}

	/**
	 * Lightweight vector map polygon with precomputed geographic bounding box
	 * for O(1) viewport culling during high-zoom panning (Natural Earth 110m & 50m).
	 */
	internal class MapPoly : GLib.Object
	{
		public double[] coords; // interleaved [lon0, lat0, lon1, lat1, ...]
		public double min_lon;
		public double max_lon;
		public double min_lat;
		public double max_lat;

		public MapPoly (double[] pts)
		{
			coords = pts;
			min_lon = 180.0;
			max_lon = -180.0;
			min_lat = 90.0;
			max_lat = -90.0;
			for (int i = 0; i + 1 < pts.length; i += 2) {
				double lon = pts[i];
				double lat = pts[i + 1];
				if (lon < min_lon) min_lon = lon;
				if (lon > max_lon) max_lon = lon;
				if (lat < min_lat) min_lat = lat;
				if (lat > max_lat) max_lat = lat;
			}
		}
	}

	/**
	 * Compact global road segment (Motorway / Regional Highway / Secondary SS/N/US) with route shield label.
	 */
	internal class MapRoad : GLib.Object
	{
		public uint8 tier; // 0=Continental Motorway (A/E/I), 1=Regional Motorway, 2=Secondary/SS
		public string ref_name;
		public double[] coords;
		public double min_lon;
		public double max_lon;
		public double min_lat;
		public double max_lat;

		public MapRoad (uint8 tier, string ref_name, double[] coords)
		{
			this.tier = tier;
			this.ref_name = ref_name;
			this.coords = coords;
			min_lon = 180.0; max_lon = -180.0;
			min_lat = 90.0; max_lat = -90.0;
			for (int i = 0; i + 1 < coords.length; i += 2) {
				double lon = coords[i];
				double lat = coords[i + 1];
				if (lon < min_lon) min_lon = lon;
				if (lon > max_lon) max_lon = lon;
				if (lat < min_lat) min_lat = lat;
				if (lat > max_lat) max_lat = lat;
			}
		}
	}

	/**
	 * Lightweight deep-zoom city/comune record loaded on demand from Natural Earth 10m
	 * (~7,300 cities) or OpenDataSoft GeoNames 1000+ (140,000+ comuni/villages by bbox).
	 */
	internal class HdCity : GLib.Object
	{
		public string id;
		public string name;
		public string country;
		public double lat;
		public double lon;
		public int pop;
		public int scalerank;
		public string iana_tz;

		public HdCity (string id, string name, string country, double lat, double lon, int pop, int scalerank,
			string iana_tz = "")
		{
			this.id = id;
			this.name = name;
			this.country = country;
			this.lat = lat;
			this.lon = lon;
			this.pop = pop;
			this.scalerank = scalerank;
			this.iana_tz = iana_tz;
		}
	}

	/**
	 * TomTom-style 4-tier vector map & places store (100% Zone 1 Core):
	 *  - Tier 1 Offline (1.0x -> 3.0x): Natural Earth 110m embedded in RAM GResource (45 KB)
	 *  - Tier 2 HD (> 2.0x -> 500.0x): Natural Earth 50m countries + 50m lakes + 50m admin-1 borders
	 *  - Tier 3 Deep Cities (>= 4.2x): Natural Earth 10m populated places (~7,300 cities)
	 *  - Tier 4 Comuni/Villages (>= 16.0x): GeoNames 1000+ (140,000+ comuni worldwide with exact
	 *    lat/lon & IANA timezone), fetched by viewport bbox & cached in ~/.cache/wayplank/maps/
	 */
	internal class WorldMapData : GLib.Object
	{
		const string NE_CDN_BASE = "https://cdn.jsdelivr.net/gh/nvkelso/natural-earth-vector@master/geojson/";
		const string NE_FASTLY_BASE = "https://fastly.jsdelivr.net/gh/nvkelso/natural-earth-vector@master/geojson/";
		const string NE_RAW_BASE = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/";
		const string NE_50M_FILE = "ne_50m_admin_0_countries.geojson";
		const string NE_50M_LAKES_FILE = "ne_50m_lakes.geojson";
		const string NE_50M_ADMIN1_FILE = "ne_50m_admin_1_states_provinces_lines.geojson";
		const string NE_50M_RIVERS_FILE = "ne_50m_rivers_lake_centerlines.geojson";
		const string NE_50M_GLACIERS_FILE = "ne_50m_glaciated_areas.geojson";
		const string NE_10M_PLACES_FILE = "ne_10m_populated_places_simple.geojson";
		const string GEONAMES_1000_API = "https://public.opendatasoft.com/api/explore/v2.1/catalog/datasets/geonames-all-cities-with-a-population-1000/records?select=name,cou_name_en,coordinates,population,timezone&limit=100&order_by=population%20DESC&where=";

		static bool fetch_ne_geojson_sync (string filename, int timeout_sec, int min_bytes, out string body)
		{
			if (Hal.Runtime.http_get_sync (NE_CDN_BASE + filename, timeout_sec, out body) && body.length >= min_bytes)
				return true;
			if (Hal.Runtime.http_get_sync (NE_FASTLY_BASE + filename, timeout_sec, out body) && body.length >= min_bytes)
				return true;
			if (Hal.Runtime.http_get_sync (NE_RAW_BASE + filename, timeout_sec, out body) && body.length >= min_bytes)
				return true;
			body = "";
			return false;
		}

		static WorldCity? find_nearest_known_city (WorldClockConfig cfg, double lat, double lon)
		{
			return cfg.find_nearest_city_safe (lat, lon);
		}

		/**
		 * Shared Multi-Server Geocoding Search (Open-Meteo -> Photon OSM -> Nominatim OSM):
		 * Guarantees resilient worldwide city/town search even if the primary server is down.
		 */
		public static Gee.ArrayList<WorldCity> geocode_search_sync (string query, bool require_timezone)
		{
			var found = new Gee.ArrayList<WorldCity> ();
			var cfg = WorldClockConfig.get_default ();
			string esc = GLib.Uri.escape_string (query);
			string body;

			// 1. Primary: Open-Meteo Geocoding API (includes exact IANA timezone!)
			string om_url = "https://geocoding-api.open-meteo.com/v1/search?name=%s&count=8&language=en&format=json".printf (esc);
			if (Hal.Runtime.http_get_sync (om_url, 6, out body) && body.length > 10) {
				try {
					var parser = new Json.Parser ();
					parser.load_from_data (body);
					var root = parser.get_root ();
					if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
						var obj = root.get_object ();
						if (obj.has_member ("results") && !obj.get_null_member ("results")) {
							var arr = obj.get_array_member ("results");
							uint len = (arr != null) ? arr.get_length () : 0;
							for (uint i = 0; i < len; i++) {
								var it = arr.get_object_element (i);
								if (it == null || !it.has_member ("name") || it.get_null_member ("name"))
									continue;
								string name = it.get_string_member ("name") ?? "";
								string iana = (it.has_member ("timezone") && !it.get_null_member ("timezone")) ? (it.get_string_member ("timezone") ?? "") : "";
								if (name == "" || (require_timezone && iana == ""))
									continue;
								string country = (it.has_member ("country") && !it.get_null_member ("country")) ? (it.get_string_member ("country") ?? "") : "";
								string admin1 = (it.has_member ("admin1") && !it.get_null_member ("admin1")) ? (it.get_string_member ("admin1") ?? "") : "";
								double lat = (it.has_member ("latitude") && !it.get_null_member ("latitude")) ? it.get_double_member ("latitude") : 0.0;
								double lon = (it.has_member ("longitude") && !it.get_null_member ("longitude")) ? it.get_double_member ("longitude") : 0.0;
								int64 geo_id = (it.has_member ("id") && !it.get_null_member ("id")) ? it.get_int_member ("id") : (int64) i;
								string display_country = (admin1 != "" && admin1.down () != name.down () && country != "")
									? "%s, %s".printf (admin1, country) : (country != "" ? country : admin1);
								string cid = "geo:%lld:%s".printf (geo_id, name.replace (" ", "_"));
								string eff_iana = (iana != "") ? iana : "UTC";
								string win_tz = cfg.map_iana_to_win_tz (eff_iana);
								int32 fallback_off = (int32) (Math.round (lon / 15.0) * 3600.0);
								found.add (new WorldCity (cid, name, display_country, lat, lon, eff_iana, win_tz, fallback_off, false, true));
							}
						}
					}
				} catch (Error e) {}
			}
			if (found.size > 0)
				return found;

			// 2. Fallback 1: Komoot Photon (OpenStreetMap fast JSON geocoder)
			string ph_url = "https://photon.komoot.io/api/?q=%s&limit=8".printf (esc);
			if (Hal.Runtime.http_get_sync (ph_url, 6, out body) && body.length > 20) {
				try {
					var parser = new Json.Parser ();
					parser.load_from_data (body);
					var root = parser.get_root ();
					if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
						var obj = root.get_object ();
						if (obj.has_member ("features") && !obj.get_null_member ("features")) {
							var arr = obj.get_array_member ("features");
							uint len = (arr != null) ? arr.get_length () : 0;
							for (uint i = 0; i < len; i++) {
								var feat = arr.get_object_element (i);
								if (feat == null || !feat.has_member ("properties") || !feat.has_member ("geometry"))
									continue;
								var props = feat.get_object_member ("properties");
								var geom = feat.get_object_member ("geometry");
								if (props == null || geom == null || !geom.has_member ("coordinates"))
									continue;
								var coords = geom.get_array_member ("coordinates");
								if (coords == null || coords.get_length () < 2)
									continue;
								string name = (props.has_member ("name") && !props.get_null_member ("name")) ? (props.get_string_member ("name") ?? "") : "";
								if (name == "") continue;
								string country = (props.has_member ("country") && !props.get_null_member ("country")) ? (props.get_string_member ("country") ?? "") : "";
								string state = (props.has_member ("state") && !props.get_null_member ("state")) ? (props.get_string_member ("state") ?? "") : "";
								double lon = coords.get_double_element (0);
								double lat = coords.get_double_element (1);
								string display_country = (state != "" && state.down () != name.down () && country != "")
									? "%s, %s".printf (state, country) : (country != "" ? country : state);
								var nearest = find_nearest_known_city (cfg, lat, lon);
								string iana = (nearest != null) ? nearest.iana_id : "UTC";
								string win_tz = cfg.map_iana_to_win_tz (iana);
								int32 off = (nearest != null) ? nearest.std_offset_sec : (int32) (Math.round (lon / 15.0) * 3600.0);
								found.add (new WorldCity ("ph:%u:%s".printf (i, name.replace (" ", "_")), name, display_country, lat, lon, iana, win_tz, off, false, true));
							}
						}
					}
				} catch (Error e) {}
			}
			if (found.size > 0)
				return found;

			// 3. Fallback 2: OpenStreetMap Nominatim
			string nom_url = "https://nominatim.openstreetmap.org/search?format=json&limit=8&q=%s".printf (esc);
			if (Hal.Runtime.http_get_sync (nom_url, 6, out body) && body.length > 20) {
				try {
					var parser = new Json.Parser ();
					parser.load_from_data (body);
					var root = parser.get_root ();
					if (root != null && root.get_node_type () == Json.NodeType.ARRAY) {
						var arr = root.get_array ();
						uint len = (arr != null) ? arr.get_length () : 0;
						for (uint i = 0; i < len; i++) {
							var it = arr.get_object_element (i);
							if (it == null || !it.has_member ("display_name")) continue;
							string disp = it.get_string_member ("display_name") ?? "";
							string[] parts = disp.split (",");
							string name = (parts.length > 0) ? parts[0].strip () : disp;
							string country = (parts.length > 1) ? parts[parts.length - 1].strip () : "";
							double lat = it.has_member ("lat") ? double.parse (it.get_string_member ("lat") ?? "0") : 0.0;
							double lon = it.has_member ("lon") ? double.parse (it.get_string_member ("lon") ?? "0") : 0.0;
							var nearest = find_nearest_known_city (cfg, lat, lon);
							string iana = (nearest != null) ? nearest.iana_id : "UTC";
							string win_tz = cfg.map_iana_to_win_tz (iana);
							int32 off = (nearest != null) ? nearest.std_offset_sec : (int32) (Math.round (lon / 15.0) * 3600.0);
							found.add (new WorldCity ("nom:%u:%s".printf (i, name.replace (" ", "_")), name, country, lat, lon, iana, win_tz, off, false, true));
						}
					}
				} catch (Error e) {}
			}
			return found;
		}

		static WorldMapData? instance = null;
		static uint idle_reclaim_timer_id = 0;

		public static void cancel_idle_reclaim ()
		{
			if (idle_reclaim_timer_id != 0) {
				Source.remove (idle_reclaim_timer_id);
				idle_reclaim_timer_id = 0;
			}
		}

		public static void schedule_idle_reclaim ()
		{
			if (WeatherMapWindow.active_instance != null || WorldClockWindow.active_instance != null) {
				cancel_idle_reclaim ();
				return;
			}
			cancel_idle_reclaim ();
			idle_reclaim_timer_id = GLib.Timeout.add_seconds (45, () => {
				if (WeatherMapWindow.active_instance != null || WorldClockWindow.active_instance != null) {
					idle_reclaim_timer_id = 0;
					return false;
				}
				if (instance != null && (instance.hd_loading || instance.physical_loading
					|| instance.cities_loading || instance.towns_loading)) {
					return true;
				}
				idle_reclaim_timer_id = 0;
				instance = null;
				GlobalDemAtlas.release_cached ();
				return false;
			});
		}

		public signal void hd_updated ();

		public Gee.ArrayList<MapPoly> polys_110m { get; private set; }
		public Gee.ArrayList<MapPoly> lakes_110m { get; private set; }
		public Gee.ArrayList<MapPoly> rivers_110m { get; private set; }
		public Gee.ArrayList<MapRoad> roads { get; private set; }
		public Gee.ArrayList<MapPoly>? polys_50m { get; private set; default = null; }
		public Gee.ArrayList<MapPoly>? lakes_50m { get; private set; default = null; }
		public Gee.ArrayList<MapPoly>? admin1_50m { get; private set; default = null; }
		public Gee.ArrayList<MapPoly>? rivers_50m { get; private set; default = null; }
		public Gee.ArrayList<MapPoly>? glaciers_50m { get; private set; default = null; }
		public Gee.ArrayList<HdCity>? hd_cities { get; private set; default = null; }
		public Gee.ArrayList<HdCity> town_cities { get; private set; }

		Gee.HashSet<string> town_id_set = new Gee.HashSet<string> ();
		Gee.HashSet<string> fetched_town_boxes = new Gee.HashSet<string> ();
		int town_fetch_gen = 0;

		public bool hd_ready { get; private set; default = false; }
		public bool hd_extras_ready { get; private set; default = false; }
		public bool hd_loading { get; private set; default = false; }
		public bool hd_offline { get; private set; default = false; }

		public bool physical_ready { get; private set; default = false; }
		public bool physical_loading { get; private set; default = false; }
		public bool physical_offline { get; private set; default = false; }

		public bool cities_ready { get; private set; default = false; }
		public bool cities_loading { get; private set; default = false; }
		public bool cities_offline { get; private set; default = false; }

		public bool towns_loading { get; private set; default = false; }
		public bool towns_offline { get; private set; default = false; }

		public static WorldMapData get_default ()
		{
			cancel_idle_reclaim ();
			if (instance == null)
				instance = new WorldMapData ();
			return instance;
		}

		WorldMapData ()
		{
			instance = this;
			polys_110m = new Gee.ArrayList<MapPoly> ();
			lakes_110m = new Gee.ArrayList<MapPoly> ();
			rivers_110m = new Gee.ArrayList<MapPoly> ();
			roads = new Gee.ArrayList<MapRoad> ();
			town_cities = new Gee.ArrayList<HdCity> ();
			load_embedded_110m ();
			load_embedded_hydro_110m ();
			load_embedded_roads ();
			load_cached_50m ();
			load_cached_physical ();
			load_cached_hd_cities ();
			load_cached_towns ();
		}

		public static string get_cache_file (string filename)
		{
			return Path.build_filename (Environment.get_user_cache_dir (), "wayplank", "maps", filename);
		}

		void load_embedded_110m ()
		{
			try {
				var bytes = GLib.resources_lookup_data (
					Plank.G_RESOURCE_PATH + "/docklets/world-map-110m.dat",
					GLib.ResourceLookupFlags.NONE
				);
				parse_dat_into ((string) bytes.get_data (), polys_110m);
			} catch (Error e) {
				warning ("WorldMapData: failed to load embedded world-map-110m.dat: %s", e.message);
			}
		}

		void load_embedded_hydro_110m ()
		{
			try {
				var bytes = GLib.resources_lookup_data (
					Plank.G_RESOURCE_PATH + "/docklets/world-hydro-110m.dat",
					GLib.ResourceLookupFlags.NONE
				);
				string text = (string) bytes.get_data ();
				foreach (string raw_line in text.split ("\n")) {
					string line = raw_line.strip ();
					if (line.length < 6)
						continue;
					bool is_lake = line.has_prefix ("L ");
					bool is_river = line.has_prefix ("R ");
					if (!is_lake && !is_river)
						continue;
					string[] pairs = line.substring (2).split (";");
					if (pairs.length < (is_lake ? 3 : 2))
						continue;
					var coords = new double[pairs.length * 2];
					int idx = 0;
					foreach (string pair in pairs) {
						int comma = pair.index_of_char (',');
						if (comma <= 0) continue;
						coords[idx++] = double.parse (pair.substring (0, comma));
						coords[idx++] = double.parse (pair.substring (comma + 1));
					}
					if (idx >= (is_lake ? 6 : 4)) {
						if (idx < coords.length) coords.resize (idx);
						if (is_lake) lakes_110m.add (new MapPoly (coords));
						else rivers_110m.add (new MapPoly (coords));
					}
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to load embedded world-hydro-110m.dat: %s", e.message);
			}
		}

		void load_embedded_roads ()
		{
			try {
				var bytes = GLib.resources_lookup_data (
					Plank.G_RESOURCE_PATH + "/docklets/world-roads.bin",
					GLib.ResourceLookupFlags.NONE
				);
				unowned uint8[] raw = bytes.get_data ();
				if (raw.length < 8 || raw[0] != 'W' || raw[1] != 'P' || raw[2] != 'R' || raw[3] != 'D')
					return;
				uint32 count = (uint32) raw[4] | ((uint32) raw[5] << 8) | ((uint32) raw[6] << 16) | ((uint32) raw[7] << 24);
				int pos = 8;
				for (uint32 i = 0; i < count && pos + 4 <= raw.length; i++) {
					uint8 tier = raw[pos++];
					uint8 rlen = raw[pos++];
					int npts = (int) raw[pos] | ((int) raw[pos + 1] << 8);
					pos += 2;
					if (pos + rlen + npts * 4 > raw.length)
						break;
					string rref = "";
					if (rlen > 0) {
						var sb = new StringBuilder.sized (rlen + 1);
						for (int k = 0; k < rlen; k++)
							sb.append_c ((char) raw[pos + k]);
						rref = sb.str;
						pos += rlen;
					}
					var coords = new double[npts * 2];
					int lx = 0, ly = 0;
					for (int p = 0; p < npts; p++) {
						int16 dx = (int16) ((uint16) raw[pos] | ((uint16) raw[pos + 1] << 8));
						int16 dy = (int16) ((uint16) raw[pos + 2] | ((uint16) raw[pos + 3] << 8));
						pos += 4;
						if (p == 0) { lx = dx; ly = dy; }
						else { lx += dx; ly += dy; }
						coords[p * 2] = (double) lx * 0.01;
						coords[p * 2 + 1] = (double) ly * 0.01;
					}
					if (npts >= 2)
						roads.add (new MapRoad (tier, rref, coords));
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to load embedded world-roads.bin: %s", e.message);
			}
		}

		/**
		 * Shared Zoom-Adaptive Road & Route-Shield Renderer (used identically by World Clock & Weather Map!):
		 *  - zoom < 3.4: skipped (0 ms)
		 *  - 3.4..5.4: Tier 0 Continental Motorways (A/E/I)
		 *  - 5.4..7.2: Tier 0+1 All Motorways
		 *  - >= 7.2: Tier 0+1+2 Motorways + Secondary / State Highways (SS/N/US)
		 *  - >= 5.8: Crisp color-coded highway shields (A1, A7, E70, E80, SS*, I-95) deduplicated & collision-free!
		 */
		public static inline double lat_to_merc_deg (double lat)
		{
			double c = lat.clamp (-84.0, 84.0) * (Math.PI / 180.0);
			return Math.log (Math.tan (Math.PI * 0.25 + c * 0.5)) * (180.0 / Math.PI);
		}

		public static inline double merc_deg_to_lat (double my)
		{
			return ((2.0 * Math.atan (Math.exp (my * (Math.PI / 180.0))) - Math.PI * 0.5) * (180.0 / Math.PI)).clamp (-84.0, 84.0);
		}

		public void draw_roads (Cairo.Context cr, double w, double h, double vx0, double vy0, double vx1, double vy1,
			double center_lon, double center_lat, double ppd, double zoom, bool dark,
			Gee.ArrayList<Gdk.Rectangle?> label_rects, bool mercator = false)
		{
			if (zoom < 3.4 || roads.size == 0)
				return;

			uint8 max_tier = (zoom >= 7.2) ? 2 : ((zoom >= 5.4) ? 1 : 0);
			double lon_span = w / ppd;
			double lat_span = h / ppd;
			double vis_min_lon = center_lon - lon_span * 0.52;
			double vis_max_lon = center_lon + lon_span * 0.52;
			double center_my = mercator ? lat_to_merc_deg (center_lat) : center_lat;
			double vis_min_lat = mercator ? merc_deg_to_lat (center_my - lat_span * 0.52) : (center_lat - lat_span * 0.52);
			double vis_max_lat = mercator ? merc_deg_to_lat (center_my + lat_span * 0.52) : (center_lat + lat_span * 0.52);
			double[] shifts = { -360.0, 0.0, 360.0 };

			// Pass 1: Secondary / State Highways (SS / N / US) underneath Motorways
			if (max_tier >= 2) {
				cr.new_path ();
				foreach (var rd in roads) {
					if (rd.tier != 2) continue;
					if (rd.max_lat < vis_min_lat || rd.min_lat > vis_max_lat) continue;
					foreach (double s in shifts) {
						if (rd.max_lon + s < vis_min_lon || rd.min_lon + s > vis_max_lon) continue;
						emit_road_line (cr, rd.coords, s, w, h, center_lon, center_my, ppd, mercator);
					}
				}
				cr.set_line_width ((zoom >= 14.0) ? 1.05 : 0.72);
				if (dark) cr.set_source_rgba (0.82, 0.72, 0.44, 0.42);
				else cr.set_source_rgba (0.64, 0.48, 0.18, 0.42);
				cr.stroke ();
			}

			// Pass 2: Primary & Regional Motorways (A / E / I / M / G)
			cr.new_path ();
			foreach (var rd in roads) {
				if (rd.tier > 1 || rd.tier > max_tier) continue;
				if (rd.max_lat < vis_min_lat || rd.min_lat > vis_max_lat) continue;
				foreach (double s in shifts) {
					if (rd.max_lon + s < vis_min_lon || rd.min_lon + s > vis_max_lon) continue;
					emit_road_line (cr, rd.coords, s, w, h, center_lon, center_my, ppd, mercator);
				}
			}
			if (zoom >= 6.5) {
				cr.set_line_width ((zoom >= 14.0) ? 2.6 : 2.0);
				if (dark) cr.set_source_rgba (0.04, 0.06, 0.10, 0.48);
				else cr.set_source_rgba (1.0, 1.0, 1.0, 0.48);
				cr.stroke_preserve ();
			}
			cr.set_line_width ((zoom >= 14.0) ? 1.45 : ((zoom >= 7.0) ? 1.10 : 0.80));
			if (dark) cr.set_source_rgba (0.96, 0.68, 0.24, 0.72);
			else cr.set_source_rgba (0.86, 0.44, 0.08, 0.74);
			cr.stroke ();

			// Pass 3: Crisp Highway Route Shields (A1, A7, E70, E80, SS*, I-95) from zoom >= 8.5x (keeps 5-8x cities uncluttered!)
			if (zoom < 8.5)
				return;
			var placed_refs = new Gee.HashMap<string, int> ();
			int max_per_ref = (zoom >= 15.0) ? 2 : 1;
			cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
			cr.set_font_size (7.4);

			foreach (var rd in roads) {
				if (rd.tier > max_tier || rd.ref_name.length == 0) continue;
				if (rd.max_lat < vis_min_lat || rd.min_lat > vis_max_lat) continue;
				int prev_cnt = placed_refs.has_key (rd.ref_name) ? placed_refs.get (rd.ref_name) : 0;
				if (prev_cnt >= max_per_ref) continue;

				foreach (double s in shifts) {
					if (rd.max_lon + s < vis_min_lon || rd.min_lon + s > vis_max_lon) continue;
					int mid = (rd.coords.length / 4) * 2;
					double sx = 0.5 * w + (rd.coords[mid] + s - center_lon) * ppd;
					double rlat = mercator ? lat_to_merc_deg (rd.coords[mid + 1]) : rd.coords[mid + 1];
					double sy = 0.5 * h + (center_my - rlat) * ppd;
					if (sx < vx0 + 28.0 || sx > vx1 - 28.0 || sy < vy0 + 20.0 || sy > vy1 - 36.0)
						continue;

					Cairo.TextExtents ext;
					cr.text_extents (rd.ref_name, out ext);
					double bw = ext.width + 6.0;
					double bh = ext.height + 3.6;
					Gdk.Rectangle rect = { (int) (sx - bw * 0.5) - 10, (int) (sy - bh * 0.5) - 8, (int) bw + 20, (int) bh + 16 };
					bool ov = false;
					foreach (var prev in label_rects) {
						if (prev != null && rect.intersect (prev, null)) { ov = true; break; }
					}
					if (ov) continue;
					label_rects.add (rect);
					placed_refs.set (rd.ref_name, prev_cnt + 1);

					// Shield fill color: green for A/E European motorways, blue for SS/I, amber for secondary
					double sr, sg, sb;
					if (rd.ref_name.has_prefix ("A") || rd.ref_name.has_prefix ("E")) {
						sr = 0.10; sg = 0.48; sb = 0.24; // Autostrada / E-route green!
					} else if (rd.ref_name.has_prefix ("SS") || rd.ref_name.has_prefix ("I-")) {
						sr = 0.10; sg = 0.36; sb = 0.72; // Statale / Interstate blue!
					} else if (rd.tier <= 1) {
						sr = 0.72; sg = 0.36; sb = 0.08;
					} else {
						sr = 0.52; sg = 0.40; sb = 0.12;
					}

					double bx = sx - bw * 0.5;
					double by = sy - bh * 0.5;
					double rad = 2.6;
					cr.new_sub_path ();
					cr.arc (bx + bw - rad, by + rad, rad, -Math.PI / 2.0, 0);
					cr.arc (bx + bw - rad, by + bh - rad, rad, 0, Math.PI / 2.0);
					cr.arc (bx + rad, by + bh - rad, rad, Math.PI / 2.0, Math.PI);
					cr.arc (bx + rad, by + rad, rad, Math.PI, 3.0 * Math.PI / 2.0);
					cr.close_path ();
					cr.set_source_rgba (sr, sg, sb, 0.90);
					cr.fill_preserve ();
					cr.set_source_rgba (1.0, 1.0, 1.0, 0.85);
					cr.set_line_width (0.75);
					cr.stroke ();

					cr.set_source_rgb (1.0, 1.0, 1.0);
					cr.move_to (sx - ext.width * 0.5 - ext.x_bearing * 0.5, sy + ext.height * 0.5 - 0.5);
					cr.show_text (rd.ref_name);
					break;
				}
			}
		}

		static void emit_road_line (Cairo.Context cr, double[] pts, double shift, double w, double h,
			double center_lon, double center_my, double ppd, bool mercator)
		{
			if (pts.length < 4) return;
			double lx = 0.5 * w + (pts[0] + shift - center_lon) * ppd;
			double ly = 0.5 * h + (center_my - (mercator ? lat_to_merc_deg (pts[1]) : pts[1])) * ppd;
			cr.move_to (lx, ly);
			for (int i = 2; i + 1 < pts.length; i += 2) {
				double px = 0.5 * w + (pts[i] + shift - center_lon) * ppd;
				double py = 0.5 * h + (center_my - (mercator ? lat_to_merc_deg (pts[i + 1]) : pts[i + 1])) * ppd;
				if (Math.fabs (px - lx) + Math.fabs (py - ly) < 1.2 && i + 2 < pts.length)
					continue;
				cr.line_to (px, py);
				lx = px; ly = py;
			}
		}

		static Gee.ArrayList<MapPoly>? load_cached_dat (string filename, int min_entries)
		{
			string path = get_cache_file (filename);
			if (!FileUtils.test (path, FileTest.IS_REGULAR))
				return null;
			try {
				string text;
				if (FileUtils.get_contents (path, out text) && text.length > 200) {
					var list = new Gee.ArrayList<MapPoly> ();
					parse_dat_into (text, list);
					if (list.size >= min_entries)
						return list;
				}
			} catch (Error e) {
				// Ignore corrupt cache and allow clean re-download
			}
			return null;
		}

		void load_cached_50m ()
		{
			var countries = load_cached_dat ("world-map-50m.dat", 200);
			if (countries != null) {
				polys_50m = countries;
				hd_ready = true;
			}
			var lakes = load_cached_dat ("world-lakes-50m.dat", 20);
			if (lakes != null)
				lakes_50m = lakes;
			var admin1 = load_cached_dat ("world-admin1-50m.dat", 50);
			if (admin1 != null)
				admin1_50m = admin1;
			hd_extras_ready = (lakes_50m != null && admin1_50m != null);
		}

		void load_cached_physical ()
		{
			var rivers = load_cached_dat ("world-rivers-50m.dat", 50);
			if (rivers != null)
				rivers_50m = rivers;
			var glaciers = load_cached_dat ("world-glaciers-50m.dat", 10);
			if (glaciers != null)
				glaciers_50m = glaciers;
			physical_ready = (rivers_50m != null && glaciers_50m != null);
		}

		void load_cached_hd_cities ()
		{
			string path = get_cache_file ("world-cities-hd.tsv");
			if (!FileUtils.test (path, FileTest.IS_REGULAR))
				return;
			try {
				string text;
				if (FileUtils.get_contents (path, out text) && text.length > 5000) {
					var list = parse_hd_cities_tsv (text);
					if (list.size >= 500) {
						hd_cities = list;
						cities_ready = true;
					}
				}
			} catch (Error e) {
				// Ignore corrupt cache
			}
		}

		static void write_cache_text (string filename, string text)
		{
			string cache_path = get_cache_file (filename);
			string? dir = Path.get_dirname (cache_path);
			if (dir != null)
				DirUtils.create_with_parents (dir, 0700);
			try {
				FileUtils.set_contents (cache_path, text);
			} catch (Error e) {
				// Non-fatal: still use in-memory data
			}
		}

		static void parse_dat_into (string text, Gee.ArrayList<MapPoly> target)
		{
			foreach (unowned string raw_line in text.split ("\n")) {
				string line = raw_line.strip ();
				if (line == "")
					continue;
				string[] pairs = line.split (" ");
				if (pairs.length < 2)
					continue;
				var buf = new double[pairs.length * 2];
				int n = 0;
				foreach (unowned string p in pairs) {
					int comma = p.index_of_char (',');
					if (comma <= 0)
						continue;
					double lon = double.parse (p.substring (0, comma));
					double lat = double.parse (p.substring (comma + 1));
					buf[n++] = lon;
					buf[n++] = lat;
				}
				if (n >= 4) {
					if (n < buf.length)
						buf.resize (n);
					target.add (new MapPoly (buf));
				}
			}
		}

		static Gee.ArrayList<MapPoly> parse_geojson_polygons (string json_text, bool skip_antarctica, out string dat_out)
		{
			var list = new Gee.ArrayList<MapPoly> ();
			var sb = new StringBuilder ();
			try {
				var parser = new Json.Parser ();
				parser.load_from_data (json_text);
				var root = parser.get_root ();
				if (root == null || root.get_node_type () != Json.NodeType.OBJECT) {
					dat_out = "";
					return list;
				}
				var root_obj = root.get_object ();
				if (!root_obj.has_member ("features")) {
					dat_out = "";
					return list;
				}
				var features = root_obj.get_array_member ("features");
				uint flen = features.get_length ();
				char lon_buf[double.DTOSTR_BUF_SIZE];
				char lat_buf[double.DTOSTR_BUF_SIZE];

				for (uint f = 0; f < flen; f++) {
					var feat = features.get_object_element (f);
					if (feat == null)
						continue;
					if (skip_antarctica && feat.has_member ("properties")) {
						var props = feat.get_object_member ("properties");
						if (props != null) {
							if (props.has_member ("ISO_A3") && !props.get_null_member ("ISO_A3")
								&& props.get_string_member ("ISO_A3") == "ATA")
								continue;
							if (props.has_member ("ADMIN") && !props.get_null_member ("ADMIN")
								&& props.get_string_member ("ADMIN") == "Antarctica")
								continue;
						}
					}
					if (!feat.has_member ("geometry") || feat.get_null_member ("geometry"))
						continue;
					var geom = feat.get_object_member ("geometry");
					if (geom == null || !geom.has_member ("type") || !geom.has_member ("coordinates"))
						continue;
					string gtype = geom.get_string_member ("type");
					var coords = geom.get_array_member ("coordinates");
					if (coords == null)
						continue;

					if (gtype == "Polygon") {
						extract_ring (coords, list, sb, lon_buf, lat_buf);
					} else if (gtype == "MultiPolygon") {
						uint plen = coords.get_length ();
						for (uint p = 0; p < plen; p++) {
							var poly_arr = coords.get_array_element (p);
							if (poly_arr != null)
								extract_ring (poly_arr, list, sb, lon_buf, lat_buf);
						}
					}
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to parse Natural Earth polygons GeoJSON: %s", e.message);
			}
			dat_out = sb.str;
			return list;
		}

		static Gee.ArrayList<MapPoly> parse_geojson_lines (string json_text, out string dat_out)
		{
			var list = new Gee.ArrayList<MapPoly> ();
			var sb = new StringBuilder ();
			try {
				var parser = new Json.Parser ();
				parser.load_from_data (json_text);
				var root = parser.get_root ();
				if (root == null || root.get_node_type () != Json.NodeType.OBJECT) {
					dat_out = "";
					return list;
				}
				var root_obj = root.get_object ();
				if (!root_obj.has_member ("features")) {
					dat_out = "";
					return list;
				}
				var features = root_obj.get_array_member ("features");
				uint flen = features.get_length ();
				char lon_buf[double.DTOSTR_BUF_SIZE];
				char lat_buf[double.DTOSTR_BUF_SIZE];

				for (uint f = 0; f < flen; f++) {
					var feat = features.get_object_element (f);
					if (feat == null || !feat.has_member ("geometry") || feat.get_null_member ("geometry"))
						continue;
					var geom = feat.get_object_member ("geometry");
					if (geom == null || !geom.has_member ("type") || !geom.has_member ("coordinates"))
						continue;
					string gtype = geom.get_string_member ("type");
					var coords = geom.get_array_member ("coordinates");
					if (coords == null)
						continue;

					if (gtype == "LineString") {
						extract_line (coords, list, sb, lon_buf, lat_buf);
					} else if (gtype == "MultiLineString") {
						uint llen = coords.get_length ();
						for (uint l = 0; l < llen; l++) {
							var line_arr = coords.get_array_element (l);
							if (line_arr != null)
								extract_line (line_arr, list, sb, lon_buf, lat_buf);
						}
					}
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to parse Natural Earth lines GeoJSON: %s", e.message);
			}
			dat_out = sb.str;
			return list;
		}

		static void extract_ring (Json.Array poly_arr, Gee.ArrayList<MapPoly> list, StringBuilder sb,
			char[] lon_buf, char[] lat_buf)
		{
			if (poly_arr.get_length () == 0)
				return;
			var ring = poly_arr.get_array_element (0);
			if (ring == null)
				return;
			extract_coord_seq (ring, 4, list, sb, lon_buf, lat_buf);
		}

		static void extract_line (Json.Array line_arr, Gee.ArrayList<MapPoly> list, StringBuilder sb,
			char[] lon_buf, char[] lat_buf)
		{
			extract_coord_seq (line_arr, 2, list, sb, lon_buf, lat_buf);
		}

		static void extract_coord_seq (Json.Array seq, uint min_pts, Gee.ArrayList<MapPoly> list, StringBuilder sb,
			char[] lon_buf, char[] lat_buf)
		{
			uint rlen = seq.get_length ();
			if (rlen < min_pts)
				return;

			var pts = new double[rlen * 2];
			int n = 0;
			double prev_lon = 999.0;
			double prev_lat = 999.0;
			var line_sb = new StringBuilder ();

			for (uint i = 0; i < rlen; i++) {
				var pair = seq.get_array_element (i);
				if (pair == null || pair.get_length () < 2)
					continue;
				double lon = Math.round (pair.get_double_element (0) * 100.0) / 100.0;
				double lat = Math.round (pair.get_double_element (1) * 100.0) / 100.0;
				if (lon == prev_lon && lat == prev_lat)
					continue;
				prev_lon = lon;
				prev_lat = lat;
				pts[n++] = lon;
				pts[n++] = lat;
				if (line_sb.len > 0)
					line_sb.append_c (' ');
				line_sb.append (lon.format (lon_buf, "%.2f"));
				line_sb.append_c (',');
				line_sb.append (lat.format (lat_buf, "%.2f"));
			}
			if (n >= (int) (min_pts * 2)) {
				if (n < pts.length)
					pts.resize (n);
				list.add (new MapPoly (pts));
				sb.append (line_sb.str);
				sb.append_c ('\n');
			}
		}

		static string sanitize_tsv_field (string s)
		{
			return s.replace ("\t", " ").replace ("\n", " ").replace ("\r", "").strip ();
		}

		static Gee.ArrayList<HdCity> parse_hd_cities_tsv (string text)
		{
			var list = new Gee.ArrayList<HdCity> ();
			foreach (unowned string raw in text.split ("\n")) {
				string line = raw.strip ();
				if (line == "")
					continue;
				string[] cols = line.split ("\t");
				if (cols.length < 6)
					continue;
				string name = cols[0].strip ();
				string country = cols[1].strip ();
				if (name == "")
					continue;
				double lat = double.parse (cols[2]);
				double lon = double.parse (cols[3]);
				int pop = int.parse (cols[4]);
				int sr = int.parse (cols[5]);
				string id = "hd:%s|%s".printf (name, country);
				list.add (new HdCity (id, name, country, lat, lon, pop, sr));
			}
			return list;
		}

		static Gee.ArrayList<HdCity> parse_geojson_places (string json_text, out string tsv_out)
		{
			var list = new Gee.ArrayList<HdCity> ();
			try {
				var parser = new Json.Parser ();
				parser.load_from_data (json_text);
				var root = parser.get_root ();
				if (root == null || root.get_node_type () != Json.NodeType.OBJECT) {
					tsv_out = "";
					return list;
				}
				var root_obj = root.get_object ();
				if (!root_obj.has_member ("features")) {
					tsv_out = "";
					return list;
				}
				var features = root_obj.get_array_member ("features");
				uint flen = features.get_length ();

				for (uint f = 0; f < flen; f++) {
					var feat = features.get_object_element (f);
					if (feat == null || !feat.has_member ("properties"))
						continue;
					var props = feat.get_object_member ("properties");
					if (props == null)
						continue;
					if (!props.has_member ("name") || props.get_null_member ("name"))
						continue;
					string name = sanitize_tsv_field (props.get_string_member ("name"));
					if (name == "")
						continue;
					string country = "";
					if (props.has_member ("adm0name") && !props.get_null_member ("adm0name"))
						country = sanitize_tsv_field (props.get_string_member ("adm0name"));
					double lat = 0.0;
					double lon = 0.0;
					bool has_coords = false;
					if (props.has_member ("latitude") && !props.get_null_member ("latitude")
						&& props.has_member ("longitude") && !props.get_null_member ("longitude")) {
						lat = props.get_double_member ("latitude");
						lon = props.get_double_member ("longitude");
						has_coords = true;
					} else if (feat.has_member ("geometry") && !feat.get_null_member ("geometry")) {
						var geom = feat.get_object_member ("geometry");
						if (geom != null && geom.has_member ("coordinates")) {
							var c = geom.get_array_member ("coordinates");
							if (c != null && c.get_length () >= 2) {
								lon = c.get_double_element (0);
								lat = c.get_double_element (1);
								has_coords = true;
							}
						}
					}
					if (!has_coords)
						continue;

					int pop = 0;
					if (props.has_member ("pop_max") && !props.get_null_member ("pop_max"))
						pop = (int) props.get_int_member ("pop_max");
					int sr = 8;
					if (props.has_member ("scalerank") && !props.get_null_member ("scalerank"))
						sr = (int) props.get_int_member ("scalerank");

					string id = "hd:%s|%s".printf (name, country);
					list.add (new HdCity (id, name, country, lat, lon, pop, sr));
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to parse Natural Earth places GeoJSON: %s", e.message);
			}

			// Sort descending by population so larger cities always win decluttering & labels
			list.sort ((a, b) => {
				if (b.pop != a.pop)
					return (b.pop > a.pop) ? 1 : -1;
				return a.scalerank - b.scalerank;
			});

			var sb = new StringBuilder ();
			char lat_buf[double.DTOSTR_BUF_SIZE];
			char lon_buf[double.DTOSTR_BUF_SIZE];
			foreach (var c in list) {
				sb.append (c.name);
				sb.append_c ('\t');
				sb.append (c.country);
				sb.append_c ('\t');
				sb.append (c.lat.format (lat_buf, "%.4f"));
				sb.append_c ('\t');
				sb.append (c.lon.format (lon_buf, "%.4f"));
				sb.append_c ('\t');
				sb.append (c.pop.to_string ());
				sb.append_c ('\t');
				sb.append (c.scalerank.to_string ());
				sb.append_c ('\n');
			}
			tsv_out = sb.str;
			return list;
		}

		public void ensure_hd_map_async ()
		{
			if ((hd_ready && hd_extras_ready) || hd_loading || hd_offline)
				return;
			hd_loading = true;
			hd_updated ();

			bool need_countries = !hd_ready;
			bool need_lakes = (lakes_50m == null);
			bool need_admin1 = (admin1_50m == null);

			var self_ref = GLib.WeakRef (this);
			new Thread<void> ("wayplank-map-50m", () => {
				Gee.ArrayList<MapPoly>? parsed_countries = null;
				Gee.ArrayList<MapPoly>? parsed_lakes = null;
				Gee.ArrayList<MapPoly>? parsed_admin1 = null;
				bool any_ok = false;

				if (need_countries) {
					string body;
					if (fetch_ne_geojson_sync (NE_50M_FILE, 15, 50000, out body)) {
						string dat_text;
						var list = parse_geojson_polygons (body, true, out dat_text);
						if (list.size >= 200) {
							parsed_countries = list;
							write_cache_text ("world-map-50m.dat", dat_text);
							any_ok = true;
						}
					}
				} else {
					any_ok = true;
				}

				if (need_lakes && any_ok) {
					string body;
					if (fetch_ne_geojson_sync (NE_50M_LAKES_FILE, 15, 10000, out body)) {
						string dat_text;
						var list = parse_geojson_polygons (body, false, out dat_text);
						if (list.size >= 20) {
							parsed_lakes = list;
							write_cache_text ("world-lakes-50m.dat", dat_text);
						}
					}
				}

				if (need_admin1 && any_ok) {
					string body;
					if (fetch_ne_geojson_sync (NE_50M_ADMIN1_FILE, 15, 10000, out body)) {
						string dat_text;
						var list = parse_geojson_lines (body, out dat_text);
						if (list.size >= 50) {
							parsed_admin1 = list;
							write_cache_text ("world-admin1-50m.dat", dat_text);
						}
					}
				}

				Idle.add (() => {
					var self = (WorldMapData?) self_ref.get ();
					if (self == null)
						return false;
					self.hd_loading = false;
					if (parsed_countries != null) {
						self.polys_50m = parsed_countries;
						self.hd_ready = true;
					}
					if (parsed_lakes != null)
						self.lakes_50m = parsed_lakes;
					if (parsed_admin1 != null)
						self.admin1_50m = parsed_admin1;
					self.hd_extras_ready = (self.lakes_50m != null && self.admin1_50m != null);
					if (self.hd_ready)
						self.hd_offline = false;
					else
						self.hd_offline = true;
					self.hd_updated ();
					return false;
				});
			});
		}

		public void ensure_hd_cities_async ()
		{
			if (cities_ready || cities_loading || cities_offline)
				return;
			cities_loading = true;
			hd_updated ();

			var self_ref = GLib.WeakRef (this);
			new Thread<void> ("wayplank-cities-10m", () => {
				Gee.ArrayList<HdCity>? parsed = null;
				string body;
				if (fetch_ne_geojson_sync (NE_10M_PLACES_FILE, 20, 100000, out body)) {
					string tsv_text;
					var list = parse_geojson_places (body, out tsv_text);
					if (list.size >= 500) {
						parsed = list;
						write_cache_text ("world-cities-hd.tsv", tsv_text);
					}
				}

				Idle.add (() => {
					var self = (WorldMapData?) self_ref.get ();
					if (self == null)
						return false;
					self.cities_loading = false;
					if (parsed != null) {
						self.hd_cities = parsed;
						self.cities_ready = true;
						self.cities_offline = false;
					} else {
						self.cities_offline = true;
					}
					self.hd_updated ();
					return false;
				});
			});
		}

		void load_cached_towns ()
		{
			string path = get_cache_file ("world-towns-cache.tsv");
			if (!FileUtils.test (path, FileTest.IS_REGULAR))
				return;
			try {
				string text;
				if (FileUtils.get_contents (path, out text) && text.length > 20) {
					foreach (unowned string raw in text.split ("\n")) {
						string line = raw.strip ();
						if (line == "")
							continue;
						string[] cols = line.split ("\t");
						if (cols.length < 6)
							continue;
						string name = cols[0].strip ();
						string country = cols[1].strip ();
						if (name == "")
							continue;
						double lat = double.parse (cols[2]);
						double lon = double.parse (cols[3]);
						int pop = int.parse (cols[4]);
						string tz = cols[5].strip ();
						string id = "gn:%s|%s".printf (name, country);
						if (!town_id_set.contains (id)) {
							town_id_set.add (id);
							town_cities.add (new HdCity (id, name, country, lat, lon, pop, 9, tz));
						}
					}
				}
			} catch (Error e) {
				// Ignore corrupt cache
			}
		}

		void save_cached_towns ()
		{
			var sb = new StringBuilder ();
			char lat_buf[double.DTOSTR_BUF_SIZE];
			char lon_buf[double.DTOSTR_BUF_SIZE];
			int limit = int.min (town_cities.size, 20000);
			for (int i = 0; i < limit; i++) {
				var c = town_cities[i];
				sb.append (c.name);
				sb.append_c ('\t');
				sb.append (c.country);
				sb.append_c ('\t');
				sb.append (c.lat.format (lat_buf, "%.5f"));
				sb.append_c ('\t');
				sb.append (c.lon.format (lon_buf, "%.5f"));
				sb.append_c ('\t');
				sb.append (c.pop.to_string ());
				sb.append_c ('\t');
				sb.append (c.iana_tz);
				sb.append_c ('\n');
			}
			write_cache_text ("world-towns-cache.tsv", sb.str);
		}

		static Gee.ArrayList<HdCity> parse_geonames_json (string json_text)
		{
			var list = new Gee.ArrayList<HdCity> ();
			try {
				var parser = new Json.Parser ();
				parser.load_from_data (json_text);
				var root = parser.get_root ();
				if (root == null || root.get_node_type () != Json.NodeType.OBJECT)
					return list;
				var root_obj = root.get_object ();
				if (!root_obj.has_member ("results"))
					return list;
				var results = root_obj.get_array_member ("results");
				uint rlen = results.get_length ();
				for (uint i = 0; i < rlen; i++) {
					var obj = results.get_object_element (i);
					if (obj == null || !obj.has_member ("name") || obj.get_null_member ("name"))
						continue;
					if (!obj.has_member ("coordinates") || obj.get_null_member ("coordinates"))
						continue;
					var coords = obj.get_object_member ("coordinates");
					if (coords == null || !coords.has_member ("lat") || !coords.has_member ("lon"))
						continue;
					string name = sanitize_tsv_field (obj.get_string_member ("name"));
					if (name == "")
						continue;
					string country = "";
					if (obj.has_member ("cou_name_en") && !obj.get_null_member ("cou_name_en"))
						country = sanitize_tsv_field (obj.get_string_member ("cou_name_en"));
					double lat = coords.get_double_member ("lat");
					double lon = coords.get_double_member ("lon");
					int pop = 0;
					if (obj.has_member ("population") && !obj.get_null_member ("population"))
						pop = (int) obj.get_int_member ("population");
					string tz = "";
					if (obj.has_member ("timezone") && !obj.get_null_member ("timezone"))
						tz = sanitize_tsv_field (obj.get_string_member ("timezone"));
					string id = "gn:%s|%s".printf (name, country);
					list.add (new HdCity (id, name, country, lat, lon, pop, 9, tz));
				}
			} catch (Error e) {
				warning ("WorldMapData: failed to parse GeoNames comuni response: %s", e.message);
			}
			return list;
		}

		public void request_towns_for_bbox (double min_lat, double min_lon, double max_lat, double max_lon)
		{
			if (towns_offline)
				return;

			double s = min_lat.clamp (-84.0, 84.0);
			double n = max_lat.clamp (-84.0, 84.0);
			double w = min_lon.clamp (-180.0, 180.0);
			double e = max_lon.clamp (-180.0, 180.0);
			if (n - s < 0.02 || e - w < 0.02 || (n - s) > 10.0 || (e - w) > 16.0)
				return;

			// Quantize bbox to ~0.25-deg grid for tile cache deduplication
			double qs = Math.floor (s * 4.0) / 4.0;
			double qn = Math.ceil (n * 4.0) / 4.0;
			double qw = Math.floor (w * 4.0) / 4.0;
			double qe = Math.ceil (e * 4.0) / 4.0;
			char b1[double.DTOSTR_BUF_SIZE];
			char b2[double.DTOSTR_BUF_SIZE];
			char b3[double.DTOSTR_BUF_SIZE];
			char b4[double.DTOSTR_BUF_SIZE];
			string tile_key = "%s,%s,%s,%s".printf (
				qs.format (b1, "%.2f"), qw.format (b2, "%.2f"),
				qn.format (b3, "%.2f"), qe.format (b4, "%.2f")
			);
			if (fetched_town_boxes.contains (tile_key))
				return;

			string where = "in_bbox(coordinates, %s, %s, %s, %s)".printf (
				s.format (b1, "%.4f"), w.format (b2, "%.4f"),
				n.format (b3, "%.4f"), e.format (b4, "%.4f")
			);
			string url = GEONAMES_1000_API + Uri.escape_string (where, null, false);

			int my_gen = ++town_fetch_gen;
			towns_loading = true;
			hd_updated ();

			var self_ref = GLib.WeakRef (this);
			new Thread<void> ("wayplank-towns-bbox", () => {
				Gee.ArrayList<HdCity>? fetched = null;
				string body;
				if (Hal.Runtime.http_get_sync (url, 10, out body) && body.length > 20) {
					fetched = parse_geonames_json (body);
				}

				Idle.add (() => {
					var self = (WorldMapData?) self_ref.get ();
					if (self == null)
						return false;
					if (my_gen == self.town_fetch_gen)
						self.towns_loading = false;
					if (fetched != null) {
						self.fetched_town_boxes.add (tile_key);
						bool added = false;
						foreach (var c in fetched) {
							if (!self.town_id_set.contains (c.id)) {
								self.town_id_set.add (c.id);
								self.town_cities.add (c);
								added = true;
							}
						}
						if (added) {
							self.town_cities.sort ((a, b) => {
								if (b.pop != a.pop)
									return (b.pop > a.pop) ? 1 : -1;
								return strcmp (a.name, b.name);
							});
							self.save_cached_towns ();
						}
						self.towns_offline = false;
					} else {
						self.towns_offline = true;
					}
					self.hd_updated ();
					return false;
				});
			});
		}

		public void ensure_physical_layers_async ()
		{
			if (physical_ready || physical_loading || physical_offline)
				return;
			physical_loading = true;
			hd_updated ();

			bool need_rivers = (rivers_50m == null);
			bool need_glaciers = (glaciers_50m == null);

			var self_ref = GLib.WeakRef (this);
			new Thread<void> ("wayplank-physical-50m", () => {
				Gee.ArrayList<MapPoly>? parsed_rivers = null;
				Gee.ArrayList<MapPoly>? parsed_glaciers = null;
				bool any_ok = false;

				if (need_rivers) {
					string body;
					if (fetch_ne_geojson_sync (NE_50M_RIVERS_FILE, 15, 10000, out body)) {
						string dat_text;
						var list = parse_geojson_lines (body, out dat_text);
						if (list.size >= 50) {
							parsed_rivers = list;
							write_cache_text ("world-rivers-50m.dat", dat_text);
							any_ok = true;
						}
					}
				} else {
					any_ok = true;
				}

				if (need_glaciers) {
					string body;
					if (fetch_ne_geojson_sync (NE_50M_GLACIERS_FILE, 15, 5000, out body)) {
						string dat_text;
						var list = parse_geojson_polygons (body, true, out dat_text);
						if (list.size >= 10) {
							parsed_glaciers = list;
							write_cache_text ("world-glaciers-50m.dat", dat_text);
							any_ok = true;
						}
					}
				} else {
					any_ok = true;
				}

				Idle.add (() => {
					var self = (WorldMapData?) self_ref.get ();
					if (self == null)
						return false;
					self.physical_loading = false;
					if (parsed_rivers != null)
						self.rivers_50m = parsed_rivers;
					if (parsed_glaciers != null)
						self.glaciers_50m = parsed_glaciers;
					self.physical_ready = (self.rivers_50m != null && self.glaciers_50m != null);
					self.physical_offline = !any_ok && !self.physical_ready;
					self.hd_updated ();
					return false;
				});
			});
		}

		public void reset_offline_flag ()
		{
			hd_offline = false;
			physical_offline = false;
			cities_offline = false;
			towns_offline = false;
		}
	}

	/**
	 * Pure Zone 1 World Clock city registry:
	 *  - Loads 491 verified offline cities from compressed in-RAM GResource (world-cities.tsv)
	 *  - Auto-detects Home city from local system timezone (zero #ifdef)
	 *  - Supports arbitrary custom/online-geocoded cities persisted in world-clocks.ini
	 *  - Resolves cross-OS DST natively (IANA -> Windows Registry -> UTC offset, zero #ifdef)
	 */
	public class WorldClockConfig : GLib.Object
	{
		static WorldClockConfig? instance = null;

		public signal void changed ();

		public Gee.ArrayList<string> selected_ids { get; private set; }
		public Gee.ArrayList<WorldCity> all_cities { get; private set; }
		GLib.Mutex cities_mutex = GLib.Mutex ();
		public WorldCity? home_city { get; private set; default = null; }
		public bool use_24h { get; set; default = true; }
		public bool show_seconds { get; set; default = false; }
		string last_added_city_id = "";

		public string consume_last_added_city_id ()
		{
			string res = last_added_city_id;
			last_added_city_id = "";
			return res;
		}

		Gee.HashMap<string, WorldCity> city_by_id;
		Gee.HashMap<string, string> iana_to_win;
		static Gee.HashMap<string, GLib.TimeZone>? tz_cache = null;

		public static WorldClockConfig get_default ()
		{
			if (instance == null)
				instance = new WorldClockConfig ();
			return instance;
		}

		WorldClockConfig ()
		{
			instance = this;
			selected_ids = new Gee.ArrayList<string> ();
			all_cities = new Gee.ArrayList<WorldCity> ();
			city_by_id = new Gee.HashMap<string, WorldCity> ();
			iana_to_win = new Gee.HashMap<string, string> ();
			load_embedded_cities ();
			detect_home_city ();
			load ();
		}

		void detect_home_city ()
		{
			var local_tz = new GLib.TimeZone.local ();
			string tz_id = local_tz.get_identifier ();
			if (tz_id != "") {
				var exact = lookup_city (tz_id);
				if (exact != null) {
					home_city = exact;
					return;
				}
				WorldCity? fallback_iana = null;
				foreach (var c in all_cities) {
					if (c.iana_id == tz_id) {
						if (c.featured) {
							home_city = c;
							return;
						}
						if (fallback_iana == null)
							fallback_iana = c;
					}
				}
				if (fallback_iana != null) {
					home_city = fallback_iana;
					return;
				}
				WorldCity? fallback_win = null;
				foreach (var c in all_cities) {
					if (c.win_tz_id == tz_id) {
						if (c.featured) {
							home_city = c;
							return;
						}
						if (fallback_win == null)
							fallback_win = c;
					}
				}
				if (fallback_win != null) {
					home_city = fallback_win;
					return;
				}
			}
			var now_local = new DateTime.now_local ();
			int64 local_off = now_local.get_utc_offset ();
			var now_utc = new DateTime.now_utc ();
			foreach (var c in all_cities) {
				if (!c.featured || c.id == "UTC")
					continue;
				var dt = now_utc.to_timezone (resolve_timezone (c));
				if (dt.get_utc_offset () == local_off) {
					home_city = c;
					return;
				}
			}
			home_city = lookup_city ("UTC");
		}

		public static string get_config_path ()
		{
			return Path.build_filename (Environment.get_user_config_dir (), "wayplank", "world-clocks.ini");
		}

		void load_embedded_cities ()
		{
			try {
				var bytes = GLib.resources_lookup_data (
					Plank.G_RESOURCE_PATH + "/docklets/world-cities.tsv",
					GLib.ResourceLookupFlags.NONE
				);
				string data = (string) bytes.get_data ();
				foreach (unowned string raw_line in data.split ("\n")) {
					string line = raw_line.strip ();
					if (line == "")
						continue;
					string[] cols = line.split ("\t");
					if (cols.length < 9)
						continue;
					string id = cols[0];
					string name = cols[1];
					string country = cols[2];
					double lat = double.parse (cols[3]);
					double lon = double.parse (cols[4]);
					string iana = cols[5];
					string win_tz = cols[6];
					int32 off_sec = (int32) int.parse (cols[7]);
					bool feat = (cols[8] == "1");

					var city = new WorldCity (id, name, country, lat, lon, iana, win_tz, off_sec, feat, false);
					all_cities.add (city);
					city_by_id.set (id, city);
					if (iana != "" && win_tz != "" && !iana_to_win.has_key (iana))
						iana_to_win.set (iana, win_tz);
				}
			} catch (Error e) {
				warning ("WorldClockConfig: failed to load embedded world-cities.tsv: %s", e.message);
			}

			if (all_cities.size == 0) {
				register_city_internal (new WorldCity ("UTC", "UTC", "Universal Time", 51.48, 0.0, "UTC", "UTC", 0, true, false));
				register_city_internal (new WorldCity ("America/New_York", "New York", "United States", 40.71, -74.01, "America/New_York", "Eastern Standard Time", -18000, true, false));
				register_city_internal (new WorldCity ("Europe/London", "London", "United Kingdom", 51.51, -0.13, "Europe/London", "GMT Standard Time", 0, true, false));
				register_city_internal (new WorldCity ("Asia/Tokyo", "Tokyo", "Japan", 35.68, 139.65, "Asia/Tokyo", "Tokyo Standard Time", 32400, true, false));
			}
		}

		void register_city_internal (WorldCity city)
		{
			cities_mutex.lock ();
			if (!city_by_id.has_key (city.id))
				all_cities.add (city);
			city_by_id.set (city.id, city);
			cities_mutex.unlock ();
		}

		public WorldCity? find_nearest_city_safe (double lat, double lon)
		{
			WorldCity? best = null;
			double best_d2 = 1e12;
			cities_mutex.lock ();
			foreach (var c in all_cities) {
				double dlat = c.lat - lat;
				double dlon = c.lon - lon;
				double d2 = dlat * dlat + dlon * dlon;
				if (d2 < best_d2) {
					best_d2 = d2;
					best = c;
				}
			}
			cities_mutex.unlock ();
			return best;
		}

		public string map_iana_to_win_tz (string iana_id)
		{
			var mapped = iana_to_win.get (iana_id);
			if (mapped != null && mapped != "")
				return mapped;
			return "UTC";
		}

		public WorldCity? lookup_city (string id)
		{
			var c = city_by_id.get (id);
			if (c != null)
				return c;
			if (id == "America/Buenos_Aires")
				return city_by_id.get ("America/Argentina/Buenos_Aires");
			return null;
		}

		/**
		 * Resolves a Natural Earth 10m deep-zoom city into a full WorldCity by inheriting
		 * IANA/Windows timezone metadata from the nearest embedded city in the same country
		 * (or nearest overall embedded city for small territories).
		 */
		internal WorldCity resolve_hd_city (HdCity hc)
		{
			var existing = lookup_city (hc.id);
			if (existing != null)
				return existing;

			string c_down = hc.country.down ();
			WorldCity? best_same = null;
			double best_same_d2 = double.MAX;
			WorldCity? best_any = null;
			double best_any_d2 = double.MAX;

			foreach (var ref_city in all_cities) {
				if (ref_city.is_custom)
					continue;
				double dlat = hc.lat - ref_city.lat;
				double dlon = hc.lon - ref_city.lon;
				if (dlon > 180.0) dlon -= 360.0;
				if (dlon < -180.0) dlon += 360.0;
				double d2 = dlat * dlat + dlon * dlon;
				if (d2 < best_any_d2) {
					best_any_d2 = d2;
					best_any = ref_city;
				}
				if (c_down != "" && ref_city.country.down () == c_down && d2 < best_same_d2) {
					best_same_d2 = d2;
					best_same = ref_city;
				}
			}

			var donor = (best_same != null) ? best_same : best_any;
			string final_iana = (hc.iana_tz != "") ? hc.iana_tz : ((donor != null) ? donor.iana_id : "UTC");
			string final_win = (donor != null) ? donor.win_tz_id : "UTC";
			int32 final_off = (donor != null) ? donor.std_offset_sec : (int32) (Math.round (hc.lon / 15.0) * 3600.0);
			return new WorldCity (hc.id, hc.name, hc.country, hc.lat, hc.lon,
				final_iana, final_win, final_off, false, true);
		}

		public static WorldCity? find_city (string id)
		{
			return get_default ().lookup_city (id);
		}

		public static GLib.TimeZone resolve_timezone (WorldCity city)
		{
			if (tz_cache == null)
				tz_cache = new Gee.HashMap<string, GLib.TimeZone> ();
			string key = city.iana_id + "|" + city.win_tz_id;
			var cached = tz_cache.get (key);
			if (cached != null)
				return cached;

			GLib.TimeZone tz;
			try {
				tz = new GLib.TimeZone.identifier (city.iana_id);
			} catch (Error e1) {
				try {
					tz = new GLib.TimeZone.identifier (city.win_tz_id);
				} catch (Error e2) {
					tz = new GLib.TimeZone.offset (city.std_offset_sec);
				}
			}
			tz_cache.set (key, tz);
			return tz;
		}

		public WorldCity? get_effective_home_city ()
		{
			if (home_city == null)
				return null;
			if (is_selected (home_city.id))
				return home_city;
			foreach (string sid in selected_ids) {
				var c = find_city (sid);
				if (c != null && c.iana_id != "" && c.iana_id == home_city.iana_id)
					return c;
			}
			return home_city;
		}

		public bool is_effective_home_city (WorldCity city)
		{
			if (home_city == null || !is_selected (city.id))
				return false;
			var eff = get_effective_home_city ();
			return (eff != null && city == eff);
		}

		public static string format_utc_offset (DateTime dt)
		{
			string dst_tag = dt.is_daylight_savings () ? " (DST)" : "";
			int64 sec = dt.get_utc_offset () / TimeSpan.SECOND;
			if (sec == 0)
				return "UTC%s".printf (dst_tag);
			string sign = (sec >= 0) ? "+" : "-";
			int64 abs_sec = (sec >= 0) ? sec : -sec;
			int64 hrs = abs_sec / 3600;
			int64 mins = (abs_sec % 3600) / 60;
			if (mins == 0)
				return "UTC%s%lld%s".printf (sign, hrs, dst_tag);
			return "UTC%s%lld:%02lld%s".printf (sign, hrs, mins, dst_tag);
		}

		public static string format_delta_vs_local (DateTime city_dt, DateTime local_dt)
		{
			int64 diff_min = (city_dt.get_utc_offset () - local_dt.get_utc_offset ()) / TimeSpan.MINUTE;
			string day_label;
			int c_ymd = city_dt.get_year () * 10000 + city_dt.get_month () * 100 + city_dt.get_day_of_month ();
			int l_ymd = local_dt.get_year () * 10000 + local_dt.get_month () * 100 + local_dt.get_day_of_month ();
			if (c_ymd == l_ymd)
				day_label = _("Today");
			else if (c_ymd > l_ymd)
				day_label = _("Tomorrow");
			else
				day_label = _("Yesterday");

			if (diff_min == 0)
				return "%s • %s".printf (day_label, _("Local"));

			string sign = (diff_min > 0) ? "+" : "-";
			int64 abs_min = (diff_min > 0) ? diff_min : -diff_min;
			int64 h = abs_min / 60;
			int64 m = abs_min % 60;
			string off = (m == 0) ? "%s%lldh".printf (sign, h) : "%s%lldh%02lldm".printf (sign, h, m);
			return "%s • %s".printf (day_label, off);
		}

		public string format_time (DateTime dt)
		{
			if (use_24h)
				return show_seconds ? dt.format ("%H:%M:%S") : dt.format ("%H:%M");
			return show_seconds ? dt.format ("%I:%M:%S %p") : dt.format ("%I:%M %p");
		}

		public bool is_selected (string id)
		{
			return selected_ids.contains (id);
		}

		void insert_or_replace_by_iana (WorldCity city)
		{
			if (selected_ids.contains (city.id)) {
				last_added_city_id = city.id;
				return;
			}
			int replace_idx = -1;
			if (city.iana_id != "") {
				for (int i = selected_ids.size - 1; i >= 0; i--) {
					var existing = find_city (selected_ids.get (i));
					if (existing != null && existing.iana_id == city.iana_id) {
						if (replace_idx < 0)
							replace_idx = i;
						else {
							selected_ids.remove_at (replace_idx);
							replace_idx = i;
						}
					}
				}
			}
			if (replace_idx >= 0)
				selected_ids.set (replace_idx, city.id);
			else
				selected_ids.add (city.id);
			last_added_city_id = city.id;
		}

		public void toggle_city (string id)
		{
			var city = lookup_city (id);
			if (city == null)
				return;
			if (selected_ids.contains (id))
				selected_ids.remove (id);
			else
				insert_or_replace_by_iana (city);
			save ();
			changed ();
		}

		public void add_custom_city (WorldCity city)
		{
			city.is_custom = true;
			register_city_internal (city);
			insert_or_replace_by_iana (city);
			save ();
			changed ();
		}

		public void remove_city (string id)
		{
			if (selected_ids.remove (id)) {
				save ();
				changed ();
			}
		}

		void populate_default_cities ()
		{
			selected_ids.clear ();
			if (home_city != null && !selected_ids.contains (home_city.id))
				selected_ids.add (home_city.id);
			string[] defaults = { "UTC", "America/New_York", "Europe/London", "Asia/Tokyo" };
			foreach (unowned string d in defaults) {
				if (lookup_city (d) != null && !selected_ids.contains (d))
					selected_ids.add (d);
			}
		}

		public void reset_defaults ()
		{
			populate_default_cities ();
			save ();
			changed ();
		}

		public void set_use_24h_and_save (bool val)
		{
			if (use_24h == val)
				return;
			use_24h = val;
			save ();
			changed ();
		}

		public void set_show_seconds_and_save (bool val)
		{
			if (show_seconds == val)
				return;
			show_seconds = val;
			save ();
			changed ();
		}

		public void load ()
		{
			selected_ids.clear ();
			string path = get_config_path ();
			var kf = new KeyFile ();
			try {
				kf.load_from_file (path, KeyFileFlags.NONE);
				if (kf.has_key ("WorldClock", "Use24Hour"))
					use_24h = kf.get_boolean ("WorldClock", "Use24Hour");
				if (kf.has_key ("WorldClock", "ShowSeconds"))
					show_seconds = kf.get_boolean ("WorldClock", "ShowSeconds");

				if (kf.has_group ("CustomCities")) {
					string[] keys = kf.get_keys ("CustomCities");
					foreach (unowned string k in keys) {
						string raw = kf.get_string ("CustomCities", k);
						string[] p = raw.split ("|");
						if (p.length >= 8) {
							var cc = new WorldCity (
								p[0], p[1], p[2],
								double.parse (p[3]), double.parse (p[4]),
								p[5], p[6], (int32) int.parse (p[7]),
								false, true
							);
							register_city_internal (cc);
						}
					}
				}

				if (kf.has_key ("WorldClock", "Cities")) {
					string[] ids = kf.get_string_list ("WorldClock", "Cities");
					foreach (unowned string raw in ids) {
						string id = raw.strip ();
						var found = (id != "") ? lookup_city (id) : null;
						if (found != null && !selected_ids.contains (found.id))
							selected_ids.add (found.id);
					}
					return;
				}
			} catch (Error e) {
				// First run or unreadable file: load clean defaults
			}
			populate_default_cities ();
		}

		public void save ()
		{
			string path = get_config_path ();
			string? dir = Path.get_dirname (path);
			if (dir != null)
				DirUtils.create_with_parents (dir, 0700);

			var kf = new KeyFile ();
			kf.set_boolean ("WorldClock", "Use24Hour", use_24h);
			kf.set_boolean ("WorldClock", "ShowSeconds", show_seconds);
			string[] arr = new string[selected_ids.size];
			int custom_idx = 0;
			for (int i = 0; i < selected_ids.size; i++) {
				arr[i] = selected_ids[i];
				var c = city_by_id.get (selected_ids[i]);
				if (c != null && c.is_custom) {
					char lat_buf[double.DTOSTR_BUF_SIZE];
					char lon_buf[double.DTOSTR_BUF_SIZE];
					string safe_name = c.name.replace ("|", " ");
					string safe_country = c.country.replace ("|", " ");
					string val = "%s|%s|%s|%s|%s|%s|%s|%d".printf (
						c.id, safe_name, safe_country,
						c.lat.format (lat_buf, "%.4f"),
						c.lon.format (lon_buf, "%.4f"),
						c.iana_id, c.win_tz_id, c.std_offset_sec
					);
					kf.set_string ("CustomCities", "City%d".printf (custom_idx++), val);
				}
			}
			kf.set_string_list ("WorldClock", "Cities", arr);

			try {
				FileUtils.set_contents (path, kf.to_data ());
			} catch (Error e) {
				warning ("WorldClockConfig: failed to save %s: %s", path, e.message);
			}
		}
	}

	/**
	 * Pure Cairo TomTom-style Interactive World Map:
	 *  - Natural Earth 110m offline (1.0x -> 3.0x cap if offline)
	 *  - Seamless Natural Earth 50m HD + Lakes + Admin-1 Borders (> 2.0x -> 80.0x, ~100 km radius)
	 *  - Seamless Natural Earth 10m Deep Cities (~7,300 clickable towns unlocked >= 4.2x)
	 *  - Sutherland-Hodgman polygon + Liang-Barsky line viewport clipping & O(1) spatial grid
	 *  - Cursor-anchored scroll zoom + Gtk.GestureZoom pinch + 2D pan + geodesic scale bar
	 *  - Live Solar Day/Night Terminator + Home pin + double-click recenter
	 */
	internal class WorldMapArea : Gtk.DrawingArea
	{
		public signal void city_toggled (string city_id);

		const double LAT_MIN = -62.0;
		const double LAT_MAX = 84.0;
		const double LAT_SPAN_FULL = 146.0;
		const double DEFAULT_CENTER_LAT = 11.0;
		const double OFFLINE_MAX_ZOOM = 5.5;
		const double HD_MAX_ZOOM = 500.0;
		const double HD_TRIGGER_ZOOM = 2.0;
		const double DEEP_CITIES_TRIGGER_ZOOM = 4.2;
		const double LOCAL_DEM_TRIGGER_ZOOM = 9.5;
		const double TOWNS_TRIGGER_ZOOM = 16.0;
		const double LOD_ALL_CITIES_ZOOM = 1.7;

		public bool show_relief { get; set; default = true; }
		public bool show_roads { get; set; default = true; }
		public bool pin_mode { get; set; default = false; }

		WorldCity? hovered_city = null;
		HdCity? hovered_hd_src = null;
		WorldCity? hovered_hd_wc = null;
		WorldCity? pinned_highlight_city = null;

		double zoom = 1.0;
		double center_lon = 0.0;
		double center_lat = DEFAULT_CENTER_LAT;

		bool pointer_down = false;
		bool is_dragging = false;
		bool click_can_pin = false;
		double drag_start_x = 0.0;
		double drag_start_y = 0.0;
		double drag_start_lon = 0.0;
		double drag_start_lat = DEFAULT_CENTER_LAT;

		// Reusable Sutherland-Hodgman clip scratch buffers (zero per-frame heap churn)
		double[] clip_buf_a = new double[4096];
		double[] clip_buf_b = new double[4096];

		Gtk.GestureZoom pinch_gesture;
		double pinch_last_scale = 1.0;
		bool hd_signal_connected = false;
		uint town_debounce_id = 0;
		uint dem_debounce_id = 0;
		int dem_fetch_gen = 0;
		int last_alloc_w = 0;
		int last_alloc_h = 0;
		LocalDemGrid? local_dem = null;
		Gee.ArrayList<LocalDemGrid> dem_cache = new Gee.ArrayList<LocalDemGrid> ();

		// Offscreen 2x pre-panning/overzoom surface cache + rebuild-paced scroll zoom (identical to WeatherMapWindow!)
		Cairo.ImageSurface? base_cache = null;
		int cache_w = 0;
		int cache_h = 0;
		int cache_vw = 0;
		int cache_vh = 0;
		double cache_lon = 0.0;
		double cache_lat = 0.0;
		double cache_ppd = 1.0;
		double override_ppd = 0.0;
		bool cache_dirty = true;
		bool fast_interacting = false;
		uint settle_timer_id = 0;
		int64 cache_solar_min = -1;

		public void invalidate_cache ()
		{
			cache_dirty = true;
			queue_draw ();
		}

		void mark_interactive_and_settle ()
		{
			fast_interacting = true;
			if (settle_timer_id != 0) {
				Source.remove (settle_timer_id);
				settle_timer_id = 0;
			}
			settle_timer_id = Timeout.add (75, () => {
				settle_timer_id = 0;
				fast_interacting = false;
				cache_dirty = true;
				queue_draw ();
				return false;
			});
		}

		inline bool is_dark_mode ()
		{
			return SystemTheme.get_default ().is_dark;
		}

		public WorldMapArea ()
		{
			set_size_request (620, 275);
			hexpand = true;
			vexpand = true;

			recenter_home (true);

			add_events (Gdk.EventMask.POINTER_MOTION_MASK
				| Gdk.EventMask.LEAVE_NOTIFY_MASK
				| Gdk.EventMask.BUTTON_PRESS_MASK
				| Gdk.EventMask.BUTTON_RELEASE_MASK
				| Gdk.EventMask.SCROLL_MASK
				| Gdk.EventMask.SMOOTH_SCROLL_MASK
				| Gdk.EventMask.TOUCH_MASK);

			motion_notify_event.connect (on_motion);
			leave_notify_event.connect (on_leave);
			button_press_event.connect (on_button_press);
			button_release_event.connect (on_button_release);
			scroll_event.connect (on_scroll);
			draw.connect (on_draw);
			size_allocate.connect ((alloc) => {
				if (alloc.width >= 20 && alloc.height >= 20
					&& (alloc.width != last_alloc_w || alloc.height != last_alloc_h)) {
					last_alloc_w = alloc.width;
					last_alloc_h = alloc.height;
					clamp_center_lat ();
					cache_dirty = true;
					schedule_towns_fetch ();
					schedule_local_dem_fetch ();
				}
			});

			// Native GTK3 touchscreen / trackpad pinch-to-zoom
			pinch_gesture = new Gtk.GestureZoom (this);
			pinch_gesture.set_propagation_phase (Gtk.PropagationPhase.CAPTURE);
			pinch_gesture.begin.connect ((seq) => {
				pinch_last_scale = 1.0;
				pointer_down = false;
				is_dragging = false;
			});
			pinch_gesture.scale_changed.connect ((scale) => {
				if (scale <= 0.01 || pinch_last_scale <= 0.01)
					return;
				double factor = scale / pinch_last_scale;
				pinch_last_scale = scale;
				double cx, cy;
				if (!pinch_gesture.get_bounding_box_center (out cx, out cy)) {
					cx = get_allocated_width () * 0.5;
					cy = get_allocated_height () * 0.5;
				}
				zoom_at (factor, cx, cy);
			});

			WorldMapData.get_default ().hd_updated.connect (on_hd_updated);
			hd_signal_connected = true;
			WorldMapData.get_default ().ensure_physical_layers_async ();
			destroy.connect (cleanup_signals);
		}

		public void cleanup_signals ()
		{
			dem_fetch_gen++;
			if (settle_timer_id != 0) {
				Source.remove (settle_timer_id);
				settle_timer_id = 0;
			}
			if (town_debounce_id != 0) {
				Source.remove (town_debounce_id);
				town_debounce_id = 0;
			}
			if (dem_debounce_id != 0) {
				Source.remove (dem_debounce_id);
				dem_debounce_id = 0;
			}
			if (hd_signal_connected) {
				hd_signal_connected = false;
				WorldMapData.get_default ().hd_updated.disconnect (on_hd_updated);
			}
			local_dem = null;
			dem_cache.clear ();
			base_cache = null;
		}

		void schedule_local_dem_fetch ()
		{
			if (!show_relief || zoom < LOCAL_DEM_TRIGGER_ZOOM)
				return;
			if (dem_debounce_id != 0) {
				Source.remove (dem_debounce_id);
				dem_debounce_id = 0;
			}
			dem_debounce_id = Timeout.add (520, () => {
				dem_debounce_id = 0;
				if (!show_relief || zoom < LOCAL_DEM_TRIGGER_ZOOM)
					return false;
				double w = get_allocated_width ();
				double h = get_allocated_height ();
				if (w < 20 || h < 20) return false;
				double ppd = get_px_per_deg (w, h);
				double lon_span = w / ppd;
				double lat_span = h / ppd;
				double v_min_lat = (center_lat - lat_span * 0.48).clamp (-80.0, 80.0);
				double v_max_lat = (center_lat + lat_span * 0.48).clamp (-80.0, 80.0);
				double v_min_lon = (center_lon - lon_span * 0.48).clamp (-179.5, 179.5);
				double v_max_lon = (center_lon + lon_span * 0.48).clamp (-179.5, 179.5);
				if (local_dem != null && local_dem.covers_viewport (v_min_lat, v_max_lat, v_min_lon, v_max_lon))
					return false;
				foreach (var cached_d in dem_cache) {
					if (cached_d.covers_viewport (v_min_lat, v_max_lat, v_min_lon, v_max_lon)) {
						local_dem = cached_d;
						invalidate_cache ();
						return false;
					}
				}

				// Full 2x overzone padding (1.05x per side) so local 90m relief fills the entire 2x buffer!
				double min_lat = (center_lat - lat_span * 1.05).clamp (-80.0, 80.0);
				double max_lat = (center_lat + lat_span * 1.05).clamp (-80.0, 80.0);
				double min_lon = (center_lon - lon_span * 1.05).clamp (-179.5, 179.5);
				double max_lon = (center_lon + lon_span * 1.05).clamp (-179.5, 179.5);
				int my_gen = ++dem_fetch_gen;
				spawn_wc_dem_worker (this, my_gen, min_lat, max_lat, min_lon, max_lon);
				return false;
			});
		}

		private static void spawn_wc_dem_worker (WorldMapArea target, int my_gen,
			double min_lat, double max_lat, double min_lon, double max_lon)
		{
			var self_ref = GLib.WeakRef (target);
			new Thread<void> ("wayplank-wc-dem", () => {
				var eg = LocalDemGrid.fetch_sync (min_lat, max_lat, min_lon, max_lon, 0);
				Idle.add (() => {
					var self = (WorldMapArea?) self_ref.get ();
					if (self == null) return false;
					if (my_gen == self.dem_fetch_gen && eg != null) {
						self.local_dem = eg;
						self.dem_cache.add (eg);
						if (self.dem_cache.size > 6)
							self.dem_cache.remove_at (0);
						self.invalidate_cache ();
					}
					return false;
				});
			});
		}

		void schedule_towns_fetch ()
		{
			if (zoom < TOWNS_TRIGGER_ZOOM)
				return;
			if (town_debounce_id != 0) {
				Source.remove (town_debounce_id);
				town_debounce_id = 0;
			}
			town_debounce_id = Timeout.add (350, () => {
				town_debounce_id = 0;
				if (zoom < TOWNS_TRIGGER_ZOOM)
					return false;
				double w = get_allocated_width ();
				double h = get_allocated_height ();
				if (w < 20 || h < 20)
					return false;
				double ppd = get_px_per_deg (w, h);
				double lon_span = w / ppd;
				double lat_span = h / ppd;
				WorldMapData.get_default ().request_towns_for_bbox (
					center_lat - lat_span * 0.55,
					center_lon - lon_span * 0.55,
					center_lat + lat_span * 0.55,
					center_lon + lon_span * 0.55
				);
				return false;
			});
		}

		void on_hd_updated ()
		{
			invalidate_cache ();
		}

		double get_max_zoom ()
		{
			return WorldMapData.get_default ().hd_ready ? HD_MAX_ZOOM : OFFLINE_MAX_ZOOM;
		}

		inline double get_px_per_deg (double w, double h)
		{
			if (override_ppd > 0.0)
				return override_ppd;
			// Isotropic 1:1 degree scale: zero horizontal/vertical distortion at any aspect ratio or maximize
			double base_scale = double.max (w / 360.0, h / LAT_SPAN_FULL);
			return base_scale * zoom;
		}

		public void recenter_home (bool reset_zoom = false)
		{
			var hc = WorldClockConfig.get_default ().get_effective_home_city ();
			if (reset_zoom) {
				zoom = 1.0;
				center_lon = (hc != null) ? normalize_lon (hc.lon) : 0.0;
				center_lat = DEFAULT_CENTER_LAT;
			} else {
				center_lon = (hc != null) ? normalize_lon (hc.lon) : 0.0;
				center_lat = (hc != null) ? hc.lat : DEFAULT_CENTER_LAT;
			}
			clamp_center_lat ();
			fast_interacting = false;
			if (!reset_zoom) {
				schedule_towns_fetch ();
				schedule_local_dem_fetch ();
			}
			invalidate_cache ();
		}

		public void step_zoom (double factor)
		{
			double w = get_allocated_width ();
			double h = get_allocated_height ();
			if (w < 20 || h < 20)
				return;
			zoom_at (factor, w * 0.5, h * 0.5);
		}

		static inline double normalize_lon (double lon)
		{
			while (lon > 180.0) lon -= 360.0;
			while (lon <= -180.0) lon += 360.0;
			return lon;
		}

		void clamp_center_lat ()
		{
			double w = get_allocated_width ();
			double h = get_allocated_height ();
			if (w < 20 || h < 20) {
				w = 620.0;
				h = 275.0;
			}
			double ppd = get_px_per_deg (w, h);
			double half_span = (h / ppd) * 0.5;
			double min_c = LAT_MIN + half_span;
			double max_c = LAT_MAX - half_span;
			if (min_c >= max_c)
				center_lat = (LAT_MIN + LAT_MAX) * 0.5;
			else if (center_lat < min_c)
				center_lat = min_c;
			else if (center_lat > max_c)
				center_lat = max_c;
		}

		void zoom_at (double factor, double anchor_x, double anchor_y)
		{
			double w = get_allocated_width ();
			double h = get_allocated_height ();
			if (w < 20 || h < 20)
				return;

			double old_ppd = get_px_per_deg (w, h);
			double anchor_lon = normalize_lon (center_lon + (anchor_x - 0.5 * w) / old_ppd);
			double anchor_lat = center_lat - (anchor_y - 0.5 * h) / old_ppd;

			double target_zoom = zoom * factor;
			var map_data = WorldMapData.get_default ();
			if (target_zoom > HD_TRIGGER_ZOOM && (!map_data.hd_ready || !map_data.hd_extras_ready))
				map_data.ensure_hd_map_async ();
			if (target_zoom >= DEEP_CITIES_TRIGGER_ZOOM && !map_data.cities_ready)
				map_data.ensure_hd_cities_async ();

			double max_z = get_max_zoom ();
			double new_zoom = target_zoom.clamp (1.0, max_z);
			if (Math.fabs (new_zoom - zoom) < 0.001) {
				queue_draw ();
				return;
			}

			zoom = new_zoom;
			double new_ppd = get_px_per_deg (w, h);
			center_lon = normalize_lon (anchor_lon - (anchor_x - 0.5 * w) / new_ppd);
			center_lat = anchor_lat + (anchor_y - 0.5 * h) / new_ppd;
			clamp_center_lat ();
			mark_interactive_and_settle ();
			schedule_towns_fetch ();
			schedule_local_dem_fetch ();
			queue_draw ();
		}

		public void set_highlighted_city (WorldCity? city)
		{
			if (pinned_highlight_city != city) {
				pinned_highlight_city = city;
				queue_draw ();
			}
		}

		inline double raw_lon_to_x (double lon, double w, double h)
		{
			return 0.5 * w + (lon - center_lon) * get_px_per_deg (w, h);
		}

		inline double lon_to_x (double lon, double w, double h)
		{
			return 0.5 * w + normalize_lon (lon - center_lon) * get_px_per_deg (w, h);
		}

		inline double lat_to_y (double lat, double w, double h)
		{
			return 0.5 * h + (center_lat - lat) * get_px_per_deg (w, h);
		}

		bool is_city_visible_at_lod (WorldCity city, WorldClockConfig cfg)
		{
			if (cfg.is_selected (city.id) || city == cfg.home_city || city == pinned_highlight_city)
				return true;
			if (zoom >= LOD_ALL_CITIES_ZOOM)
				return true;
			return city.featured;
		}

		inline void get_hd_city_lod_thresholds (out int min_pop, out int max_rank)
		{
			if (zoom >= 15.0) {
				min_pop = 0;
				max_rank = 10;
			} else if (zoom >= 10.5) {
				min_pop = 20000;
				max_rank = 8;
			} else if (zoom >= 7.0) {
				min_pop = 75000;
				max_rank = 7;
			} else {
				min_pop = 220000;
				max_rank = 5;
			}
		}

		WorldCity? find_nearest_map_city (double x, double y, double w, double h)
		{
			var cfg = WorldClockConfig.get_default ();
			WorldCity? best = null;
			double best_d2 = 20.0 * 20.0;

			foreach (var city in cfg.all_cities) {
				if (!is_city_visible_at_lod (city, cfg))
					continue;
				double cx = lon_to_x (city.lon, w, h);
				double cy = lat_to_y (city.lat, w, h);
				if (cx < -16.0 || cx > w + 16.0 || cy < -16.0 || cy > h + 16.0)
					continue;
				double dx = x - cx;
				double dy = y - cy;
				double d2 = dx * dx + dy * dy;
				if (cfg.is_selected (city.id))
					d2 *= 0.80;
				if (d2 < best_d2) {
					best_d2 = d2;
					best = city;
				}
			}

			var map_data = WorldMapData.get_default ();
			double ppd = get_px_per_deg (w, h);
			double lat_span = h / ppd;
			double vis_min_lat = center_lat - lat_span * 0.55;
			double vis_max_lat = center_lat + lat_span * 0.55;
			HdCity? best_hd = null;

			if (zoom >= DEEP_CITIES_TRIGGER_ZOOM && map_data.hd_cities != null) {
				int min_pop, max_rank;
				get_hd_city_lod_thresholds (out min_pop, out max_rank);

				foreach (var hc in map_data.hd_cities) {
					if (hc.pop < min_pop && hc.scalerank > max_rank)
						continue;
					if (hc.lat < vis_min_lat || hc.lat > vis_max_lat)
						continue;
					double cx = lon_to_x (hc.lon, w, h);
					if (cx < -16.0 || cx > w + 16.0)
						continue;
					double cy = lat_to_y (hc.lat, w, h);
					if (cy < -16.0 || cy > h + 16.0)
						continue;
					double dx = x - cx;
					double dy = y - cy;
					double d2 = dx * dx + dy * dy;
					if (d2 < best_d2) {
						best_d2 = d2;
						best_hd = hc;
						best = null;
					}
				}
			}

			if (zoom >= TOWNS_TRIGGER_ZOOM && map_data.town_cities.size > 0) {
				foreach (var tc in map_data.town_cities) {
					if (tc.lat < vis_min_lat || tc.lat > vis_max_lat)
						continue;
					double cx = lon_to_x (tc.lon, w, h);
					if (cx < -16.0 || cx > w + 16.0)
						continue;
					double cy = lat_to_y (tc.lat, w, h);
					if (cy < -16.0 || cy > h + 16.0)
						continue;
					double dx = x - cx;
					double dy = y - cy;
					double d2 = dx * dx + dy * dy;
					if (d2 < best_d2) {
						best_d2 = d2;
						best_hd = tc;
						best = null;
					}
				}
			}

			if (best_hd != null) {
				if (hovered_hd_src != best_hd || hovered_hd_wc == null) {
					hovered_hd_src = best_hd;
					hovered_hd_wc = cfg.resolve_hd_city (best_hd);
				}
				return hovered_hd_wc;
			}

			return best;
		}

		bool on_scroll (Gdk.EventScroll e)
		{
			double factor = 1.0;
			if (e.direction == Gdk.ScrollDirection.UP) {
				factor = 1.24;
			} else if (e.direction == Gdk.ScrollDirection.DOWN) {
				factor = 1.0 / 1.24;
			} else if (e.direction == Gdk.ScrollDirection.SMOOTH) {
				double dx, dy;
				if (e.get_scroll_deltas (out dx, out dy) && Math.fabs (dy) > 0.001) {
					double cdy = dy.clamp (-1.5, 1.5);
					factor = Math.pow (1.24, -cdy);
				}
			}
			if (factor != 1.0) {
				zoom_at (factor, e.x, e.y);
				return Gdk.EVENT_STOP;
			}
			return Gdk.EVENT_PROPAGATE;
		}

		bool on_motion (Gdk.EventMotion e)
		{
			int w = get_allocated_width ();
			int h = get_allocated_height ();
			if (pointer_down && w > 20 && h > 20) {
				double dx = e.x - drag_start_x;
				double dy = e.y - drag_start_y;
				if (!is_dragging && (dx * dx + dy * dy) > 25.0) {
					is_dragging = true;
					hovered_city = null;
					var gwin = get_window ();
					if (gwin != null)
						gwin.set_cursor (new Gdk.Cursor.for_display (gwin.get_display (), Gdk.CursorType.FLEUR));
				}
				if (is_dragging) {
					double ppd = get_px_per_deg ((double) w, (double) h);
					center_lon = normalize_lon (drag_start_lon - dx / ppd);
					center_lat = drag_start_lat + dy / ppd;
					clamp_center_lat ();
					mark_interactive_and_settle ();
					schedule_towns_fetch ();
					schedule_local_dem_fetch ();
					queue_draw ();
					return Gdk.EVENT_STOP;
				}
			}

			var nearest = find_nearest_map_city (e.x, e.y, w, h);
			if (nearest != hovered_city || pin_mode) {
				bool changed = (nearest != hovered_city);
				hovered_city = nearest;
				var gwin = get_window ();
				if (gwin != null) {
					if (pin_mode) {
						var ctype = (hovered_city != null) ? Gdk.CursorType.HAND2 : Gdk.CursorType.CROSSHAIR;
						gwin.set_cursor (new Gdk.Cursor.for_display (gwin.get_display (), ctype));
					} else {
						gwin.set_cursor (null);
					}
				}
				if (changed)
					queue_draw ();
			}
			return Gdk.EVENT_PROPAGATE;
		}

		bool on_leave (Gdk.EventCrossing e)
		{
			if (!is_dragging && hovered_city != null) {
				hovered_city = null;
				var gwin = get_window ();
				if (gwin != null)
					gwin.set_cursor (null);
				queue_draw ();
			}
			return Gdk.EVENT_PROPAGATE;
		}

		bool on_button_press (Gdk.EventButton e)
		{
			if (e.button != 1)
				return Gdk.EVENT_PROPAGATE;
			if (e.type == Gdk.EventType.2BUTTON_PRESS) {
				pointer_down = false;
				is_dragging = false;
				recenter_home ();
				return Gdk.EVENT_STOP;
			}
			pointer_down = true;
			is_dragging = false;
			var top = get_toplevel () as Gtk.Window;
			bool win_active = (top != null && (top.is_active || top.has_toplevel_focus));
			click_can_pin = (pin_mode && win_active);
			drag_start_x = e.x;
			drag_start_y = e.y;
			drag_start_lon = center_lon;
			drag_start_lat = center_lat;
			return Gdk.EVENT_STOP;
		}

		bool on_button_release (Gdk.EventButton e)
		{
			if (e.button != 1)
				return Gdk.EVENT_PROPAGATE;
			bool was_down = pointer_down;
			bool was_dragging = is_dragging;
			bool allow_pin = click_can_pin;
			pointer_down = false;
			is_dragging = false;
			click_can_pin = false;
			var gwin = get_window ();
			if (gwin != null)
				gwin.set_cursor (null);

			if (was_down && allow_pin && !was_dragging && pin_mode) {
				pin_mode = false;
				int w = get_allocated_width ();
				int h = get_allocated_height ();
				var city = find_nearest_map_city (e.x, e.y, w, h);
				if (city != null) {
					var cfg = WorldClockConfig.get_default ();
					if (city.is_custom && cfg.lookup_city (city.id) == null)
						cfg.add_custom_city (city);
					else
						city_toggled (city.id);
					queue_draw ();
				}
			}
			return Gdk.EVENT_STOP;
		}

		void draw_rounded_rect (Cairo.Context cr, double x, double y, double w, double h, double r)
		{
			cr.new_sub_path ();
			cr.arc (x + w - r, y + r, r, -Math.PI / 2.0, 0);
			cr.arc (x + w - r, y + h - r, r, 0, Math.PI / 2.0);
			cr.arc (x + r, y + h - r, r, Math.PI / 2.0, Math.PI);
			cr.arc (x + r, y + r, r, Math.PI, 3.0 * Math.PI / 2.0);
			cr.close_path ();
		}

		static inline void ensure_clip_cap (ref double[] buf, int needed)
		{
			if (needed > buf.length) {
				int next = buf.length * 2;
				if (next < needed)
					next = needed + 1024;
				buf.resize (next);
			}
		}

		static inline bool sh_inside (double x, double y, int edge, double lim)
		{
			switch (edge) {
			case 0: return x >= lim; // Left
			case 1: return x <= lim; // Right
			case 2: return y >= lim; // Top
			default: return y <= lim; // Bottom
			}
		}

		static inline void sh_intersect (double sx, double sy, double ex, double ey,
			int edge, double lim, out double ix, out double iy)
		{
			if (edge == 0 || edge == 1) {
				double dx = ex - sx;
				double t = (Math.fabs (dx) > 1e-9) ? ((lim - sx) / dx) : 0.0;
				ix = lim;
				iy = sy + t * (ey - sy);
			} else {
				double dy = ey - sy;
				double t = (Math.fabs (dy) > 1e-9) ? ((lim - sy) / dy) : 0.0;
				ix = sx + t * (ex - sx);
				iy = lim;
			}
		}

		static int sh_clip_edge (double[] src, int src_pts, ref double[] dst, int edge, double lim)
		{
			if (src_pts < 3)
				return 0;
			int out_pts = 0;
			int prev = src_pts - 1;
			double sx = src[prev * 2];
			double sy = src[prev * 2 + 1];
			bool s_in = sh_inside (sx, sy, edge, lim);

			for (int i = 0; i < src_pts; i++) {
				double ex = src[i * 2];
				double ey = src[i * 2 + 1];
				bool e_in = sh_inside (ex, ey, edge, lim);

				if (e_in) {
					if (!s_in) {
						double ix, iy;
						sh_intersect (sx, sy, ex, ey, edge, lim, out ix, out iy);
						ensure_clip_cap (ref dst, (out_pts + 1) * 2);
						dst[out_pts * 2] = ix;
						dst[out_pts * 2 + 1] = iy;
						out_pts++;
					}
					ensure_clip_cap (ref dst, (out_pts + 1) * 2);
					dst[out_pts * 2] = ex;
					dst[out_pts * 2 + 1] = ey;
					out_pts++;
				} else if (s_in) {
					double ix, iy;
					sh_intersect (sx, sy, ex, ey, edge, lim, out ix, out iy);
					ensure_clip_cap (ref dst, (out_pts + 1) * 2);
					dst[out_pts * 2] = ix;
					dst[out_pts * 2 + 1] = iy;
					out_pts++;
				}
				sx = ex;
				sy = ey;
				s_in = e_in;
			}
			return out_pts;
		}

		void emit_clipped_polygon (Cairo.Context cr, MapPoly poly, double shift, double w, double h,
			double xmin, double ymin, double xmax, double ymax)
		{
			double sx0 = raw_lon_to_x (poly.min_lon + shift, w, h);
			double sx1 = raw_lon_to_x (poly.max_lon + shift, w, h);
			double sy0 = lat_to_y (poly.max_lat, w, h);
			double sy1 = lat_to_y (poly.min_lat, w, h);

			// O(1) screen-space reject + sub-pixel speck culling
			if (sx1 < xmin || sx0 > xmax || sy1 < ymin || sy0 > ymax)
				return;
			if ((sx1 - sx0) < 0.7 && (sy1 - sy0) < 0.7)
				return;

			unowned double[] pts = poly.coords;
			int vcount = pts.length / 2;
			if (vcount < 3)
				return;

			// Fast path: polygon lies 100% inside viewport -> emit directly with 1.0px decimation
			if (sx0 >= xmin && sx1 <= xmax && sy0 >= ymin && sy1 <= ymax) {
				double fx = raw_lon_to_x (pts[0] + shift, w, h);
				double fy = lat_to_y (pts[1], w, h);
				cr.move_to (fx, fy);
				double lx = fx;
				double ly = fy;
				for (int i = 2; i + 1 < pts.length; i += 2) {
					double px = raw_lon_to_x (pts[i] + shift, w, h);
					double py = lat_to_y (pts[i + 1], w, h);
					if (Math.fabs (px - lx) + Math.fabs (py - ly) < 1.0)
						continue;
					cr.line_to (px, py);
					lx = px;
					ly = py;
				}
				cr.close_path ();
				return;
			}

			// Partially overlapping viewport -> project with screen-space decimation, then 4-edge Sutherland-Hodgman
			ensure_clip_cap (ref clip_buf_a, vcount * 2);
			int n = 0;
			double lx = 1e12;
			double ly = 1e12;
			for (int i = 0; i + 1 < pts.length; i += 2) {
				double px = raw_lon_to_x (pts[i] + shift, w, h);
				double py = lat_to_y (pts[i + 1], w, h);
				if (n > 0 && Math.fabs (px - lx) + Math.fabs (py - ly) < 0.9)
					continue;
				clip_buf_a[n * 2] = px;
				clip_buf_a[n * 2 + 1] = py;
				n++;
				lx = px;
				ly = py;
			}
			if (n < 3)
				return;

			n = sh_clip_edge (clip_buf_a, n, ref clip_buf_b, 0, xmin);
			if (n < 3) return;
			n = sh_clip_edge (clip_buf_b, n, ref clip_buf_a, 1, xmax);
			if (n < 3) return;
			n = sh_clip_edge (clip_buf_a, n, ref clip_buf_b, 2, ymin);
			if (n < 3) return;
			n = sh_clip_edge (clip_buf_b, n, ref clip_buf_a, 3, ymax);
			if (n < 3) return;

			cr.move_to (clip_buf_a[0], clip_buf_a[1]);
			for (int i = 1; i < n; i++) {
				cr.line_to (clip_buf_a[i * 2], clip_buf_a[i * 2 + 1]);
			}
			cr.close_path ();
		}

		static inline bool lb_test (double p, double q, ref double t0, ref double t1)
		{
			if (p == 0.0)
				return q >= 0.0;
			double r = q / p;
			if (p < 0.0) {
				if (r > t1) return false;
				if (r > t0) t0 = r;
			} else {
				if (r < t0) return false;
				if (r < t1) t1 = r;
			}
			return true;
		}

		void emit_clipped_polyline (Cairo.Context cr, MapPoly line, double shift, double w, double h,
			double xmin, double ymin, double xmax, double ymax)
		{
			double sx0 = raw_lon_to_x (line.min_lon + shift, w, h);
			double sx1 = raw_lon_to_x (line.max_lon + shift, w, h);
			double sy0 = lat_to_y (line.max_lat, w, h);
			double sy1 = lat_to_y (line.min_lat, w, h);
			if (sx1 < xmin || sx0 > xmax || sy1 < ymin || sy0 > ymax)
				return;

			unowned double[] pts = line.coords;
			if (pts.length < 4)
				return;

			double ax = raw_lon_to_x (pts[0] + shift, w, h);
			double ay = lat_to_y (pts[1], w, h);
			double pen_x = 1e12;
			double pen_y = 1e12;
			bool pen_down = false;

			for (int i = 2; i + 1 < pts.length; i += 2) {
				double bx = raw_lon_to_x (pts[i] + shift, w, h);
				double by = lat_to_y (pts[i + 1], w, h);

				// Trivial reject
				if ((ax < xmin && bx < xmin) || (ax > xmax && bx > xmax)
					|| (ay < ymin && by < ymin) || (ay > ymax && by > ymax)) {
					pen_down = false;
					ax = bx;
					ay = by;
					continue;
				}

				double dx = bx - ax;
				double dy = by - ay;
				if (Math.fabs (dx) + Math.fabs (dy) < 0.8) {
					continue;
				}

				double t0 = 0.0;
				double t1 = 1.0;
				if (lb_test (-dx, ax - xmin, ref t0, ref t1)
					&& lb_test (dx, xmax - ax, ref t0, ref t1)
					&& lb_test (-dy, ay - ymin, ref t0, ref t1)
					&& lb_test (dy, ymax - ay, ref t0, ref t1)) {
					double cx0 = ax + t0 * dx;
					double cy0 = ay + t0 * dy;
					double cx1 = ax + t1 * dx;
					double cy1 = ay + t1 * dy;
					if (!pen_down || Math.fabs (cx0 - pen_x) + Math.fabs (cy0 - pen_y) > 0.5)
						cr.move_to (cx0, cy0);
					cr.line_to (cx1, cy1);
					pen_x = cx1;
					pen_y = cy1;
					pen_down = (t1 >= 0.9999);
				} else {
					pen_down = false;
				}
				ax = bx;
				ay = by;
			}
		}

		void paint_geo_surface (Cairo.Context cr, Cairo.ImageSurface surf,
			double min_lon, double max_lon, double min_lat, double max_lat, double w, double h)
		{
			double ry0 = lat_to_y (max_lat, w, h);
			double ry1 = lat_to_y (min_lat, w, h);
			double rh = ry1 - ry0;
			if (rh <= 2.0 || ry1 < -4.0 || ry0 > h + 4.0)
				return;
			double[] shifts = { -360.0, 0.0, 360.0 };
			foreach (double s in shifts) {
				double rx0 = raw_lon_to_x (min_lon + s, w, h);
				double rx1 = raw_lon_to_x (max_lon + s, w, h);
				double rw = rx1 - rx0;
				if (rw <= 2.0 || rx1 < -4.0 || rx0 > w + 4.0)
					continue;
				cr.save ();
				cr.translate (rx0, ry0);
				cr.scale (rw / (double) surf.get_width (), rh / (double) surf.get_height ());
				var pat = new Cairo.Pattern.for_surface (surf);
				pat.set_filter (Cairo.Filter.BILINEAR);
				pat.set_extend (Cairo.Extend.PAD);
				cr.set_source (pat);
				cr.rectangle (0, 0, surf.get_width (), surf.get_height ());
				cr.fill ();
				cr.restore ();
			}
		}

		bool on_draw (Cairo.Context cr)
		{
			int iw = get_allocated_width ();
			int ih = get_allocated_height ();
			if (iw < 20 || ih < 20)
				return false;
			render_frame (cr, iw, ih);
			return false;
		}

		/**
		 * Rebuilds the 2x pre-panning/pre-zooming overzone offscreen surface (up to 3840x2160)
		 * containing ALL static & solar base layers: ocean, 15° timezone grid, vector coastlines,
		 * Global SRTM + Local 90m DEM 3D hillshade, glaciers, rivers, lakes, admin borders,
		 * motorways/highways (A/E/SS + shields), and real-time solar Day/Night terminator.
		 */
		void rebuild_base_cache (int vw, int vh, DateTime now_utc)
		{
			int cw = int.min (vw * 2, 3840);
			int ch = int.min (vh * 2, 2160);
			if (cw < vw) cw = vw;
			if (ch < vh) ch = vh;

			if (base_cache == null || cache_w != cw || cache_h != ch) {
				base_cache = new Cairo.ImageSurface (Cairo.Format.ARGB32, cw, ch);
				cache_w = cw;
				cache_h = ch;
			}
			cache_vw = vw;
			cache_vh = vh;

			var cr = new Cairo.Context (base_cache);
			double dw = (double) cw;
			double dh = (double) ch;
			double vx0 = (dw - (double) vw) * 0.5;
			double vy0 = (dh - (double) vh) * 0.5;
			double vx1 = vx0 + (double) vw;
			double vy1 = vy0 + (double) vh;

			override_ppd = 0.0;
			double ppd = get_px_per_deg ((double) vw, (double) vh);
			// Aspect-ratio clamp: mathematically guarantees zero empty top/bottom bars at ANY window ratio!
			double half_lat = ((double) vh / ppd) * 0.5;
			double min_c = LAT_MIN + half_lat;
			double max_c = LAT_MAX - half_lat;
			if (min_c >= max_c) center_lat = (LAT_MIN + LAT_MAX) * 0.5;
			else center_lat = center_lat.clamp (min_c, max_c);
			override_ppd = ppd;

			bool dark = is_dark_mode ();
			var map_data = WorldMapData.get_default ();
			var dem_atlas = GlobalDemAtlas.get_default ();

			double lon_span = dw / ppd;
			double lat_span = dh / ppd;
			double vis_min_lon = center_lon - lon_span * 0.52;
			double vis_max_lon = center_lon + lon_span * 0.52;
			double vis_min_lat = center_lat - lat_span * 0.52;
			double vis_max_lat = center_lat + lat_span * 0.52;

			// 1. Ocean gradient
			var ocean = new Cairo.Pattern.linear (0, 0, 0, dh);
			if (dark) {
				ocean.add_color_stop_rgb (0.0, 0.08, 0.14, 0.24);
				ocean.add_color_stop_rgb (0.5, 0.06, 0.11, 0.20);
				ocean.add_color_stop_rgb (1.0, 0.05, 0.09, 0.17);
			} else {
				ocean.add_color_stop_rgb (0.0, 0.78, 0.89, 0.98);
				ocean.add_color_stop_rgb (0.5, 0.72, 0.85, 0.96);
				ocean.add_color_stop_rgb (1.0, 0.68, 0.82, 0.94);
			}
			cr.set_source (ocean);
			cr.paint ();

			// 2. Subtle 15-degree timezone meridian grid + equator (always visible across 2x overzone)
			cr.set_line_width (0.7);
			double[] tz_shifts = { -360.0, 0.0, 360.0 };
			for (int lon = -165; lon <= 180; lon += 15) {
				foreach (double s in tz_shifts) {
					double gx = raw_lon_to_x ((double) lon + s, dw, dh);
					if (gx < -2.0 || gx > dw + 2.0)
						continue;
					if (lon == 0)
						cr.set_source_rgba (dark ? 1.0 : 0.1, dark ? 1.0 : 0.2, dark ? 1.0 : 0.4, 0.22);
					else
						cr.set_source_rgba (dark ? 1.0 : 0.1, dark ? 1.0 : 0.2, dark ? 1.0 : 0.4, 0.08);
					cr.move_to (gx, 0);
					cr.line_to (gx, dh);
					cr.stroke ();
				}
			}
			double eq_y = lat_to_y (0.0, dw, dh);
			if (eq_y >= -2.0 && eq_y <= dh + 2.0) {
				cr.set_source_rgba (dark ? 1.0 : 0.1, dark ? 1.0 : 0.2, dark ? 1.0 : 0.4, 0.18);
				cr.move_to (0, eq_y);
				cr.line_to (dw, eq_y);
				cr.stroke ();
			}

			// 3. Natural Earth vector countries & coastlines (seamless 110m -> 50m HD + 4-edge viewport clipping)
			bool using_hd = (map_data.hd_ready && map_data.polys_50m != null && zoom >= HD_TRIGGER_ZOOM);
			Gee.ArrayList<MapPoly> active_polys = using_hd ? map_data.polys_50m : map_data.polys_110m;
			double[] shifts = { -360.0, 0.0, 360.0 };
			double clip_xmin = -4.0;
			double clip_ymin = -4.0;
			double clip_xmax = dw + 4.0;
			double clip_ymax = dh + 4.0;

			cr.new_path ();
			foreach (var poly in active_polys) {
				if (poly.max_lat < vis_min_lat || poly.min_lat > vis_max_lat)
					continue;
				foreach (double s in shifts) {
					if (poly.max_lon + s < vis_min_lon || poly.min_lon + s > vis_max_lon)
						continue;
					emit_clipped_polygon (cr, poly, s, dw, dh, clip_xmin, clip_ymin, clip_xmax, clip_ymax);
				}
			}

			var land_path = cr.copy_path ();

			if (dark)
				cr.set_source_rgb (0.16, 0.29, 0.21);
			else
				cr.set_source_rgb (0.60, 0.79, 0.56);
			cr.fill_preserve ();

			// 3a. Shared Global 1080x540 NASA SRTM 3D Physical Relief + Zoom-Adaptive 90m Copernicus Local DEM
			if (show_relief && dem_atlas.loaded) {
				var dem_surf = dark ? dem_atlas.relief_dark : dem_atlas.relief_light;
				if (dem_surf != null) {
					cr.save ();
					cr.clip ();
					paint_geo_surface (cr, dem_surf, -180.0, 180.0, -90.0, 90.0, dw, dh);
					if (zoom >= LOCAL_DEM_TRIGGER_ZOOM && local_dem != null) {
						var l_surf = dark ? local_dem.relief_dark : local_dem.relief_light;
						if (l_surf != null) {
							paint_geo_surface (cr, l_surf, local_dem.min_lon, local_dem.max_lon,
								local_dem.min_lat, local_dem.max_lat, dw, dh);
						}
					}
					cr.restore ();
				}
			}

			cr.new_path ();
			cr.append_path (land_path);
			cr.set_line_width (using_hd ? 0.85 : 0.75);
			if (dark)
				cr.set_source_rgba (0.44, 0.68, 0.62, 0.60);
			else
				cr.set_source_rgba (0.20, 0.40, 0.32, 0.60);
			cr.stroke ();

			// 3b. Glaciers, Rivers (50m HD or 110m offline), Lakes (50m HD or 110m offline)
			if (show_relief && map_data.glaciers_50m != null) {
				cr.new_path ();
				foreach (var gp in map_data.glaciers_50m) {
					if (gp.max_lat < vis_min_lat || gp.min_lat > vis_max_lat) continue;
					foreach (double s in shifts) {
						if (gp.max_lon + s < vis_min_lon || gp.min_lon + s > vis_max_lon) continue;
						emit_clipped_polygon (cr, gp, s, dw, dh, clip_xmin, clip_ymin, clip_xmax, clip_ymax);
					}
				}
				if (dark) cr.set_source_rgba (0.86, 0.93, 0.99, 0.65);
				else cr.set_source_rgba (0.97, 0.99, 1.0, 0.84);
				cr.fill ();
			}

			Gee.ArrayList<MapPoly>? active_rivers = (map_data.rivers_50m != null) ? map_data.rivers_50m : map_data.rivers_110m;
			if (show_relief && active_rivers != null && active_rivers.size > 0 && zoom >= 1.5) {
				cr.new_path ();
				foreach (var rv in active_rivers) {
					if (rv.max_lat < vis_min_lat || rv.min_lat > vis_max_lat) continue;
					foreach (double s in shifts) {
						if (rv.max_lon + s < vis_min_lon || rv.min_lon + s > vis_max_lon) continue;
						emit_clipped_polyline (cr, rv, s, dw, dh, clip_xmin, clip_ymin, clip_xmax, clip_ymax);
					}
				}
				cr.set_line_width (0.75);
				if (dark) cr.set_source_rgba (0.26, 0.58, 0.88, 0.60);
				else cr.set_source_rgba (0.18, 0.50, 0.82, 0.66);
				cr.stroke ();
			}

			Gee.ArrayList<MapPoly>? active_lakes = (using_hd && map_data.lakes_50m != null) ? map_data.lakes_50m : map_data.lakes_110m;
			if (active_lakes != null && active_lakes.size > 0) {
				cr.new_path ();
				foreach (var lake in active_lakes) {
					if (lake.max_lat < vis_min_lat || lake.min_lat > vis_max_lat)
						continue;
					foreach (double s in shifts) {
						if (lake.max_lon + s < vis_min_lon || lake.min_lon + s > vis_max_lon)
							continue;
						emit_clipped_polygon (cr, lake, s, dw, dh, clip_xmin, clip_ymin, clip_xmax, clip_ymax);
					}
				}
				if (dark)
					cr.set_source_rgb (0.06, 0.12, 0.21);
				else
					cr.set_source_rgb (0.56, 0.76, 0.92);
				cr.fill ();
			}

			// 3c. Natural Earth 50m Admin-1 Regional/State Borders (Liang-Barsky clipped >= 2.2x)
			if (using_hd && zoom >= 2.2 && map_data.admin1_50m != null) {
				cr.new_path ();
				foreach (var border in map_data.admin1_50m) {
					if (border.max_lat < vis_min_lat || border.min_lat > vis_max_lat)
						continue;
					foreach (double s in shifts) {
						if (border.max_lon + s < vis_min_lon || border.min_lon + s > vis_max_lon)
							continue;
						emit_clipped_polyline (cr, border, s, dw, dh, clip_xmin, clip_ymin, clip_xmax, clip_ymax);
					}
				}
				cr.set_line_width (0.55);
				cr.set_dash ({ 2.5, 2.5 }, 0.0);
				if (dark)
					cr.set_source_rgba (0.85, 0.90, 0.92, 0.24);
				else
					cr.set_source_rgba (0.20, 0.28, 0.26, 0.24);
				cr.stroke ();
				cr.set_dash ({}, 0.0);
			}

			// 3d. Shared Zoom-Adaptive Motorways & State Highways (A/E/I/SS + route shields across 2x overzone!)
			var cache_rects = new Gee.ArrayList<Gdk.Rectangle?> ();
			if (show_roads)
				map_data.draw_roads (cr, dw, dh, vx0, vy0, vx1, vy1, center_lon, center_lat, ppd, zoom, dark, cache_rects);

			// 4. Real-time Solar Day/Night Terminator overlay (360-deg zoom-aware across full 2x overzone)
			int doy = now_utc.get_day_of_year ();
			double utc_hours = now_utc.get_hour () + now_utc.get_minute () / 60.0 + now_utc.get_second () / 3600.0;
			double decl_rad = (-23.44 * Math.PI / 180.0) * Math.cos (2.0 * Math.PI * (doy + 10.0) / 365.24);
			double decl_deg = decl_rad * 180.0 / Math.PI;
			double sun_lon_deg = normalize_lon ((12.0 - utc_hours) * 15.0);

			double tan_decl = Math.tan (decl_rad);
			cr.new_path ();
			if (Math.fabs (tan_decl) >= 0.004) {
				bool north_summer = (tan_decl > 0.0);
				cr.move_to (0, north_summer ? dh : 0);
				for (int step = 0; step <= 140; step++) {
					double frac = (double) step / 140.0;
					double lon = center_lon - lon_span * 0.5 + lon_span * frac;
					double ha = (lon - sun_lon_deg) * Math.PI / 180.0;
					double t_lat = Math.atan (-Math.cos (ha) / tan_decl) * 180.0 / Math.PI;
					double tx = frac * dw;
					double ty = lat_to_y (t_lat, dw, dh);
					if (ty < -2.0) ty = -2.0;
					if (ty > dh + 2.0) ty = dh + 2.0;
					cr.line_to (tx, ty);
				}
				cr.line_to (dw, north_summer ? dh : 0);
				cr.close_path ();
				cr.set_source_rgba (0.02, 0.04, 0.12, dark ? 0.44 : 0.25);
				cr.fill ();
			}

			// Glowing subsolar Sun indicator
			double sun_x = lon_to_x (sun_lon_deg, dw, dh);
			double sun_y = lat_to_y (decl_deg, dw, dh);
			if (sun_x >= -15.0 && sun_x <= dw + 15.0 && sun_y >= -15.0 && sun_y <= dh + 15.0) {
				var sun_glow = new Cairo.Pattern.radial (sun_x, sun_y, 1.5, sun_x, sun_y, 11.0);
				sun_glow.add_color_stop_rgba (0.0, 1.0, 0.90, 0.35, 0.85);
				sun_glow.add_color_stop_rgba (1.0, 1.0, 0.78, 0.15, 0.0);
				cr.set_source (sun_glow);
				cr.arc (sun_x, sun_y, 11.0, 0, 2.0 * Math.PI);
				cr.fill ();
				cr.set_source_rgba (1.0, 0.95, 0.65, 0.95);
				cr.arc (sun_x, sun_y, 3.0, 0, 2.0 * Math.PI);
				cr.fill ();
			}

			override_ppd = 0.0;
			cache_lon = center_lon;
			cache_lat = center_lat;
			cache_ppd = ppd;
			cache_solar_min = now_utc.to_unix () / 60;
			cache_dirty = false;
		}

		void render_frame (Cairo.Context cr, int iw, int ih)
		{
			double w = (double) iw;
			double h = (double) ih;
			bool dark = is_dark_mode ();
			var cfg = WorldClockConfig.get_default ();
			var map_data = WorldMapData.get_default ();
			var now_utc = new DateTime.now_utc ();
			var now_local = new DateTime.now_local ();

			double ppd = get_px_per_deg (w, h);
			double half_lat = (h / ppd) * 0.5;
			double min_c = LAT_MIN + half_lat;
			double max_c = LAT_MAX - half_lat;
			if (min_c >= max_c) center_lat = (LAT_MIN + LAT_MAX) * 0.5;
			else center_lat = center_lat.clamp (min_c, max_c);
			double lat_span = h / ppd;
			double vis_min_lat = center_lat - lat_span * 0.52;
			double vis_max_lat = center_lat + lat_span * 0.52;

			// Refresh 2x overzone cache when solar minute ticks or before panning/zooming hits the clipping boundary
			int64 cur_solar_min = now_utc.to_unix () / 60;
			if (cur_solar_min != cache_solar_min)
				cache_dirty = true;

			bool out_of_overzone = false;
			if (base_cache != null && fast_interacting && cache_ppd > 0.0) {
				double sc = ppd / cache_ppd;
				double dl = normalize_lon (cache_lon - center_lon);
				double da = center_lat - cache_lat;
				double tx0 = 0.5 * w + dl * ppd - 0.5 * (double) cache_w * sc;
				double ty0 = 0.5 * h + da * ppd - 0.5 * (double) cache_h * sc;
				if (sc > 1.48 || sc < 0.66
					|| tx0 > -8.0 || tx0 + (double) cache_w * sc < w + 8.0
					|| ty0 > -8.0 || ty0 + (double) cache_h * sc < h + 8.0) {
					out_of_overzone = true;
				}
			}

			if (base_cache == null || cache_vw != iw || cache_vh != ih || out_of_overzone || (cache_dirty && !fast_interacting))
				rebuild_base_cache (iw, ih, now_utc);

			cr.save ();
			draw_rounded_rect (cr, 0.5, 0.5, w - 1.0, h - 1.0, 10.0);
			cr.clip ();

			// Fast 0.2ms blit of 2x overzone cache (zero blank edges while panning/zooming!)
			if (base_cache != null) {
				double scale = (cache_ppd > 0.0) ? (ppd / cache_ppd) : 1.0;
				double dlon = normalize_lon (cache_lon - center_lon);
				double dlat = center_lat - cache_lat;
				if (Math.fabs (scale - 1.0) < 0.0005 && Math.fabs (dlon) < 1e-6 && Math.fabs (dlat) < 1e-6) {
					double ox = 0.5 * w - 0.5 * (double) cache_w;
					double oy = 0.5 * h - 0.5 * (double) cache_h;
					cr.set_source_surface (base_cache, ox, oy);
					cr.paint ();
				} else {
					if (dark) cr.set_source_rgb (0.06, 0.11, 0.20);
					else cr.set_source_rgb (0.72, 0.85, 0.96);
					cr.paint ();

					double tx = 0.5 * w + dlon * ppd - 0.5 * (double) cache_w * scale;
					double ty = 0.5 * h + dlat * ppd - 0.5 * (double) cache_h * scale;
					cr.save ();
					cr.translate (tx, ty);
					cr.scale (scale, scale);
					cr.set_source_surface (base_cache, 0, 0);
					cr.get_source ().set_filter (Cairo.Filter.BILINEAR);
					cr.paint ();
					cr.restore ();
				}
			}

			// Interactive hovered/highlighted timezone vertical band (0.1ms live overlay)
			var focus_city = (hovered_city != null) ? hovered_city : pinned_highlight_city;
			if (focus_city != null) {
				double bx = lon_to_x (focus_city.lon, w, h);
				double band_w = 15.0 * ppd;
				cr.set_source_rgba (0.98, 0.72, 0.18, dark ? 0.11 : 0.14);
				cr.rectangle (bx - band_w / 2.0, 0, band_w, h);
				cr.fill ();
			}

			bool using_hd = (map_data.hd_ready && map_data.polys_50m != null && zoom >= HD_TRIGGER_ZOOM);
			int doy = now_utc.get_day_of_year ();
			double decl_rad = (-23.44 * Math.PI / 180.0) * Math.cos (2.0 * Math.PI * (doy + 10.0) / 365.24);
			var label_rects = new Gee.ArrayList<Gdk.Rectangle?> ();

			// 6. LOD Progressive City Pins with O(1) spatial grid decluttering
			cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.NORMAL);
			cr.set_font_size (8.8);

			int grid_cols = ((int) w / 10) + 2;
			int grid_rows = ((int) h / 10) + 2;
			var dot_grid = new bool[grid_cols * grid_rows];
			bool lod_unlocked = (zoom >= LOD_ALL_CITIES_ZOOM);

			foreach (var city in cfg.all_cities) {
				if (cfg.is_selected (city.id))
					continue;
				if (!lod_unlocked && !city.featured)
					continue;
				double px = lon_to_x (city.lon, w, h);
				double py = lat_to_y (city.lat, w, h);
				if (px < -8.0 || px > w + 8.0 || py < -8.0 || py > h + 8.0)
					continue;

				int gx = ((int) px / 10).clamp (0, grid_cols - 1);
				int gy = ((int) py / 10).clamp (0, grid_rows - 1);
				int cell = gy * grid_cols + gx;

				bool is_h = (city == hovered_city);
				if (!is_h && !city.featured && dot_grid[cell])
					continue;
				dot_grid[cell] = true;

				double dot_r = is_h ? 4.4 : (city.featured ? 2.3 : 1.9);
				double alpha = is_h ? 0.96 : (city.featured ? 0.55 : 0.45);
				cr.set_source_rgba (dark ? 0.84 : 0.12, dark ? 0.92 : 0.22, dark ? 1.0 : 0.36, alpha);
				cr.arc (px, py, dot_r, 0, 2.0 * Math.PI);
				cr.fill ();

				// At high zoom (>= 2.6x), show subtle city labels for unlocked non-overlapping cities
				if (zoom >= 2.6 && !is_h) {
					Cairo.TextExtents ext;
					cr.text_extents (city.name, out ext);
					double lx = px + 4.5;
					double ly = py + 2.8;
					if (lx > 4.0 && lx + ext.width + 4.0 < w && ly - ext.height > 4.0 && ly < h - 24.0) {
						Gdk.Rectangle r = { (int) lx - 2, (int) (ly - ext.height) - 2, (int) ext.width + 6, (int) ext.height + 5 };
						bool overlap = false;
						foreach (var prev in label_rects) {
							if (prev != null && r.intersect (prev, null)) {
								overlap = true;
								break;
							}
						}
						if (!overlap) {
							label_rects.add (r);
							cr.set_source_rgba (dark ? 0.90 : 0.12, dark ? 0.94 : 0.16, dark ? 0.98 : 0.22, 0.78);
							cr.move_to (lx, ly);
							cr.show_text (city.name);
						}
					}
				}
			}

			// 6b. Tier 3 Deep-Zoom Natural Earth 10m Towns (~7,300 clickable cities unlocked >= 4.2x)
			if (zoom >= DEEP_CITIES_TRIGGER_ZOOM && map_data.hd_cities != null) {
				int min_pop, max_rank;
				get_hd_city_lod_thresholds (out min_pop, out max_rank);
				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.NORMAL);
				cr.set_font_size (8.4);

				foreach (var hc in map_data.hd_cities) {
					if (hc.pop < min_pop && hc.scalerank > max_rank)
						continue;
					if (hc.lat < vis_min_lat || hc.lat > vis_max_lat)
						continue;
					if (cfg.is_selected (hc.id))
						continue;
					double px = lon_to_x (hc.lon, w, h);
					if (px < -8.0 || px > w + 8.0)
						continue;
					double py = lat_to_y (hc.lat, w, h);
					if (py < -8.0 || py > h + 8.0)
						continue;

					int gx = ((int) px / 10).clamp (0, grid_cols - 1);
					int gy = ((int) py / 10).clamp (0, grid_rows - 1);
					int cell = gy * grid_cols + gx;

					bool is_h = (hovered_city != null && hovered_city.id == hc.id);
					if (!is_h && dot_grid[cell])
						continue;
					dot_grid[cell] = true;

					double dot_r = is_h ? 4.2 : 1.7;
					double alpha = is_h ? 0.96 : 0.42;
					cr.set_source_rgba (dark ? 0.76 : 0.14, dark ? 0.88 : 0.28, dark ? 1.0 : 0.42, alpha);
					cr.arc (px, py, dot_r, 0, 2.0 * Math.PI);
					cr.fill ();

					if (!is_h) {
						Cairo.TextExtents ext;
						cr.text_extents (hc.name, out ext);
						double lx = px + 4.2;
						double ly = py + 2.6;
						if (lx > 4.0 && lx + ext.width + 4.0 < w && ly - ext.height > 4.0 && ly < h - 24.0) {
							Gdk.Rectangle r = { (int) lx - 2, (int) (ly - ext.height) - 2, (int) ext.width + 6, (int) ext.height + 5 };
							bool overlap = false;
							foreach (var prev in label_rects) {
								if (prev != null && r.intersect (prev, null)) {
									overlap = true;
									break;
								}
							}
							if (!overlap) {
								label_rects.add (r);
								cr.set_source_rgba (dark ? 0.84 : 0.14, dark ? 0.90 : 0.20, dark ? 0.96 : 0.26, 0.72);
								cr.move_to (lx, ly);
								cr.show_text (hc.name);
							}
						}
					}
				}
			}

			// 6c. Tier 4 Live Comuni & Villages (GeoNames 140k+ loaded by viewport bbox >= 16.0x)
			if (zoom >= TOWNS_TRIGGER_ZOOM && map_data.town_cities.size > 0) {
				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.NORMAL);
				cr.set_font_size (8.2);

				foreach (var tc in map_data.town_cities) {
					if (tc.lat < vis_min_lat || tc.lat > vis_max_lat)
						continue;
					if (cfg.is_selected (tc.id))
						continue;
					double px = lon_to_x (tc.lon, w, h);
					if (px < -8.0 || px > w + 8.0)
						continue;
					double py = lat_to_y (tc.lat, w, h);
					if (py < -8.0 || py > h + 8.0)
						continue;

					int gx = ((int) px / 10).clamp (0, grid_cols - 1);
					int gy = ((int) py / 10).clamp (0, grid_rows - 1);
					int cell = gy * grid_cols + gx;

					bool is_h = (hovered_city != null && hovered_city.id == tc.id);
					if (!is_h && dot_grid[cell])
						continue;
					dot_grid[cell] = true;

					double dot_r = is_h ? 4.2 : 1.6;
					double alpha = is_h ? 0.96 : 0.48;
					cr.set_source_rgba (dark ? 0.68 : 0.12, dark ? 0.92 : 0.34, dark ? 0.96 : 0.44, alpha);
					cr.arc (px, py, dot_r, 0, 2.0 * Math.PI);
					cr.fill ();

					if (!is_h) {
						Cairo.TextExtents ext;
						cr.text_extents (tc.name, out ext);
						double lx = px + 4.0;
						double ly = py + 2.5;
						if (lx > 4.0 && lx + ext.width + 4.0 < w && ly - ext.height > 4.0 && ly < h - 24.0) {
							Gdk.Rectangle r = { (int) lx - 2, (int) (ly - ext.height) - 2, (int) ext.width + 6, (int) ext.height + 5 };
							bool overlap = false;
							foreach (var prev in label_rects) {
								if (prev != null && r.intersect (prev, null)) {
									overlap = true;
									break;
								}
							}
							if (!overlap) {
								label_rects.add (r);
								cr.set_source_rgba (dark ? 0.80 : 0.14, dark ? 0.90 : 0.24, dark ? 0.94 : 0.30, 0.72);
								cr.move_to (lx, ly);
								cr.show_text (tc.name);
							}
						}
					}
				}
			}

			// Highlighted search candidate pin
			if (pinned_highlight_city != null && !cfg.is_selected (pinned_highlight_city.id)) {
				double px = lon_to_x (pinned_highlight_city.lon, w, h);
				double py = lat_to_y (pinned_highlight_city.lat, w, h);
				if (px >= -12.0 && px <= w + 12.0 && py >= -12.0 && py <= h + 12.0) {
					cr.set_source_rgba (0.28, 0.64, 1.0, 0.38);
					cr.arc (px, py, 9.0, 0, 2.0 * Math.PI);
					cr.fill ();
					cr.set_source_rgb (0.24, 0.58, 0.98);
					cr.arc (px, py, 4.4, 0, 2.0 * Math.PI);
					cr.fill_preserve ();
					cr.set_source_rgb (1.0, 1.0, 1.0);
					cr.set_line_width (1.2);
					cr.stroke ();
				}
			}

			// Selected pins (emerald for effective local home city, gold for others) + bold labels on top
			cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
			cr.set_font_size (9.5);

			foreach (string sid in cfg.selected_ids) {
				var city = WorldClockConfig.find_city (sid);
				if (city == null)
					continue;
				double px = lon_to_x (city.lon, w, h);
				double py = lat_to_y (city.lat, w, h);
				if (px < -14.0 || px > w + 14.0 || py < -14.0 || py > h + 14.0)
					continue;
				bool is_focus = (city == hovered_city || city == pinned_highlight_city);
				bool is_home = cfg.is_effective_home_city (city);

				if (is_home)
					cr.set_source_rgba (0.16, 0.88, 0.65, is_focus ? 0.48 : 0.30);
				else
					cr.set_source_rgba (1.0, 0.75, 0.15, is_focus ? 0.45 : 0.25);
				cr.arc (px, py, is_focus ? 9.5 : 6.8, 0, 2.0 * Math.PI);
				cr.fill ();

				if (is_home)
					cr.set_source_rgb (0.12, 0.82, 0.58);
				else
					cr.set_source_rgb (1.0, 0.72, 0.12);
				cr.arc (px, py, is_focus ? 4.8 : 3.9, 0, 2.0 * Math.PI);
				cr.fill_preserve ();
				cr.set_source_rgb (1.0, 1.0, 1.0);
				cr.set_line_width (1.2);
				cr.stroke ();

				if (city != hovered_city) {
					Cairo.TextExtents ext;
					cr.text_extents (city.name, out ext);
					double lx = px + 6.0;
					double ly = py + 3.0;
					if (lx + ext.width + 6.0 > w)
						lx = px - ext.width - 7.0;
					Gdk.Rectangle r = { (int) lx - 2, (int) (ly - ext.height) - 2, (int) ext.width + 4, (int) ext.height + 4 };
					bool overlap = false;
					foreach (var prev in label_rects) {
						if (prev != null && r.intersect (prev, null)) {
							overlap = true;
							break;
						}
					}
					if (!overlap) {
						label_rects.add (r);
						cr.set_source_rgba (0.0, 0.0, 0.0, dark ? 0.68 : 0.52);
						draw_rounded_rect (cr, lx - 3.0, ly - ext.height - 2.0, ext.width + 6.0, ext.height + 5.0, 3.0);
						cr.fill ();
						cr.set_source_rgb (1.0, 1.0, 1.0);
						cr.move_to (lx, ly);
						cr.show_text (city.name);
					}
				}
			}

			// 7. Interactive hover callout pill (auto-clamped)
			if (hovered_city != null) {
				var callout_city = hovered_city;
				var tz = WorldClockConfig.resolve_timezone (callout_city);
				var city_dt = now_utc.to_timezone (tz);
				bool sel = cfg.is_selected (callout_city.id);
				string status_mark = sel ? "✓ " : "+ ";
				string lat_dir = (callout_city.lat >= 0.0) ? "N" : "S";
				string lon_dir = (callout_city.lon >= 0.0) ? "E" : "W";
				string line1 = "%s%s (%s) • %.2f°%s %.2f°%s".printf (
					status_mark, callout_city.name, callout_city.country,
					Math.fabs (callout_city.lat), lat_dir,
					Math.fabs (callout_city.lon), lon_dir
				);
				string line2 = "%s • %s • %s".printf (
					cfg.format_time (city_dt),
					WorldClockConfig.format_utc_offset (city_dt),
					WorldClockConfig.format_delta_vs_local (city_dt, now_local)
				);

				// Offline NOAA solar sunrise / sunset calculation (zero network calls)
				double lat_rad = callout_city.lat * Math.PI / 180.0;
				double cos_ha = (Math.sin (-0.833 * Math.PI / 180.0) - Math.sin (lat_rad) * Math.sin (decl_rad))
					/ (Math.cos (lat_rad) * Math.cos (decl_rad) + 1e-9);
				if (cos_ha > -1.0 && cos_ha < 1.0) {
					double ha_hrs = (Math.acos (cos_ha) * 180.0 / Math.PI) / 15.0;
					double tz_hrs = (double) city_dt.get_utc_offset () / (double) TimeSpan.HOUR;
					double solar_noon = 12.0 + tz_hrs - (callout_city.lon / 15.0);
					double sr_h = solar_noon - ha_hrs;
					double ss_h = solar_noon + ha_hrs;
					while (sr_h < 0.0) sr_h += 24.0;
					while (sr_h >= 24.0) sr_h -= 24.0;
					while (ss_h < 0.0) ss_h += 24.0;
					while (ss_h >= 24.0) ss_h -= 24.0;
					int sr_hh = (int) Math.floor (sr_h);
					int sr_mm = (int) Math.round ((sr_h - sr_hh) * 60.0);
					if (sr_mm >= 60) { sr_mm = 0; sr_hh = (sr_hh + 1) % 24; }
					int ss_hh = (int) Math.floor (ss_h);
					int ss_mm = (int) Math.round ((ss_h - ss_hh) * 60.0);
					if (ss_mm >= 60) { ss_mm = 0; ss_hh = (ss_hh + 1) % 24; }
					line2 += " • ☀ %02d:%02d  ☾ %02d:%02d".printf (sr_hh, sr_mm, ss_hh, ss_mm);
				}

				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
				cr.set_font_size (11.0);
				Cairo.TextExtents ext1;
				cr.text_extents (line1, out ext1);
				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.NORMAL);
				cr.set_font_size (10.0);
				Cairo.TextExtents ext2;
				cr.text_extents (line2, out ext2);

				double pad_x = 10.0;
				double pad_y = 6.0;
				double box_w = double.max (ext1.width, ext2.width) + pad_x * 2.0;
				double box_h = 36.0;

				double px = lon_to_x (callout_city.lon, w, h);
				double py = lat_to_y (callout_city.lat, w, h);
				double bx = px - box_w / 2.0;
				double by = py - box_h - 12.0;
				if (by < 6.0)
					by = py + 12.0;
				if (bx < 6.0)
					bx = 6.0;
				if (bx + box_w > w - 6.0)
					bx = w - box_w - 6.0;

				draw_rounded_rect (cr, bx, by, box_w, box_h, 7.0);
				if (dark)
					cr.set_source_rgba (0.10, 0.12, 0.16, 0.94);
				else
					cr.set_source_rgba (0.98, 0.99, 1.0, 0.96);
				cr.fill_preserve ();
				cr.set_line_width (1.1);
				cr.set_source_rgba (sel ? 0.98 : 0.28, sel ? 0.72 : 0.56, sel ? 0.16 : 0.96, 0.90);
				cr.stroke ();

				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
				cr.set_font_size (11.0);
				cr.set_source_rgb (dark ? 0.96 : 0.10, dark ? 0.97 : 0.12, dark ? 0.99 : 0.16);
				cr.move_to (bx + pad_x, by + pad_y + 10.0);
				cr.show_text (line1);

				cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.NORMAL);
				cr.set_font_size (10.0);
				cr.set_source_rgb (dark ? 0.72 : 0.34, dark ? 0.78 : 0.40, dark ? 0.86 : 0.48);
				cr.move_to (bx + pad_x, by + pad_y + 24.0);
				cr.show_text (line2);
			}

			// 8. Bottom-left Dynamic Geodesic Scale Bar (latitude-corrected km down to 1 km)
			double cos_lat = Math.cos (center_lat * Math.PI / 180.0).clamp (0.15, 1.0);
			double km_per_px = (111.32 * cos_lat) / ppd;
			int[] scale_steps = { 5000, 2000, 1000, 500, 200, 100, 50, 25, 10, 5, 2, 1 };
			int chosen_km = 500;
			double bar_px = 70.0;
			foreach (int step in scale_steps) {
				double px_len = (double) step / km_per_px;
				if (px_len >= 38.0 && px_len <= 115.0) {
					chosen_km = step;
					bar_px = px_len;
					break;
				}
			}
			string scale_lbl = "%d km".printf (chosen_km);
			cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
			cr.set_font_size (9.0);
			Cairo.TextExtents sext;
			cr.text_extents (scale_lbl, out sext);
			double sw = double.max (bar_px, sext.width) + 16.0;
			double sh = 18.0;
			double sx = 8.0;
			double sy = h - sh - 7.0;
			draw_rounded_rect (cr, sx, sy, sw, sh, 9.0);
			cr.set_source_rgba (0.05, 0.08, 0.14, dark ? 0.72 : 0.58);
			cr.fill ();
			double bx0 = sx + (sw - bar_px) * 0.5;
			double by_line = sy + sh - 4.0;
			cr.set_source_rgba (0.94, 0.97, 1.0, 0.88);
			cr.set_line_width (1.2);
			cr.move_to (bx0, by_line - 3.0);
			cr.line_to (bx0, by_line);
			cr.line_to (bx0 + bar_px, by_line);
			cr.line_to (bx0 + bar_px, by_line - 3.0);
			cr.stroke ();
			cr.move_to (sx + (sw - sext.width) * 0.5, sy + 10.5);
			cr.show_text (scale_lbl);

			// 9. Compact bottom-right Zoom & Map Resolution HUD pill
			string hud;
			if (map_data.hd_loading)
				hud = "%.1fx • %s".printf (zoom, _("Loading HD..."));
			else if ((map_data.cities_loading && zoom >= DEEP_CITIES_TRIGGER_ZOOM)
				|| (map_data.towns_loading && zoom >= TOWNS_TRIGGER_ZOOM))
				hud = "%.1fx • %s".printf (zoom, _("Loading Cities..."));
			else if (using_hd && zoom >= TOWNS_TRIGGER_ZOOM && map_data.town_cities.size > 0)
				hud = "%.1fx • HD+".printf (zoom);
			else if (using_hd && zoom >= DEEP_CITIES_TRIGGER_ZOOM && map_data.cities_ready)
				hud = "%.1fx • HD+".printf (zoom);
			else if (using_hd)
				hud = "%.1fx • HD".printf (zoom);
			else if (map_data.hd_offline && zoom >= OFFLINE_MAX_ZOOM - 0.05)
				hud = "%.1fx • %s".printf (zoom, _("Offline"));
			else if (lod_unlocked)
				hud = "%.1fx • 491".printf (zoom);
			else
				hud = "%.1fx".printf (zoom);

			cr.select_font_face ("Sans", Cairo.FontSlant.NORMAL, Cairo.FontWeight.BOLD);
			cr.set_font_size (9.5);
			Cairo.TextExtents hext;
			cr.text_extents (hud, out hext);
			double hw = hext.width + 14.0;
			double hh = 18.0;
			double hx = w - hw - 8.0;
			double hy = h - hh - 7.0;
			draw_rounded_rect (cr, hx, hy, hw, hh, 9.0);
			cr.set_source_rgba (0.05, 0.08, 0.14, dark ? 0.72 : 0.58);
			cr.fill ();
			cr.set_source_rgba (0.94, 0.97, 1.0, 0.92);
			cr.move_to (hx + 7.0, hy + 12.5);
			cr.show_text (hud);

			cr.restore ();

			draw_rounded_rect (cr, 0.5, 0.5, w - 1.0, h - 1.0, 10.0);
			cr.set_line_width (1.0);
			cr.set_source_rgba (dark ? 1.0 : 0.0, dark ? 1.0 : 0.0, dark ? 1.0 : 0.0, dark ? 0.16 : 0.18);
			cr.stroke ();
		}
	}

	/**
	 * Compact live Cairo analog clock face (bright face during daytime 06:00-18:59,
	 * deep indigo face during nighttime 19:00-05:59).
	 */
	internal class MiniAnalogClock : Gtk.DrawingArea
	{
		int hour = 0;
		int minute = 0;
		int second = 0;
		bool show_sec = false;

		public MiniAnalogClock ()
		{
			set_size_request (34, 34);
			halign = Gtk.Align.CENTER;
			valign = Gtk.Align.CENTER;
			draw.connect (on_draw);
		}

		public void set_time (int h, int m, int s, bool show_seconds)
		{
			hour = h;
			minute = m;
			second = s;
			show_sec = show_seconds;
			queue_draw ();
		}

		bool on_draw (Cairo.Context cr)
		{
			double w = get_allocated_width ();
			double h = get_allocated_height ();
			double cx = w / 2.0;
			double cy = h / 2.0;
			double r = double.min (w, h) / 2.0 - 1.5;
			bool is_day = (hour >= 6 && hour < 19);

			cr.arc (cx, cy, r, 0, 2.0 * Math.PI);
			if (is_day)
				cr.set_source_rgb (0.97, 0.98, 0.99);
			else
				cr.set_source_rgb (0.14, 0.18, 0.28);
			cr.fill_preserve ();

			cr.set_line_width (1.2);
			if (is_day)
				cr.set_source_rgba (0.25, 0.30, 0.38, 0.45);
			else
				cr.set_source_rgba (0.65, 0.76, 0.95, 0.45);
			cr.stroke ();

			cr.set_line_width (1.1);
			for (int i = 0; i < 4; i++) {
				double ang = i * Math.PI / 2.0;
				cr.move_to (cx + Math.cos (ang) * (r - 3.5), cy + Math.sin (ang) * (r - 3.5));
				cr.line_to (cx + Math.cos (ang) * (r - 1.5), cy + Math.sin (ang) * (r - 1.5));
			}
			cr.stroke ();

			double h_ang = (((hour % 12) + minute / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0;
			cr.set_line_cap (Cairo.LineCap.ROUND);
			cr.set_line_width (2.0);
			if (is_day)
				cr.set_source_rgb (0.12, 0.14, 0.18);
			else
				cr.set_source_rgb (0.94, 0.96, 1.0);
			cr.move_to (cx, cy);
			cr.line_to (cx + Math.cos (h_ang) * (r * 0.50), cy + Math.sin (h_ang) * (r * 0.50));
			cr.stroke ();

			double m_ang = ((minute + second / 60.0) / 60.0) * 2.0 * Math.PI - Math.PI / 2.0;
			cr.set_line_width (1.5);
			cr.move_to (cx, cy);
			cr.line_to (cx + Math.cos (m_ang) * (r * 0.72), cy + Math.sin (m_ang) * (r * 0.72));
			cr.stroke ();

			if (show_sec) {
				double s_ang = (second / 60.0) * 2.0 * Math.PI - Math.PI / 2.0;
				cr.set_line_width (0.9);
				cr.set_source_rgb (0.95, 0.48, 0.14);
				cr.move_to (cx, cy);
				cr.line_to (cx + Math.cos (s_ang) * (r * 0.78), cy + Math.sin (s_ang) * (r * 0.78));
				cr.stroke ();
			}

			cr.set_source_rgb (0.95, 0.55, 0.14);
			cr.arc (cx, cy, 1.6, 0, 2.0 * Math.PI);
			cr.fill ();
			return false;
		}
	}

	/**
	 * Independent WayPlank World Clock & Interactive Natural Earth Solar World Map window.
	 * Uses the exact same TOPLEVEL/DIALOG contract as CalendarWindow (zero HAL/Mutter bridge edits).
	 */
	public class WorldClockWindow : Gtk.Window
	{
		public static WorldClockWindow? active_instance = null;

		WorldMapArea map_area;
		Gtk.Label local_banner_label;
		Gtk.SearchEntry search_entry;
		Gtk.Button btn_search_online;
		Gtk.ToggleButton btn_pin_city;
		Gtk.ListBox search_results_box;
		Gtk.ScrolledWindow search_scroll;
		Gtk.ScrolledWindow list_scroll;
		Gtk.Box clocks_box;
		Gtk.ToggleButton btn_24h;
		Gtk.ToggleButton btn_sec;
		uint tick_timer_id = 0;
		uint online_debounce_id = 0;
		uint scroll_idle_id = 0;
		int online_search_gen = 0;
		bool updating_toggles = false;
		bool torn_down = false;

		Gee.ArrayList<WorldCity> online_results = new Gee.ArrayList<WorldCity> ();
		bool online_searching = false;

		class ClockRowWidgets : GLib.Object
		{
			public string city_id;
			public Gtk.Widget row_widget;
			public MiniAnalogClock analog;
			public Gtk.Label time_label;
			public Gtk.Label meta_label;
		}

		Gee.ArrayList<ClockRowWidgets> active_rows = new Gee.ArrayList<ClockRowWidgets> ();

		public static bool is_open ()
		{
			return (active_instance != null && active_instance.get_visible ());
		}

		static void raise_active_instance ()
		{
			if (active_instance == null)
				return;
			active_instance.deiconify ();
			active_instance.set_keep_above (true);
			active_instance.present ();
			var gdk_win = active_instance.get_window ();
			if (gdk_win != null) {
				gdk_win.raise ();
				gdk_win.focus (Gdk.CURRENT_TIME);
			}
			active_instance.grab_focus ();
		}

		public static void toggle_world_clock ()
		{
			if (active_instance != null) {
				if (active_instance.is_active || active_instance.has_toplevel_focus) {
					active_instance.destroy ();
					active_instance = null;
					return;
				}
				raise_active_instance ();
				return;
			}
			WorldMapData.get_default ().reset_offline_flag ();
			var win = new WorldClockWindow ();
			active_instance = win;
			win.show_all ();
			win.search_scroll.hide ();
			win.present ();
		}

		public static void show_world_clock ()
		{
			if (active_instance != null) {
				raise_active_instance ();
				return;
			}
			toggle_world_clock ();
		}

		public WorldClockWindow ()
		{
			Object (type: Gtk.WindowType.TOPLEVEL);
		}

		construct
		{
			title = _("World Clock");
			set_role ("help");
			set_default_size (680, 595);
			window_position = Gtk.WindowPosition.MOUSE;
			skip_taskbar_hint = true;
			skip_pager_hint = true;
			set_keep_above (true);
			type_hint = Gdk.WindowTypeHint.NORMAL;
			decorated = true;

			var cfg = WorldClockConfig.get_default ();

			var root = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
			root.margin = 12;

			// Top bar: Local time reference + Zoom -/+ + Home + 24h / Seconds / Reset controls
			var top_bar = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6);
			local_banner_label = new Gtk.Label ("");
			local_banner_label.halign = Gtk.Align.START;
			local_banner_label.hexpand = true;
			local_banner_label.use_markup = true;
			top_bar.pack_start (local_banner_label, true, true, 0);

			var btn_relief = new Gtk.ToggleButton.with_label (_("Relief"));
			btn_relief.tooltip_text = _("Physical Elevation & 3D Hillshade");
			btn_relief.active = true;
			btn_relief.toggled.connect (() => {
				map_area.show_relief = btn_relief.active;
				map_area.invalidate_cache ();
			});
			top_bar.pack_start (btn_relief, false, false, 0);

			var btn_roads = new Gtk.ToggleButton.with_label ("A/SS");
			btn_roads.tooltip_text = _("Highways & Major Roads");
			btn_roads.active = true;
			btn_roads.toggled.connect (() => {
				map_area.show_roads = btn_roads.active;
				map_area.invalidate_cache ();
			});
			top_bar.pack_start (btn_roads, false, false, 0);

			var btn_zout = new Gtk.Button.with_label ("−");
			btn_zout.tooltip_text = _("Zoom Out");
			btn_zout.clicked.connect (() => { map_area.step_zoom (1.0 / 1.6); });
			top_bar.pack_start (btn_zout, false, false, 0);

			var btn_zin = new Gtk.Button.with_label ("+");
			btn_zin.tooltip_text = _("Zoom In");
			btn_zin.clicked.connect (() => { map_area.step_zoom (1.6); });
			top_bar.pack_start (btn_zin, false, false, 0);

			var btn_home = new Gtk.Button.with_label ("⌂");
			btn_home.tooltip_text = _("Center on Home");
			btn_home.clicked.connect (() => { map_area.recenter_home (); });
			top_bar.pack_start (btn_home, false, false, 0);

			btn_24h = new Gtk.ToggleButton.with_label (_("24h"));
			btn_24h.tooltip_text = _("24-Hour Format");
			btn_24h.active = cfg.use_24h;
			btn_24h.toggled.connect (() => {
				if (!updating_toggles)
					cfg.set_use_24h_and_save (btn_24h.active);
			});
			top_bar.pack_start (btn_24h, false, false, 0);

			btn_sec = new Gtk.ToggleButton.with_label (_("Sec"));
			btn_sec.tooltip_text = _("Show Seconds");
			btn_sec.active = cfg.show_seconds;
			btn_sec.toggled.connect (() => {
				if (!updating_toggles)
					cfg.set_show_seconds_and_save (btn_sec.active);
			});
			top_bar.pack_start (btn_sec, false, false, 0);

			var btn_reset = new Gtk.Button.with_label (_("Reset"));
			btn_reset.tooltip_text = _("Reset Defaults");
			btn_reset.clicked.connect (() => {
				cfg.reset_defaults ();
				map_area.recenter_home (true);
			});
			top_bar.pack_start (btn_reset, false, false, 0);
			root.pack_start (top_bar, false, false, 0);

			// Interactive Cairo TomTom-style Natural Earth World Map (expands proportionally on maximize!)
			map_area = new WorldMapArea ();
			map_area.notify["pin-mode"].connect (() => {
				if (btn_pin_city != null && btn_pin_city.active != map_area.pin_mode)
					btn_pin_city.active = map_area.pin_mode;
			});
			map_area.city_toggled.connect ((city_id) => {
				cfg.toggle_city (city_id);
			});
			root.pack_start (map_area, true, true, 0);

			var hint = new Gtk.Label (_("Drag to pan • Scroll/Pinch to zoom • Click 📍 Pin on Map or search below:"));
			hint.halign = Gtk.Align.START;
			hint.get_style_context ().add_class ("dim-label");
			root.pack_start (hint, false, false, 0);

			// Search entry + Search Online + one-shot Pin on Map button
			var search_row = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 6);
			search_entry = new Gtk.SearchEntry ();
			search_entry.placeholder_text = _("Search city, country, or timezone (e.g. Tokyo, UTC+9, New York)...");
			search_entry.search_changed.connect (on_search_changed);
			search_entry.activate.connect (() => {
				string q = search_entry.text.strip ();
				if (q.length >= 2)
					trigger_online_search (q);
			});
			search_row.pack_start (search_entry, true, true, 0);

			btn_search_online = new Gtk.Button.with_label (_("Search Online"));
			btn_search_online.tooltip_text = _("Search any city or town worldwide online");
			btn_search_online.clicked.connect (() => {
				string q = search_entry.text.strip ();
				if (q.length >= 2)
					trigger_online_search (q);
			});
			search_row.pack_start (btn_search_online, false, false, 0);

			btn_pin_city = new Gtk.ToggleButton.with_label (_("📍 Pin on Map"));
			btn_pin_city.tooltip_text = _("Click a city on the map to pin or unpin it");
			btn_pin_city.active = false;
			btn_pin_city.toggled.connect (() => {
				if (map_area != null) {
					map_area.pin_mode = btn_pin_city.active;
					var gw = map_area.get_window ();
					if (gw != null && !btn_pin_city.active)
						gw.set_cursor (null);
				}
			});
			search_row.pack_start (btn_pin_city, false, false, 0);
			root.pack_start (search_row, false, false, 0);

			search_results_box = new Gtk.ListBox ();
			search_results_box.selection_mode = Gtk.SelectionMode.NONE;
			search_scroll = new Gtk.ScrolledWindow (null, null);
			search_scroll.set_policy (Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC);
			search_scroll.set_min_content_height (120);
			search_scroll.set_max_content_height (155);
			search_scroll.add (search_results_box);
			search_scroll.no_show_all = true;
			root.pack_start (search_scroll, false, false, 0);

			// Scrollable active clocks list (compact height so map dominates when window is maximized)
			list_scroll = new Gtk.ScrolledWindow (null, null);
			list_scroll.set_policy (Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC);
			list_scroll.set_min_content_height (185);
			list_scroll.vexpand = false;
			clocks_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 6);
			list_scroll.add (clocks_box);
			root.pack_start (list_scroll, false, true, 0);

			add (root);

			rebuild_clock_rows ();
			update_times ();

			cfg.changed.connect (on_config_changed);
			SystemTheme.get_default ().theme_changed.connect (on_theme_changed);

			tick_timer_id = Timeout.add_seconds (1, on_tick);

			key_press_event.connect ((w, e) => {
				if (e.keyval == Gdk.Key.Escape) {
					if (map_area != null && map_area.pin_mode) {
						map_area.pin_mode = false;
						if (btn_pin_city != null)
							btn_pin_city.active = false;
						var gw = map_area.get_window ();
						if (gw != null)
							gw.set_cursor (null);
						return Gdk.EVENT_STOP;
					}
					if (search_entry.text != "") {
						search_entry.text = "";
						return Gdk.EVENT_STOP;
					}
					destroy ();
					return Gdk.EVENT_STOP;
				}
				return Gdk.EVENT_PROPAGATE;
			});

			notify["is-active"].connect (() => { AbstractMain.sync_hide_all_docks (); });
			window_state_event.connect ((e) => { AbstractMain.sync_hide_all_docks (); return Gdk.EVENT_PROPAGATE; });
			configure_event.connect ((e) => { AbstractMain.sync_hide_all_docks (); return Gdk.EVENT_PROPAGATE; });
			show.connect (() => { AbstractMain.sync_hide_all_docks (); });
			destroy.connect (on_teardown);
			hide.connect (on_teardown);
		}

		void on_teardown ()
		{
			online_search_gen++;
			if (online_debounce_id != 0) {
				Source.remove (online_debounce_id);
				online_debounce_id = 0;
			}
			if (tick_timer_id != 0) {
				Source.remove (tick_timer_id);
				tick_timer_id = 0;
			}
			if (scroll_idle_id != 0) {
				Source.remove (scroll_idle_id);
				scroll_idle_id = 0;
			}
			map_area.cleanup_signals ();
			if (!torn_down) {
				torn_down = true;
				WorldClockConfig.get_default ().changed.disconnect (on_config_changed);
				SystemTheme.get_default ().theme_changed.disconnect (on_theme_changed);
			}
			if (active_instance == this)
				active_instance = null;
			WorldMapData.schedule_idle_reclaim ();
			AbstractMain.sync_hide_all_docks ();
			AbstractMain.check_collapse_all_docks (this);
		}

		void on_theme_changed (bool is_dark)
		{
			map_area.invalidate_cache ();
			foreach (var row in active_rows)
				row.analog.queue_draw ();
		}

		void on_config_changed ()
		{
			var cfg = WorldClockConfig.get_default ();
			updating_toggles = true;
			btn_24h.active = cfg.use_24h;
			btn_sec.active = cfg.show_seconds;
			updating_toggles = false;

			rebuild_clock_rows ();
			update_times ();
			string added_id = cfg.consume_last_added_city_id ();
			if (added_id != "" && !torn_down) {
				if (scroll_idle_id != 0) {
					Source.remove (scroll_idle_id);
					scroll_idle_id = 0;
				}
				string target_cid = added_id;
				scroll_idle_id = Idle.add (() => {
					scroll_idle_id = 0;
					if (torn_down || list_scroll == null || clocks_box == null)
						return Source.REMOVE;
					foreach (var rw in active_rows) {
						if (rw.city_id == target_cid && rw.row_widget != null) {
							int rx, ry;
							if (rw.row_widget.translate_coordinates (clocks_box, 0, 0, out rx, out ry)) {
								var vadj = list_scroll.get_vadjustment ();
								if (vadj != null) {
									double row_h = (double) rw.row_widget.get_allocated_height ();
									double top = (double) ry;
									double bottom = top + row_h;
									if (top < vadj.value)
										vadj.value = top;
									else if (bottom > vadj.value + vadj.page_size)
										vadj.value = double.max (0.0, bottom - vadj.page_size);
								}
							}
							break;
						}
					}
					return Source.REMOVE;
				});
			}
			if (search_entry.text.strip () != "")
				render_search_results (search_entry.text.strip ().down ());
			map_area.queue_draw ();
		}

		bool on_tick ()
		{
			if (!get_visible ()) {
				tick_timer_id = 0;
				return false;
			}
			update_times ();
			map_area.queue_draw ();
			return true;
		}

		void copy_city_time (string city_id)
		{
			var city = WorldClockConfig.find_city (city_id);
			if (city == null)
				return;
			var cfg = WorldClockConfig.get_default ();
			var dt = new DateTime.now_utc ().to_timezone (WorldClockConfig.resolve_timezone (city));
			string text = "%s: %s %s (%s)".printf (
				city.name,
				dt.format ("%Y-%m-%d"),
				cfg.format_time (dt),
				WorldClockConfig.format_utc_offset (dt)
			);
			var cb = Gtk.Clipboard.get (Gdk.SELECTION_CLIPBOARD);
			cb.set_text (text, -1);
		}

		void rebuild_clock_rows ()
		{
			foreach (var child in clocks_box.get_children ())
				clocks_box.remove (child);
			active_rows.clear ();

			var cfg = WorldClockConfig.get_default ();
			if (cfg.selected_ids.size == 0) {
				var empty = new Gtk.Label (_("No world clocks selected. Click any city on the map above to add one."));
				empty.margin = 16;
				empty.get_style_context ().add_class ("dim-label");
				clocks_box.pack_start (empty, false, false, 0);
				clocks_box.show_all ();
				return;
			}

			foreach (string cid in cfg.selected_ids) {
				var city = WorldClockConfig.find_city (cid);
				if (city == null)
					continue;

				var event_box = new Gtk.EventBox ();
				event_box.add_events (Gdk.EventMask.ENTER_NOTIFY_MASK | Gdk.EventMask.LEAVE_NOTIFY_MASK);
				WorldCity hover_city = city;
				event_box.enter_notify_event.connect (() => {
					map_area.set_highlighted_city (hover_city);
					return Gdk.EVENT_PROPAGATE;
				});
				event_box.leave_notify_event.connect (() => {
					map_area.set_highlighted_city (null);
					return Gdk.EVENT_PROPAGATE;
				});

				var frame = new Gtk.Frame (null);
				var row = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 10);
				row.margin_top = 6;
				row.margin_bottom = 6;
				row.margin_start = 10;
				row.margin_end = 8;

				var analog = new MiniAnalogClock ();
				row.pack_start (analog, false, false, 0);

				var left_col = new Gtk.Box (Gtk.Orientation.VERTICAL, 2);
				string home_tag = cfg.is_effective_home_city (city) ? "🏠 " : "";
				var name_lbl = new Gtk.Label ("<b>%s%s</b>  <small>%s</small>".printf (
					home_tag,
					Markup.escape_text (city.name),
					Markup.escape_text (city.country)
				));
				name_lbl.use_markup = true;
				name_lbl.halign = Gtk.Align.START;
				left_col.pack_start (name_lbl, false, false, 0);

				var meta_lbl = new Gtk.Label ("");
				meta_lbl.halign = Gtk.Align.START;
				meta_lbl.get_style_context ().add_class ("dim-label");
				left_col.pack_start (meta_lbl, false, false, 0);
				row.pack_start (left_col, true, true, 0);

				var time_lbl = new Gtk.Label ("");
				time_lbl.use_markup = true;
				time_lbl.halign = Gtk.Align.END;
				row.pack_start (time_lbl, false, false, 4);

				var btn_copy = new Gtk.Button.from_icon_name ("edit-copy", Gtk.IconSize.BUTTON);
				btn_copy.relief = Gtk.ReliefStyle.NONE;
				btn_copy.tooltip_text = _("Copy Time");
				string copy_cid = cid;
				btn_copy.clicked.connect (() => {
					copy_city_time (copy_cid);
				});
				row.pack_start (btn_copy, false, false, 0);

				var btn_rm = new Gtk.Button.from_icon_name ("window-close", Gtk.IconSize.BUTTON);
				btn_rm.relief = Gtk.ReliefStyle.NONE;
				btn_rm.tooltip_text = _("Remove");
				string rm_cid = cid;
				btn_rm.clicked.connect (() => {
					WorldClockConfig.get_default ().remove_city (rm_cid);
				});
				row.pack_start (btn_rm, false, false, 0);

				frame.add (row);
				event_box.add (frame);
				clocks_box.pack_start (event_box, false, false, 0);

				var rw = new ClockRowWidgets ();
				rw.city_id = cid;
				rw.row_widget = event_box;
				rw.analog = analog;
				rw.time_label = time_lbl;
				rw.meta_label = meta_lbl;
				active_rows.add (rw);
			}
			clocks_box.show_all ();
		}

		void update_times ()
		{
			var cfg = WorldClockConfig.get_default ();
			var now_utc = new DateTime.now_utc ();
			var now_local = new DateTime.now_local ();

			local_banner_label.set_markup ("<b>%s:</b> %s  <small>(%s • %s)</small>".printf (
				Markup.escape_text (_("Local")),
				Markup.escape_text (cfg.format_time (now_local)),
				Markup.escape_text (now_local.format ("%a %d %b")),
				Markup.escape_text (WorldClockConfig.format_utc_offset (now_local))
			));

			foreach (var rw in active_rows) {
				var city = WorldClockConfig.find_city (rw.city_id);
				if (city == null)
					continue;
				var dt = now_utc.to_timezone (WorldClockConfig.resolve_timezone (city));
				rw.analog.set_time (dt.get_hour (), dt.get_minute (), dt.get_second (), cfg.show_seconds);
				string icon_sym = (dt.get_hour () >= 6 && dt.get_hour () < 19) ? "☀" : "☾";
				rw.time_label.set_markup ("<span font_desc='Monospace Bold 13'>%s</span>".printf (
					Markup.escape_text (cfg.format_time (dt))
				));
				rw.meta_label.set_text ("%s %s • %s".printf (
					icon_sym,
					WorldClockConfig.format_utc_offset (dt),
					WorldClockConfig.format_delta_vs_local (dt, now_local)
				));
			}
		}

		void on_search_changed ()
		{
			if (online_debounce_id != 0) {
				Source.remove (online_debounce_id);
				online_debounce_id = 0;
			}
			online_search_gen++;
			online_results.clear ();
			online_searching = false;

			string raw = search_entry.text.strip ();
			string q = raw.down ();
			if (q == "") {
				search_scroll.hide ();
				map_area.set_highlighted_city (null);
				return;
			}

			int local_hits = render_search_results (q);

			if (local_hits < 5 && raw.length >= 3) {
				string query_copy = raw;
				online_debounce_id = Timeout.add (450, () => {
					online_debounce_id = 0;
					trigger_online_search (query_copy);
					return false;
				});
			}
		}

		void trigger_online_search (string query)
		{
			online_search_gen++;
			int gen = online_search_gen;
			online_searching = true;
			render_search_results (search_entry.text.strip ().down ());

			spawn_worldclock_geo_worker (this, gen, query);
		}

		private static void spawn_worldclock_geo_worker (WorldClockWindow target, int gen, string query)
		{
			var self_ref = GLib.WeakRef (target);

			new Thread<void> ("wayplank-worldclock-geo", () => {
				var fetched = WorldMapData.geocode_search_sync (query, true);

				Idle.add (() => {
					var self = (WorldClockWindow?) self_ref.get ();
					if (self == null || self.torn_down || self.online_search_gen != gen)
						return false;
					self.online_searching = false;
					self.online_results.clear ();
					foreach (var c in fetched)
						self.online_results.add (c);
					self.render_search_results (self.search_entry.text.strip ().down ());
					return false;
				});
			});
		}

		void add_search_row (WorldCity city, DateTime now_utc, bool is_online)
		{
			var cfg = WorldClockConfig.get_default ();
			var dt = now_utc.to_timezone (WorldClockConfig.resolve_timezone (city));
			string utc_str = WorldClockConfig.format_utc_offset (dt);
			bool sel = cfg.is_selected (city.id);

			var event_box = new Gtk.EventBox ();
			event_box.add_events (Gdk.EventMask.ENTER_NOTIFY_MASK | Gdk.EventMask.LEAVE_NOTIFY_MASK);
			WorldCity hover_city = city;
			event_box.enter_notify_event.connect (() => {
				map_area.set_highlighted_city (hover_city);
				return Gdk.EVENT_PROPAGATE;
			});
			event_box.leave_notify_event.connect (() => {
				map_area.set_highlighted_city (null);
				return Gdk.EVENT_PROPAGATE;
			});

			var hbox = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
			hbox.margin_start = 8;
			hbox.margin_end = 8;
			hbox.margin_top = 3;
			hbox.margin_bottom = 3;

			string prefix = is_online ? "🌐 " : "";
			var lbl = new Gtk.Label ("%s%s (%s) — %s • %s".printf (
				prefix, city.name, city.country, cfg.format_time (dt), utc_str
			));
			lbl.halign = Gtk.Align.START;
			lbl.hexpand = true;
			lbl.ellipsize = Pango.EllipsizeMode.END;
			hbox.pack_start (lbl, true, true, 0);

			var btn = new Gtk.Button.with_label (sel ? _("Remove") : _("Add"));
			WorldCity target_city = city;
			btn.clicked.connect (() => {
				if (is_online && !WorldClockConfig.get_default ().is_selected (target_city.id))
					WorldClockConfig.get_default ().add_custom_city (target_city);
				else
					WorldClockConfig.get_default ().toggle_city (target_city.id);
			});
			hbox.pack_start (btn, false, false, 0);

			event_box.add (hbox);
			var lb_row = new Gtk.ListBoxRow ();
			lb_row.add (event_box);
			search_results_box.add (lb_row);
		}

		int render_search_results (string q)
		{
			foreach (var child in search_results_box.get_children ())
				search_results_box.remove (child);

			if (q == "") {
				search_scroll.hide ();
				return 0;
			}

			var cfg = WorldClockConfig.get_default ();
			var now_utc = new DateTime.now_utc ();

			var prefix_hits = new Gee.ArrayList<WorldCity> ();
			var sub_hits = new Gee.ArrayList<WorldCity> ();
			var seen_keys = new Gee.HashSet<string> ();

			foreach (var city in cfg.all_cities) {
				string nl = city.name.down ();
				if (nl.has_prefix (q)) {
					prefix_hits.add (city);
				} else {
					var dt = now_utc.to_timezone (WorldClockConfig.resolve_timezone (city));
					string utc_str = WorldClockConfig.format_utc_offset (dt);
					string hay = "%s %s %s %s".printf (city.name, city.country, city.iana_id, utc_str).down ();
					if (hay.contains (q))
						sub_hits.add (city);
				}
			}

			int local_shown = 0;
			foreach (var c in prefix_hits) {
				if (local_shown >= 15)
					break;
				add_search_row (c, now_utc, false);
				seen_keys.add (c.name.down () + "|" + c.iana_id);
				local_shown++;
			}
			foreach (var c in sub_hits) {
				if (local_shown >= 15)
					break;
				add_search_row (c, now_utc, false);
				seen_keys.add (c.name.down () + "|" + c.iana_id);
				local_shown++;
			}

			int online_shown = 0;
			foreach (var oc in online_results) {
				string k = oc.name.down () + "|" + oc.iana_id;
				if (seen_keys.contains (k))
					continue;
				add_search_row (oc, now_utc, true);
				seen_keys.add (k);
				online_shown++;
			}

			if (online_searching) {
				var busy = new Gtk.Label (_("Searching online..."));
				busy.margin = 6;
				busy.get_style_context ().add_class ("dim-label");
				search_results_box.add (busy);
			} else if (local_shown == 0 && online_shown == 0) {
				var none = new Gtk.Label (_("No matching city found."));
				none.margin = 6;
				none.get_style_context ().add_class ("dim-label");
				search_results_box.add (none);
			}

			search_results_box.show_all ();
			search_scroll.show ();
			return local_shown;
		}
	}
}
