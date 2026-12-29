//
//  Copyright (C) 2026-2027 Sergio Melas
//  Copyright (C) 2026 sfs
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
	 * Minimal `org.kde.StatusNotifierWatcher`, exported only when no other watcher
	 * (sfwbar, waybar, KDE, ...) runs on the session bus.
	 */
	[DBus (name = "org.kde.StatusNotifierWatcher")]
	public class StatusNotifierWatcherObject : GLib.Object
	{
		internal unowned StatusNotifierHost host;
		Gee.HashSet<string> registered_hosts = new Gee.HashSet<string> ();

		public signal void status_notifier_item_registered (string service);
		public signal void status_notifier_item_unregistered (string service);
		public signal void status_notifier_host_registered ();
		public signal void status_notifier_host_unregistered ();

		public string[] registered_status_notifier_items {
			owned get { return host.registered_specs (); }
		}

		public bool is_status_notifier_host_registered {
			get { return true; }
		}

		public int protocol_version {
			get { return 0; }
		}

		public void register_status_notifier_item (string service, GLib.BusName sender) throws GLib.DBusError, GLib.IOError
		{
			// Ayatana items pass only an object path, KDE items pass a bus name
			string spec = service.has_prefix ("/") ? (string) sender + service : service;
			// Announce the same string as RegisteredStatusNotifierItems and ItemUnregistered:
			// hosts such as sfwbar match ItemUnregistered against it to remove the item
			if (host.add_item (spec))
				status_notifier_item_registered (StatusNotifierHost.key_for_spec (spec));
		}

		public void register_status_notifier_host (string service) throws GLib.DBusError, GLib.IOError
		{
			string clean = service.strip ();
			if (clean.length > 0 && registered_hosts.add (clean))
				status_notifier_host_registered ();
		}

		internal void unregister_host (string name)
		{
			if (registered_hosts.remove (name))
				status_notifier_host_unregistered ();
		}

		internal void clear_hosts ()
		{
			registered_hosts.clear ();
		}
	}

	/**
	 * Southbound StatusNotifierItem host + dbusmenu reader (`ITrayBus`).
	 */
	public class StatusNotifierHost : GLib.Object, ITrayBus
	{
		const string WATCHER_NAME = "org.kde.StatusNotifierWatcher";
		const string WATCHER_PATH = "/StatusNotifierWatcher";
		const string ITEM_IFACE = "org.kde.StatusNotifierItem";
		const string MENU_IFACE = "com.canonical.dbusmenu";
		const string DEFAULT_ITEM_PATH = "/StatusNotifierItem";
		const int CALL_TIMEOUT_MS = 2000;
		// shortcut: menus are read synchronously on right click; switch to async popup if a client ever stalls the dock
		const int MENU_TIMEOUT_MS = 350;
		const int MAX_PIXMAP_DIM = 512;

		class Entry
		{
			public string bus = "";
			public string path = "";
			public string owner = "";
			public string menu_path = "";
			public TrayItemInfo info = new TrayItemInfo ();
			public bool announced = false;
			public uint refresh_id = 0U;
		}

		static StatusNotifierHost? instance = null;

		public static StatusNotifierHost get_default ()
		{
			if (instance == null)
				instance = new StatusNotifierHost ();
			return instance;
		}

		DBusConnection? conn = null;
		Cancellable? cancellable = null;
		bool started = false;
		string host_name = "";
		uint host_name_id = 0U;
		uint watch_id = 0U;
		uint watcher_name_id = 0U;
		uint watcher_reg_id = 0U;
		uint watcher_signal_sub = 0U;
		uint item_signal_sub = 0U;
		ulong owner_handler = 0UL;
		StatusNotifierWatcherObject? own_watcher = null;
		Gee.HashMap<string, Entry> entries = new Gee.HashMap<string, Entry> ();
		Gee.ArrayList<string> order = new Gee.ArrayList<string> ();

		public void start ()
		{
			if (started)
				return;
			var broker = DbusBroker.get_default ();
			conn = broker.get_session_bus ();
			if (conn == null)
				return;
			started = true;
			cancellable = new Cancellable ();

			host_name = "org.kde.StatusNotifierHost-%d".printf (Hal.Runtime.get_current_pid ());
			host_name_id = broker.own_session_name (host_name, BusNameOwnerFlags.NONE, null, null, null);
			item_signal_sub = conn.signal_subscribe (null, ITEM_IFACE, null, null, null,
				DBusSignalFlags.NONE, on_item_signal);
			owner_handler = broker.session_name_owner_changed.connect (on_owner_changed);
			watch_id = broker.watch_session_name (WATCHER_NAME, BusNameWatcherFlags.NONE,
				on_watcher_appeared, on_watcher_vanished);
		}

		void on_watcher_appeared (DBusConnection c, string name, string owner)
		{
			if (!started || conn == null)
				return;
			if (own_watcher != null && owner == c.get_unique_name ())
				return;

			if (watcher_signal_sub != 0U) {
				c.signal_unsubscribe (watcher_signal_sub);
				watcher_signal_sub = 0U;
			}
			watcher_signal_sub = c.signal_subscribe (owner, WATCHER_NAME, null, WATCHER_PATH, null,
				DBusSignalFlags.NONE, on_watcher_signal);

			var cancel = cancellable;
			c.call.begin (WATCHER_NAME, WATCHER_PATH, WATCHER_NAME, "RegisterStatusNotifierHost",
				new Variant ("(s)", host_name), null, DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
					try {
						c.call.end (res);
					} catch (Error e) {
						debug ("StatusNotifierHost: RegisterStatusNotifierHost failed: %s", e.message);
					}
				});

			c.call.begin (WATCHER_NAME, WATCHER_PATH, "org.freedesktop.DBus.Properties", "Get",
				new Variant ("(ss)", WATCHER_NAME, "RegisteredStatusNotifierItems"),
				new VariantType ("(v)"), DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
					try {
						var reply = c.call.end (res);
						if (!started || cancellable != cancel)
							return;
						var list = reply.get_child_value (0).get_variant ();
						if (list.is_of_type (VariantType.STRING_ARRAY))
							foreach (unowned string spec in list.get_strv ())
								add_item (spec);
					} catch (Error e) {
						debug ("StatusNotifierHost: cannot list items: %s", e.message);
					}
				});
		}

		void on_watcher_vanished (DBusConnection c, string name)
		{
			if (!started || conn == null)
				return;
			if (watcher_signal_sub != 0U && conn != null) {
				conn.signal_unsubscribe (watcher_signal_sub);
				watcher_signal_sub = 0U;
			}
			// Items re-register with whichever watcher appears next, so start from scratch
			foreach (var key in order.to_array ())
				remove_key (key);

			if (own_watcher == null && watcher_name_id == 0U && conn != null)
				become_watcher ();
		}

		void become_watcher ()
		{
			own_watcher = new StatusNotifierWatcherObject ();
			own_watcher.host = this;
			try {
				watcher_reg_id = conn.register_object (WATCHER_PATH, own_watcher);
			} catch (IOError e) {
				warning ("StatusNotifierHost: cannot export watcher: %s", e.message);
				own_watcher = null;
				return;
			}
			watcher_name_id = DbusBroker.get_default ().own_session_name (WATCHER_NAME, BusNameOwnerFlags.NONE,
				null, null, (c, name) => {
					// Another watcher won the name; fall back to being a plain host
					drop_own_watcher ();
				});
		}

		void drop_own_watcher ()
		{
			if (watcher_reg_id != 0U && conn != null) {
				conn.unregister_object (watcher_reg_id);
				watcher_reg_id = 0U;
			}
			if (watcher_name_id != 0U) {
				DbusBroker.get_default ().unown_name (watcher_name_id);
				watcher_name_id = 0U;
			}
			own_watcher = null;
		}

		void on_watcher_signal (DBusConnection c, string? sender, string path, string iface, string signal_name, Variant parameters)
		{
			if (!started || conn == null)
				return;
			if (!parameters.is_of_type (new VariantType ("(s)")))
				return;
			string spec = parameters.get_child_value (0).get_string ();
			if (signal_name == "StatusNotifierItemRegistered")
				add_item (spec);
			else if (signal_name == "StatusNotifierItemUnregistered")
				remove_key (key_for_spec (spec));
		}

		internal static string key_for_spec (string spec)
		{
			int slash = spec.index_of_char ('/');
			return (slash < 0) ? spec + DEFAULT_ITEM_PATH : spec;
		}

		internal string[] registered_specs ()
		{
			return order.to_array ();
		}

		internal bool add_item (string spec)
		{
			if (spec == "" || conn == null)
				return false;
			string key = key_for_spec (spec);
			if (entries.has_key (key))
				return false;

			int slash = key.index_of_char ('/');
			var entry = new Entry ();
			entry.bus = key.substring (0, slash);
			entry.path = key.substring (slash);
			entry.info.key = key;
			entries[key] = entry;
			order.add (key);

			if (entry.bus.has_prefix (":")) {
				entry.owner = entry.bus;
			} else {
				var c = conn;
				var cancel = cancellable;
				c.call.begin ("org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "GetNameOwner",
					new Variant ("(s)", entry.bus), new VariantType ("(s)"), DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
						try {
							var owner_str = c.call.end (res).get_child_value (0).get_string ();
							if (started && cancellable == cancel)
								entry.owner = owner_str;
						} catch (Error e) { }
					});
			}

			refresh (key);
			return true;
		}

		void remove_key (string key)
		{
			var entry = entries[key];
			if (entry == null)
				return;
			if (entry.refresh_id != 0U)
				Source.remove (entry.refresh_id);
			entries.unset (key);
			order.remove (key);
			if (own_watcher != null)
				own_watcher.status_notifier_item_unregistered (key);
			if (entry.announced)
				item_removed (key);
		}

		void on_owner_changed (string name, string old_owner, string new_owner)
		{
			if (!started || new_owner != "")
				return;
			if (own_watcher != null)
				own_watcher.unregister_host (name);
			foreach (var key in order.to_array ()) {
				var e = entries[key];
				if (e != null && (e.bus == name || e.owner == name))
					remove_key (key);
			}
		}

		void on_item_signal (DBusConnection c, string? sender, string path, string iface, string signal_name, Variant parameters)
		{
			if (!started)
				return;
			foreach (var e in entries.values) {
				if (e.path == path && (e.bus == sender || e.owner == sender)) {
					schedule_refresh (e);
					return;
				}
			}
		}

		void schedule_refresh (Entry e)
		{
			if (e.refresh_id != 0U)
				return;
			string key = e.info.key;
			e.refresh_id = Timeout.add (100, () => {
				var cur = entries[key];
				if (cur != null) {
					cur.refresh_id = 0U;
					refresh (key);
				}
				return Source.REMOVE;
			});
		}

		void refresh (string key)
		{
			var e = entries[key];
			if (e == null || conn == null || !started)
				return;
			var c = conn;
			var cancel = cancellable;
			c.call.begin (e.bus, e.path, "org.freedesktop.DBus.Properties", "GetAll",
				new Variant ("(s)", ITEM_IFACE), new VariantType ("(a{sv})"), DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
					Variant reply;
					try {
						reply = c.call.end (res);
					} catch (Error err) {
						debug ("StatusNotifierHost: GetAll failed for %s: %s", key, err.message);
						return;
					}
					if (!started || cancellable != cancel)
						return;
					var cur = entries[key];
					if (cur == null)
						return;
					apply_properties (cur, reply.get_child_value (0));
					if (!cur.announced) {
						cur.announced = true;
						item_added (key);
					} else {
						item_changed (key);
					}
				});
		}

		static string prop_string (Variant props, string name)
		{
			var v = props.lookup_value (name, null);
			if (v == null)
				return "";
			if (v.is_of_type (VariantType.STRING) || v.is_of_type (VariantType.OBJECT_PATH))
				return v.get_string ();
			return "";
		}

		void apply_properties (Entry e, Variant props)
		{
			var info = e.info;
			info.id = prop_string (props, "Id");
			info.title = prop_string (props, "Title");
			info.status = prop_string (props, "Status");
			info.icon_name = prop_string (props, "IconName");
			info.attention_icon_name = prop_string (props, "AttentionIconName");
			info.icon_theme_path = prop_string (props, "IconThemePath");
			info.icon_pixbuf = pixbuf_from_pixmaps (props.lookup_value ("IconPixmap", null));
			info.attention_pixbuf = pixbuf_from_pixmaps (props.lookup_value ("AttentionIconPixmap", null));

			info.tooltip = "";
			var tip = props.lookup_value ("ToolTip", null);
			if (tip != null && tip.is_of_type (new VariantType ("(sa(iiay)ss)"))) {
				string tip_title = tip.get_child_value (2).get_string ();
				string tip_text = tip.get_child_value (3).get_string ();
				info.tooltip = (tip_text != "" && tip_title != "") ? tip_title + "\n" + tip_text : tip_title + tip_text;
			}

			// libayatana-appindicator items have no ItemIsMenu and no Activate: they are menu-only
			var is_menu = props.lookup_value ("ItemIsMenu", VariantType.BOOLEAN);
			info.item_is_menu = (is_menu != null) ? is_menu.get_boolean ()
				: (info.item_is_menu || e.path.has_prefix ("/org/ayatana/NotificationItem/"));
			e.menu_path = prop_string (props, "Menu");
			if (e.menu_path == "/")
				e.menu_path = "";
			info.has_menu = (e.menu_path != "");
		}

		// SNI pixmaps are ARGB32 in network byte order; pick the largest one
		static Gdk.Pixbuf? pixbuf_from_pixmaps (Variant? v)
		{
			if (v == null || !v.is_of_type (new VariantType ("a(iiay)")))
				return null;
			Variant? best = null;
			int best_w = 0, best_h = 0;
			for (size_t i = 0; i < v.n_children (); i++) {
				var child = v.get_child_value (i);
				int w = child.get_child_value (0).get_int32 ();
				int h = child.get_child_value (1).get_int32 ();
				if (w > 0 && h > 0 && w <= MAX_PIXMAP_DIM && h <= MAX_PIXMAP_DIM
					&& (int64) w * h > (int64) best_w * best_h) {
					best = child;
					best_w = w;
					best_h = h;
				}
			}
			if (best == null)
				return null;

			var bytes = best.get_child_value (2).get_data_as_bytes ();
			unowned uint8[] src = bytes.get_data ();
			size_t n = (size_t) best_w * best_h * 4;
			if (src.length < n)
				return null;
			var dst = new uint8[n];
			for (size_t p = 0; p < n; p += 4) {
				dst[p] = src[p + 1];
				dst[p + 1] = src[p + 2];
				dst[p + 2] = src[p + 3];
				dst[p + 3] = src[p];
			}
			return new Gdk.Pixbuf.from_bytes (new Bytes.take ((owned) dst), Gdk.Colorspace.RGB, true, 8, best_w, best_h, best_w * 4);
		}

		public Gee.List<string> list_items ()
		{
			var result = new Gee.ArrayList<string> ();
			foreach (var key in order)
				if (entries[key].announced)
					result.add (key);
			return result;
		}

		public TrayItemInfo? get_item (string key)
		{
			var e = entries[key];
			return (e != null && e.announced) ? e.info : null;
		}

		void call_item (string key, string method, Variant args)
		{
			var e = entries[key];
			if (e == null || conn == null || !started)
				return;
			var c = conn;
			var cancel = cancellable;
			c.call.begin (e.bus, e.path, ITEM_IFACE, method, args, null, DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
				try {
					c.call.end (res);
				} catch (Error err) {
					if (!started || cancellable != cancel)
						return;
					debug ("StatusNotifierHost: %s failed for %s: %s", method, key, err.message);
					// Items without Activate behave as menu-only from now on (KDE does the same)
					var cur = entries[key];
					if (method == "Activate" && err is DBusError.UNKNOWN_METHOD && cur != null
						&& cur.menu_path != "" && !cur.info.item_is_menu) {
						cur.info.item_is_menu = true;
						item_changed (key);
					}
				}
			});
		}

		public void activate (string key)
		{
			call_item (key, "Activate", new Variant ("(ii)", 0, 0));
		}

		public void secondary_activate (string key)
		{
			call_item (key, "SecondaryActivate", new Variant ("(ii)", 0, 0));
		}

		public void scroll (string key, int delta, bool horizontal)
		{
			call_item (key, "Scroll", new Variant ("(is)", delta, horizontal ? "horizontal" : "vertical"));
		}

		public TrayMenuNode? get_menu (string key)
		{
			var e = entries[key];
			if (e == null || e.menu_path == "" || conn == null || !started)
				return null;
			try {
				conn.call_sync (e.bus, e.menu_path, MENU_IFACE, "AboutToShow", new Variant ("(i)", 0),
					null, DBusCallFlags.NO_AUTO_START, MENU_TIMEOUT_MS, cancellable);
			} catch (Error err) {
				if (err is IOError.TIMED_OUT || err is IOError.CANCELLED) {
					debug ("StatusNotifierHost: AboutToShow timed out for %s", key);
					return null;
				}
			}
			try {
				var reply = conn.call_sync (e.bus, e.menu_path, MENU_IFACE, "GetLayout",
					new Variant.tuple ({ new Variant.int32 (0), new Variant.int32 (-1), new Variant.strv ({}) }),
					new VariantType ("(u(ia{sv}av))"), DBusCallFlags.NO_AUTO_START, MENU_TIMEOUT_MS, cancellable);
				return parse_menu_node (reply.get_child_value (1));
			} catch (Error err) {
				debug ("StatusNotifierHost: GetLayout failed for %s: %s", key, err.message);
				return null;
			}
		}

		static TrayMenuNode parse_menu_node (Variant v)
		{
			var node = new TrayMenuNode ();
			node.id = v.get_child_value (0).get_int32 ();
			var props = v.get_child_value (1);
			node.is_separator = (prop_string (props, "type") == "separator");
			node.label = prop_string (props, "label");
			node.icon_name = prop_string (props, "icon-name");
			node.toggle_type = prop_string (props, "toggle-type");
			var enabled = props.lookup_value ("enabled", VariantType.BOOLEAN);
			node.enabled = (enabled == null || enabled.get_boolean ());
			var visible = props.lookup_value ("visible", VariantType.BOOLEAN);
			node.visible = (visible == null || visible.get_boolean ());
			var state = props.lookup_value ("toggle-state", VariantType.INT32);
			node.toggle_state = (state == null) ? -1 : state.get_int32 ();
			var icon_data = props.lookup_value ("icon-data", new VariantType ("ay"));
			if (icon_data != null) {
				var loader = new Gdk.PixbufLoader ();
				bool closed = false;
				try {
					loader.write_bytes (icon_data.get_data_as_bytes ());
					loader.close ();
					closed = true;
					node.icon_pixbuf = loader.get_pixbuf ();
				} catch (Error err) {
					if (!closed) {
						try { loader.close (); } catch (Error e2) { }
					}
				}
			}

			var children = v.get_child_value (2);
			for (size_t i = 0; i < children.n_children (); i++) {
				var child = children.get_child_value (i).get_variant ();
				if (child.is_of_type (new VariantType ("(ia{sv}av)")))
					node.children.add (parse_menu_node (child));
			}
			return node;
		}

		public void menu_clicked (string key, int id)
		{
			var e = entries[key];
			if (e == null || e.menu_path == "" || conn == null || !started)
				return;
			var args = new Variant.tuple ({
				new Variant.int32 (id),
				new Variant.string ("clicked"),
				new Variant.variant (new Variant.int32 (0)),
				new Variant.uint32 (0)
			});
			var c = conn;
			var cancel = cancellable;
			c.call.begin (e.bus, e.menu_path, MENU_IFACE, "Event", args, null, DBusCallFlags.NO_AUTO_START, CALL_TIMEOUT_MS, cancel, (obj, res) => {
				try {
					c.call.end (res);
				} catch (Error err) { }
			});
		}

		~StatusNotifierHost ()
		{
			cleanup ();
		}

		public void cleanup ()
		{
			if (!started)
				return;
			started = false;
			if (own_watcher != null)
				own_watcher.clear_hosts ();
			if (cancellable != null) {
				cancellable.cancel ();
				cancellable = null;
			}
			var broker = DbusBroker.get_default ();
			if (owner_handler != 0UL) {
				broker.disconnect (owner_handler);
				owner_handler = 0UL;
			}
			if (watch_id != 0U) {
				broker.unwatch_name (watch_id);
				watch_id = 0U;
			}
			drop_own_watcher ();
			if (host_name_id != 0U) {
				broker.unown_name (host_name_id);
				host_name_id = 0U;
			}
			if (conn != null) {
				if (item_signal_sub != 0U)
					conn.signal_unsubscribe (item_signal_sub);
				if (watcher_signal_sub != 0U)
					conn.signal_unsubscribe (watcher_signal_sub);
			}
			item_signal_sub = 0U;
			watcher_signal_sub = 0U;
			foreach (var e in entries.values)
				if (e.refresh_id != 0U)
					Source.remove (e.refresh_id);
			entries.clear ();
			order.clear ();
			conn = null;
		}
	}
}
