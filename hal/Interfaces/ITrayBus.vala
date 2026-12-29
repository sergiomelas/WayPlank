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
	 * Snapshot of one system tray icon (`Hal.Tray`).
	 */
	public class TrayItemInfo : GLib.Object
	{
		/** Stable key of the item for the lifetime of the owning process. */
		public string key = "";
		/** Application-provided id (e.g. "nm-applet"), may be empty. */
		public string id = "";
		public string title = "";
		/** "Passive", "Active" or "NeedsAttention". */
		public string status = "";
		public string icon_name = "";
		public string attention_icon_name = "";
		/** Extra icon theme directory supplied by the application, may be empty. */
		public string icon_theme_path = "";
		public Gdk.Pixbuf? icon_pixbuf = null;
		public Gdk.Pixbuf? attention_pixbuf = null;
		public string tooltip = "";
		/** The item only provides a menu, so a primary click should open it. */
		public bool item_is_menu = false;
		public bool has_menu = false;
	}

	/**
	 * One entry of a tray icon menu.
	 */
	public class TrayMenuNode : GLib.Object
	{
		public int id = 0;
		public string label = "";
		public string icon_name = "";
		public Gdk.Pixbuf? icon_pixbuf = null;
		public bool enabled = true;
		public bool visible = true;
		public bool is_separator = false;
		/** "", "checkmark" or "radio". */
		public string toggle_type = "";
		/** 1 checked, 0 unchecked, -1 indeterminate. */
		public int toggle_state = -1;
		public Gee.ArrayList<TrayMenuNode> children = new Gee.ArrayList<TrayMenuNode> ();
	}

	/**
	 * Northbound system tray host (`Hal.Tray`).
	 */
	public interface ITrayBus : GLib.Object
	{
		public signal void item_added (string key);
		public signal void item_removed (string key);
		public signal void item_changed (string key);

		/** Starts tracking tray icons; safe to call repeatedly. */
		public abstract void start ();
		public abstract Gee.List<string> list_items ();
		public abstract TrayItemInfo? get_item (string key);
		public abstract void activate (string key);
		public abstract void secondary_activate (string key);
		public abstract void scroll (string key, int delta, bool horizontal);
		/** Returns the current menu of the item, blocking for a short bounded time. */
		public abstract TrayMenuNode? get_menu (string key);
		public abstract void menu_clicked (string key, int id);
		public abstract void cleanup ();
	}

	internal class NullTrayBus : GLib.Object, ITrayBus
	{
		public void start () {}
		public Gee.List<string> list_items () { return new Gee.ArrayList<string> (); }
		public TrayItemInfo? get_item (string key) { return null; }
		public void activate (string key) {}
		public void secondary_activate (string key) {}
		public void scroll (string key, int delta, bool horizontal) {}
		public TrayMenuNode? get_menu (string key) { return null; }
		public void menu_clicked (string key, int id) {}
		public void cleanup () {}
	}
}
