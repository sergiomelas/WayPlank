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
	 * Lightweight Windows implementation of `ITrayBus` (`hal/Windows/`).
	 *
	 * Windows keeps the native `Shell_NotifyIcon` table private inside `explorer.exe`
	 * with no public Win32/COM enumeration API. Rather than injecting DLLs or adding
	 * a second identity engine, this driver reuses `Win32AppSystem` (installed app
	 * cache + `scan_user_processes`) and `Hal.Windows` (visible top-level windows)
	 * to surface running installed background apps that currently have 0 visible
	 * taskbar windows. Clicking an icon launches/activates its `.lnk` so single-instance
	 * background apps (Telegram, Discord, Steam, Spotify, OneDrive, OBS, PowerToys,
	 * KeePassXC, etc.) cleanly bring their main window to the foreground.
	 */
	public class Win32TrayBus : GLib.Object, ITrayBus
	{
		static Win32WeakHolder? active_tray_instance = null;

		bool started = false;
		bool app_index_dirty = true;
		uint refresh_debounce_id = 0U;
		bool scan_in_flight = false;
		bool scan_rescan_needed = false;
		ulong windows_signal_id = 0UL;
		ulong apps_signal_id = 0UL;
		ulong resume_signal_id = 0UL;
		IPlatformRuntime? connected_runtime = null;
		string win_dir_prefix = "c:\\windows\\";

		Gee.HashMap<string, AppDescriptor> apps_by_exe = new Gee.HashMap<string, AppDescriptor> ();
		Gee.HashMap<string, AppDescriptor> apps_by_aumid = new Gee.HashMap<string, AppDescriptor> ();
		Gee.HashMap<string, TrayItemInfo> items = new Gee.HashMap<string, TrayItemInfo> ();
		Gee.HashMap<string, string> launch_uris = new Gee.HashMap<string, string> ();
		Gee.HashMap<string, int> item_pids = new Gee.HashMap<string, int> ();
		Gee.HashMap<int, void*> watched_pids = new Gee.HashMap<int, void*> ();

		construct
		{
			string? windir = Environment.get_variable ("SystemRoot");
			if (windir != null && windir.strip ().length > 0) {
				string clean = windir.strip ().down ().replace ("/", "\\");
				if (!clean.has_suffix ("\\"))
					clean += "\\";
				win_dir_prefix = clean;
			}
		}

		~Win32TrayBus ()
		{
			cleanup ();
		}

		static void on_watched_pid_exited (int pid)
		{
			if (active_tray_instance == null)
				return;
			var self = (Win32TrayBus?) active_tray_instance.get_obj ();
			if (self == null || !self.started)
				return;
			if (self.watched_pids.has_key (pid)) {
				void* h = self.watched_pids.get (pid);
				self.watched_pids.unset (pid);
				if (h != null)
					Win32SysBridge.unwatch_pid_exit (h);
			}
			self.schedule_refresh (50U);
		}

		void clear_pid_watchers ()
		{
			foreach (var entry in watched_pids.entries) {
				if (entry.value != null)
					Win32SysBridge.unwatch_pid_exit (entry.value);
			}
			watched_pids.clear ();
		}

		void sync_pid_watchers ()
		{
			var live_pids = new Gee.HashSet<int> ();
			foreach (int p in item_pids.values) {
				if (p > 0)
					live_pids.add (p);
			}
			var stale = new Gee.ArrayList<int> ();
			foreach (int p in watched_pids.keys) {
				if (!live_pids.contains (p))
					stale.add (p);
			}
			foreach (int p in stale) {
				void* h = watched_pids.get (p);
				watched_pids.unset (p);
				if (h != null)
					Win32SysBridge.unwatch_pid_exit (h);
			}
			foreach (int p in live_pids) {
				if (!watched_pids.has_key (p)) {
					void* h = Win32SysBridge.watch_pid_exit (p, on_watched_pid_exited);
					if (h != null)
						watched_pids.set (p, h);
				}
			}
		}

		void on_windows_state_changed ()
		{
			schedule_refresh (400U);
		}

		void on_system_resumed (uint delay_ms)
		{
			schedule_refresh (400U);
		}

		public void start ()
		{
			if (started)
				return;
			started = true;
			app_index_dirty = true;
			active_tray_instance = new Win32WeakHolder (this);

			windows_signal_id = Hal.Windows.state_changed.connect (on_windows_state_changed);
			apps_signal_id = Win32AppSystem.get_default ().apps_changed.connect (on_apps_changed);
			var rt = Hal.Runtime;
			if (rt != null) {
				connected_runtime = rt;
				resume_signal_id = rt.system_resumed.connect (on_system_resumed);
			}

			trigger_async_refresh ();
		}

		public void cleanup ()
		{
			started = false;
			scan_rescan_needed = false;
			if (refresh_debounce_id != 0U) {
				GLib.Source.remove (refresh_debounce_id);
				refresh_debounce_id = 0U;
			}
			clear_pid_watchers ();
			if (active_tray_instance != null && active_tray_instance.get_obj () == this)
				active_tray_instance = null;
			if (windows_signal_id != 0UL) {
				GLib.SignalHandler.disconnect (Hal.Windows, windows_signal_id);
				windows_signal_id = 0UL;
			}
			if (apps_signal_id != 0UL) {
				GLib.SignalHandler.disconnect (Win32AppSystem.get_default (), apps_signal_id);
				apps_signal_id = 0UL;
			}
			if (resume_signal_id != 0UL && connected_runtime != null) {
				connected_runtime.disconnect (resume_signal_id);
				resume_signal_id = 0UL;
			}
			connected_runtime = null;
			apps_by_exe.clear ();
			apps_by_aumid.clear ();
			items.clear ();
			launch_uris.clear ();
			item_pids.clear ();
		}

		public Gee.List<string> list_items ()
		{
			var list = new Gee.ArrayList<string> ();
			list.add_all (items.keys);
			list.sort ();
			return list;
		}

		public TrayItemInfo? get_item (string key)
		{
			return items[key];
		}

		public void activate (string key)
		{
			string? uri = launch_uris[key];
			if (uri != null && uri.length > 0)
				Win32AppSystem.get_default ().launch_app (uri, new string[0]);
		}

		public void secondary_activate (string key)
		{
			activate (key);
		}

		public void scroll (string key, int delta, bool horizontal)
		{
		}

		public TrayMenuNode? get_menu (string key)
		{
			if (!items.has_key (key))
				return null;
			var root = new TrayMenuNode ();
			var open_node = new TrayMenuNode ();
			open_node.id = 1;
			open_node.label = _("_Open");
			open_node.icon_name = "window-new";
			open_node.enabled = true;
			open_node.visible = true;
			root.children.add (open_node);

			var sep = new TrayMenuNode ();
			sep.id = 0;
			sep.is_separator = true;
			sep.visible = true;
			root.children.add (sep);

			var quit_node = new TrayMenuNode ();
			quit_node.id = 2;
			quit_node.label = _("_Quit");
			quit_node.icon_name = "application-exit";
			quit_node.enabled = item_pids.has_key (key) && item_pids.get (key) > 0;
			quit_node.visible = true;
			root.children.add (quit_node);
			return root;
		}

		public void menu_clicked (string key, int id)
		{
			if (id == 1) {
				activate (key);
			} else if (id == 2 && item_pids.has_key (key)) {
				int pid = item_pids.get (key);
				if (pid > 0 && Win32AppBridge.quit_process (pid) != 0)
					schedule_refresh (300U);
			}
		}

		void on_apps_changed ()
		{
			app_index_dirty = true;
			schedule_refresh (400U);
		}

		void schedule_refresh (uint delay_ms = 400U)
		{
			if (!started)
				return;
			if (refresh_debounce_id != 0U) {
				GLib.Source.remove (refresh_debounce_id);
				refresh_debounce_id = 0U;
			}
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			refresh_debounce_id = GLib.Timeout.add (delay_ms, () => {
				var self = (Win32TrayBus?) weak_self.get ();
				if (self == null || !self.started)
					return GLib.Source.REMOVE;
				self.refresh_debounce_id = 0U;
				self.trigger_async_refresh ();
				return GLib.Source.REMOVE;
			});
		}

		static bool is_excluded_system_aumid (string alow)
		{
			if (alow.has_prefix ("windows.") || alow.has_prefix ("microsoftwindows."))
				return true;
			string[] builtin_prefixes = {
				"microsoft.windowscalculator",
				"microsoft.windows.photos",
				"microsoft.windowscamera",
				"microsoft.windowsstore",
				"microsoft.windowsnotepad",
				"microsoft.paint",
				"microsoft.screensketch",
				"microsoft.windowsalarms",
				"microsoft.windowsfeedbackhub",
				"microsoft.windowssoundrecorder",
				"microsoft.windowsterminal",
				"microsoft.gethelp",
				"microsoft.getstarted",
				"microsoft.yourphone",
				"microsoft.sechealthui",
				"microsoft.bingweather",
				"microsoft.bingnews",
				"microsoft.zunevideo",
				"microsoft.zunemusic",
				"microsoft.microsoftstickynotes",
				"microsoft.todos",
				"microsoft.desktopappinstaller",
				"microsoft.startexperiencesapp",
				"microsoft.widgetsplatformruntime",
				"microsoft.xboxgamingoverlay",
				"microsoft.people",
				"microsoft.windowscommunicationsapps"
			};
			foreach (unowned string pfx in builtin_prefixes) {
				if (alow.has_prefix (pfx))
					return true;
			}
			return false;
		}

		static string extract_exe_basename (string path)
		{
			if (path.length == 0)
				return "";
			int bs = path.last_index_of_char ('\\');
			int fs = path.last_index_of_char ('/');
			int sep = int.max (bs, fs);
			string base_name = (sep >= 0) ? path.substring (sep + 1) : path;
			return base_name.strip ().down ();
		}

		static bool is_excluded_exe (string exe_lower, string full_path_lower, string win_dir_pfx)
		{
			if (exe_lower.length == 0 || !exe_lower.has_suffix (".exe"))
				return true;
			if (full_path_lower.length > 0 && full_path_lower.has_prefix (win_dir_pfx))
				return true;

			switch (exe_lower) {
			// Self & dock processes
			case "wayplank.exe":
			case "plank.exe":
			// Web browsers (often keep headless Startup Boost / background workers alive)
			case "msedge.exe":
			case "msedge_proxy.exe":
			case "chrome.exe":
			case "chrome_proxy.exe":
			case "chromium.exe":
			case "brave.exe":
			case "brave_proxy.exe":
			case "vivaldi.exe":
			case "opera.exe":
			case "firefox.exe":
			case "waterfox.exe":
			case "librewolf.exe":
			case "zen.exe":
			case "thorium.exe":
			case "arc.exe":
			// OS shells, terminals & generic script/runtime wrappers
			case "explorer.exe":
			case "cmd.exe":
			case "powershell.exe":
			case "pwsh.exe":
			case "conhost.exe":
			case "wt.exe":
			case "windowsterminal.exe":
			case "wscript.exe":
			case "cscript.exe":
			case "mshta.exe":
			case "rundll32.exe":
			case "mmc.exe":
			case "regedit.exe":
			case "taskmgr.exe":
			case "msiexec.exe":
			case "javaw.exe":
			case "java.exe":
			case "python.exe":
			case "pythonw.exe":
			case "node.exe":
			case "git.exe":
			case "ssh.exe":
			case "bash.exe":
			case "wsl.exe":
				return true;
			default:
				return false;
			}
		}

		void rebuild_app_index ()
		{
			apps_by_exe.clear ();
			apps_by_aumid.clear ();
			var app_sys = Win32AppSystem.get_default ();
			foreach (var app in app_sys.discover_installed_apps (false)) {
				if (!app.is_launchable || app.is_nodisplay || app.is_hidden || app.uri.length == 0)
					continue;
				if (app.uri.down ().has_prefix ("aumid://")) {
					string aumid_key = app.uri.substring (8).strip ().down ();
					if (aumid_key.length > 0 && !is_excluded_system_aumid (aumid_key) && !apps_by_aumid.has_key (aumid_key))
						apps_by_aumid.set (aumid_key, app);
					continue;
				}
				if (app.exec_command.length == 0)
					continue;
				string exec_low = app.exec_command.down ();
				// Skip web-app/PWA shortcuts so they never claim their host browser executable
				if (exec_low.contains ("--app-id=") || exec_low.contains ("--app="))
					continue;
				var argv = Hal.Runtime.parse_command_argv (app.exec_command);
				if (argv.length == 0)
					continue;
				string exe_full = argv[0].strip ();
				string exe_base = extract_exe_basename (exe_full);
				string exe_full_low = exe_full.down ().replace ("/", "\\");
				if (is_excluded_exe (exe_base, exe_full_low, win_dir_prefix))
					continue;
				if (!apps_by_exe.has_key (exe_base))
					apps_by_exe.set (exe_base, app);
			}
			app_index_dirty = false;
		}

		static bool is_worker_pid (int pid)
		{
			if (pid <= 0)
				return true;
			string? cmd = null;
			string? cwd = null;
			if (Win32AppBridge.get_process_cmdline_and_cwd (pid, out cmd, out cwd) != 0 && cmd != null) {
				string low = cmd.down ();
				if (low.contains ("--type=") || low.contains ("crashpad") || low.contains ("--utility-sub-type="))
					return true;
			}
			return false;
		}

		void trigger_async_refresh ()
		{
			if (!started)
				return;
			if (scan_in_flight) {
				scan_rescan_needed = true;
				return;
			}
			if (app_index_dirty || (apps_by_exe.size == 0 && apps_by_aumid.size == 0))
				rebuild_app_index ();

			var visible_exes = new Gee.HashSet<string> ();
			var visible_aumids = new Gee.HashSet<string> ();
			foreach (var win in Hal.Windows.get_windows ()) {
				string wexe = extract_exe_basename (win.Executable);
				if (wexe.length > 0)
					visible_exes.add (wexe);
				if (win.DesktopFileName.length > 0)
					visible_aumids.add (win.DesktopFileName.down ());
			}

			var snap_exes = new Gee.HashMap<string, AppDescriptor> ();
			foreach (var e in apps_by_exe.entries)
				snap_exes.set (e.key, e.value);
			var snap_aumids = new Gee.HashMap<string, AppDescriptor> ();
			foreach (var e in apps_by_aumid.entries)
				snap_aumids.set (e.key, e.value);

			scan_in_flight = true;
			scan_rescan_needed = false;
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			string win_pfx = win_dir_prefix;

			new Thread<void*> ("wayplank-tray-scan", () => {
				Win32AppBridge.set_thread_low_priority ();
				var active_bg = new Gee.HashMap<string, AppDescriptor> ();
				var active_pids = new Gee.HashMap<string, int> ();
				var pid_is_worker = new Gee.HashMap<string, bool> ();

				// Enumerate directly via Win32AppBridge (zero mutation of Win32AppSystem caches
				// and zero PEB reads on excluded or already-visible processes).
				Win32AppBridge.enum_processes ((pid, exe_name, exe_path) => {
					if (pid <= 0 || exe_path.length == 0)
						return;
					string full_low = exe_path.down ().replace ("/", "\\");
					string exe_base = extract_exe_basename (exe_path);
					if (is_excluded_exe (exe_base, full_low, win_pfx))
						return;
					// Visible apps (including MSIX/Store apps whose DesktopFileName may be empty)
					// must NEVER be surfaced as background tray icons.
					if (visible_exes.contains (exe_base))
						return;

					if (snap_exes.has_key (exe_base)) {
						bool worker = is_worker_pid (pid);
						if (!active_bg.has_key (exe_base)) {
							active_bg.set (exe_base, snap_exes[exe_base]);
							active_pids.set (exe_base, pid);
							pid_is_worker.set (exe_base, worker);
						} else if (pid_is_worker.get (exe_base) && !worker) {
							active_pids.set (exe_base, pid);
							pid_is_worker.set (exe_base, false);
						}
						return;
					}
					if (snap_aumids.size > 0) {
						string? aumid = Win32AppBridge.get_process_aumid (pid);
						if (aumid != null && aumid.length > 0) {
							string alow = aumid.down ();
							if (!visible_aumids.contains (alow) && snap_aumids.has_key (alow)) {
								string ukey = "aumid:" + alow;
								bool worker = is_worker_pid (pid);
								if (!active_bg.has_key (ukey)) {
									active_bg.set (ukey, snap_aumids[alow]);
									active_pids.set (ukey, pid);
									pid_is_worker.set (ukey, worker);
								} else if (pid_is_worker.get (ukey) && !worker) {
									active_pids.set (ukey, pid);
									pid_is_worker.set (ukey, false);
								}
							}
						}
					}
				});

				GLib.Idle.add (() => {
					var self = (Win32TrayBus?) weak_self.get ();
					if (self == null)
						return GLib.Source.REMOVE;
					self.scan_in_flight = false;
					if (self.started) {
						self.apply_scan_results (active_bg, active_pids);
						if (self.scan_rescan_needed) {
							self.scan_rescan_needed = false;
							self.trigger_async_refresh ();
						}
					}
					return GLib.Source.REMOVE;
				});
				return null;
			});
		}

		void apply_scan_results (Gee.HashMap<string, AppDescriptor> active_bg, Gee.HashMap<string, int> active_pids)
		{
			if (!started)
				return;
			var app_sys = Win32AppSystem.get_default ();

			// Emit removals first
			var removed = new Gee.ArrayList<string> ();
			foreach (var existing_key in items.keys) {
				if (!active_bg.has_key (existing_key))
					removed.add (existing_key);
			}
			foreach (var k in removed) {
				items.unset (k);
				launch_uris.unset (k);
				item_pids.unset (k);
				item_removed (k);
			}

			// Emit additions or updates for backgrounded installed apps
			foreach (var entry in active_bg.entries) {
				string k = entry.key;
				var app = entry.value;
				int pid = active_pids.has_key (k) ? active_pids.get (k) : 0;
				string title = (app.display_name.length > 0) ? app.display_name : k;

				if (items.has_key (k)) {
					item_pids.set (k, pid);
					var cur = items.get (k);
					if (cur != null && (cur.title != title || cur.icon_name != app.icon_token)) {
						cur.title = title;
						cur.tooltip = title;
						cur.icon_name = app.icon_token;
						if (app.icon_token.length > 0)
							cur.icon_pixbuf = app_sys.load_native_icon (app.icon_token, 64);
						item_changed (k);
					}
					continue;
				}

				var info = new TrayItemInfo ();
				info.key = k;
				info.id = app.base_id;
				info.title = title;
				info.tooltip = title;
				info.status = "Active";
				info.icon_name = app.icon_token;
				if (app.icon_token.length > 0)
					info.icon_pixbuf = app_sys.load_native_icon (app.icon_token, 64);
				info.has_menu = true;
				info.item_is_menu = false;

				items.set (k, info);
				launch_uris.set (k, app.uri);
				item_pids.set (k, pid);
				item_added (k);
			}
			sync_pid_watchers ();
		}
	}
}
