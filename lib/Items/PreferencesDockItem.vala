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
	public class PreferencesDockItem : DockItem
	{
		const string ICON_NAMES = "plank;;wayplank;;preferences-other;;configure;;preferences-system";

		public PreferencesDockItem ()
		{
			GLib.Object (Prefs: new DockItemPreferences ());
		}

		public PreferencesDockItem.with_dockitem_file (GLib.File file)
		{
			GLib.Object (Prefs: new DockItemPreferences.with_file (file));
		}

		construct
		{
			Text = _("Preferences");
			Icon = ICON_NAMES;
			Button = PopupButton.RIGHT;
		}

		public override bool is_valid ()
		{
			return true;
		}

		public override bool can_be_removed ()
		{
			return false;
		}

		public override void delete ()
		{
			unowned DockController? dock = get_dock ();
			if (dock != null && dock.prefs.SystemMenuAccess == 4) {
				dock.prefs.SystemMenuAccess = 2;
			}
			base.delete ();
		}

		public void open_preferences ()
		{
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.open_preferences_for_dock (get_dock ());
			else
				Application.get_default ().activate_action ("preferences", null);
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.LEFT) {
				open_preferences ();
				return AnimationType.BOUNCE;
			}

			return AnimationType.NONE;
		}

		class DockletsSubmenuBatcher : GLib.Object
		{
			GLib.WeakRef menu_ref;
			GLib.WeakRef root_menu_ref;
			GLib.WeakRef controller_ref;
			bool applied = false;
			bool root_hooked = false;

			public DockletsSubmenuBatcher (Gtk.Menu submenu, DockController controller)
			{
				menu_ref = GLib.WeakRef (submenu);
				root_menu_ref = GLib.WeakRef (null);
				controller_ref = GLib.WeakRef (controller);

				submenu.cancel.connect (apply_and_close);
			}

			public void on_item_parent_set (Gtk.Widget item, Gtk.Widget? old_parent)
			{
				if (root_hooked)
					return;
				unowned Gtk.Menu? root_menu = item.get_parent () as Gtk.Menu;
				if (root_menu != null) {
					root_hooked = true;
					root_menu_ref.set (root_menu);
					root_menu.hide.connect (apply);
					root_menu.deactivate.connect (apply);
					root_menu.selection_done.connect (apply);
					root_menu.grab_broken_event.connect ((ev) => {
						if (ev.implicit)
							return false;
						var submenu = menu_ref.get () as Gtk.Menu;
						if (ev.grab_window == null && (submenu == null || !submenu.get_visible ()))
							apply_and_close ();
						return false;
					});
				}
			}

			public void apply ()
			{
				if (applied)
					return;
				applied = true;
				var submenu = menu_ref.get () as Gtk.Menu;
				var controller = controller_ref.get () as DockController;
				if (submenu != null && controller != null) {
					var desired = new Gee.HashMap<string, bool> ();
					foreach (var child in submenu.get_children ()) {
						unowned Gtk.CheckMenuItem? check = child as Gtk.CheckMenuItem;
						if (check == null)
							continue;
						unowned string? d_uri = check.get_data<string> ("wayplank-docklet-uri");
						if (d_uri != null && d_uri != "")
							desired.set (d_uri, check.active);
					}
					if (desired.size > 0) {
						var ctrl_weak = GLib.WeakRef (controller);
						GLib.Idle.add (() => {
							var c = ctrl_weak.get () as DockController;
							if (c != null)
								PreferencesDockItem.apply_docklets_snapshot (desired, c);
							return GLib.Source.REMOVE;
						});
					}
				}
			}

			public void apply_and_close ()
			{
				apply ();
				var submenu = menu_ref.get () as Gtk.Menu;
				if (submenu != null && submenu.get_visible ()) {
					submenu.popdown ();
					submenu.deactivate ();
				}
				var root_menu = root_menu_ref.get () as Gtk.Menu;
				if (root_menu != null && root_menu.get_visible ()) {
					root_menu.popdown ();
					root_menu.deactivate ();
				}
			}
		}

		static bool on_docklet_check_button_release (Gtk.Widget widget, Gdk.EventButton event)
		{
			if (event.button == Gdk.BUTTON_PRIMARY || event.button == Gdk.BUTTON_SECONDARY) {
				unowned Gtk.CheckMenuItem? check = widget as Gtk.CheckMenuItem;
				if (check != null && check.sensitive)
					check.active = !check.active;
				return Gdk.EVENT_STOP;
			}
			return Gdk.EVENT_PROPAGATE;
		}

		static bool on_docklet_menu_key_press (Gtk.Widget widget, Gdk.EventKey event)
		{
			if (event.keyval == Gdk.Key.space || event.keyval == Gdk.Key.Return || event.keyval == Gdk.Key.KP_Enter) {
				unowned Gtk.Menu? m = widget as Gtk.Menu;
				unowned Gtk.CheckMenuItem? check = (m != null) ? (m.get_selected_item () as Gtk.CheckMenuItem) : null;
				if (check != null && check.sensitive) {
					check.active = !check.active;
					return Gdk.EVENT_STOP;
				}
			}
			return Gdk.EVENT_PROPAGATE;
		}

		internal static void apply_docklets_snapshot (Gee.HashMap<string, bool> desired, DockController controller)
		{
			unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_provider == null)
				return;

			bool changed = false;
			foreach (var entry in desired.entries) {
				string d_uri = entry.key;
				bool want_active = entry.value;

				if (d_uri == "wayplank://system-tray") {
					if (Hal.Capabilities.supports_system_tray && controller.prefs.ShowTray != want_active) {
						controller.prefs.ShowTray = want_active;
						changed = true;
					}
					continue;
				}

				bool exists = (default_provider.item_for_uri (d_uri) != null);
				if (want_active && !exists) {
					if (default_provider.add_item_with_uri (d_uri))
						changed = true;
				} else if (!want_active && exists) {
					var to_remove = new Gee.ArrayList<DockItem> ();
					foreach (var el in default_provider.Elements) {
						unowned DockItem? item = el as DockItem;
						if (item == null)
							continue;
						if (DockItemProvider.uri_matches (item.Launcher, d_uri) || (d_uri == "docklet://trash" && item is TrashDockItem))
							to_remove.add (item);
					}
					foreach (var di in to_remove) {
						if (default_provider.Elements.contains (di))
							default_provider.remove (di);
						di.delete ();
						changed = true;
					}
				}
			}

			if (!changed)
				return;

			default_provider.refresh_separators ();
			if (controller.renderer != null && controller.renderer.theme != null) {
				controller.update_items ();
				controller.position_manager.update (controller.renderer.theme);
				controller.renderer.reset_buffers ();
				controller.renderer.animated_draw ();
				controller.schedule_serialize_item_positions ();
				if (controller.window != null) {
					controller.window.update_size_and_position ();
					controller.window.update_icon_regions ();
					controller.window.set_input_mask ();
				}
			}
		}

		public static Gtk.MenuItem? create_docklets_submenu_item (DockController? controller)
		{
			if (controller == null)
				return null;
			unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_provider == null)
				return null;

			var docklets_item = DockElement.create_menu_item (_("_Docklets"), "system-run", true);
			var docklets_menu = new Gtk.Menu ();
			DockletMenuEntry[] docklets = {
				{ _("_Trash"), "docklet://trash" },
				{ _("A_pplications Menu"), "docklet://applications" },
				{ _("_Analog Clock"), "docklet://clock" },
				{ _("_Digital Clock"), "docklet://digital-clock" },
				{ _("_Battery"), "docklet://battery" },
				{ _("_CPU / RAM Monitor"), "docklet://cpu" },
				{ _("_Show Desktop"), "docklet://desktop" },
				{ _("_Media Player"), "docklet://mpris" },
				{ _("_Volume Control"), "docklet://volume" },
				{ _("_Screenshot"), "docklet://screenshot" },
				{ _("_Session / Power"), "docklet://session" },
				{ _("_Screen Brightness"), "docklet://brightness" },
				{ _("_Removable Drives"), "docklet://ejector" },
				{ _("_Weather Forecast"), "docklet://weather" },
				{ _("_Network / Wi-Fi"), "docklet://network" },
				{ _("_Do Not Disturb"), "docklet://dnd" },
				{ _("_World Clock"), "docklet://worldclock" }
			};
			foreach (var d in docklets) {
				var c_item = new Gtk.CheckMenuItem.with_mnemonic (d.label);
				c_item.active = (default_provider.item_for_uri (d.uri) != null);
				if (d.uri == "docklet://brightness")
					c_item.sensitive = (Hal.Telemetry.Brightness.is_available () || c_item.active);
				c_item.set_data_full ("wayplank-docklet-uri", d.uri.dup (), GLib.g_free);
				c_item.button_release_event.connect (on_docklet_check_button_release);
				docklets_menu.add (c_item);
				if (d.uri == "docklet://trash") {
					var sep = new Gtk.SeparatorMenuItem ();
					var sep_css = new Gtk.CssProvider ();
					try {
						sep_css.load_from_data (
							"separator { min-height: 3px; margin-top: 3px; margin-bottom: 3px; background-color: alpha(currentColor, 0.28); }"
						);
						sep.get_style_context ().add_provider (sep_css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);
					} catch (Error e) { }
					docklets_menu.add (sep);
				}
			}

			var tray_sep = new Gtk.SeparatorMenuItem ();
			var tray_sep_css = new Gtk.CssProvider ();
			try {
				tray_sep_css.load_from_data (
					"separator { min-height: 3px; margin-top: 3px; margin-bottom: 3px; background-color: alpha(currentColor, 0.28); }"
				);
				tray_sep.get_style_context ().add_provider (tray_sep_css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);
			} catch (Error e) { }
			docklets_menu.add (tray_sep);

			var tray_item = new Gtk.CheckMenuItem.with_label (_("System Tray"));
			tray_item.active = controller.prefs.ShowTray;
			tray_item.sensitive = Hal.Capabilities.supports_system_tray;
			tray_item.set_data_full ("wayplank-docklet-uri", "wayplank://system-tray".dup (), GLib.g_free);
			tray_item.button_release_event.connect (on_docklet_check_button_release);
			docklets_menu.add (tray_item);

			docklets_menu.key_press_event.connect (on_docklet_menu_key_press);

			var batcher = new DockletsSubmenuBatcher (docklets_menu, controller);
			docklets_item.set_data<DockletsSubmenuBatcher> ("wayplank-docklets-batcher", batcher);
			docklets_item.parent_set.connect (batcher.on_item_parent_set);

			docklets_menu.add (new Gtk.SeparatorMenuItem ());
			var apply_item = DockElement.create_menu_item (_("_Apply"), "emblem-ok-symbolic;;dialog-ok-apply;;gtk-apply", true);
			apply_item.activate.connect (batcher.apply_and_close);
			apply_item.button_release_event.connect ((ev) => {
				if (ev.button == Gdk.BUTTON_PRIMARY || ev.button == Gdk.BUTTON_SECONDARY) {
					batcher.apply_and_close ();
					return Gdk.EVENT_STOP;
				}
				return Gdk.EVENT_PROPAGATE;
			});
			docklets_menu.add (apply_item);

			docklets_menu.show_all ();
			docklets_item.set_submenu (docklets_menu);
			return docklets_item;
		}

		public static void append_full_system_menu (DockController? controller, Gee.ArrayList<Gtk.MenuItem> items)
		{
			var ctrl_ref = GLib.WeakRef (controller);
			items.add (new Gtk.SeparatorMenuItem ());

			var docklets_item = create_docklets_submenu_item (controller);
			if (docklets_item != null) {
				items.add (docklets_item);
			}

			var add_folder_item = DockElement.create_menu_item (_("Add _Folder..."), "folder-new", true);
			add_folder_item.sensitive = (controller != null && !controller.prefs.LockItems);
			add_folder_item.activate.connect (() => {
				DockFolderDialogs.show_add_folder_dialog (ctrl_ref.get () as DockController);
			});
			items.add (add_folder_item);

			var new_dock_item = DockElement.create_menu_item (_("Open _Dock..."), "list-add", true);
			new_dock_item.sensitive = (AbstractMain.app_instance != null && AbstractMain.app_instance.get_dock_count () < DockPreferences.MAX_DOCK_SLOTS);
			new_dock_item.activate.connect (() => {
				DockFolderDialogs.show_new_dock_dialog (ctrl_ref.get () as DockController);
			});
			items.add (new_dock_item);

			items.add (new Gtk.SeparatorMenuItem ());

			var pref_item = DockElement.create_menu_item (_("_Preferences..."), "preferences-system", true);
			pref_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController);
				else
					Application.get_default ().activate_action ("preferences", null);
			});
			items.add (pref_item);

			var appearance_item = DockElement.create_menu_item (_("_Appearance..."), "preferences-desktop-theme", true);
			appearance_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController, "grid_appearance");
				else
					Application.get_default ().activate_action ("preferences-appearance", null);
			});
			items.add (appearance_item);

			var behaviour_item = DockElement.create_menu_item (_("_Behaviour..."), "preferences-desktop", true);
			behaviour_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController, "grid_behaviour");
				else
					Application.get_default ().activate_action ("preferences-behaviour", null);
			});
			items.add (behaviour_item);

			var apps_item = DockElement.create_menu_item (_("A_pplications..."), "applications-other", true);
			apps_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController, "grid_windows");
				else
					Application.get_default ().activate_action ("preferences-applications", null);
			});
			items.add (apps_item);

			var docklets_tab_item = DockElement.create_menu_item (_("_Docklets..."), "preferences-plugin", true);
			docklets_tab_item.activate.connect (() => {
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.open_preferences_for_dock (ctrl_ref.get () as DockController, "grid_docklets");
				else
					Application.get_default ().activate_action ("preferences-docklets", null);
			});
			items.add (docklets_tab_item);

			var shortcuts_item = DockElement.create_menu_item (_("_Shortcuts & Gestures..."), "help-browser");
			shortcuts_item.activate.connect (() => Application.get_default ().activate_action ("shortcuts", null));
			items.add (shortcuts_item);

			var guide_item = DockElement.create_menu_item (_("User Guide..."), "help-browser", true);
			guide_item.activate.connect (() => Application.get_default ().activate_action ("guide", null));
			items.add (guide_item);

			var report_item = DockElement.create_menu_item (_("Report a _Bug Online..."), "tools-report-bug");
			report_item.activate.connect (() => Application.get_default ().activate_action ("help", null));
			items.add (report_item);

			var about_item = DockElement.create_menu_item (_("_About"), "help-about", true);
			about_item.activate.connect (() => Application.get_default ().activate_action ("about", null));
			items.add (about_item);

			if (controller != null && controller.name != "dock1") {
				items.add (new Gtk.SeparatorMenuItem ());
				var close_dock_item = DockElement.create_menu_item (_("_Close This Dock"), "window-close", true);
				close_dock_item.activate.connect (() => {
					var target = ctrl_ref.get () as DockController;
					if (target != null) {
						var close_ref = GLib.WeakRef (target);
						GLib.Idle.add (() => {
							var d = close_ref.get () as DockController;
							if (AbstractMain.app_instance != null && d != null)
								AbstractMain.app_instance.close_dock (d);
							return GLib.Source.REMOVE;
						});
					}
				});
				items.add (close_dock_item);
			}

			if (Hal.Capabilities.supports_quit_action) {
				items.add (new Gtk.SeparatorMenuItem ());

				var quit_item = DockElement.create_menu_item (_("_Quit"), "application-exit", true);
				quit_item.activate.connect (() => Application.get_default ().activate_action ("quit", null));
				items.add (quit_item);
			}
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();
			append_full_system_menu (get_dock (), items);
			return items;
		}
	}
}
