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
	public class WeatherForecastDay
	{
		public double temp_min = 0.0;
		public double temp_max = 0.0;
		public int weather_code = 0;
		public string icon_name = "weather-few-clouds";
		public int humidity = 0;
		public double wind_speed = 0.0;
	}

	public class WeatherDockItemPreferences : DockItemPreferences
	{
		[Description (nick = "City", blurb = "City name for weather (empty for automatic IP location)")]
		public string City { get; set; default = ""; }

		[Description (nick = "Units", blurb = "Temperature units: C or F")]
		public string Units { get; set; default = "C"; }

		[Description (nick = "Lat", blurb = "Optional pinned latitude for weather location (0 for geocoding/IP)")]
		public double Lat { get; set; default = 0.0; }

		[Description (nick = "Lon", blurb = "Optional pinned longitude for weather location (0 for geocoding/IP)")]
		public double Lon { get; set; default = 0.0; }

		public WeatherDockItemPreferences ()
		{
			base ();
			City = "";
			Units = "C";
			Lat = 0.0;
			Lon = 0.0;
		}

		public WeatherDockItemPreferences.with_file (GLib.File file)
		{
			base.with_file (file);
		}
	}

	public class WeatherDockItem : DockItem
	{
		const string DEFAULT_ICON = "weather-few-clouds;;weather-clear;;weather";

		public string city_name { get; private set; default = ""; }
		public string country_name { get; private set; default = ""; }
		public double current_lat { get; private set; default = 0.0; }
		public double current_lon { get; private set; default = 0.0; }
		public bool has_coords { get; private set; default = false; }
		public double current_temp { get; private set; default = 0.0; }
		public double feels_like_temp { get; private set; default = 0.0; }
		public string condition_desc { get; private set; default = _("Checking weather..."); }
		public int humidity { get; private set; default = 0; }
		public double wind_speed { get; private set; default = 0.0; }
		public double wind_direction { get; private set; default = 0.0; }
		public double pressure_msl { get; private set; default = 0.0; }
		public string units { get; private set; default = "C"; }
		public int current_code { get; private set; default = 1; }
		public double today_temp_max { get; private set; default = 0.0; }
		public double today_temp_min { get; private set; default = 0.0; }
		public bool has_today_minmax { get; private set; default = false; }
		public WeatherForecastDay[] forecast_days;
		public string yr_location_id { get; private set; default = ""; }

		private enum WeatherFetchOutcome
		{
			OK,
			NOT_FOUND,
			OFFLINE
		}

		private class WeatherFetchResult
		{
			public WeatherFetchOutcome outcome = WeatherFetchOutcome.OFFLINE;
			public string city_name = "";
			public string country_name = "";
			public double lat = 0.0;
			public double lon = 0.0;
			public bool has_coords = false;
			public string detected_place = "";
			public string condition_desc = "";
			public double current_temp = 0.0;
			public double feels_like_temp = 0.0;
			public int humidity = 0;
			public double wind_speed = 0.0;
			public double wind_direction = 0.0;
			public double pressure_msl = 0.0;
			public int current_code = -1;
			public double today_temp_max = 0.0;
			public double today_temp_min = 0.0;
			public bool has_today_minmax = false;
			public WeatherForecastDay[] forecast_days = new WeatherForecastDay[0];
			public string yr_location_id = "";
		}

		private unowned WeatherDockItemPreferences weather_prefs;
		private uint timer_id = 0;
		private bool is_fetching = false;
		private bool is_disposed = false;
		private int fetch_generation = 0;

		public WeatherDockItem ()
		{
			GLib.Object (Prefs: new WeatherDockItemPreferences ());
		}

		public WeatherDockItem.with_dockitem_file (GLib.File file)
		{
			GLib.Object (Prefs: new WeatherDockItemPreferences.with_file (file));
		}

		construct
		{
			weather_prefs = (WeatherDockItemPreferences) Prefs;
			units = (weather_prefs.Units.up () == "F") ? "F" : "C";

			Text = _("Weather");
			Icon = DEFAULT_ICON;
			Button = PopupButton.RIGHT;
			forecast_days = new WeatherForecastDay[0];

			refresh_weather ();

			// Refresh every 20 minutes (1200 seconds)
			timer_id = GLib.Timeout.add_seconds (1200, () => {
				refresh_weather ();
				return true;
			});
		}

		~WeatherDockItem ()
		{
			is_disposed = true;
			if (timer_id != 0) {
				GLib.Source.remove (timer_id);
				timer_id = 0;
			}
			WeatherWindow.detach_item (this);
			WeatherMapWindow.detach_item (this);
			WeatherCityDialog.detach_item (this);
		}

		public override void cleanup ()
		{
			is_disposed = true;
			if (timer_id != 0) {
				GLib.Source.remove (timer_id);
				timer_id = 0;
			}
			WeatherWindow.detach_item (this);
			WeatherMapWindow.detach_item (this);
			WeatherCityDialog.detach_item (this);
			base.cleanup ();
		}

		public override void @delete ()
		{
			is_disposed = true;
			if (timer_id != 0) {
				GLib.Source.remove (timer_id);
				timer_id = 0;
			}
			WeatherWindow.detach_item (this);
			WeatherMapWindow.detach_item (this);
			WeatherCityDialog.detach_item (this);
			base.@delete ();
		}

		public override bool is_valid ()
		{
			return true;
		}

		public void set_location_and_units (string new_city, string new_units)
		{
			bool city_changed = (weather_prefs.City.strip () != new_city.strip ());
			weather_prefs.City = new_city;
			weather_prefs.Units = new_units;
			if (city_changed) {
				weather_prefs.Lat = 0.0;
				weather_prefs.Lon = 0.0;
				has_coords = false;
			}
			units = (new_units.up () == "F") ? "F" : "C";
			city_name = (new_city.length > 0) ? new_city : _("Detecting location...");
			country_name = "";
			condition_desc = _("Updating weather...");
			yr_location_id = "";
			fetch_generation++;
			is_fetching = false;
			WeatherWindow.update_if_open (this);
			WeatherMapWindow.update_if_open (this);
			refresh_weather ();
		}

		public void set_location_by_coords (string new_city, string new_country, double lat, double lon)
		{
			string stored = (new_country.length > 0) ? "%s, %s".printf (new_city, new_country) : new_city;
			weather_prefs.City = stored;
			weather_prefs.Lat = lat;
			weather_prefs.Lon = lon;
			current_lat = lat;
			current_lon = lon;
			has_coords = true;
			city_name = new_city;
			country_name = new_country;
			condition_desc = _("Updating weather...");
			yr_location_id = "";
			fetch_generation++;
			is_fetching = false;
			WeatherWindow.update_if_open (this);
			WeatherMapWindow.update_if_open (this);
			refresh_weather ();
		}

		public void open_location_dialog (Gtk.Window? parent = null)
		{
			WeatherMapWindow.show_for_item (this, parent is WeatherWindow);
		}

		public string get_current_icon_name ()
		{
			if (current_code == -1)
				return "dialog-warning;;weather-severe-alert;;weather-few-clouds;;weather";
			return code_to_icon_name (current_code);
		}

		public string get_details_url (int day_offset = 0)
		{
			if (yr_location_id.length > 0) {
				if (day_offset > 0)
					return "https://www.yr.no/en/forecast/hourly-table/%s?i=%d".printf (yr_location_id, day_offset);
				else
					return "https://www.yr.no/en/forecast/daily-table/" + yr_location_id;
			}

			string query = city_name;
			if (country_name.length > 0)
				query += " " + country_name;
			if (query.length == 0 || query == _("Detecting location...") || query == _("Offline") || query == _("Checking weather..."))
				query = "weather";
			return "https://www.yr.no/en/search?q=" + GLib.Uri.escape_string (query);
		}

		private static void spawn_weather_worker (WeatherDockItem target, int gen, string configured_city, string unit_snap, double pinned_lat, double pinned_lon)
		{
			GLib.WeakRef self_ref = GLib.WeakRef (target);

			new GLib.Thread<void*> ("weather-worker", () => {
				var res = perform_fetch (configured_city, unit_snap, pinned_lat, pinned_lon);
				GLib.Idle.add (() => {
					var self = (WeatherDockItem?) self_ref.get ();
					if (self == null || self.is_disposed)
						return false;
					if (gen != self.fetch_generation)
						return false;
					self.is_fetching = false;
					self.apply_fetch_result (res);
					return false;
				});
				return null;
			});
		}

		public void refresh_weather ()
		{
			if (is_disposed || is_fetching)
				return;
			is_fetching = true;
			int gen = ++fetch_generation;
			string configured_city = weather_prefs.City.strip ();
			string unit_snap = units;
			double p_lat = weather_prefs.Lat;
			double p_lon = weather_prefs.Lon;

			spawn_weather_worker (this, gen, configured_city, unit_snap, p_lat, p_lon);
		}

		private void apply_fetch_result (WeatherFetchResult res)
		{
			if (res.detected_place.length > 0 && weather_prefs.City.strip ().length == 0)
				weather_prefs.City = res.detected_place;

			city_name = res.city_name;
			country_name = res.country_name;
			if (res.has_coords) {
				current_lat = res.lat;
				current_lon = res.lon;
				has_coords = true;
			}
			condition_desc = res.condition_desc;
			current_code = res.current_code;
			forecast_days = res.forecast_days;

			if (res.outcome == WeatherFetchOutcome.NOT_FOUND) {
				has_today_minmax = false;
				yr_location_id = "";
				CountVisible = false;
				BadgeText = null;
				Text = "%s: %s".printf (city_name, condition_desc);
				Icon = "dialog-warning;;weather-severe-alert;;weather-few-clouds";
				reset_icon_buffer ();
				WeatherWindow.update_if_open (this);
				WeatherMapWindow.update_if_open (this);
				return;
			}

			if (res.outcome == WeatherFetchOutcome.OFFLINE) {
				has_today_minmax = false;
				CountVisible = false;
				BadgeText = null;
				Text = "%s: %s".printf (city_name, condition_desc);
				Icon = "weather-few-clouds;;weather";
				reset_icon_buffer ();
				WeatherWindow.update_if_open (this);
				WeatherMapWindow.update_if_open (this);
				return;
			}

			current_temp = res.current_temp;
			feels_like_temp = res.feels_like_temp;
			humidity = res.humidity;
			wind_speed = res.wind_speed;
			wind_direction = res.wind_direction;
			pressure_msl = res.pressure_msl;
			today_temp_max = res.today_temp_max;
			today_temp_min = res.today_temp_min;
			has_today_minmax = res.has_today_minmax;
			if (res.yr_location_id.length > 0)
				yr_location_id = res.yr_location_id;

			update_display ();
		}

		private static WeatherFetchResult perform_fetch (string configured_city, string unit_snap, double pinned_lat = 0.0, double pinned_lon = 0.0)
		{
			var res = new WeatherFetchResult ();
			double lat = 0.0;
			double lon = 0.0;
			string resolved_city = "";
			string resolved_country = "";

			// 1. Resolve coordinates (direct map-pinned lat/lon first, else geocoding/IP)
			if (pinned_lat != 0.0 || pinned_lon != 0.0) {
				lat = pinned_lat;
				lon = pinned_lon;
				if (configured_city.length > 0) {
					int comma = configured_city.index_of_char (',');
					if (comma > 0) {
						resolved_city = configured_city.substring (0, comma).strip ();
						resolved_country = configured_city.substring (comma + 1).strip ();
					} else {
						resolved_city = configured_city;
					}
				}
			} else if (configured_city.length > 0) {
				string[] queries = { configured_city };
				int comma = configured_city.index_of_char (',');
				if (comma > 0) {
					string primary = configured_city.substring (0, comma).strip ();
					if (primary.length > 0)
						queries = { configured_city, primary };
				}
				foreach (string q_city in queries) {
					string geo_url = "https://geocoding-api.open-meteo.com/v1/search?name=%s&count=1&language=en&format=json".printf (GLib.Uri.escape_string (q_city));
					string geo_out;
					try {
						if (Hal.Runtime.http_get_sync (geo_url, 5, out geo_out)) {
							var parser = new Json.Parser ();
							parser.load_from_data (geo_out);
							var root = parser.get_root ();
							if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
								var obj = root.get_object ();
								if (obj.has_member ("results") && !obj.get_null_member ("results")) {
									var results = obj.get_array_member ("results");
									if (results != null && results.get_length () > 0) {
										var first = results.get_object_element (0);
										if (first != null) {
											if (first.has_member ("latitude") && !first.get_null_member ("latitude"))
												lat = first.get_double_member ("latitude");
											if (first.has_member ("longitude") && !first.get_null_member ("longitude"))
												lon = first.get_double_member ("longitude");
											if (first.has_member ("name") && !first.get_null_member ("name"))
												resolved_city = first.get_string_member ("name") ?? "";
											if (first.has_member ("country") && !first.get_null_member ("country"))
												resolved_country = first.get_string_member ("country") ?? "";
										}
									}
								}
							}
						}
					} catch (GLib.Error e) { }
					if (lat != 0.0 || lon != 0.0)
						break;
				}
			}

			// 1b. Handle Geocoding resolution result
			if (lat == 0.0 && lon == 0.0) {
				if (configured_city.length > 0) {
					res.outcome = WeatherFetchOutcome.NOT_FOUND;
					res.city_name = configured_city;
					res.country_name = "";
					res.condition_desc = _("Location not found");
					res.current_code = -1;
					res.forecast_days = new WeatherForecastDay[0];
					return res;
				}

				// Only if configured_city was EMPTY -> perform automatic IP Geolocation detection
				string ip_out;
				try {
					if (Hal.Runtime.http_get_sync ("http://ip-api.com/json", 4, out ip_out)) {
						var parser = new Json.Parser ();
						parser.load_from_data (ip_out);
						var root = parser.get_root ();
						if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
							var obj = root.get_object ();
							if (obj.has_member ("lat") && !obj.get_null_member ("lat") && obj.has_member ("lon") && !obj.get_null_member ("lon")) {
								lat = obj.get_double_member ("lat");
								lon = obj.get_double_member ("lon");
								if (obj.has_member ("city") && !obj.get_null_member ("city"))
									resolved_city = obj.get_string_member ("city") ?? "";
								if (obj.has_member ("country") && !obj.get_null_member ("country"))
									resolved_country = obj.get_string_member ("country") ?? "";

								if (configured_city.length == 0 && resolved_city.length > 0)
									res.detected_place = (resolved_country.length > 0) ? "%s, %s".printf (resolved_city, resolved_country) : resolved_city;
							}
						}
					}
				} catch (GLib.Error e) { }
			}

			// If network failed completely (offline / no internet):
			if (lat == 0.0 && lon == 0.0) {
				res.outcome = WeatherFetchOutcome.OFFLINE;
				res.city_name = (configured_city.length > 0) ? configured_city : _("Offline");
				res.country_name = "";
				res.condition_desc = _("No internet connection");
				res.current_code = -1;
				res.forecast_days = new WeatherForecastDay[0];
				return res;
			}

			// 2. Fetch Open-Meteo forecast (with atmospheric pressure & wind direction)
			res.lat = lat;
			res.lon = lon;
			res.has_coords = true;
			string unit_param = (unit_snap == "F") ? "&temperature_unit=fahrenheit&wind_speed_unit=mph" : "";
			char lat_buf[double.DTOSTR_BUF_SIZE];
			char lon_buf[double.DTOSTR_BUF_SIZE];
			string lat_str = lat.format (lat_buf, "%.4f");
			string lon_str = lon.format (lon_buf, "%.4f");
			string forecast_url = "https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,wind_direction_10m,pressure_msl&daily=weather_code,temperature_2m_max,temperature_2m_min,wind_speed_10m_max,relative_humidity_2m_max,relative_humidity_2m_min&timezone=auto%s".printf (lat_str, lon_str, unit_param);
			string forecast_out = "";
			bool fetched_ok = false;

			for (int attempt = 0; attempt < 2 && !fetched_ok; attempt++) {
				if (attempt > 0)
					GLib.Thread.usleep (1200000);
				try {
					if (Hal.Runtime.http_get_sync (forecast_url, 10, out forecast_out)) {
						var parser = new Json.Parser ();
						parser.load_from_data (forecast_out);
						var root = parser.get_root ();
						if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
							var obj = root.get_object ();
							if (obj.has_member ("current") && !obj.get_null_member ("current")) {
								var cur = obj.get_object_member ("current");
								if (cur != null) {
									res.current_temp = cur.has_member ("temperature_2m") && !cur.get_null_member ("temperature_2m") ? cur.get_double_member ("temperature_2m") : 0.0;
									res.feels_like_temp = cur.has_member ("apparent_temperature") && !cur.get_null_member ("apparent_temperature") ? cur.get_double_member ("apparent_temperature") : res.current_temp;
									res.humidity = cur.has_member ("relative_humidity_2m") && !cur.get_null_member ("relative_humidity_2m") ? (int) cur.get_int_member ("relative_humidity_2m") : 0;
									res.wind_speed = cur.has_member ("wind_speed_10m") && !cur.get_null_member ("wind_speed_10m") ? cur.get_double_member ("wind_speed_10m") : 0.0;
									res.wind_direction = cur.has_member ("wind_direction_10m") && !cur.get_null_member ("wind_direction_10m") ? cur.get_double_member ("wind_direction_10m") : 0.0;
									res.pressure_msl = cur.has_member ("pressure_msl") && !cur.get_null_member ("pressure_msl") ? cur.get_double_member ("pressure_msl") : 0.0;
									res.current_code = cur.has_member ("weather_code") && !cur.get_null_member ("weather_code") ? (int) cur.get_int_member ("weather_code") : 0;
									res.condition_desc = code_to_description (res.current_code);
									fetched_ok = true;
								}
							}

							res.city_name = resolved_city;
							res.country_name = resolved_country;

							// Daily forecast
							if (obj.has_member ("daily") && !obj.get_null_member ("daily")) {
								var daily = obj.get_object_member ("daily");
								var max_arr = (daily != null && daily.has_member ("temperature_2m_max") && !daily.get_null_member ("temperature_2m_max")) ? daily.get_array_member ("temperature_2m_max") : null;
								var min_arr = (daily != null && daily.has_member ("temperature_2m_min") && !daily.get_null_member ("temperature_2m_min")) ? daily.get_array_member ("temperature_2m_min") : null;
								var code_arr = (daily != null && daily.has_member ("weather_code") && !daily.get_null_member ("weather_code")) ? daily.get_array_member ("weather_code") : null;
								var wind_arr = (daily != null && daily.has_member ("wind_speed_10m_max") && !daily.get_null_member ("wind_speed_10m_max")) ? daily.get_array_member ("wind_speed_10m_max") : null;
								var h_max_arr = (daily != null && daily.has_member ("relative_humidity_2m_max") && !daily.get_null_member ("relative_humidity_2m_max")) ? daily.get_array_member ("relative_humidity_2m_max") : null;
								var h_min_arr = (daily != null && daily.has_member ("relative_humidity_2m_min") && !daily.get_null_member ("relative_humidity_2m_min")) ? daily.get_array_member ("relative_humidity_2m_min") : null;

								if (max_arr != null && min_arr != null && code_arr != null) {
									if (max_arr.get_length () > 0 && min_arr.get_length () > 0) {
										res.today_temp_max = max_arr.get_double_element (0);
										res.today_temp_min = min_arr.get_double_element (0);
										res.has_today_minmax = true;
									}

									uint total_days = (uint) max_arr.get_length ();
									uint len = (uint) uint.min (4, (uint) uint.min (total_days, (uint) uint.min ((uint) min_arr.get_length (), (uint) code_arr.get_length ())));
									var days = new WeatherForecastDay[len];
									for (uint i = 0; i < len; i++) {
										days[i] = new WeatherForecastDay ();
										days[i].temp_max = max_arr.get_double_element (i);
										days[i].temp_min = min_arr.get_double_element (i);
										days[i].weather_code = (int) code_arr.get_int_element (i);
										days[i].icon_name = code_to_icon_name (days[i].weather_code);
										if (wind_arr != null && i < wind_arr.get_length ())
											days[i].wind_speed = wind_arr.get_double_element (i);
										if (h_max_arr != null && h_min_arr != null && i < h_max_arr.get_length () && i < h_min_arr.get_length ()) {
											int h_max = (int) h_max_arr.get_int_element (i);
											int h_min = (int) h_min_arr.get_int_element (i);
											days[i].humidity = (h_max + h_min) / 2;
										}
									}
									res.forecast_days = days;
								}
							}
						}
					}
				} catch (GLib.Error e) {
					warning ("WeatherDockItem: error fetching forecast (attempt %d): %s", attempt + 1, e.message);
				}
			}

			// 2a. Fallback Open Weather Server: MET Norway (api.met.no) if Open-Meteo is unreachable or throttled
			if (!fetched_ok) {
				string met_url = "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=%s&lon=%s".printf (lat_str, lon_str);
				string met_out;
				if (Hal.Runtime.http_get_sync (met_url, 10, out met_out) && met_out.length > 200) {
					try {
						var parser = new Json.Parser ();
						parser.load_from_data (met_out);
						var root = parser.get_root ();
						if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
							var props = root.get_object ().get_object_member ("properties");
							var ts = (props != null && props.has_member ("timeseries")) ? props.get_array_member ("timeseries") : null;
							if (ts != null && ts.get_length () > 0) {
								var first = ts.get_object_element (0);
								var data_obj = (first != null && first.has_member ("data")) ? first.get_object_member ("data") : null;
								var inst = (data_obj != null && data_obj.has_member ("instant")) ? data_obj.get_object_member ("instant").get_object_member ("details") : null;
								if (inst != null) {
									double tc = inst.has_member ("air_temperature") ? inst.get_double_member ("air_temperature") : 0.0;
									double ws_ms = inst.has_member ("wind_speed") ? inst.get_double_member ("wind_speed") : 0.0;
									double ws_kmh = ws_ms * 3.6;
									res.current_temp = (unit_snap == "F") ? (tc * 9.0 / 5.0 + 32.0) : tc;
									res.feels_like_temp = res.current_temp;
									res.humidity = inst.has_member ("relative_humidity") ? (int) Math.round (inst.get_double_member ("relative_humidity")) : 0;
									res.wind_speed = (unit_snap == "F") ? (ws_kmh * 0.621371) : ws_kmh;
									res.wind_direction = inst.has_member ("wind_from_direction") ? inst.get_double_member ("wind_from_direction") : 0.0;
									res.pressure_msl = inst.has_member ("air_pressure_at_sea_level") ? inst.get_double_member ("air_pressure_at_sea_level") : 0.0;
									string sym = "";
									if (data_obj.has_member ("next_1_hours")) {
										var n1 = data_obj.get_object_member ("next_1_hours");
										if (n1 != null && n1.has_member ("summary"))
											sym = n1.get_object_member ("summary").get_string_member ("symbol_code") ?? "";
									}
									res.current_code = metno_symbol_to_wmo (sym);
									res.condition_desc = code_to_description (res.current_code);
									res.city_name = resolved_city;
									res.country_name = resolved_country;

									// Aggregate up to 4 days min/max from MET Norway timeseries
									var day_map = new Gee.ArrayList<string> ();
									var d_max = new double[4];
									var d_min = new double[4];
									var d_code = new int[4];
									for (int di = 0; di < 4; di++) { d_max[di] = -999.0; d_min[di] = 999.0; d_code[di] = res.current_code; }
									uint nts = ts.get_length ();
									for (uint ti = 0; ti < nts; ti++) {
										var entry = ts.get_object_element (ti);
										if (entry == null || !entry.has_member ("time") || !entry.has_member ("data")) continue;
										string tstr = entry.get_string_member ("time") ?? "";
										if (tstr.length < 10) continue;
										string dkey = tstr.substring (0, 10);
										int slot = day_map.index_of (dkey);
										if (slot < 0) {
											if (day_map.size >= 4) break;
											slot = day_map.size;
											day_map.add (dkey);
										}
										var dobj = entry.get_object_member ("data");
										var det = (dobj != null && dobj.has_member ("instant")) ? dobj.get_object_member ("instant").get_object_member ("details") : null;
										if (det != null && det.has_member ("air_temperature")) {
											double tval = det.get_double_member ("air_temperature");
											double tdisp = (unit_snap == "F") ? (tval * 9.0 / 5.0 + 32.0) : tval;
											if (tdisp > d_max[slot]) d_max[slot] = tdisp;
											if (tdisp < d_min[slot]) d_min[slot] = tdisp;
										}
									}
									int nd = day_map.size;
									if (nd > 0) {
										res.today_temp_max = d_max[0];
										res.today_temp_min = d_min[0];
										res.has_today_minmax = true;
										var days = new WeatherForecastDay[nd];
										for (int di = 0; di < nd; di++) {
											days[di] = new WeatherForecastDay ();
											days[di].temp_max = d_max[di];
											days[di].temp_min = d_min[di];
											days[di].weather_code = d_code[di];
											days[di].icon_name = code_to_icon_name (d_code[di]);
											days[di].wind_speed = res.wind_speed;
											days[di].humidity = res.humidity;
										}
										res.forecast_days = days;
									}
									fetched_ok = true;
								}
							}
						}
					} catch (GLib.Error e) {
						warning ("WeatherDockItem: MET Norway fallback failed: %s", e.message);
					}
				}
			}

			if (!fetched_ok) {
				res.outcome = WeatherFetchOutcome.OFFLINE;
				res.city_name = (resolved_city.length > 0) ? resolved_city : ((configured_city.length > 0) ? configured_city : _("Offline"));
				res.country_name = resolved_country;
				res.condition_desc = _("No internet connection");
				res.current_code = -1;
				res.forecast_days = new WeatherForecastDay[0];
				return res;
			}

			res.outcome = WeatherFetchOutcome.OK;

			// 2b. Resolve Yr.no direct location URL
			string yr_target_city = (resolved_city.length > 0) ? resolved_city : configured_city;
			if (yr_target_city.length > 0)
				res.yr_location_id = resolve_yr_direct_url (yr_target_city, lat, lon);

			return res;
		}

		private static string resolve_yr_direct_url (string query, double target_lat, double target_lon)
		{
			if (query.length == 0 || query == _("Detecting location...") || query == _("Offline") || query == _("Checking weather..."))
				return "";

			string yr_search_url = "https://www.yr.no/api/v0/locations/search?q=%s".printf (GLib.Uri.escape_string (query));
			string yr_out;
			try {
				if (Hal.Runtime.http_get_sync (yr_search_url, 4, out yr_out)) {
					var parser = new Json.Parser ();
					parser.load_from_data (yr_out);
					var root = parser.get_root ();
					if (root != null && root.get_node_type () == Json.NodeType.OBJECT) {
						var obj = root.get_object ();
						if (obj.has_member ("_embedded") && !obj.get_null_member ("_embedded")) {
							var embedded = obj.get_object_member ("_embedded");
							if (embedded != null && embedded.has_member ("location") && !embedded.get_null_member ("location")) {
								var loc_arr = embedded.get_array_member ("location");
								string best_id = "";
								double min_dist = 1e12;
								for (uint i = 0; loc_arr != null && i < loc_arr.get_length (); i++) {
									var loc = loc_arr.get_object_element (i);
									if (loc == null || !loc.has_member ("id") || loc.get_null_member ("id"))
										continue;
									string id = loc.get_string_member ("id") ?? "";
									if (loc.has_member ("position") && !loc.get_null_member ("position") && (target_lat != 0.0 || target_lon != 0.0)) {
										var pos = loc.get_object_member ("position");
										if (pos != null && pos.has_member ("lat") && !pos.get_null_member ("lat") && pos.has_member ("lon") && !pos.get_null_member ("lon")) {
											double plat = pos.get_double_member ("lat");
											double plon = pos.get_double_member ("lon");
											double d = (plat - target_lat) * (plat - target_lat) + (plon - target_lon) * (plon - target_lon);
											if (d < min_dist) {
												min_dist = d;
												best_id = id;
											}
										}
									} else if (best_id.length == 0) {
										best_id = id;
									}
								}
								if (best_id.length > 0)
									return best_id;
							}
						}
					}
				}
			} catch (GLib.Error e) {
				warning ("WeatherDockItem: error resolving Yr.no URL: %s", e.message);
			}
			return "";
		}

		private void update_display ()
		{
			Count = (int64) Math.round (current_temp);
			BadgeText = "%d°%s".printf ((int) Math.round (current_temp), units);
			CountVisible = (current_code != -1);
			Text = "%s: %d°%s, %s".printf (city_name, (int) Math.round (current_temp), units, condition_desc);
			Icon = get_current_icon_name ();
			reset_icon_buffer ();
			WeatherWindow.update_if_open (this);
			WeatherMapWindow.update_if_open (this);
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.LEFT) {
				WeatherWindow.toggle_window (this, event_time);
				return AnimationType.BOUNCE;
			}

			return AnimationType.NONE;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();

			var refresh_item = create_menu_item (_("Refresh Weather"), "view-refresh", true);
			refresh_item.activate.connect (() => {
				refresh_weather ();
			});
			items.add (refresh_item);

			var location_item = create_menu_item (_("Set Location..."), "preferences-system", true);
			location_item.activate.connect (() => {
				open_location_dialog ();
			});
			items.add (location_item);

			string toggle_unit_label = (units == "C") ? _("Switch to Fahrenheit (°F)") : _("Switch to Celsius (°C)");
			var unit_item = create_menu_item (toggle_unit_label, "weather-clear", true);
			unit_item.activate.connect (() => {
				string new_units = (units == "C") ? "F" : "C";
				set_location_and_units (weather_prefs.City, new_units);
			});
			items.add (unit_item);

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

		private static int metno_symbol_to_wmo (string sym)
		{
			string s = sym.down ();
			if (s.contains ("thunder")) return 95;
			if (s.contains ("heavysnow")) return 75;
			if (s.contains ("snow")) return 71;
			if (s.contains ("sleet")) return 66;
			if (s.contains ("heavyrain")) return 65;
			if (s.contains ("rainshowers")) return 80;
			if (s.contains ("rain")) return 61;
			if (s.contains ("fog")) return 45;
			if (s.contains ("cloudy")) return 3;
			if (s.contains ("partlycloudy") || s.contains ("fair")) return 2;
			if (s.contains ("clearsky")) return 0;
			return 2;
		}

		public static string code_to_description (int code)
		{
			switch (code) {
				case 0: return _("Clear sky");
				case 1: return _("Mainly clear");
				case 2: return _("Partly cloudy");
				case 3: return _("Overcast");
				case 45:
				case 48: return _("Foggy");
				case 51:
				case 53:
				case 55: return _("Drizzle");
				case 56:
				case 57: return _("Freezing drizzle");
				case 61:
				case 63: return _("Rain");
				case 65: return _("Heavy rain");
				case 66:
				case 67: return _("Freezing rain");
				case 71:
				case 73: return _("Snow");
				case 75: return _("Heavy snow");
				case 77: return _("Snow grains");
				case 80:
				case 81: return _("Rain showers");
				case 82: return _("Violent rain showers");
				case 85:
				case 86: return _("Snow showers");
				case 95: return _("Thunderstorm");
				case 96:
				case 99: return _("Thunderstorm with hail");
				default: return _("Partly cloudy");
			}
		}

		public static string code_to_icon_name (int code)
		{
			switch (code) {
				case 0:
					return "weather-clear;;weather-clear-symbolic";
				case 1:
				case 2:
					return "weather-few-clouds;;weather-few-clouds-symbolic";
				case 3:
					return "weather-overcast;;weather-clouds;;weather-many-clouds";
				case 45:
				case 48:
					return "weather-fog;;weather-mist";
				case 51:
				case 53:
				case 55:
				case 56:
				case 57:
					return "weather-showers-scattered;;weather-showers";
				case 61:
				case 63:
				case 65:
				case 66:
				case 67:
				case 80:
				case 81:
				case 82:
					return "weather-showers;;weather-freezing-rain";
				case 71:
				case 73:
				case 75:
				case 77:
				case 85:
				case 86:
					return "weather-snow;;weather-snow-symbolic";
				case 95:
				case 96:
				case 99:
					return "weather-storm;;weather-severe-alert";
				default:
					return "weather-few-clouds;;weather-clear";
			}
		}
	}
}
