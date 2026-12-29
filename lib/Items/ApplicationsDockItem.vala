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
	 * Classic Plank "Applications" docklet: a plain menu of installed
	 * applications grouped into category submenus.
	 */
	public class ApplicationsDockItem : DockItem
	{
		public const string ICON_NAMES = "start-here;;gnome-applications;;gnome-main-menu;;applications-other";

		struct Category
		{
			public unowned string key;
			public unowned string name;
			public unowned string icon;
		}

		struct CategoryAlias
		{
			public unowned string from;
			public unowned string to;
			public bool authoritative;
		}

		// Categories and mapping follow the sfwbar "appmenu" module (GPL-3.0-or-later):
		// every app lands in exactly one category, unmatched apps go to Accessories.
		const Category[] CATEGORIES = {
			{ "Settings", N_("Settings"), "preferences-system" },
			{ "Multimedia", N_("Sound & Video"), "applications-multimedia" },
			{ "Accessibility", N_("Universal Access"), "preferences-desktop-accessibility" },
			{ "Development", N_("Programming"), "applications-development" },
			{ "Education", N_("Education"), "applications-science" },
			{ "Games", N_("Games"), "applications-games" },
			{ "Graphics", N_("Graphics"), "applications-graphics" },
			{ "Network", N_("Internet"), "applications-internet" },
			{ "Office", N_("Office"), "applications-office" },
			{ "System", N_("System Tools"), "applications-system" },
			{ "Utility", N_("Accessories"), "applications-accessories" }
		};
		const int DEFAULT_CATEGORY = 10;

		const CategoryAlias[] ALIASES = {
			{ "AudioVideo", "Multimedia", true },
			{ "Building", "Development", true },
			{ "Debugger", "Development", true },
			{ "IDE", "Development", true },
			{ "GUIDesigner", "Development", true },
			{ "Profiling", "Development", true },
			{ "RevisionControl", "Development", true },
			{ "Translation", "Development", true },
			{ "Calendar", "Office", true },
			{ "ContactManagement", "Office", true },
			{ "Database", "Office", true },
			{ "Dictionary", "Office", true },
			{ "Chart", "Office", true },
			{ "Email", "Office", false },
			{ "Finance", "Office", true },
			{ "FlowChart", "Office", true },
			{ "PDA", "Office", true },
			{ "ProjectManagement", "Office", false },
			{ "Presentation", "Office", true },
			{ "Spreadsheet", "Office", true },
			{ "WordProcessor", "Office", true },
			{ "2DGraphics", "Graphics", true },
			{ "VectorGraphics", "Graphics", true },
			{ "RasterGraphics", "Graphics", true },
			{ "3DGraphics", "Graphics", true },
			{ "Scanning", "Graphics", true },
			{ "OCR", "Graphics", true },
			{ "Photography", "Graphics", false },
			{ "Publishing", "Graphics", false },
			{ "Viewer", "Graphics", false },
			{ "TextTools", "Utility", true },
			{ "DesktopSettings", "Settings", true },
			{ "HardwareSettings", "Settings", true },
			{ "Printing", "Settings", true },
			{ "PackageManager", "Settings", true },
			{ "Dialup", "Network", true },
			{ "InstantMessaging", "Network", true },
			{ "Chat", "Network", true },
			{ "IRCClient", "Network", true },
			{ "FileTransfer", "Network", true },
			{ "HamRadio", "Network", false },
			{ "News", "Network", true },
			{ "P2P", "Network", true },
			{ "RemoteAccess", "Network", true },
			{ "Telephony", "Network", true },
			{ "TelephonyTools", "Utility", true },
			{ "VideoConference", "Network", true },
			{ "WebBrowser", "Network", true },
			{ "WebDevelopment", "Development", false },
			{ "Midi", "Multimedia", true },
			{ "Mixer", "Multimedia", true },
			{ "Sequencer", "Multimedia", true },
			{ "Tuner", "Multimedia", true },
			{ "TV", "Multimedia", true },
			{ "AudioVideoEditing", "Multimedia", true },
			{ "Player", "Multimedia", true },
			{ "Recorder", "Multimedia", true },
			{ "DiscBurning", "Multimedia", true },
			{ "ActionGame", "Game", true },
			{ "AdventureGame", "Game", true },
			{ "ArcadeGame", "Game", true },
			{ "BoardGame", "Game", true },
			{ "BlocksGame", "Game", true },
			{ "CardGame", "Game", true },
			{ "KidsGame", "Game", true },
			{ "LogicGame", "Game", true },
			{ "RolePlaying", "Game", true },
			{ "Simulation", "Game", true },
			{ "SportsGame", "Game", true },
			{ "StrategyGame", "Game", true },
			{ "Art", "Education", true },
			{ "Construction", "Education", true },
			{ "Music", "Multimedia", false },
			{ "Languages", "Education", true },
			{ "Science", "Education", true },
			{ "ArtificialIntelligence", "Education", true },
			{ "Astronomy", "Education", true },
			{ "Biology", "Education", true },
			{ "Chemistry", "Education", true },
			{ "ComputerScience", "Education", true },
			{ "DataVisualization", "Education", true },
			{ "Economy", "Education", true },
			{ "Electricity", "Education", true },
			{ "Geography", "Education", true },
			{ "Geology", "Education", true },
			{ "Geoscience", "Education", true },
			{ "History", "Education", true },
			{ "ImageProcessing", "Education", true },
			{ "Literature", "Education", true },
			{ "Math", "Education", true },
			{ "NumericalAnalysis", "Education", true },
			{ "MedicalSoftware", "Education", true },
			{ "Physics", "Education", true },
			{ "Robotics", "Education", true },
			{ "Sports", "Education", true },
			{ "ParallelComputing", "Education", true },
			{ "Amusement", "Game", true },
			{ "Archiving", "Utility", true },
			{ "Compression", "Utility", true },
			{ "Electronics", "Education", true },
			{ "Emulator", "System", true },
			{ "Engineering", "Education", true },
			{ "FileTools", "Utility", false },
			{ "FileManager", "System", false },
			{ "TerminalEmulator", "System", true },
			{ "Filesystem", "System", true },
			{ "Monitor", "System", true },
			{ "Security", "System", true },
			{ "Calculator", "Utility", true },
			{ "Clock", "Utility", false },
			{ "TextEditor", "Utility", false },
			{ "Core", "Utility", true },
		};

		public ApplicationsDockItem ()
		{
			GLib.Object (Prefs: new DockItemPreferences ());
		}

		public ApplicationsDockItem.with_dockitem_file (GLib.File file)
		{
			GLib.Object (Prefs: new DockItemPreferences.with_file (file));
		}

		construct
		{
			Text = _("Applications");
			Icon = ICON_NAMES;
			Button = PopupButton.LEFT | PopupButton.RIGHT;
		}

		public override bool is_valid ()
		{
			return true;
		}

		// sfwbar compares a category token as a case-insensitive prefix of the known names
		static int main_category (string token)
		{
			string t = token.down ();
			for (int i = 0; i < CATEGORIES.length; i++)
				if (CATEGORIES[i].key.down ().has_prefix (t))
					return i;
			return -1;
		}

		static int category_of (AppDescriptor app)
		{
			int fallback = -1;
			foreach (string token in app.categories) {
				if (token == "")
					continue;
				int direct = main_category (token);
				if (direct >= 0)
					return direct;
				string t = token.down ();
				foreach (var alias in ALIASES) {
					if (!alias.from.down ().has_prefix (t))
						continue;
					int mapped = main_category (alias.to);
					if (mapped < 0)
						continue;
					if (alias.authoritative)
						return mapped;
					fallback = mapped;
				}
			}
			return (fallback >= 0) ? fallback : DEFAULT_CATEGORY;
		}

		static Gee.ArrayList<AppDescriptor> visible_apps ()
		{
			var apps = new Gee.ArrayList<AppDescriptor> ();
			// include_nodisplay = true so a user-level NoDisplay override still hides the system launcher
			foreach (var app in Hal.Apps.discover_installed_apps (true)) {
				if (app.is_launchable && !app.is_nodisplay && app.is_shown_in_current_desktop && app.try_exec_satisfied)
					apps.add (app);
			}
			apps.sort ((a, b) => a.display_name.collate (b.display_name));
			return apps;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items_for_button (PopupButton button)
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();
			var apps = visible_apps ();

			if (apps.size == 0) {
				var empty = create_menu_item (_("No applications available"));
				empty.sensitive = false;
				items.add (empty);
			}

			var members = new Gee.ArrayList<Gee.ArrayList<AppDescriptor>> ();
			for (int i = 0; i < CATEGORIES.length; i++)
				members.add (new Gee.ArrayList<AppDescriptor> ());
			foreach (var app in apps)
				members[category_of (app)].add (app);

			// Like sfwbar, categories are sorted by their translated name
			var order = new Gee.ArrayList<int> ();
			for (int i = 0; i < CATEGORIES.length; i++)
				if (members[i].size > 0)
					order.add (i);
			order.sort ((a, b) => _(CATEGORIES[a].name).collate (_(CATEGORIES[b].name)));
			foreach (int i in order)
				items.add (create_category_item (_(CATEGORIES[i].name), CATEGORIES[i].icon, members[i]));

			if ((button & PopupButton.RIGHT) != 0 && !is_dock_locked ()) {
				items.add (new Gtk.SeparatorMenuItem ());
				var remove_item = create_menu_item (_("_Remove from Dock"), "edit-delete", true);
				remove_item.activate.connect (() => {
					this.@delete ();
				});
				items.add (remove_item);
			}

			return items;
		}

		Gtk.MenuItem create_category_item (string name, string icon, Gee.ArrayList<AppDescriptor> members)
		{
			var item = create_literal_menu_item (name, icon, true);
			item.submenu = new Gtk.Menu ();

			// Fill the submenu (and load its icons) only when it is first opened, like Plank did.
			// The handler uses its sender instead of capturing item/submenu to avoid a reference cycle.
			ulong handler = 0;
			handler = item.activate.connect ((sender) => {
				SignalHandler.disconnect (sender, handler);
				foreach (var app in members) {
					var app_item = create_literal_menu_item (app.display_name, app.icon_token, true);
					string uri = app.uri;
					app_item.activate.connect (() => {
						AppUsageService.get_default ().note_launch (uri);
						Hal.Apps.launch_app (uri, {});
					});
					app_item.show ();
					((Gtk.MenuShell) sender.submenu).append (app_item);
				}
			});

			return item;
		}
	}
}
