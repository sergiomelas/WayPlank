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
	class Win32DesktopThemeBus : GLib.Object, IDesktopThemeBus
	{
		bool last_prefer_dark = false;
		bool initialized = false;

		construct
		{
			bool dark = false;
			if (query_prefer_dark (out dark)) {
				last_prefer_dark = dark;
				initialized = true;
			}
			Win32Bridge.set_theme_callback (on_win32_theme_event);
		}

		~Win32DesktopThemeBus ()
		{
			cleanup ();
		}

		void on_win32_theme_event ()
		{
			bool dark = false;
			if (query_prefer_dark (out dark)) {
				if (!initialized || dark != last_prefer_dark) {
					initialized = true;
					last_prefer_dark = dark;
					color_scheme_changed ();
				}
			}
		}

		public bool query_prefer_dark (out bool prefer_dark)
		{
			int val = 0;
			int ok = Win32SysBridge.query_prefer_dark (out val);
			prefer_dark = (val != 0);
			return ok != 0;
		}

		public double get_font_scale_factor ()
		{
			return Win32SysBridge.query_font_scale_factor ();
		}

		public void cleanup ()
		{
			Win32Bridge.set_theme_callback (null);
		}
	}

	class Win32MediaController : GLib.Object, IMediaController
	{
		public bool has_event_subscription () { return false; }

		public bool probe_players_sync (out Gee.ArrayList<MediaPlayerInfo> players)
		{
			var list = new Gee.ArrayList<MediaPlayerInfo> ();
			int ok = Win32MediaBridge.probe_players ((player_id, identity, fallback_name, status, title, artist, can_pause, is_browser, owner_pid) => {
				var info = new MediaPlayerInfo ();
				info.player_id = player_id;
				info.identity = identity;
				info.fallback_app_name = fallback_name;
				info.status = status;
				info.title = title;
				info.artist = artist;
				info.can_pause = (can_pause != 0);
				info.is_browser = (is_browser != 0);
				int resolved_pid = owner_pid;
				if (resolved_pid <= 0) {
					string hint = (fallback_name.length > 0) ? fallback_name : identity;
					if (hint.length > 0)
						resolved_pid = Win32AppSystem.get_default ().find_pid_by_app_hint (hint, title);
				}
				info.owner_pid = resolved_pid;
				list.add (info);
			});
			players = list;
			return (ok != 0);
		}

		public bool pause_player_sync (string player_id)
		{
			return Win32MediaBridge.send_command (player_id, "pause") != 0;
		}

		public bool send_player_command_sync (string player_id, string command)
		{
			return Win32MediaBridge.send_command (player_id, command) != 0;
		}

		public void cleanup () {}
	}

	class Win32WeakHolder : GLib.Object
	{
		GLib.WeakRef wref;

		public Win32WeakHolder (GLib.Object obj)
		{
			wref = GLib.WeakRef (obj);
		}

		public GLib.Object? get_obj ()
		{
			return wref.get ();
		}
	}

	class Win32NotificationBus : GLib.Object, INotificationBus
	{
		static Win32WeakHolder? active_instance = null;
		bool watcher_active = false;
		bool last_inhibited = false;
		bool fallback_override = false;
		bool fallback_state = false;
		bool is_cleaned_up = false;

		construct
		{
			last_inhibited = (Win32SysBridge.query_dnd_inhibited () != 0);
			active_instance = new Win32WeakHolder (this);
			watcher_active = (Win32SysBridge.set_dnd_callback (on_os_dnd_changed) != 0);
		}

		~Win32NotificationBus ()
		{
			cleanup ();
		}

		void emit_dnd_if_changed (bool next, bool force_emit = false)
		{
			if (is_cleaned_up)
				return;
			if (!force_emit && next == last_inhibited)
				return;
			last_inhibited = next;
			dnd_state_changed (next);
			show_launcher_badges_changed ();
		}

		static void on_os_dnd_changed (int inhibited)
		{
			if (active_instance == null)
				return;
			var self = (Win32NotificationBus?) active_instance.get_obj ();
			if (self == null || self.is_cleaned_up)
				return;
			bool next = (inhibited != 0);
			self.fallback_override = false;
			self.emit_dnd_if_changed (next);
		}

		// Cached O(1) read (Pitfall #8: never perform registry/WNF syscalls inside render loop).
		public bool show_launcher_badges { get { return !last_inhibited; } }
		public bool has_instant_dnd_settings () { return true; }
		public bool has_push_dnd_subscription () { return watcher_active; }

		public bool get_instant_dnd_inhibited ()
		{
			bool os_dnd = (Win32SysBridge.query_dnd_inhibited () != 0);
			if (!fallback_override)
				return os_dnd;
			return os_dnd || fallback_state;
		}

		public bool probe_dnd_inhibited_sync ()
		{
			bool cur = get_instant_dnd_inhibited ();
			if (cur != last_inhibited && !is_cleaned_up) {
				GLib.WeakRef weak_self = GLib.WeakRef (this);
				GLib.Idle.add (() => {
					var self = (Win32NotificationBus?) weak_self.get ();
					if (self != null && !self.is_cleaned_up)
						self.emit_dnd_if_changed (cur);
					return GLib.Source.REMOVE;
				});
			}
			return cur;
		}

		public void inhibit_dnd ()
		{
			if (Win32SysBridge.set_dnd_inhibited (1) != 0) {
				fallback_override = false;
			} else {
				fallback_override = true;
				fallback_state = true;
			}
			emit_dnd_if_changed (true, true);
		}

		public void uninhibit_dnd ()
		{
			if (Win32SysBridge.set_dnd_inhibited (0) != 0) {
				fallback_override = false;
			} else {
				fallback_override = true;
				fallback_state = false;
			}
			emit_dnd_if_changed (false, true);
		}

		public void send_toast (string summary, string body, string icon_name)
		{
			Win32SysBridge.send_toast (summary, body, icon_name);
		}

		public void cleanup ()
		{
			if (is_cleaned_up)
				return;
			is_cleaned_up = true;
			watcher_active = false;
			active_instance = null;
			Win32SysBridge.set_dnd_callback (null);
			Win32SysBridge.toast_cleanup ();
		}
	}

	class Win32AppMenuBus : GLib.Object, IAppMenuBus
	{
		static Gee.HashMap<string, string> load_profile_names_for_browser (BrowserFamily family)
		{
			var map = new Gee.HashMap<string, string> ();
			foreach (var ls_path in Hal.Apps.get_browser_local_state_paths (family)) {
				try {
					var parser = new Json.Parser ();
					parser.load_from_file (ls_path);
					var root = parser.get_root ();
					if (root == null || root.get_node_type () != Json.NodeType.OBJECT)
						continue;
					var obj = root.get_object ();
					if (!obj.has_member ("profile"))
						continue;
					var prof_node = obj.get_member ("profile");
					if (prof_node == null || prof_node.get_node_type () != Json.NodeType.OBJECT)
						continue;
					var prof_obj = prof_node.get_object ();
					if (prof_obj == null || !prof_obj.has_member ("info_cache"))
						continue;
					var cache_node = prof_obj.get_member ("info_cache");
					if (cache_node == null || cache_node.get_node_type () != Json.NodeType.OBJECT)
						continue;
					var cache_obj = cache_node.get_object ();
					if (cache_obj == null)
						continue;
					foreach (var dir_key in cache_obj.get_members ()) {
						var entry_node = cache_obj.get_member (dir_key);
						if (entry_node == null || entry_node.get_node_type () != Json.NodeType.OBJECT)
							continue;
						var entry = entry_node.get_object ();
						if (entry != null && entry.has_member ("name")) {
							var name_node = entry.get_member ("name");
							if (name_node != null && name_node.get_node_type () == Json.NodeType.VALUE) {
								string? name = name_node.get_string ();
								if (name != null && name.strip ().length > 0)
									map.set (dir_key.down (), name.strip ());
							}
						}
					}
				} catch (Error e) {}
			}
			return map;
		}

		static string extract_profile_dir_from_cmdline (string cmdline)
		{
			if (cmdline.length == 0)
				return "";
			var argv = Hal.Runtime.parse_command_argv (cmdline);
			foreach (var arg in argv) {
				if (arg.down ().has_prefix ("--profile-directory="))
					return arg.substring (20).strip ();
			}
			return "";
		}

		static BrowserFamily? browser_family_for_app_id (string low_app)
		{
			switch (low_app) {
			case "chrome": return BrowserFamily.CHROME;
			case "msedge": return BrowserFamily.EDGE;
			case "brave": return BrowserFamily.BRAVE;
			case "vivaldi": return BrowserFamily.VIVALDI;
			case "opera": return BrowserFamily.OPERA;
			case "chromium": return BrowserFamily.CHROMIUM;
			default: return null;
			}
		}

		static string resolve_window_profile_label (
			WindowInfo w,
			Gee.HashMap<int, Gee.HashMap<string, string>> family_cache,
			string[]? known_profile_labels
		)
		{
			string prof_dir = extract_profile_dir_from_cmdline (w.Cmdline);
			if (prof_dir.length == 0)
				return "";

			string low_app = w.ApplicationId.down ();
			string resolved = prof_dir;
			BrowserFamily? fam = browser_family_for_app_id (low_app);
			if (fam != null) {
				int fkey = (int) fam;
				if (!family_cache.has_key (fkey))
					family_cache.set (fkey, load_profile_names_for_browser (fam));
				var names = family_cache.get (fkey);
				if (names != null && names.has_key (prof_dir.down ()))
					resolved = names.get (prof_dir.down ());
			}

			if (known_profile_labels != null) {
				foreach (var known in known_profile_labels) {
					if (known.down () == resolved.down () || known.down () == prof_dir.down ()) {
						resolved = known;
						break;
					}
				}
			}
			return resolved;
		}

		public Gee.ArrayList<string> query_ordered_window_profile_labels (int pid, string[]? known_profile_labels = null)
		{
			var labels = new Gee.ArrayList<string> ();
			if (pid <= 0)
				return labels;

			var family_cache = new Gee.HashMap<int, Gee.HashMap<string, string>> ();
			foreach (var w in Hal.Windows.get_windows ()) {
				if (w.Pid != pid)
					continue;
				string resolved = resolve_window_profile_label (w, family_cache, known_profile_labels);
				if (resolved.length > 0)
					labels.add (resolved);
			}
			return labels;
		}

		public string query_profile_label_at_token (int pid, string menu_token, string[]? known_profile_labels = null)
		{
			string tok = menu_token.strip ().down ();
			if (tok.length > 0) {
				var family_cache = new Gee.HashMap<int, Gee.HashMap<string, string>> ();
				foreach (var w in Hal.Windows.get_windows ()) {
					if (w.Id.down () == tok && (pid <= 0 || w.Pid == pid)) {
						string resolved = resolve_window_profile_label (w, family_cache, known_profile_labels);
						if (resolved.length > 0)
							return resolved;
					}
				}
			}
			var list = query_ordered_window_profile_labels (pid, known_profile_labels);
			return list.size > 0 ? list[0] : "";
		}

		public void cleanup () {}
	}

	class Win32DockIpcServer : GLib.Object, IDockIpcServer
	{
		static int next_server_id = 1;
		static Gee.HashMap<int, Win32WeakHolder>? active_servers = null;

		int server_id = 0;
		void* native_handle = null;
		IDockIpcTarget? target = null;
		bool is_disposed = false;

		public Win32DockIpcServer (IDockIpcTarget ipc_target)
		{
			target = ipc_target;
			if (active_servers == null)
				active_servers = new Gee.HashMap<int, Win32WeakHolder> ();
			server_id = next_server_id++;
			active_servers.set (server_id, new Win32WeakHolder (this));
			string dock_name = ipc_target.get_ipc_dock_name ();
			if (dock_name.length == 0)
				dock_name = "dock1";
			native_handle = Win32SysBridge.ipc_server_start (server_id, dock_name, on_ipc_request);
		}

		~Win32DockIpcServer ()
		{
			dispose_ipc ();
		}

		static string on_ipc_request (int sid, string request)
		{
			if (active_servers == null || !active_servers.has_key (sid))
				return "ERR";
			var holder = active_servers.get (sid);
			if (holder == null)
				return "ERR";
			var self = (Win32DockIpcServer?) holder.get_obj ();
			if (self == null || self.is_disposed || self.target == null)
				return "ERR";
			return self.handle_request (request);
		}

		string handle_request (string raw)
		{
			string req = raw.strip ();
			if (req == "GET_COUNT")
				return "OK:%d".printf (target.ipc_get_item_count ());
			if (req == "GET_PERSISTENT")
				return "OK:" + string.joinv ("\n", target.ipc_get_persistent_applications ());
			if (req == "GET_TRANSIENT")
				return "OK:" + string.joinv ("\n", target.ipc_get_transient_applications ());
			if (req.has_prefix ("ADD ")) {
				string uri = req.substring (4).strip ();
				return target.ipc_add_item (uri) ? "OK:1" : "OK:0";
			}
			if (req.has_prefix ("REMOVE ")) {
				string uri = req.substring (7).strip ();
				return target.ipc_remove_item (uri) ? "OK:1" : "OK:0";
			}
			if (req.has_prefix ("HOVER ")) {
				string uri = req.substring (6).strip ();
				int x = 0, y = 0;
				Gtk.PositionType pos = Gtk.PositionType.BOTTOM;
				if (target.ipc_get_hover_position (uri, out x, out y, out pos))
					return "OK:%d,%d,%d".printf (x, y, (int) pos);
				return "ERR";
			}
			return "ERR";
		}

		public void dispose_ipc ()
		{
			if (is_disposed)
				return;
			is_disposed = true;
			if (active_servers != null && server_id != 0)
				active_servers.unset (server_id);
			if (native_handle != null) {
				Win32SysBridge.ipc_server_stop (native_handle);
				native_handle = null;
			}
			target = null;
		}
	}

	class Win32DockIpcClient : GLib.Object, IDockIpcClient
	{
		string dock_name = "dock1";
		bool is_cleaned_up = false;

		~Win32DockIpcClient ()
		{
			cleanup ();
		}

		public bool is_connected {
			get {
				if (is_cleaned_up)
					return false;
				return Win32SysBridge.ipc_client_is_connected (dock_name) != 0;
			}
		}

		public bool add_item (string uri)
		{
			if (is_cleaned_up || uri.length == 0)
				return false;
			string? resp = null;
			return Win32SysBridge.ipc_client_call (dock_name, "ADD " + uri, out resp) != 0 && resp == "OK:1";
		}

		public bool remove_item (string uri)
		{
			if (is_cleaned_up || uri.length == 0)
				return false;
			string? resp = null;
			return Win32SysBridge.ipc_client_call (dock_name, "REMOVE " + uri, out resp) != 0 && resp == "OK:1";
		}

		public int get_count ()
		{
			if (is_cleaned_up)
				return -1;
			string? resp = null;
			if (Win32SysBridge.ipc_client_call (dock_name, "GET_COUNT", out resp) == 0 || resp == null || !resp.has_prefix ("OK:"))
				return -1;
			return int.parse (resp.substring (3));
		}

		public string[]? get_persistent_applications ()
		{
			if (is_cleaned_up)
				return null;
			string? resp = null;
			if (Win32SysBridge.ipc_client_call (dock_name, "GET_PERSISTENT", out resp) == 0 || resp == null || !resp.has_prefix ("OK:"))
				return null;
			string payload = resp.substring (3);
			if (payload.length == 0)
				return {};
			return payload.split ("\n");
		}

		public string[]? get_transient_applications ()
		{
			if (is_cleaned_up)
				return null;
			string? resp = null;
			if (Win32SysBridge.ipc_client_call (dock_name, "GET_TRANSIENT", out resp) == 0 || resp == null || !resp.has_prefix ("OK:"))
				return null;
			string payload = resp.substring (3);
			if (payload.length == 0)
				return {};
			return payload.split ("\n");
		}

		public bool get_hover_position (string uri, out int x, out int y, out Gtk.PositionType dock_position)
		{
			x = 0;
			y = 0;
			dock_position = Gtk.PositionType.BOTTOM;
			if (is_cleaned_up || uri.length == 0)
				return false;
			string? resp = null;
			if (Win32SysBridge.ipc_client_call (dock_name, "HOVER " + uri, out resp) == 0 || resp == null || !resp.has_prefix ("OK:"))
				return false;
			string[] parts = resp.substring (3).split (",");
			if (parts.length != 3)
				return false;
			x = int.parse (parts[0]);
			y = int.parse (parts[1]);
			dock_position = (Gtk.PositionType) int.parse (parts[2]);
			return true;
		}

		public void cleanup ()
		{
			is_cleaned_up = true;
		}
	}

	/**
	 * Native Windows implementation of `IBusBackend`.
	 */
	public class Win32BusBroker : GLib.Object, IBusBackend
	{
		Win32DockIpcClient ipc_client = new Win32DockIpcClient ();
		Win32MediaController media = new Win32MediaController ();
		Win32NotificationBus notifications = new Win32NotificationBus ();
		Win32DesktopThemeBus theme = new Win32DesktopThemeBus ();
		ILauncherBadgeBus badges = new NullLauncherBadgeBus ();
		Win32AppMenuBus app_menu = new Win32AppMenuBus ();

		public IDockIpcServer create_dock_ipc_server (IDockIpcTarget target)
		{
			return new Win32DockIpcServer (target);
		}

		public IDockIpcClient DockIpcClient { get { return ipc_client; } }
		public IMediaController Media { get { return media; } }
		public INotificationBus Notifications { get { return notifications; } }
		public IDesktopThemeBus Theme { get { return theme; } }
		public ILauncherBadgeBus Badges { get { return badges; } }
		public IAppMenuBus AppMenu { get { return app_menu; } }

		~Win32BusBroker ()
		{
			cleanup ();
		}

		public void cleanup ()
		{
			ipc_client.cleanup ();
			app_menu.cleanup ();
			theme.cleanup ();
			media.cleanup ();
			notifications.cleanup ();
		}
	}
}
