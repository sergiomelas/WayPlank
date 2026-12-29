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
	 * Milestone W1 bootstrap runtime for Windows (`hal/Windows/`).
	 * Extracts embedded `gschemas.compiled` from GResource into
	 * `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas` and provides backslash-safe
	 * `CommandLineToArgvW` command parsing. Expanded into full Win32 runtime
	 * in Milestone W5 (`Win32PlatformRuntime`).
	 */
	class Win32BootstrapRuntime : GLib.Object, IPlatformRuntime
	{
		static Win32BootstrapRuntime? instance = null;
		string? cached_schema_dir = null;
		bool lifecycle_installed = false;

		public static Win32BootstrapRuntime get_default ()
		{
			if (instance == null)
				instance = new Win32BootstrapRuntime ();
			return instance;
		}

		public string ensure_embedded_schemas_dir ()
		{
			if (cached_schema_dir != null && cached_schema_dir.length > 0)
				return cached_schema_dir;

			string? base_dir = Environment.get_variable ("LOCALAPPDATA");
			if (base_dir == null || base_dir.strip ().length == 0)
				base_dir = Environment.get_user_data_dir ();

			string schema_dir = Path.build_filename (base_dir, "WayPlank", "glib-2.0", "schemas");
			DirUtils.create_with_parents (schema_dir, 0755);

			string schema_file = Path.build_filename (schema_dir, "gschemas.compiled");
			try {
				var bytes = GLib.resources_lookup_data (
					"/net/launchpad/plank/glib-2.0/schemas/gschemas.compiled",
					GLib.ResourceLookupFlags.NONE
				);
				if (bytes != null) {
					unowned uint8[] data = bytes.get_data ();
					bool need_write = !FileUtils.test (schema_file, FileTest.IS_REGULAR);
					if (!need_write) {
						try {
							uint8[] existing;
							if (!FileUtils.get_data (schema_file, out existing)
								|| existing.length != data.length
								|| Memory.cmp (existing, data, data.length) != 0)
								need_write = true;
						} catch (Error e) {
							need_write = true;
						}
					}
					if (need_write)
						FileUtils.set_data (schema_file, data);
				}
			} catch (Error e) {
				warning ("Win32BootstrapRuntime: failed to extract embedded gschemas.compiled: %s", e.message);
			}

			cached_schema_dir = schema_dir;
			Environment.set_variable ("GSETTINGS_SCHEMA_DIR", schema_dir, true);
			return schema_dir;
		}

		public bool open_system_utility (DesktopUtilityKind kind)
		{
			switch (kind) {
			case DesktopUtilityKind.DATE_TIME_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:dateandtime", null, null) != 0;
			case DesktopUtilityKind.CALENDAR:
				return Win32AppBridge.shell_execute ("outlookcal:", null, null) != 0;
			case DesktopUtilityKind.POWER_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:powersleep", null, null) != 0;
			case DesktopUtilityKind.SOUND_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:sound", null, null) != 0;
			case DesktopUtilityKind.NETWORK_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:network", null, null) != 0;
			case DesktopUtilityKind.DISPLAY_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:display", null, null) != 0;
			case DesktopUtilityKind.NOTIFICATION_SETTINGS:
				return Win32AppBridge.shell_execute ("ms-settings:notifications", null, null) != 0;
			case DesktopUtilityKind.SYSTEM_MONITOR:
				return Win32AppBridge.shell_execute ("taskmgr.exe", null, null) != 0;
			default:
				return false;
			}
		}

		public bool open_uri (string uri, Gtk.Window? parent = null)
		{
			if (uri.length == 0)
				return false;
			return Win32AppBridge.shell_execute (uri, null, null) != 0;
		}

		public bool http_get_sync (string url, int timeout_sec, out string response_body)
		{
			string? body = null;
			int ok = Win32SysBridge.http_get_sync (url, timeout_sec, out body);
			response_body = body ?? "";
			return ok != 0;
		}

		public bool http_get_file_sync (string url, int timeout_sec, string dest_path)
		{
			return Win32SysBridge.http_get_file_sync (url, timeout_sec, dest_path) != 0;
		}

		public bool extract_archive (string archive_path, string dest_dir)
		{
			try {
				string[] argv = { "tar.exe", "-xf", archive_path, "-C", dest_dir };
				int exit_status = 0;
				Process.spawn_sync (null, argv, null, SpawnFlags.SEARCH_PATH, null, null, null, out exit_status);
				return exit_status == 0;
			} catch (Error e) {
				warning ("Win32BootstrapRuntime: extract_archive failed: %s", e.message);
				return false;
			}
		}
		public bool validate_keyfile_isolated (string path)
		{
			if (path.length == 0)
				return false;
			return Win32SysBridge.validate_keyfile_isolated (path) != 0;
		}

		public bool is_autostart_enabled ()
		{
			return Win32SysBridge.is_autostart_enabled () != 0;
		}

		public bool set_autostart_enabled (bool enabled)
		{
			return Win32SysBridge.set_autostart_enabled (enabled ? 1 : 0) != 0;
		}
		public void terminate_legacy_competing_docks () {}
		public void replace_running_instances (string target_dock_name)
		{
			Win32SysBridge.replace_running_instances ();
		}

		public bool uses_native_single_instance_ipc ()
		{
			return true;
		}

		public bool try_forward_cli_to_running_instance (string dock_name, string action)
		{
			if (Win32SysBridge.acquire_single_instance (dock_name) != 0) {
				int code = Win32Bridge.IPC_REFRESH;
				if (action == "preferences")
					code = Win32Bridge.IPC_PREFERENCES;
				else if (action == "shortcuts")
					code = Win32Bridge.IPC_SHORTCUTS;
				Win32Bridge.post_ipc_action (code);
				return true;
			}
			return false;
		}

		public void prepare_process_environment ()
		{
			ensure_embedded_schemas_dir ();
		}

		public void restore_process_environment () {}

		public bool verify_supported_display (Gdk.Display? display, out string error_message)
		{
			if (display == null) {
				error_message = "No Win32 display available.";
				return false;
			}
			error_message = "";
			return true;
		}

		public string get_self_launcher_id () { return "wayplank"; }
		public string get_system_data_dir () { return Build.DATADIR; }

		public string[] get_extra_schema_dirs ()
		{
			string dir = ensure_embedded_schemas_dir ();
			return dir.length > 0 ? new string[] { dir } : new string[] {};
		}

		public string canonicalize_path (string path)
		{
			if (path.length == 0)
				return "";
			string? canon = Win32SysBridge.canonicalize_path (path);
			if (canon != null && canon.length > 0)
				return canon;
			return path.replace ("/", "\\");
		}

		public bool paths_equal (string path_a, string path_b)
		{
			if (path_a == path_b)
				return true;
			if (path_a.length == 0 || path_b.length == 0)
				return false;
			return canonicalize_path (path_a).down () == canonicalize_path (path_b).down ();
		}

		static string? lookup_env_ci (string name)
		{
			string? direct = Environment.get_variable (name);
			if (direct != null)
				return direct;
			string needle = name.down ();
			foreach (unowned string key in Environment.list_variables ()) {
				if (key.down () == needle)
					return Environment.get_variable (key);
			}
			return null;
		}

		public string expand_path_variables (string raw, Gee.HashMap<string, string>? extra_vars = null)
		{
			if (raw.length == 0)
				return raw;
			string s = raw.strip ();

			if (extra_vars != null && extra_vars.size > 0 && (s.contains ("$") || s.contains ("%"))) {
				var sorted_keys = new Gee.ArrayList<string> ();
				sorted_keys.add_all (extra_vars.keys);
				sorted_keys.sort ((a, b) => {
					if (a.length != b.length)
						return b.length - a.length;
					return strcmp (a, b);
				});
				foreach (var k in sorted_keys) {
					var val = extra_vars.get (k) ?? "";
					s = s.replace ("${" + k + "}", val);
					s = s.replace ("$" + k, val);
					s = s.replace ("%" + k + "%", val);
				}
			}

			string home = Environment.get_home_dir ();
			string user = Environment.get_user_name ();
			string cfg = Environment.get_user_config_dir ();
			string data = Environment.get_user_data_dir ();
			if (cfg.length > 0) {
				if (home.length > 0)
					s = s.replace ("${XDG_CONFIG_HOME:-$HOME/.config}", cfg).replace ("${XDG_CONFIG_HOME:-${HOME}/.config}", cfg);
				s = s.replace ("${XDG_CONFIG_HOME}", cfg).replace ("$XDG_CONFIG_HOME", cfg);
			}
			if (data.length > 0) {
				if (home.length > 0)
					s = s.replace ("${XDG_DATA_HOME:-$HOME/.local/share}", data).replace ("${XDG_DATA_HOME:-${HOME}/.local/share}", data);
				s = s.replace ("${XDG_DATA_HOME}", data).replace ("$XDG_DATA_HOME", data);
			}
			if (home.length > 0) {
				s = s.replace ("${HOME}", home).replace ("$HOME", home);
				if (s == "~")
					s = home;
				else if (s.has_prefix ("~/") || s.has_prefix ("~\\"))
					s = Path.build_filename (home, s.substring (2));
			}
			if (user.length > 0)
				s = s.replace ("${USER}", user).replace ("$USER", user);

			/* Expand Windows %ENVVAR% references */
			if (s.contains ("%")) {
				var sb = new StringBuilder.sized (s.length);
				int i = 0;
				while (i < s.length) {
					if (s[i] == '%') {
						int close = s.index_of_char ('%', i + 1);
						if (close > i + 1) {
							string vname = s.substring (i + 1, close - i - 1);
							string? val = lookup_env_ci (vname);
							if (val != null) {
								sb.append (val);
								i = close + 1;
								continue;
							}
						}
					}
					sb.append_c (s[i]);
					i++;
				}
				s = sb.str;
			}
			return s;
		}

		public int get_current_pid ()
		{
			return Win32Bridge.get_current_pid ();
		}

		public void set_process_title (string title) {}

		public string os_release_summary ()
		{
			string? ver = Win32SysBridge.get_os_version ();
			if (ver != null && ver.length > 0)
				return ver;
			return "Windows (Win32 HAL)";
		}

		void on_win32_resume ()
		{
			system_resumed (250);
		}

		void on_win32_ipc_action (int action_code)
		{
			string action = "refresh";
			if (action_code == Win32Bridge.IPC_PREFERENCES)
				action = "preferences";
			else if (action_code == Win32Bridge.IPC_SHORTCUTS)
				action = "shortcuts";
			remote_action_requested ("dock1", action);
		}

		void on_win32_terminate ()
		{
			termination_requested (15);
		}

		public void install_lifecycle_signals ()
		{
			if (lifecycle_installed)
				return;
			lifecycle_installed = true;
			Win32Bridge.set_terminate_callback (on_win32_terminate);
		}
		public void install_session_and_upgrade_watchers ()
		{
			Win32Bridge.set_resume_callback (on_win32_resume);
			Win32Bridge.set_ipc_callback (on_win32_ipc_action);
			// Startup autostart GC: deduplicate HKCU vs HKLM Run entries if both point to this binary
			Win32SysBridge.is_autostart_enabled ();
		}
		public void reexec_self_on_upgrade (string executable_path, string? dock_name) {}

		public void exit_immediately (int status_code)
		{
			Win32Bridge.exit_immediately (status_code);
		}

		/**
		 * Backslash-preserving Windows `CommandLineToArgvW` tokenization grammar:
		 * backslashes are literal path separators unless immediately preceding `"`.
		 */
		public string[] parse_command_argv (string cmdline)
		{
			var args = new Gee.ArrayList<string> ();
			var cur = new StringBuilder ();
			bool in_quotes = false;
			bool has_token = false;
			int len = cmdline.length;
			int i = 0;

			while (i < len) {
				char c = cmdline[i];
				if (!in_quotes && (c == ' ' || c == '\t' || c == '\r' || c == '\n')) {
					if (has_token) {
						args.add (cur.str);
						cur.truncate (0);
						has_token = false;
					}
					i++;
					continue;
				}
				has_token = true;
				if (c == '\\') {
					int bs = 0;
					while (i < len && cmdline[i] == '\\') {
						bs++;
						i++;
					}
					if (i < len && cmdline[i] == '"') {
						for (int k = 0; k < bs / 2; k++)
							cur.append_c ('\\');
						if ((bs % 2) == 1) {
							cur.append_c ('"');
							i++;
						}
					} else {
						for (int k = 0; k < bs; k++)
							cur.append_c ('\\');
					}
					continue;
				}
				if (c == '"') {
					if (in_quotes && i + 1 < len && cmdline[i + 1] == '"') {
						cur.append_c ('"');
						i += 2;
					} else {
						in_quotes = !in_quotes;
						i++;
					}
					continue;
				}
				cur.append_c (c);
				i++;
			}

			if (has_token)
				args.add (cur.str);

			return args.to_array ();
		}

		public void invalidate_process_cache (int pid)
		{
			Win32AppSystem.get_default ().evict_process_cache (pid);
		}

		~Win32BootstrapRuntime ()
		{
			cleanup ();
		}

		public void cleanup ()
		{
			if (lifecycle_installed) {
				Win32Bridge.set_terminate_callback (null);
				lifecycle_installed = false;
			}
			Win32Bridge.set_resume_callback (null);
			Win32Bridge.set_ipc_callback (null);
		}
	}

	/**
	 * Southbound Windows HAL bootstrapper linked exclusively into Windows builds
	 * (`BuildWin.sh` -> `build/wayplank.exe`) via `wayplank_hal_platform_*`.
	 */
	public class WindowsHalBootstrap : GLib.Object
	{
		[CCode (cname = "wayplank_hal_platform_early_runtime")]
		public static IPlatformRuntime early_runtime ()
		{
			Win32SysBridge.handle_path_cli_if_requested ();
			var rt = Win32BootstrapRuntime.get_default ();
			rt.ensure_embedded_schemas_dir ();
			return rt;
		}

		[CCode (cname = "wayplank_hal_platform_early_apps")]
		public static IAppSystem early_apps ()
		{
			return Win32AppSystem.get_default ();
		}

		[CCode (cname = "wayplank_hal_platform_bootstrap")]
		public static void initialize ()
		{
			var rt = Win32BootstrapRuntime.get_default ();
			rt.ensure_embedded_schemas_dir ();
			Win32Shell.ensure_win32_ui_icons_and_css ();

			var telemetry = new Win32Telemetry ();
			var bus = new Win32BusBroker ();

			var caps = new PlatformCapabilities ();
			caps.supports_intelligent_hide = true;
			caps.supports_dodge_maximized = true;
			caps.supports_dodge_all = true;
			caps.supports_dodge_active = true;
			caps.fallback_hide_mode = HideType.DODGE_MAXIMIZED;
			caps.supports_primary_display = true;
			caps.supports_live_thumbnails = true;
			caps.supports_panel_struts = true;
			caps.supports_poof_overlay = true;
			caps.supports_quit_action = true;
			caps.supports_pressure_reveal = false;
			caps.supports_hardware_brightness = telemetry.get_cached_brightness_available ();
			caps.supports_workspace_filtering = (Win32Bridge.has_virtual_desktop_manager () != 0);
			caps.supports_system_tray = true;
			caps.uses_shell_anchored_surfaces = false;
			caps.unsupported_hide_mode_suffix = "";
			caps.workspace_filtering_unavailable_reason = caps.supports_workspace_filtering
				? ""
				: _("Not supported on Windows 7/8 (Virtual Desktops require Windows 10 or newer)");
			caps.fully_supported_summary = "Windows (Win32/DWM)";
			caps.partially_supported_summary = "";

			var win32_backend = new Win32Backend ();
			Hal.bind_display_stack (
				caps,
				new Win32Shell (),
				win32_backend,
				new Win32ThumbnailProvider ()
			);
			Hal.bind_system_stack (
				bus,
				telemetry,
				rt,
				Win32AppSystem.get_default ()
			);
			Hal.bind_tray (new Win32TrayBus ());
			/* Start Win32 window tracking immediately (~2 ms) so Hal.Windows.has_state()
			 * is already true before create_docks() runs, preventing Matcher from launching
			 * a redundant 300-process fallback scan during startup. */
			win32_backend.start ();
			telemetry.start_async_probes ();
		}
	}
}
