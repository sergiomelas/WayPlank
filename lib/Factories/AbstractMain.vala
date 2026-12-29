//
//  Copyright (C) 2011-2012 Robert Dyer, Michal Hruby, Rico Tzschichholz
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
	 * The main class for all dock applications.  All docks should extend this class.
	 * In the constructor, the string fields should be initialized to customize the dock.
	 */
	public abstract class AbstractMain : Gtk.Application
	{
		/**
		 * The default command-line options for the dock.
		 */
		const OptionEntry[] options = {
			{ "debug", 'd', 0, OptionArg.NONE, null, "Enable debug logging", null },
			{ "verbose", 'V', 0, OptionArg.NONE, null, "Enable verbose logging", null },
			{ "name", 'n', 0, OptionArg.STRING, null, "The name of this dock. Defaults to \"dock1\".", null },
			{ "preferences", 'p', 0, OptionArg.NONE, null, "Show preferences dialog of the just started or already running instance", null },
			{ "shortcuts", 's', 0, OptionArg.NONE, null, "Show shortcuts and gestures guide dialog", null },
			{ "reload", 'r', 0, OptionArg.NONE, null, "Reload and refresh running dock instance", null },
			{ "replace", 0, 0, OptionArg.NONE, null, "Restart and replace running dock instance", null },
			{ "version", 'v', 0, OptionArg.NONE, null, "Show the application's version", null },
			{ null }
		};

		static bool is_shutting_down = false;

		public static void perform_clean_shutdown ()
		{
			if (is_shutting_down)
				return;
			is_shutting_down = true;

			if (app_instance != null) {
				if (app_instance.arbitration_timer_id > 0U) {
					GLib.Source.remove (app_instance.arbitration_timer_id);
					app_instance.arbitration_timer_id = 0U;
				}
				if (app_instance.resume_timer_id > 0U) {
					GLib.Source.remove (app_instance.resume_timer_id);
					app_instance.resume_timer_id = 0U;
				}
				if (app_instance.preferences_dlg != null) {
					var dlg = app_instance.preferences_dlg;
					app_instance.preferences_dlg = null;
					dlg.destroy ();
				}
				if (app_instance.help_dlg != null) {
					var dlg = app_instance.help_dlg;
					app_instance.help_dlg = null;
					dlg.destroy ();
				}
				if (app_instance.first_run_dlg != null) {
					var dlg = app_instance.first_run_dlg;
					app_instance.first_run_dlg = null;
					dlg.cancel_without_applying ();
					dlg.destroy ();
				}
				if (app_instance.env_error_dlg != null) {
					var dlg = app_instance.env_error_dlg;
					app_instance.env_error_dlg = null;
					dlg.destroy ();
				}
				if (app_instance.about_dlg != null) {
					app_instance.stop_about_easter_egg (true);
					var dlg = app_instance.about_dlg;
					app_instance.about_dlg = null;
					dlg.destroy ();
				}
				if (app_instance.docks != null) {
					var docks_snapshot = app_instance.docks.to_array ();
					foreach (var dock in docks_snapshot) {
						if (dock.window != null)
							app_instance.remove_window (dock.window);
						dock.dispose_dock ();
					}
					app_instance.primary_dock = null;
					app_instance.docks.clear ();
				}
			}

			SystemTheme.cleanup_if_active ();
			AppUsageService.shutdown_if_active ();
			ApplicationIdentity.cleanup ();
			Matcher.cleanup_if_active ();
			WindowManager.cleanup_if_active ();
			ApplicationDiscovery.cleanup_if_active ();
			Hal.cleanup ();
			GLib.Settings.sync ();
		}

		static void handle_termination_signal (int sig)
		{
			warning ("Caught signal (%d), exiting", sig);
			perform_clean_shutdown ();
			if (app_instance != null)
				app_instance.quit ();
			else
				Hal.Runtime.exit_immediately (0);
		}
		
		static construct
		{
			Hal.Runtime.termination_requested.connect (handle_termination_signal);
			Hal.Runtime.install_lifecycle_signals ();
		}
		
		/**
		 * Should be Build.DATADIR
		 */
		public string build_data_dir { get; construct; }
		/**
		 * Should be Build.PKGDATADIR
		 */
		public string build_pkg_data_dir { get; construct; }
		/**
		 * Should be Build.RELEASE_NAME
		 */
		public string build_release_name { get; construct; }
		/**
		 * Should be Build.VERSION
		 */
		public string build_version { get; construct; }
		/**
		 * Should be Build.VERSION_INFO
		 */
		public string build_version_info { get; construct; }
		
		/**
		 * The displayed name of the program.
		 */
		public string program_name { get; construct; }
		/**
		 * The executable name of the program.
		 */
		public string exec_name { get; construct; }
		
		/**
		 * The copyright year(s).
		 */
		public string app_copyright { get; construct; }
		/**
		 * The unique application ID / namespace for this program.
		 */
		public string app_namespace { get; construct; }
		/**
		 * The name of this program's icon.
		 */
		public string app_icon { get; construct; }
		/**
		 * The name of the launcher file for this program.
		 */
		public string app_launcher { get; construct; }

		/**
		 * The URL for this program's website.
		 */
		public string main_url { get; construct set; }
		/**
		 * The URL for this program's help.
		 */
		public string help_url { get; construct set; }
		/**
		 * The URL for translating this program.
		 */
		public string translate_url { get; construct set; }
		
		/**
		 * The list of authors (to show in about dialog).
		 */
		public string[] about_authors { get; construct set; }
		/**
		 * The list of documenters (to show in about dialog).
		 */
		public string[] about_documenters { get; construct set; }
		/**
		 * The list of artists (to show in about dialog).
		 */
		public string[] about_artists { get; construct set; }
		/**
		 * The list of translators (to show in about dialog).
		 */
		public string about_translators { get; construct set; }
		/**
		 * The license of this program (to show in about dialog).
		 */
		public Gtk.License about_license_type { get; construct set; default = Gtk.License.UNKNOWN; }
		
		string dock_name = "";
		
		public static bool is_about_open { get; private set; default = false; }
		public static bool is_easter_egg_running { get; private set; default = false; }
		public static unowned AbstractMain? app_instance = null;

		public static bool stop_easter_egg_if_running ()
		{
			if (is_easter_egg_running && app_instance != null) {
				app_instance.stop_about_easter_egg ();
				return true;
			}
			return false;
		}

		public static bool is_screenshot_concealed { get; private set; default = false; }

		public static void set_screenshot_concealed (bool concealed)
		{
			if (is_screenshot_concealed == concealed)
				return;
			is_screenshot_concealed = concealed;
			if (app_instance != null) {
				foreach (var dock in app_instance.docks) {
					if (concealed && dock.hover != null && dock.hover.get_visible ())
						dock.hover.hide ();
					if (dock.window != null)
						dock.window.queue_draw ();
					if (!concealed && dock.renderer != null)
						dock.renderer.animated_draw ();
				}
			}
		}

		public static void check_collapse_all_docks (Gtk.Window? closing_win = null)
		{
			if (app_instance != null) {
				foreach (var dock in app_instance.docks)
					dock.check_collapse_after_interaction (closing_win);
			}
		}

		public static void sync_hide_all_docks ()
		{
			if (app_instance != null) {
				foreach (var dock in app_instance.docks)
					dock.hide_manager?.notify_own_window_state_changed ();
			}
		}

		Gtk.Window? about_dlg;
		Gtk.Box? about_content_box;
		Gtk.Stack? about_top_stack;
		string about_saved_tab = "main";
		PreferencesWindow? preferences_dlg;
		HelpWindow? help_dlg;
		FirstRunWindow? first_run_dlg;
		Gtk.MessageDialog? env_error_dlg;
		DockController? primary_dock;
		Gee.ArrayList<DockController> docks;
		
		construct
		{
			app_instance = this;
			flags = ApplicationFlags.HANDLES_COMMAND_LINE;
			if (Hal.Runtime.uses_native_single_instance_ipc ())
				flags |= ApplicationFlags.NON_UNIQUE;
			docks = new Gee.ArrayList<DockController> ();
			
			// set program name
			Hal.Runtime.set_process_title (exec_name);
			Environment.set_prgname (exec_name);
			
			Intl.bindtextdomain (Build.GETTEXT_PACKAGE, Path.build_filename (Hal.Runtime.get_system_data_dir (), "locale"));
			Intl.bind_textdomain_codeset (Build.GETTEXT_PACKAGE, "UTF-8");
			
			add_main_option_entries (options);
		}
		
		/**
		 * {@inheritDoc}
		 */
		public override void activate ()
		{
			refresh_docks ();
		}
		
		/**
		 * {@inheritDoc}
		 */
		public override int handle_local_options (VariantDict options)
		{
			if (options.contains ("version")) {
				print ("%s\n", build_version);
				return 0;
			}
			
			Logger.initialize (program_name);
			
			if (options.contains ("verbose"))
				Logger.DisplayLevel = LogLevel.VERBOSE;
			else if (options.contains ("debug"))
				Logger.DisplayLevel = LogLevel.DEBUG;
			else
				Logger.DisplayLevel = LogLevel.WARN;
			
			string? raw_dock_opt = null;
			if (options.lookup ("name", "s", out raw_dock_opt) && raw_dock_opt != null && raw_dock_opt != "") {
				dock_name = Hal.Runtime.sanitize_dock_name (raw_dock_opt);
				application_id = (dock_name == "dock1") ? app_namespace : "%s.%s".printf (app_namespace, dock_name);
			} else {
				dock_name = "";
				application_id = app_namespace;
			}
			
			return -1;
		}
		
		/**
		 * {@inheritDoc}
		 */
		public override int command_line (ApplicationCommandLine command_line)
		{
			var options = command_line.get_options_dict ();
			
			if (options.contains ("preferences")) {
				activate_action ("preferences", null);
				return 0;
			}
			
			if (options.contains ("shortcuts")) {
				activate_action ("shortcuts", null);
				return 0;
			}
			
			if (command_line.is_remote) {
				refresh_docks ();
				command_line.print ("WayPlank is already running. Refreshing dock surface and position.\n");
			}

			return 0;
		}
		
		/**
		 * {@inheritDoc}
		 */
		public override void startup ()
		{
			// Make sure important properties are set
			assert (build_data_dir != null);
			assert (build_pkg_data_dir != null);
			assert (build_release_name != null);
			assert (build_version != null);
			assert (build_version_info != null);
			assert (program_name != null);
			assert (exec_name != null);
			assert (app_namespace != null);
			
			base.startup ();

			Hal.Runtime.restore_process_environment ();
			
			if (!Thread.supported ())
				critical ("Problem initializing thread support.");
			
			message ("%s version: %s", program_name, build_version);
			message ("Kernel version: %s", Hal.Runtime.os_release_summary ());
			message ("GLib version: %u.%u.%u (%u.%u.%u)",
				GLib.Version.major, GLib.Version.minor, GLib.Version.micro,
				GLib.Version.MAJOR, GLib.Version.MINOR, GLib.Version.MICRO);
			message ("GTK+ version: %u.%u.%u (%i.%i.%i)",
				Gtk.get_major_version (), Gtk.get_minor_version () , Gtk.get_micro_version (),
				Gtk.MAJOR_VERSION, Gtk.MINOR_VERSION, Gtk.MICRO_VERSION);
			message ("Cairo version: %s", Cairo.version_string ());
			message ("Pango version: %s", Pango.version_string ());
			message ("+ Cairo/Gtk+ HiDPI support enabled");
			if (Gtk.Widget.get_default_direction () == Gtk.TextDirection.RTL)
				message ("+ RTL support enabled");
			
			internal_quarks_initialize ();
			
			Hal.initialize ();
			Paths.initialize (exec_name, build_pkg_data_dir);
			var default_win_icon = DrawingService.load_icon ("wayplank;;plank", 48, 48);
			if (default_win_icon != null)
				Gtk.Window.set_default_icon (default_win_icon);
			
			initialize ();
			create_docks ();
			Hal.Windows.bridge_reconnected.connect (() => {
				schedule_dock_refresh (150);
			});
			Hal.start ();
			create_actions ();
			setup_runtime_watchers ();
		}
		
		/**
		 * Additional initializations before the dock is created.
		 */
		protected virtual void initialize ()
		{
		}
		
		/**
		 * Creates the docks.
		 */
		protected virtual void create_docks ()
		{
			if (dock_name != null && dock_name != "") {
				message ("Running with 1 dock ('%s')", dock_name);
				add_dock (create_dock (dock_name));
				foreach (var d in docks)
					d.flush_pending_serialization ();
				DockPreferences.finish_startup_phase ();
				if (primary_dock != null && has_any_dock_load_environment_failed ())
					show_load_environment_failed (primary_dock);
				else if (primary_dock != null && primary_dock.is_first_run_launch)
					show_first_run (primary_dock);
				return;
			}

			// Always construct undeletable dock1 FIRST so DockPreferences.load_latch_state ()
			// validates latch-state.ini in an isolated subprocess + per-key try/catch before
			// inspecting secondary MultiDock slots (dock2..dock4).
			var valid_docks = new Gee.ArrayList<string> ();
			valid_docks.add ("dock1");
			add_dock (create_dock ("dock1"));

			for (int s = 2; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
				if (DockPreferences.is_slot_enabled (s)) {
					string dn = DockPreferences.dock_name_for_slot (s);
					valid_docks.add (dn);
					add_dock (create_dock (dn));
				}
			}

			var enabled_docks = DockPreferences.list_to_strv (valid_docks);
			save_configured_docks (valid_docks);
			message ("Running with %i docks ('%s')", enabled_docks.length, string.joinv ("', '", enabled_docks));

			sync_all_global_prefs_from_primary ();
			arbitrate_docks ();
			setup_multidock_monitor_watchers ();

			foreach (var d in docks)
				d.flush_pending_serialization ();
			DockPreferences.finish_startup_phase ();

			if (!has_any_dock_load_environment_failed ()) {
				var empty_secondary = new Gee.ArrayList<DockController> ();
				foreach (var d in docks) {
					if (d.name != "dock1" && !d.has_any_real_items ())
						empty_secondary.add (d);
				}
				foreach (var empty_d in empty_secondary)
					delete_dock (empty_d);

				for (int s = 2; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
					if (!DockPreferences.has_slot_saved_config (s)
						&& DockPreferences.is_slot_empty_after_onboarding (s)) {
						delete_directory_recursive (Paths.AppConfigFolder.get_child (DockPreferences.dock_name_for_slot (s)));
					}
				}
			}

			if (!has_any_dock_load_environment_failed () && primary_dock != null && primary_dock.prefs != null) {
				bool any_sync = false;
				foreach (var d in docks) {
					if (d != null && d.prefs != null && d.prefs.needs_startup_sync) {
						any_sync = true;
						break;
					}
				}
				if (any_sync)
					primary_dock.prefs.save_latch_state ();
			}

			if (primary_dock != null && has_any_dock_load_environment_failed ())
				show_load_environment_failed (primary_dock);
			else if (primary_dock != null && primary_dock.is_first_run_launch)
				show_first_run (primary_dock);
		}

		bool has_any_dock_load_environment_failed ()
		{
			if (docks == null)
				return false;
			foreach (var d in docks) {
				if (d.prefs != null && d.prefs.load_environment_failed)
					return true;
			}
			return false;
		}

		void save_configured_docks (Gee.ArrayList<string> names)
		{
			string[] arr = DockPreferences.list_to_strv (names);
			var settings = create_settings ("net.launchpad.plank");
			settings.set_strv ("enabled-docks", arr);
			GLib.Settings.sync ();
		}

		void persist_active_dock_list ()
		{
			var names = new Gee.ArrayList<string> ();
			if (docks != null) {
				for (int s = 1; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
					var d = find_dock_for_slot (s);
					if (d != null)
						names.add (d.name);
				}
			}
			if (names.size == 0)
				names.add ("dock1");
			save_configured_docks (names);
			if (primary_dock != null && primary_dock.prefs != null)
				primary_dock.prefs.flush_to_disk ();
		}
		
		DockController create_dock (string dock_name, int initial_pos_override = -1, int initial_scr_override = -1)
		{
			var config_folder = Paths.AppConfigFolder.get_child (dock_name);
			// Make sure our config-directory exists
			Paths.ensure_directory_exists (config_folder);
			
			var dock = new DockController (dock_name, config_folder);
			if (dock_name != "dock1" && primary_dock != null && primary_dock.prefs != null && dock.prefs != null)
				copy_global_prefs_between (primary_dock.prefs, dock.prefs);
			if (initial_pos_override >= 0) {
				dock.initial_position_override = initial_pos_override;
				if (dock.prefs != null)
					dock.prefs.Position = (Gtk.PositionType) initial_pos_override;
			}
			if (initial_scr_override >= 0) {
				dock.initial_screen_override = initial_scr_override;
				if (dock.prefs != null)
					dock.prefs.Monitor = PositionManager.monitor_token_for_screen_index (initial_scr_override);
			}
			dock.initialize ();
			
			return dock;
		}

		bool syncing_global_prefs = false;
		bool multidock_watchers_connected = false;
		uint arbitration_timer_id = 0U;

		static bool is_per_dock_property (string prop_name)
		{
			return DockPreferences.is_per_dock_property (prop_name);
		}

		void copy_global_prefs_between (DockPreferences src, DockPreferences dst)
		{
			bool prev = syncing_global_prefs;
			syncing_global_prefs = true;
			dst.delay ();
			foreach (unowned ParamSpec p in src.get_class ().list_properties ()) {
				unowned string pname = p.get_name ();
				if (p.get_nick () == "" || pname == "dock-name" || pname == "dock_name" || is_per_dock_property (pname))
					continue;
				if ((p.flags & ParamFlags.READWRITE) != ParamFlags.READWRITE || (p.flags & ParamFlags.CONSTRUCT_ONLY) != 0)
					continue;
				var val = GLib.Value (p.value_type);
				src.get_property (pname, ref val);
				dst.set_property (pname, val);
			}
			dst.apply ();
			syncing_global_prefs = prev;
		}

		void sync_all_global_prefs_from_primary ()
		{
			if (primary_dock == null || primary_dock.prefs == null || docks == null)
				return;
			foreach (var d in docks) {
				if (d != primary_dock && d.prefs != null)
					copy_global_prefs_between (primary_dock.prefs, d.prefs);
			}
		}

		void handle_dock_pref_notify (DockController source_dock, ParamSpec pspec)
		{
			if (is_shutting_down || docks == null)
				return;
			unowned string pname = pspec.get_name ();
			if (pname == "Position" || pname == "Monitor") {
				schedule_arbitrate_docks (10);
				if (preferences_dlg != null)
					preferences_dlg.refresh_multi_dock_controls ();
				return;
			}
			if (syncing_global_prefs || is_per_dock_property (pname))
				return;
			if ((pspec.flags & ParamFlags.READWRITE) != ParamFlags.READWRITE || (pspec.flags & ParamFlags.CONSTRUCT_ONLY) != 0)
				return;

			syncing_global_prefs = true;
			var val = GLib.Value (pspec.value_type);
			source_dock.prefs.get_property (pname, ref val);
			foreach (var other in docks) {
				if (other != source_dock && other.prefs != null)
					other.prefs.set_property (pname, val);
			}
			syncing_global_prefs = false;
		}

		void setup_multidock_monitor_watchers ()
		{
			if (multidock_watchers_connected)
				return;
			multidock_watchers_connected = true;
			unowned Gdk.Screen? scr = Gdk.Screen.get_default ();
			if (scr != null) {
				scr.monitors_changed.connect (() => {
					schedule_arbitrate_docks (80);
				});
			}
			Hal.Shell.primary_monitor_changed.connect (() => {
				schedule_arbitrate_docks (80);
			});
		}

		void schedule_arbitrate_docks (uint delay_ms = 50)
		{
			if (is_shutting_down)
				return;
			if (arbitration_timer_id > 0U) {
				GLib.Source.remove (arbitration_timer_id);
				arbitration_timer_id = 0U;
			}
			arbitration_timer_id = GLib.Timeout.add (delay_ms, () => {
				arbitration_timer_id = 0U;
				if (!is_shutting_down)
					arbitrate_docks ();
				return false;
			});
		}

		public Gee.ArrayList<DockController> get_ordered_docks ()
		{
			var ordered = new Gee.ArrayList<DockController> ();
			if (docks == null)
				return ordered;
			for (int s = 1; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
				var d = find_dock_for_slot (s);
				if (d != null)
					ordered.add (d);
			}
			foreach (var d in docks) {
				if (!ordered.contains (d))
					ordered.add (d);
			}
			return ordered;
		}

		DockController? find_dock_for_slot (int slot)
		{
			if (docks == null)
				return null;
			foreach (var d in docks) {
				if (DockPreferences.slot_index_for_dock_name (d.name) == slot)
					return d;
			}
			return null;
		}

		public void arbitrate_docks ()
		{
			if (docks == null || docks.size == 0)
				return;
			var display = Gdk.Display.get_default ();
			int n_monitors = (display != null) ? int.max (1, display.get_n_monitors ()) : 1;
			var occupied_tuples = new Gee.HashSet<string> ();

			// Strict ascending slot priority: dock1 (1) > dock2 (2) > dock3 (3) > dock4 (4).
			// On monitor unplug, lowest dock index per (effective_screen, Position) stays visible;
			// colliding higher-index docks suspend non-destructively until screen returns.
			for (int slot = 1; slot <= DockPreferences.MAX_DOCK_SLOTS; slot++) {
				var d = find_dock_for_slot (slot);
				if (d == null || d.prefs == null)
					continue;
				int cfg_screen = PositionManager.screen_index_for_monitor_token (display, d.prefs.Monitor);
				int eff_screen = int.min (cfg_screen, n_monitors - 1);
				int pos = (int) d.prefs.Position;
				string tuple_key = "%d:%d".printf (eff_screen, pos);
				if (occupied_tuples.contains (tuple_key)) {
					d.set_arbitration_suspended (true);
				} else {
					occupied_tuples.add (tuple_key);
					d.set_arbitration_suspended (false);
				}
			}
			sync_windows_across_all_docks ();
		}

		public bool any_visible_dock_has_pinned_window (WindowInfo window)
		{
			if (docks == null)
				return false;
			foreach (var d in docks) {
				if (d == null || d.suspended_by_arbitration)
					continue;
				unowned ApplicationDockItemProvider? ap = d.default_provider as ApplicationDockItemProvider;
				if (ap != null && ap.has_local_pinned_item_for_window (window))
					return true;
			}
			return false;
		}

		public void sync_windows_across_all_docks ()
		{
			if (docks == null || is_shutting_down)
				return;
			foreach (var d in docks) {
				if (d == null)
					continue;
				unowned DefaultApplicationDockItemProvider? ap = d.default_provider as DefaultApplicationDockItemProvider;
				if (ap != null) {
					ap.sync_compositor_windows ();
					ap.refresh_separators ();
				}
			}
		}

		public string? resolve_global_active_launcher ()
		{
			if (docks == null || is_shutting_down)
				return null;
			var window_manager = WindowManager.get_default ();
			foreach (var d in docks) {
				if (d == null || d.default_provider == null)
					continue;
				foreach (var element in d.default_provider.Elements) {
					unowned ApplicationDockItem? app = (element as ApplicationDockItem);
					if (app != null && app.Launcher != "" && window_manager.app_is_active (app.Launcher))
						return app.Launcher;
				}
			}
			return null;
		}

		public int get_dock_count ()
		{
			return (docks != null) ? docks.size : 0;
		}

		public unowned DockController? get_primary_dock ()
		{
			return primary_dock;
		}

		public bool is_dock_running (string candidate_name)
		{
			int slot = DockPreferences.slot_index_for_dock_name (Hal.Runtime.sanitize_dock_name (candidate_name));
			if (slot >= 1)
				return find_dock_for_slot (slot) != null;
			string clean = Hal.Runtime.sanitize_dock_name (candidate_name);
			if (docks == null)
				return false;
			foreach (var d in docks) {
				if (d.name == clean)
					return true;
			}
			return false;
		}

		public bool has_existing_dock_config (string candidate_name)
		{
			int slot = DockPreferences.slot_index_for_dock_name (Hal.Runtime.sanitize_dock_name (candidate_name));
			if (slot >= 2 && DockPreferences.has_slot_saved_config (slot))
				return true;
			string clean = (slot >= 1) ? DockPreferences.dock_name_for_slot (slot) : Hal.Runtime.sanitize_dock_name (candidate_name);
			if (clean == "")
				return false;
			var l_dir = Paths.AppConfigFolder.get_child (clean).get_child ("launchers");
			if (l_dir.query_exists ()) {
				try {
					var en = l_dir.enumerate_children (FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NONE);
					FileInfo? fi = null;
					while ((fi = en.next_file ()) != null) {
						if (fi.get_name ().has_suffix (".dockitem")) {
							try { en.close (null); } catch { }
							return true;
						}
					}
					try { en.close (null); } catch { }
				} catch { }
			}
			return false;
		}

		public string suggest_next_dock_name ()
		{
			// First offer any closed dock that already has saved configuration on disk
			for (int s = 2; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
				if (find_dock_for_slot (s) == null && has_existing_dock_config (DockPreferences.dock_name_for_slot (s)))
					return DockPreferences.dock_name_for_slot (s);
			}
			for (int s = 2; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
				if (find_dock_for_slot (s) == null)
					return DockPreferences.dock_name_for_slot (s);
			}
			return "dock2";
		}

		public DockController? find_dock_at_placement (int screen_idx, Gtk.PositionType edge, DockController? ignore_dock = null)
		{
			if (docks == null)
				return null;
			var display = Gdk.Display.get_default ();
			int n_monitors = (display != null) ? int.max (1, display.get_n_monitors ()) : 1;
			int cand_scr = int.max (0, screen_idx);
			int cand_eff = int.min (cand_scr, n_monitors - 1);

			foreach (var d in docks) {
				if (d == ignore_dock || d.prefs == null)
					continue;
				int d_scr = PositionManager.screen_index_for_monitor_token (display, d.prefs.Monitor);
				if (d.prefs.Position != edge)
					continue;
				if (cand_scr >= n_monitors) {
					if (d_scr == cand_scr)
						return d;
				} else if (!d.suspended_by_arbitration) {
					int d_eff = int.min (int.max (0, d_scr), n_monitors - 1);
					if (d_eff == cand_eff)
						return d;
				}
			}
			return null;
		}

		public bool is_placement_used (int screen_idx, Gtk.PositionType edge, DockController? ignore_dock = null)
		{
			return (find_dock_at_placement (screen_idx, edge, ignore_dock) != null);
		}

		public void suggest_free_placement (out int out_screen, out Gtk.PositionType out_edge)
		{
			var display = Gdk.Display.get_default ();
			int n_monitors = (display != null) ? display.get_n_monitors ().clamp (1, DockPreferences.MAX_DOCK_SLOTS) : 1;
			Gtk.PositionType[] edges = {
				Gtk.PositionType.BOTTOM,
				Gtk.PositionType.TOP,
				Gtk.PositionType.LEFT,
				Gtk.PositionType.RIGHT
			};
			// First prefer Bottom on any unoccupied connected screen (multi-screen ergonomic default),
			// then fall back to free edges across connected screens.
			foreach (var edge in edges) {
				for (int scr = 0; scr < n_monitors; scr++) {
					if (!is_placement_used (scr, edge)) {
						out_screen = scr;
						out_edge = edge;
						return;
					}
				}
			}
			out_screen = 0;
			out_edge = Gtk.PositionType.TOP;
		}

		public void open_preferences_for_dock (DockController? target_dock, string? page_name = null)
		{
			unowned DockController? resolved = target_dock ?? primary_dock;
			if (resolved != null)
				show_preferences (resolved, page_name);
		}

		public DockController? create_or_launch_dock (string raw_name, Gtk.PositionType initial_pos = Gtk.PositionType.TOP, int initial_screen = 0)
		{
			if (docks == null || docks.size >= DockPreferences.MAX_DOCK_SLOTS)
				return null;

			int slot = DockPreferences.slot_index_for_dock_name (Hal.Runtime.sanitize_dock_name (raw_name));
			if (slot < 2 || slot > DockPreferences.MAX_DOCK_SLOTS) {
				for (int s = 2; s <= DockPreferences.MAX_DOCK_SLOTS; s++) {
					if (find_dock_for_slot (s) == null) {
						slot = s;
						break;
					}
				}
			}
			if (slot < 2 || slot > DockPreferences.MAX_DOCK_SLOTS)
				return null;

			var already = find_dock_for_slot (slot);
			if (already != null)
				return already;

			string clean = DockPreferences.dock_name_for_slot (slot);
			int clamped_scr = initial_screen.clamp (0, DockPreferences.MAX_DOCK_SLOTS - 1);
			bool is_reopening = DockPreferences.has_slot_saved_config (slot);
			DockPreferences.allow_disk_writes_after_user_action ();
			if (!is_reopening && primary_dock != null && primary_dock.prefs != null)
				DockPreferences.seed_new_slot_from_prefs (slot, primary_dock.prefs);
			DockPreferences.set_slot_placement (slot, clamped_scr, (int) initial_pos);
			if (primary_dock != null && primary_dock.prefs != null)
				primary_dock.prefs.save_latch_state ();

			var dock = create_dock (clean, (int) initial_pos, clamped_scr);
			if (primary_dock != null && primary_dock.prefs != null && dock.prefs != null)
				copy_global_prefs_between (primary_dock.prefs, dock.prefs);
			dock.prefs.Position = initial_pos;
			dock.prefs.Monitor = PositionManager.monitor_token_for_screen_index (clamped_scr);
			add_dock (dock);
			dock.flush_pending_serialization ();
			persist_active_dock_list ();
			arbitrate_docks ();

			if (preferences_dlg != null)
				preferences_dlg.refresh_multi_dock_controls ();

			return dock;
		}

		static void delete_directory_recursive (GLib.File dir)
		{
			if (!dir.query_exists ())
				return;
			try {
				if (dir.query_file_type (FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null) == FileType.DIRECTORY) {
					var en = dir.enumerate_children (FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NOFOLLOW_SYMLINKS);
					FileInfo? fi = null;
					while ((fi = en.next_file ()) != null)
						delete_directory_recursive (dir.get_child (fi.get_name ()));
					try { en.close (null); } catch { }
				}
				dir.delete (null);
			} catch { }
		}

		public bool close_dock (DockController target_dock)
		{
			if (target_dock == null || target_dock.name == "dock1" || docks == null || docks.size <= 1 || !docks.contains (target_dock))
				return false;

			// Hold a strong reference for the entire teardown: switching preferences_dlg.controller
			// and removing target_dock from docks can drop the last external ref before dispose_dock().
			DockController dock_ref = target_dock;

			int close_slot = DockPreferences.slot_index_for_dock_name (dock_ref.name);
			dock_ref.flush_pending_serialization ();
			if (dock_ref.prefs != null)
				dock_ref.prefs.flush_to_disk ();

			if (preferences_dlg != null && preferences_dlg.controller == dock_ref) {
				var fallback_dock = find_dock_for_slot (1);
				if (fallback_dock != null && fallback_dock != dock_ref) {
					preferences_dlg.controller = fallback_dock;
				} else {
					var dlg = preferences_dlg;
					preferences_dlg = null;
					dlg.destroy ();
				}
			}

			docks.remove (dock_ref);
			if (primary_dock == dock_ref)
				primary_dock = (docks.size > 0) ? docks[0] : null;

			if (close_slot >= 2)
				DockPreferences.set_slot_enabled (close_slot, false);

			if (dock_ref.window != null)
				remove_window (dock_ref.window);
			dock_ref.dispose_dock ();

			persist_active_dock_list ();
			arbitrate_docks ();

			if (preferences_dlg != null)
				preferences_dlg.refresh_multi_dock_controls ();

			return true;
		}

		public bool delete_dock (DockController target_dock)
		{
			if (target_dock == null || target_dock.name == "dock1" || docks == null || docks.size <= 1 || !docks.contains (target_dock))
				return false;

			// Hold a strong reference for the entire teardown so docks.remove() never frees
			// target_dock before remove_window() and dispose_dock() complete.
			DockController dock_ref = target_dock;

			string del_name = dock_ref.name;
			int del_slot = DockPreferences.slot_index_for_dock_name (del_name);
			var del_folder = Paths.AppConfigFolder.get_child (del_name);

			if (preferences_dlg != null && preferences_dlg.controller == dock_ref) {
				var fallback_dock = find_dock_for_slot (1);
				if (fallback_dock != null && fallback_dock != dock_ref) {
					preferences_dlg.controller = fallback_dock;
				} else {
					var dlg = preferences_dlg;
					preferences_dlg = null;
					dlg.destroy ();
				}
			}

			docks.remove (dock_ref);
			if (primary_dock == dock_ref)
				primary_dock = (docks.size > 0) ? docks[0] : null;

			if (del_slot >= 2)
				DockPreferences.set_slot_placement (del_slot, -1, -1);

			if (dock_ref.window != null)
				remove_window (dock_ref.window);
			dock_ref.dispose_dock ();

			var dock_settings = create_settings ("net.launchpad.plank.dock.settings", "/net/launchpad/plank/docks/%s/".printf (del_name));
			var schema = dock_settings.settings_schema;
			if (schema != null) {
				foreach (unowned string key in schema.list_keys ())
					dock_settings.reset (key);
			}
			GLib.Settings.sync ();

			delete_directory_recursive (del_folder);
			persist_active_dock_list ();
			arbitrate_docks ();

			if (preferences_dlg != null)
				preferences_dlg.refresh_multi_dock_controls ();

			return true;
		}
		
		void add_dock (DockController dock)
		{
			// Make sure to populate our primary-dock field (dock1 is always primary when present)
			if (primary_dock == null || dock.name == "dock1"
				|| (primary_dock.name != "dock1" && primary_dock.prefs.PinnedOnly && !dock.prefs.PinnedOnly))
				primary_dock = dock;
			
			docks.add (dock);
			if (dock.prefs != null) {
				var d_ref = GLib.WeakRef (dock);
				dock.prefs.notify.connect ((sender, pspec) => {
					var src = d_ref.get () as DockController;
					if (src != null)
						handle_dock_pref_notify (src, pspec);
				});
			}
			add_window (dock.window);
		}
		
		/**
		 * Creates the actions and adds them to this {@link GLib.Application}.
		 */
		protected virtual void create_actions ()
		{
			SimpleAction action;
			
			action = new SimpleAction ("help", null);
			action.activate.connect (() => {
				System.get_default ().open_uri (help_url);
			});
			add_action (action);
			
			action = new SimpleAction ("translate", null);
			action.activate.connect (() => {
				System.get_default ().open_uri (translate_url);
			});
			add_action (action);
			
			action = new SimpleAction ("preferences", null);
			action.activate.connect (() => {
				show_preferences (primary_dock);
			});
			add_action (action);

			action = new SimpleAction ("preferences-appearance", null);
			action.activate.connect (() => {
				show_preferences (primary_dock, "grid_appearance");
			});
			add_action (action);

			action = new SimpleAction ("preferences-behaviour", null);
			action.activate.connect (() => {
				show_preferences (primary_dock, "grid_behaviour");
			});
			add_action (action);

			action = new SimpleAction ("preferences-applications", null);
			action.activate.connect (() => {
				show_preferences (primary_dock, "grid_windows");
			});
			add_action (action);

			action = new SimpleAction ("preferences-docklets", null);
			action.activate.connect (() => {
				show_preferences (primary_dock, "grid_docklets");
			});
			add_action (action);

			action = new SimpleAction ("shortcuts", null);
			action.activate.connect (() => {
				show_help ();
			});
			add_action (action);

			action = new SimpleAction ("guide", null);
			action.activate.connect (() => {
				show_guide ();
			});
			add_action (action);
			
			action = new SimpleAction ("about", null);
			action.activate.connect (() => {
				show_about ();
			});
			add_action (action);
			
			action = new SimpleAction ("quit", null);
			action.activate.connect (() => {
				perform_clean_shutdown ();
				quit ();
			});
			add_action (action);
		}

		/**
		 * {@inheritDoc}
		 */
		public override void shutdown ()
		{
			perform_clean_shutdown ();
			base.shutdown ();
		}
		
		/**
		 * Is true if the launcher given is the launcher for this dock.
		 *
		 * @param launcher the launcher to test
		 */
		public bool is_launcher_for_dock (string launcher)
		{
			if (Hal.Apps.is_self_launcher (launcher))
				return true;
			if (app_launcher == null || app_launcher == "")
				return false;
			return launcher.has_suffix (app_launcher);
		}
		
		/**
		 * Displays the handmade about dialog (About / Credits / Full GPLv3 License)
		 * with a single homogeneous Gtk.Stack so all 3 tabs share the exact same
		 * fixed window geometry across all supported platforms.
		 */
		void show_about ()
		{
			uint32 click_time = Gtk.get_current_event_time ();
			if (about_dlg != null) {
				raise_and_focus_window (about_dlg, click_time);
				return;
			}

			about_dlg = new Gtk.Window (Gtk.WindowType.TOPLEVEL);
			is_about_open = true;
			about_dlg.set_role ("help");
			about_dlg.set_title (_("About WayPlank"));
			about_dlg.set_decorated (true);
			about_dlg.set_destroy_with_parent (false);
			about_dlg.set_position (Gtk.WindowPosition.CENTER);
			about_dlg.window_position = Gtk.WindowPosition.CENTER;
			about_dlg.gravity = Gdk.Gravity.CENTER;
			about_dlg.set_type_hint (Gdk.WindowTypeHint.DIALOG);
			about_dlg.set_skip_taskbar_hint (true);
			about_dlg.set_skip_pager_hint (true);
			about_dlg.set_keep_above (true);
			about_dlg.set_focus_on_map (true);
			about_dlg.set_resizable (false);

			Gdk.Pixbuf? logo_buf = null;
			try {
				logo_buf = new Gdk.Pixbuf.from_resource_at_scale (
					"%s/img/wayplank.svg".printf (G_RESOURCE_PATH),
					128, 128, true
				);
			} catch (Error e) {
				logo_buf = null;
			}

			var meta = ReleaseMetadata.get_default ();
			var supported_os_list = meta.supported_os;
			var fully_supported_compositors = (meta.fully_supported_compositors.length > 0
				? meta.fully_supported_compositors
				: Hal.Capabilities.fully_supported_summary);
			var fully_supported = (fully_supported_compositors == ""
				? _("Fully supported compositors: none")
				: _("Fully supported compositors: %s").printf (fully_supported_compositors));
			var partially_supported_compositors = (meta.partially_supported_compositors.length > 0
				? meta.partially_supported_compositors
				: Hal.Capabilities.partially_supported_summary);
			var partially_supported = (partially_supported_compositors == ""
				? _("Partially supported compositors: none")
				: _("Partially supported compositors: %s").printf (partially_supported_compositors));

			string comments_text;
			if (supported_os_list.length > 0) {
				var supported_os = _("Supported operating systems: %s").printf (supported_os_list);
				comments_text = "%s. %s\n%s\n%s\n%s".printf (program_name, build_release_name, supported_os, fully_supported, partially_supported);
			} else {
				comments_text = "%s. %s\n%s\n%s".printf (program_name, build_release_name, fully_supported, partially_supported);
			}

			var top_stack = new Gtk.Stack ();
			top_stack.set_transition_type (Gtk.StackTransitionType.NONE);
			top_stack.set_transition_duration (0);
			top_stack.set_homogeneous (true);
			top_stack.set_hexpand (true);
			top_stack.set_vexpand (true);

			// ── Tab 1: About ─────────────────────────────────────────────────
			var main_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
			main_page.margin_top = 18;
			main_page.margin_bottom = 18;
			main_page.margin_start = 28;
			main_page.margin_end = 28;
			main_page.set_halign (Gtk.Align.CENTER);
			main_page.set_valign (Gtk.Align.CENTER);

			Gtk.Image logo_img;
			if (logo_buf != null)
				logo_img = new Gtk.Image.from_pixbuf (logo_buf);
			else
				logo_img = new Gtk.Image.from_icon_name (app_icon, Gtk.IconSize.DIALOG);
			logo_img.set_halign (Gtk.Align.CENTER);
			logo_img.margin_bottom = 4;
			main_page.pack_start (logo_img, false, false, 0);

			var title_lbl = new Gtk.Label (null);
			title_lbl.set_use_markup (true);
			title_lbl.set_markup ("<b><span size=\"x-large\">%s</span></b>".printf (GLib.Markup.escape_text (program_name)));
			title_lbl.set_halign (Gtk.Align.CENTER);
			main_page.pack_start (title_lbl, false, false, 0);

			var ver_lbl = new Gtk.Label ("%s\n%s".printf (build_version, build_version_info));
			ver_lbl.set_justify (Gtk.Justification.CENTER);
			ver_lbl.set_halign (Gtk.Align.CENTER);
			ver_lbl.opacity = 0.85;
			main_page.pack_start (ver_lbl, false, false, 0);

			var comments_lbl = new Gtk.Label (comments_text);
			comments_lbl.set_justify (Gtk.Justification.CENTER);
			comments_lbl.set_halign (Gtk.Align.CENTER);
			comments_lbl.set_line_wrap (true);
			comments_lbl.set_max_width_chars (68);
			comments_lbl.margin_top = 4;
			main_page.pack_start (comments_lbl, false, false, 0);

			var web_lbl = new Gtk.Label (null);
			web_lbl.set_use_markup (true);
			web_lbl.set_markup ("<a href=\"%s\">%s</a>".printf (
				GLib.Markup.escape_text (main_url),
				GLib.Markup.escape_text (_("Website"))
			));
			web_lbl.set_track_visited_links (false);
			web_lbl.set_halign (Gtk.Align.CENTER);
			web_lbl.margin_top = 4;
			web_lbl.activate_link.connect ((uri) => {
				return Hal.Runtime.open_uri (uri, about_dlg);
			});
			main_page.pack_start (web_lbl, false, false, 0);

			var copy_lbl = new Gtk.Label (null);
			copy_lbl.set_use_markup (true);
			copy_lbl.set_markup ("<span size=\"small\">%s</span>".printf (
				GLib.Markup.escape_text ("Copyright © %s %s Developers".printf (app_copyright, program_name))
			));
			copy_lbl.set_halign (Gtk.Align.CENTER);
			copy_lbl.margin_top = 4;
			copy_lbl.opacity = 0.82;
			main_page.pack_start (copy_lbl, false, false, 0);

			var short_lic_lbl = new Gtk.Label (null);
			short_lic_lbl.set_use_markup (true);
			short_lic_lbl.set_markup (
				"<span size=\"x-small\">This program comes with absolutely no warranty. " +
				"See the <a href=\"license\">GNU General Public License, version 3 or later</a> for details.</span>"
			);
			short_lic_lbl.set_track_visited_links (false);
			short_lic_lbl.set_justify (Gtk.Justification.CENTER);
			short_lic_lbl.set_halign (Gtk.Align.CENTER);
			short_lic_lbl.opacity = 0.78;
			short_lic_lbl.activate_link.connect ((uri) => {
				if (uri == "license") {
					top_stack.set_visible_child_name ("license");
					return true;
				}
				return Hal.Runtime.open_uri (uri, about_dlg);
			});
			main_page.pack_start (short_lic_lbl, false, false, 0);

			top_stack.add_titled (main_page, "main", "About");

			// ── Tab 2: Credits (WayPlank + Historic Plank) ───────────────────
			var credits_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
			credits_page.margin_top = 10;
			credits_page.margin_bottom = 12;
			credits_page.margin_start = 16;
			credits_page.margin_end = 16;

			var credits_stack = new Gtk.Stack ();
			credits_stack.set_transition_type (Gtk.StackTransitionType.NONE);
			credits_stack.set_transition_duration (0);
			credits_stack.set_vhomogeneous (false);
			credits_stack.set_hexpand (true);
			credits_stack.set_vexpand (true);

			var credits_switcher = new Gtk.StackSwitcher ();
			credits_switcher.set_stack (credits_stack);
			credits_switcher.set_halign (Gtk.Align.FILL);
			credits_switcher.set_hexpand (true);
			credits_switcher.set_homogeneous (true);
			credits_page.pack_start (credits_switcher, false, true, 0);

			var wp_grid = new Gtk.Grid ();
			wp_grid.set_row_spacing (3);
			wp_grid.set_column_spacing (12);
			wp_grid.margin_top = 6;
			wp_grid.margin_bottom = 6;
			wp_grid.margin_start = 8;
			wp_grid.margin_end = 8;
			wp_grid.set_halign (Gtk.Align.FILL);
			wp_grid.set_valign (Gtk.Align.START);
			wp_grid.set_hexpand (true);

			int wp_row = 0;
			foreach (var grp in meta.get_credit_groups ())
				add_credit_group_to_grid (wp_grid, ref wp_row, grp.heading, grp.lines);

			var plank_grid = new Gtk.Grid ();
			plank_grid.set_row_spacing (3);
			plank_grid.set_column_spacing (12);
			plank_grid.margin_top = 6;
			plank_grid.margin_bottom = 6;
			plank_grid.margin_start = 8;
			plank_grid.margin_end = 8;
			plank_grid.set_halign (Gtk.Align.FILL);
			plank_grid.set_valign (Gtk.Align.START);
			plank_grid.set_hexpand (true);

			int plank_row = 0;
			add_credit_group_to_grid (plank_grid, ref plank_row, "Created by", {
				"<a href=\"mailto:psybers@gmail.com\">Robert Dyer &lt;psybers@gmail.com&gt;</a>",
				"<a href=\"mailto:michal.mhr@gmail.com\">Michal Hruby &lt;michal.mhr@gmail.com&gt;</a>",
				"<a href=\"https://launchpad.net/~ricotz\">Rico Tzschichholz</a> &lt;<a href=\"mailto:ricotz@ubuntu.com\">ricotz@ubuntu.com</a>&gt;"
			});
			add_credit_group_to_grid (plank_grid, ref plank_row, "Artwork by", {
				"<a href=\"https://github.com/danrabbit\">Daniel Foré</a> &lt;<a href=\"mailto:daniel@elementaryos.org\">daniel@elementaryos.org</a>&gt;"
			});
			add_credit_group_to_grid (plank_grid, ref plank_row, "Documented by", {
				"<a href=\"mailto:psybers@gmail.com\">Robert Dyer &lt;psybers@gmail.com&gt;</a>",
				"<a href=\"https://launchpad.net/~ricotz\">Rico Tzschichholz</a> &lt;<a href=\"mailto:ricotz@ubuntu.com\">ricotz@ubuntu.com</a>&gt;"
			});
			add_credit_group_to_grid (plank_grid, ref plank_row, "Upstream Tribute", {
				"Modernized for native Wayland from the original X11 Plank",
				"project (<a href=\"https://launchpad.net/plank\">https://launchpad.net/plank</a> — GPL-3.0+)."
			});

			credits_stack.add_titled (wp_grid, "wayplank", meta.credits_tab_title);
			credits_stack.add_titled (plank_grid, "plank_historic", "🏛️ Plank (Historic)");

			var credits_sw = new Gtk.ScrolledWindow (null, null);
			credits_sw.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
			credits_sw.set_shadow_type (Gtk.ShadowType.NONE);
			credits_sw.set_propagate_natural_width (false);
			credits_sw.set_propagate_natural_height (false);
			credits_sw.set_min_content_width (1);
			credits_sw.set_min_content_height (1);
			credits_sw.set_hexpand (true);
			credits_sw.set_vexpand (true);
			credits_sw.add (credits_stack);
			var credits_vp = credits_sw.get_child ();
			if (credits_vp is Gtk.Viewport)
				((Gtk.Viewport) credits_vp).set_shadow_type (Gtk.ShadowType.NONE);
			credits_page.pack_start (credits_sw, true, true, 0);

			credits_stack.notify["visible-child-name"].connect (() => {
				var vadj = credits_sw.get_vadjustment ();
				if (vadj != null)
					vadj.set_value (0.0);
			});

			top_stack.add_titled (credits_page, "credits", "Credits");

			// ── Tab 3: License (Full GPLv3 Text + Always-Visible Slider + GNU Link) ──
			var license_page = new Gtk.Box (Gtk.Orientation.VERTICAL, 8);
			license_page.margin_top = 10;
			license_page.margin_bottom = 12;
			license_page.margin_start = 16;
			license_page.margin_end = 16;

			var license_sw = new Gtk.ScrolledWindow (null, null);
			license_sw.set_policy (Gtk.PolicyType.EXTERNAL, Gtk.PolicyType.ALWAYS);
			license_sw.set_overlay_scrolling (false);
			license_sw.set_shadow_type (Gtk.ShadowType.IN);
			license_sw.set_propagate_natural_width (false);
			license_sw.set_propagate_natural_height (false);
			license_sw.set_min_content_width (1);
			license_sw.set_min_content_height (1);
			license_sw.set_hexpand (true);
			license_sw.set_vexpand (true);

			var lic_tv = new Gtk.TextView ();
			lic_tv.set_editable (false);
			lic_tv.set_cursor_visible (false);
			lic_tv.set_wrap_mode (Gtk.WrapMode.WORD_CHAR);
			lic_tv.set_left_margin (12);
			lic_tv.set_right_margin (12);
			lic_tv.set_top_margin (10);
			lic_tv.set_bottom_margin (10);
			lic_tv.set_hexpand (true);
			lic_tv.set_vexpand (true);
			lic_tv.buffer.set_text (load_full_license_text ());
			license_sw.add (lic_tv);

			var lic_css = new Gtk.CssProvider ();
			try {
				lic_css.load_from_data (
					"scrolledwindow { " +
					"  border: 1px solid alpha(currentColor, 0.22); " +
					"  border-radius: 4px; " +
					"  background-color: @theme_base_color; " +
					"} " +
					"textview, textview text { " +
					"  font-family: monospace; " +
					"  font-size: 9pt; " +
					"  background-color: @theme_base_color; " +
					"  color: @theme_fg_color; " +
					"}"
				);
				license_sw.get_style_context ().add_provider (lic_css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
				lic_tv.get_style_context ().add_provider (lic_css, Gtk.STYLE_PROVIDER_PRIORITY_USER);
			} catch (Error e) {
			}

			license_page.pack_start (license_sw, true, true, 0);

			var license_footer = new Gtk.Label (null);
			license_footer.set_use_markup (true);
			license_footer.set_markup (
				"<span size=\"small\">GNU General Public License v3.0 — " +
				"<a href=\"https://www.gnu.org/licenses/gpl-3.0.html\">www.gnu.org/licenses/gpl-3.0.html</a></span>"
			);
			license_footer.set_track_visited_links (false);
			license_footer.set_halign (Gtk.Align.CENTER);
			license_footer.margin_top = 2;
			license_footer.activate_link.connect ((uri) => {
				return Hal.Runtime.open_uri (uri, about_dlg);
			});
			license_page.pack_end (license_footer, false, true, 0);

			top_stack.add_titled (license_page, "license", "License");
			about_top_stack = top_stack;

			top_stack.notify["visible-child-name"].connect (() => {
				if (is_easter_egg_running)
					return;
				var cur = top_stack.get_visible_child_name ();
				if (cur == "license") {
					var vadj = license_sw.get_vadjustment ();
					if (vadj != null)
						vadj.set_value (0.0);
				} else if (cur == "credits") {
					var vadj = credits_sw.get_vadjustment ();
					if (vadj != null)
						vadj.set_value (0.0);
				}
			});

			// ── CSD HeaderBar with 3-tab StackSwitcher ───────────────────────
			var header = new Gtk.HeaderBar ();
			header.show_close_button = true;
			header.title = _("About WayPlank");

			var top_switcher = new Gtk.StackSwitcher ();
			top_switcher.set_stack (top_stack);
			top_switcher.set_homogeneous (true);
			foreach (var tab_btn in top_switcher.get_children ()) {
				tab_btn.button_press_event.connect (() => {
					if (is_easter_egg_running) {
						stop_about_easter_egg ();
						return Gdk.EVENT_STOP;
					}
					return Gdk.EVENT_PROPAGATE;
				});
			}
			header.set_custom_title (top_switcher);
			header.show_all ();
			about_dlg.set_titlebar (header);

			about_content_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);
			about_content_box.pack_start (top_stack, true, true, 0);
			about_dlg.add (about_content_box);
			about_content_box.show_all ();
			top_stack.set_visible_child_name ("main");

			foreach (var dock in docks) {
				if (dock.hide_manager != null)
					dock.hide_manager.refresh_visibility ();
			}

			setup_about_easter_egg (about_dlg, logo_buf);

			about_dlg.hide.connect (() => {
				stop_about_easter_egg (true);
				is_about_open = false;
				if (about_dlg == null)
					return;
				Gtk.Window? old = about_dlg;
				about_dlg = null;
				about_content_box = null;
				about_top_stack = null;
				old.destroy ();
				check_collapse_all_docks (old);
				foreach (var dock in docks) {
					if (dock.hide_manager != null)
						dock.hide_manager.refresh_visibility ();
				}
			});

			about_dlg.destroy.connect (() => {
				stop_about_easter_egg (true);
				is_about_open = false;
				about_content_box = null;
				about_top_stack = null;
				if (about_dlg != null) {
					Gtk.Window? old = about_dlg;
					about_dlg = null;
					check_collapse_all_docks (old);
					foreach (var dock in docks) {
						if (dock.hide_manager != null)
							dock.hide_manager.refresh_visibility ();
					}
				}
			});

			raise_and_focus_window (about_dlg, click_time);
		}

		static void add_credit_group_to_grid (Gtk.Grid grid, ref int row, string heading, string[] lines)
		{
			if (row > 0) {
				var spacer = new Gtk.Label ("");
				spacer.set_size_request (-1, 4);
				grid.attach (spacer, 0, row, 2, 1);
				row++;
			}

			var hdr = new Gtk.Label (null);
			hdr.set_use_markup (true);
			hdr.set_markup ("<span size=\"small\"><b>%s</b></span>".printf (GLib.Markup.escape_text (heading)));
			hdr.set_halign (Gtk.Align.END);
			hdr.set_valign (Gtk.Align.START);
			hdr.set_hexpand (true);
			hdr.set_justify (Gtk.Justification.RIGHT);
			hdr.xalign = 1.0f;
			hdr.opacity = 0.78;
			grid.attach (hdr, 0, row, 1, 1);

			for (int i = 0; i < lines.length; i++) {
				var lbl = new Gtk.Label (null);
				lbl.set_use_markup (true);
				lbl.set_markup ("<span size=\"small\">%s</span>".printf (lines[i]));
				lbl.set_track_visited_links (false);
				lbl.activate_link.connect ((uri) => {
					return Hal.Runtime.open_uri (uri, lbl.get_toplevel () as Gtk.Window);
				});
				lbl.set_selectable (false);
				lbl.set_can_focus (false);
				lbl.set_halign (Gtk.Align.START);
				lbl.set_valign (Gtk.Align.START);
				lbl.set_hexpand (true);
				lbl.set_justify (Gtk.Justification.LEFT);
				lbl.xalign = 0.0f;
				lbl.set_line_wrap (false);
				grid.attach (lbl, 1, row + i, 1, 1);
			}
			row += int.max (1, lines.length);
		}

		static string load_full_license_text ()
		{
			try {
				var bytes = GLib.resources_lookup_data ("%s/doc/LICENSE".printf (G_RESOURCE_PATH), GLib.ResourceLookupFlags.NONE);
				unowned uint8[] data = bytes.get_data ();
				if (data.length > 0)
					return ((string) data).strip ();
			} catch (Error e) {
				warning ("Unable to load embedded GPLv3 LICENSE resource: %s", e.message);
			}
			return "GNU General Public License v3.0 — https://www.gnu.org/licenses/gpl-3.0.html";
		}

		// =====================================================================
		// About Dialog Easter Egg ("Ahoy Captain — Disco Dock & Ocean Anchor")
		// Trigger: Ctrl + Alt + Shift + Left Click on the WayPlank icon in About
		// Exit:    Any key press or any mouse click anywhere
		// =====================================================================
		Gtk.DrawingArea? easter_canvas = null;
		Gee.ArrayList<Gtk.Widget>? easter_hidden_widgets = null;
		uint easter_tick_id = 0U;
		int64 easter_start_us = 0LL;
		int64 easter_last_beat_us = 0LL;
		int64 easter_last_wave_cascade_us = 0LL;
		int64 easter_last_ticker_us = 0LL;
		int64 easter_last_tab_cycle_us = 0LL;
		int easter_cascade_idx = -1;
		int easter_tab_idx = 0;
		string easter_ticker_line = "⚓ All 8 Launch Engines & 7 Glow Halos Armed!";
		Gdk.Pixbuf? easter_logo_pixbuf = null;

		const string[] EASTER_ABOUT_TABS = { "main", "credits", "license" };
		const string[] EASTER_EFFECT_NAMES = {
			"BOUNCE", "ELASTIC", "PULSE", "SPRING", "RIPPLE", "FLIP 360°", "SWING", "FLASH"
		};
		const string[] EASTER_GLOW_NAMES = {
			"CLASSIC BOX", "ICON GLOW", "SPOTLIGHT", "ROUNDED CARD", "ACCENT BAR", "RIM HALO", "REFLECTION"
		};

		static Gtk.Image? find_first_image_widget (Gtk.Widget root)
		{
			if (root is Gtk.Image)
				return (Gtk.Image) root;
			if (root is Gtk.Container) {
				foreach (var child in ((Gtk.Container) root).get_children ()) {
					var found = find_first_image_widget (child);
					if (found != null)
						return found;
				}
			}
			return null;
		}

		void setup_about_easter_egg (Gtk.Window dlg, Gdk.Pixbuf? logo_buf)
		{
			easter_logo_pixbuf = logo_buf;
			dlg.add_events (Gdk.EventMask.BUTTON_PRESS_MASK | Gdk.EventMask.KEY_PRESS_MASK);

			dlg.key_press_event.connect ((ev) => {
				if (is_easter_egg_running) {
					stop_about_easter_egg ();
					return Gdk.EVENT_STOP;
				}
				if (ev.keyval == Gdk.Key.Escape) {
					dlg.destroy ();
					return Gdk.EVENT_STOP;
				}
				return Gdk.EVENT_PROPAGATE;
			});

			dlg.button_press_event.connect ((ev) => {
				if (is_easter_egg_running) {
					stop_about_easter_egg ();
					return Gdk.EVENT_STOP;
				}
				var req = Gdk.ModifierType.CONTROL_MASK | Gdk.ModifierType.MOD1_MASK | Gdk.ModifierType.SHIFT_MASK;
				if (ev.button == Gdk.BUTTON_PRIMARY && (ev.state & req) == req) {
					var img = find_first_image_widget (dlg);
					bool hit_logo = true;
					if (img != null && img.get_mapped ()) {
						int ix = 0, iy = 0;
						Gtk.Allocation alloc;
						img.get_allocation (out alloc);
						if (img.translate_coordinates (dlg, 0, 0, out ix, out iy)) {
							hit_logo = (ev.x >= ix - 24 && ev.x <= ix + alloc.width + 24
								&& ev.y >= iy - 24 && ev.y <= iy + alloc.height + 24);
						}
					}
					if (hit_logo) {
						start_about_easter_egg ();
						return Gdk.EVENT_STOP;
					}
				}
				return Gdk.EVENT_PROPAGATE;
			});
		}

		void start_about_easter_egg ()
		{
			if (is_easter_egg_running || about_dlg == null || about_content_box == null)
				return;

			is_easter_egg_running = true;
			easter_start_us = GLib.get_monotonic_time ();
			easter_last_beat_us = 0LL;
			easter_last_wave_cascade_us = easter_start_us;
			easter_last_ticker_us = easter_start_us;
			easter_last_tab_cycle_us = easter_start_us;
			easter_cascade_idx = 0;
			easter_ticker_line = "⚓ AHOY! Full Dock Choreography Engaged!";

			about_saved_tab = (about_top_stack != null && about_top_stack.get_visible_child_name () != null)
				? about_top_stack.get_visible_child_name ()
				: "main";
			easter_tab_idx = 0;
			for (int i = 0; i < EASTER_ABOUT_TABS.length; i++) {
				if (EASTER_ABOUT_TABS[i] == about_saved_tab) {
					easter_tab_idx = i;
					break;
				}
			}

			int canvas_w = 520;
			int canvas_h = 360;
			if (about_top_stack != null) {
				Gtk.Allocation st_alloc;
				about_top_stack.get_allocation (out st_alloc);
				if (st_alloc.width > 120 && st_alloc.height > 120) {
					canvas_w = st_alloc.width;
					canvas_h = st_alloc.height;
				}
			}

			var content = about_content_box;
			easter_hidden_widgets = new Gee.ArrayList<Gtk.Widget> ();
			foreach (var child in content.get_children ()) {
				if (child != easter_canvas && child.get_visible ()) {
					easter_hidden_widgets.add (child);
					child.hide ();
				}
			}

			if (easter_canvas == null) {
				easter_canvas = new Gtk.DrawingArea ();
				easter_canvas.set_size_request (canvas_w, canvas_h);
				easter_canvas.set_hexpand (true);
				easter_canvas.set_vexpand (true);
				easter_canvas.set_can_focus (true);
				easter_canvas.add_events (Gdk.EventMask.BUTTON_PRESS_MASK | Gdk.EventMask.KEY_PRESS_MASK);
				easter_canvas.button_press_event.connect (() => {
					stop_about_easter_egg ();
					return Gdk.EVENT_STOP;
				});
				easter_canvas.key_press_event.connect (() => {
					stop_about_easter_egg ();
					return Gdk.EVENT_STOP;
				});
				easter_canvas.draw.connect (draw_easter_egg_canvas);
				content.pack_start (easter_canvas, true, true, 0);
			}
			easter_canvas.show ();
			easter_canvas.grab_focus ();

			foreach (var dock in docks) {
				if (dock.app_provider != null) {
					if (dock.app_provider.is_docklets_accordion_enabled () && !dock.app_provider.docklets_expanded)
						dock.app_provider.expand_docklets ();
					if (dock.app_provider.is_pinned_accordion_enabled () && !dock.app_provider.pinned_expanded)
						dock.app_provider.expand_pinned ();
				}
				if (dock.renderer != null) {
					dock.renderer.easter_egg_active = true;
					dock.renderer.animated_draw ();
				}
				if (dock.hide_manager != null)
					dock.hide_manager.refresh_visibility ();
			}

			easter_tick_id = easter_canvas.add_tick_callback ((widget, frame_clock) => {
				if (!is_easter_egg_running)
					return Source.REMOVE;

				int64 now = GLib.get_monotonic_time ();
				tick_easter_egg_dock_dance (now);
				widget.queue_draw ();
				return Source.CONTINUE;
			});
		}

		public void stop_about_easter_egg (bool destroying = false)
		{
			if (!is_easter_egg_running)
				return;

			is_easter_egg_running = false;
			if (easter_tick_id != 0U && easter_canvas != null) {
				easter_canvas.remove_tick_callback (easter_tick_id);
			}
			easter_tick_id = 0U;

			if (easter_canvas != null) {
				if (!destroying)
					easter_canvas.destroy ();
				easter_canvas = null;
			}

			if (easter_hidden_widgets != null) {
				if (!destroying) {
					foreach (var w in easter_hidden_widgets) {
						if (w != null)
							w.show ();
					}
				}
				easter_hidden_widgets = null;
			}

			if (!destroying && about_top_stack != null)
				about_top_stack.set_visible_child_name (about_saved_tab);

			foreach (var dock in docks) {
				foreach (var item in dock.VisibleItems)
					item.stop_dance ();
				if (dock.renderer != null) {
					dock.renderer.easter_egg_active = false;
					dock.renderer.local_cursor.x = -1;
					dock.renderer.local_cursor.y = -1;
					dock.renderer.animated_draw ();
				}
				dock.check_collapse_after_interaction ();
				if (dock.hide_manager != null)
					dock.hide_manager.refresh_visibility ();
			}
		}

		void tick_easter_egg_dock_dance (int64 now_us)
		{
			if (about_top_stack != null && now_us - easter_last_tab_cycle_us >= 400000LL) {
				easter_last_tab_cycle_us = now_us;
				easter_tab_idx = (easter_tab_idx + 1) % EASTER_ABOUT_TABS.length;
				about_top_stack.set_visible_child_name (EASTER_ABOUT_TABS[easter_tab_idx]);
			}

			foreach (var dock in docks) {
				var items = dock.VisibleItems;
				if (items.size == 0)
					continue;

				// 1. Periodic sequential cascade wave across all icons every 2.8s
				if (now_us - easter_last_wave_cascade_us >= 75000LL) {
					easter_last_wave_cascade_us = now_us;
					if (easter_cascade_idx >= 0 && easter_cascade_idx < items.size) {
						var c_item = items.get (easter_cascade_idx);
						if (!(c_item is SeparatorDockItem)) {
							int eff = (easter_cascade_idx + (int) ((now_us / 500000LL) % 8)) % 8;
							int hl = (easter_cascade_idx % 7);
							c_item.trigger_dance (eff, hl);
							if (now_us - easter_last_ticker_us >= 2000000LL) {
								easter_last_ticker_us = now_us;
								string label = (c_item.Text != null && c_item.Text != "") ? c_item.Text : "WayPlank";
								easter_ticker_line = "⚡ %s  ➔  [%s  +  %s]".printf (
									label, EASTER_EFFECT_NAMES[eff], EASTER_GLOW_NAMES[hl]
								);
							}
						}
						easter_cascade_idx++;
						if (easter_cascade_idx >= items.size)
							easter_cascade_idx = -1;
					} else if (now_us - easter_start_us > 1500000LL && ((now_us / 100000LL) % 28 == 0)) {
						easter_cascade_idx = 0;
					}
				}

				// 2. Random multi-icon bursts every 130 ms so all icons dance with random effects
				if (now_us - easter_last_beat_us >= 130000LL) {
					easter_last_beat_us = now_us;
					int bursts = int.min (2, items.size);
					for (int b = 0; b < bursts; b++) {
						int idx = GLib.Random.int_range (0, items.size);
						var item = items.get (idx);
						if (item is SeparatorDockItem)
							continue;
						int eff = GLib.Random.int_range (0, 8);
						int hl = GLib.Random.int_range (0, 7);
						item.trigger_dance (eff, hl);
						if (b == 0 && now_us - easter_last_ticker_us >= 2000000LL) {
							easter_last_ticker_us = now_us;
							string label = (item.Text != null && item.Text != "") ? item.Text : "WayPlank";
							easter_ticker_line = "🎵 %s  ➔  [%s  +  %s]".printf (
								label, EASTER_EFFECT_NAMES[eff], EASTER_GLOW_NAMES[hl]
							);
						}
					}
				}

				if (dock.renderer != null)
					dock.renderer.animated_draw ();
			}
		}

		bool draw_easter_egg_canvas (Cairo.Context cr)
		{
			if (easter_canvas == null)
				return false;

			double w = easter_canvas.get_allocated_width ();
			double h = easter_canvas.get_allocated_height ();
			double t = (GLib.get_monotonic_time () - easter_start_us) / 1000000.0;

			// 1. Deep night sky & ocean backdrop gradient
			var sky = new Cairo.Pattern.linear (0, 0, 0, h);
			sky.add_color_stop_rgb (0.00, 0.03, 0.05, 0.12);
			sky.add_color_stop_rgb (0.55, 0.06, 0.14, 0.28);
			sky.add_color_stop_rgb (1.00, 0.04, 0.22, 0.38);
			cr.set_source (sky);
			cr.rectangle (0, 0, w, h);
			cr.fill ();

			// 2. Twinkling starfield
			for (int i = 0; i < 36; i++) {
				double sx = ((i * 97 + 31) % 100) / 100.0 * w;
				double sy = ((i * 53 + 17) % 100) / 100.0 * (h * 0.58);
				double twinkle = 0.25 + 0.75 * (0.5 + 0.5 * Math.sin (t * (2.2 + (i % 5) * 0.7) + i));
				double sr = (i % 4 == 0) ? 2.1 : 1.3;
				cr.set_source_rgba (1.0, 0.98, 0.90, twinkle * 0.85);
				cr.arc (sx, sy, sr, 0, 2.0 * Math.PI);
				cr.fill ();
			}

			// 3. Multi-burst fireworks in the sky
			double[,] fw_colors = {
				{ 1.00, 0.82, 0.22 }, // Gold
				{ 0.20, 0.92, 1.00 }, // Cyan
				{ 1.00, 0.32, 0.78 }, // Magenta
				{ 0.30, 1.00, 0.58 }, // Emerald
				{ 1.00, 0.48, 0.24 }  // Coral
			};
			for (int f = 0; f < 5; f++) {
				double cycle = (t * 0.85 + f * 0.37);
				double phase = cycle - Math.floor (cycle);
				int burst_seed = (int) Math.floor (cycle) * 7 + f * 13;
				double fx = w * (0.15 + 0.70 * (((burst_seed * 43 + 19) % 100) / 100.0));
				double fy = h * (0.16 + 0.28 * (((burst_seed * 29 + 7) % 100) / 100.0));
				double max_r = 52.0 + (f % 3) * 16.0;
				double r = max_r * (1.0 - Math.pow (1.0 - phase, 2.2));
				double alpha = (1.0 - phase) * (1.0 - phase);
				double cr_col = fw_colors[f, 0];
				double cg_col = fw_colors[f, 1];
				double cb_col = fw_colors[f, 2];

				for (int p = 0; p < 18; p++) {
					double ang = (2.0 * Math.PI * p) / 18.0 + f * 0.2;
					double px = fx + Math.cos (ang) * r;
					double py = fy + Math.sin (ang) * r + 14.0 * phase * phase;
					cr.set_source_rgba (cr_col, cg_col, cb_col, alpha * 0.9);
					cr.arc (px, py, 2.6 * (1.0 - 0.5 * phase), 0, 2.0 * Math.PI);
					cr.fill ();
				}
			}

			// 4. Rotating compass rose / sunburst halo behind the anchor
			double cx = w * 0.5;
			double ship_bob = Math.sin (t * 3.2) * 9.0;
			double cy = h * 0.47 + ship_bob;

			cr.save ();
			cr.translate (cx, cy);
			cr.rotate (t * 0.65);
			for (int ray = 0; ray < 12; ray++) {
				cr.rotate (2.0 * Math.PI / 12.0);
				var ray_pat = new Cairo.Pattern.linear (0, 0, 0, -92);
				ray_pat.add_color_stop_rgba (0.0, 0.25, 0.85, 1.0, 0.32);
				ray_pat.add_color_stop_rgba (1.0, 0.25, 0.85, 1.0, 0.0);
				cr.set_source (ray_pat);
				cr.move_to (-8, 0);
				cr.line_to (0, -92);
				cr.line_to (8, 0);
				cr.close_path ();
				cr.fill ();
			}
			cr.restore ();

			// 5. Back ocean wave
			draw_ocean_wave_layer (cr, w, h, h * 0.60, 11.0, 0.022, t * 2.4, 0.08, 0.42, 0.68, 0.55);

			// 6. Surfing WayPlank Anchor (rocking + periodic 360° coin flip)
			if (easter_logo_pixbuf != null) {
				cr.save ();
				cr.translate (cx, cy);
				double rock_angle = Math.sin (t * 2.8) * 0.24;
				cr.rotate (rock_angle);

				double flip_mod = Math.fmod (t, 4.0);
				double sx = 1.0;
				if (flip_mod > 3.0) {
					double fp = (flip_mod - 3.0);
					sx = Math.cos (2.0 * Math.PI * fp);
					if (Math.fabs (sx) < 0.05)
						sx = (sx >= 0.0 ? 0.05 : -0.05);
				}
				double pulse_s = 1.0 + 0.08 * Math.sin (t * 5.6);
				cr.scale (sx * pulse_s, pulse_s);
				Gdk.cairo_set_source_pixbuf (cr, easter_logo_pixbuf, -easter_logo_pixbuf.width / 2.0, -easter_logo_pixbuf.height / 2.0);
				cr.paint ();
				cr.restore ();
			}

			// 7. Mid & front ocean waves
			draw_ocean_wave_layer (cr, w, h, h * 0.65, 14.0, 0.026, -t * 3.1 + 1.2, 0.12, 0.58, 0.84, 0.68);
			draw_ocean_wave_layer (cr, w, h, h * 0.71, 12.0, 0.032, t * 3.9 + 2.5, 0.18, 0.74, 0.96, 0.80);

			// 8. 20-Band Rainbow Spectrum Equalizer at the bottom
			int bars = 20;
			double bar_w = (w - 80.0) / bars;
			double base_y = h - 42.0;
			for (int b = 0; b < bars; b++) {
				double bh = 8.0 + 28.0 * Math.fabs (Math.sin (t * 6.5 + b * 0.55) * Math.cos (t * 3.2 - b * 0.3));
				double bx = 40.0 + b * bar_w;
				double hue_deg = Math.fmod (((b / (double) bars) + t * 0.25) * 360.0, 360.0);
				var bar_col = Color.from_hsv (hue_deg, 0.85, 1.0);
				cr.set_source_rgba (bar_col.red, bar_col.green, bar_col.blue, 0.88);
				cr.rectangle (bx + 2.0, base_y - bh, bar_w - 4.0, bh);
				cr.fill ();
			}

			// 9. Title Banner & Smooth Right-to-Left Scrolling Hall of Fame Marquee (Pango Full CJK / Unicode Layout)
			var title_layout = Pango.cairo_create_layout (cr);
			title_layout.set_font_description (Pango.FontDescription.from_string ("Sans Bold 10"));
			string title = "⚓  AHOY CAPTAIN! FULL STEAM AHEAD ON WAYLAND LINUX • FREEBSD • WINDOWS!  ⚓";
			title_layout.set_text (title, -1);
			int title_w = 0, title_h = 0;
			title_layout.get_pixel_size (out title_w, out title_h);
			double max_title_w = double.max (100.0, w - 20.0);
			double title_scale = (title_w > max_title_w) ? (max_title_w / title_w) : 1.0;
			double title_x = (w - title_w * title_scale) / 2.0;
			double title_y = 10.0;
			cr.save ();
			cr.translate (title_x, title_y);
			cr.scale (title_scale, title_scale);
			cr.set_source_rgba (0.0, 0.0, 0.0, 0.65);
			cr.move_to (1.5, 1.5);
			Pango.cairo_show_layout (cr, title_layout);
			cr.set_source_rgba (1.0, 0.90, 0.35, 1.0);
			cr.move_to (0.0, 0.0);
			Pango.cairo_show_layout (cr, title_layout);
			cr.restore ();

			// Continuous right-to-left scrolling Hall of Fame banner (WayPlank credits from VERSION + immutable Plank tribute)
			string hall_of_fame = ReleaseMetadata.get_default ().get_hall_of_fame (
				"Original Plank Creators (Tribute): Robert Dyer, Michal Hruby, Rico Tzschichholz"
			);
			double pill_x = 16.0;
			double pill_y = 40.0;
			double pill_w = w - 32.0;
			double pill_h = 26.0;

			cr.save ();
			cr.set_source_rgba (0.02, 0.08, 0.18, 0.82);
			cr.rectangle (pill_x, pill_y, pill_w, pill_h);
			cr.fill_preserve ();
			cr.set_source_rgba (0.35, 0.82, 1.0, 0.45);
			cr.set_line_width (1.0);
			cr.stroke ();

			cr.rectangle (pill_x + 4.0, pill_y, pill_w - 8.0, pill_h);
			cr.clip ();

			var marquee_layout = Pango.cairo_create_layout (cr);
			marquee_layout.set_font_description (Pango.FontDescription.from_string ("Sans Bold 10"));
			marquee_layout.set_text (hall_of_fame, -1);
			int mq_w = 0, mq_h = 0;
			marquee_layout.get_pixel_size (out mq_w, out mq_h);
			double text_w = double.max ((double) mq_w, 400.0);
			double scroll_px = Math.fmod (t * 78.0, text_w);
			double start_x = pill_x + pill_w - scroll_px;
			double mq_y = pill_y + (pill_h - mq_h) / 2.0;

			cr.set_source_rgba (0.55, 0.95, 1.0, 0.98);
			cr.move_to (start_x, mq_y);
			Pango.cairo_show_layout (cr, marquee_layout);
			cr.move_to (start_x + text_w, mq_y);
			Pango.cairo_show_layout (cr, marquee_layout);
			if (start_x - text_w < pill_x + pill_w) {
				cr.move_to (start_x - text_w, mq_y);
				Pango.cairo_show_layout (cr, marquee_layout);
			}
			cr.restore ();

			// Footer hint (Pango layout)
			var hint_layout = Pango.cairo_create_layout (cr);
			hint_layout.set_font_description (Pango.FontDescription.from_string ("Sans Italic 9"));
			string hint = "Press any key or click anywhere to drop anchor";
			hint_layout.set_text (hint, -1);
			int hint_w = 0, hint_h = 0;
			hint_layout.get_pixel_size (out hint_w, out hint_h);
			cr.set_source_rgba (0.85, 0.94, 1.0, 0.90);
			cr.move_to ((w - hint_w) / 2.0, h - hint_h - 10.0);
			Pango.cairo_show_layout (cr, hint_layout);

			return true;
		}

		static void draw_ocean_wave_layer (Cairo.Context cr, double w, double h, double y_base, double amp, double freq, double phase, double r, double g, double b, double alpha)
		{
			cr.save ();
			cr.move_to (0, h);
			for (double x = 0; x <= w; x += 6.0) {
				double y = y_base + Math.sin (x * freq + phase) * amp + Math.cos (x * freq * 0.5 - phase * 0.7) * (amp * 0.4);
				cr.line_to (x, y);
			}
			cr.line_to (w, h);
			cr.close_path ();

			var wpat = new Cairo.Pattern.linear (0, y_base - amp, 0, h);
			wpat.add_color_stop_rgba (0.0, r, g, b, alpha);
			wpat.add_color_stop_rgba (1.0, r * 0.25, g * 0.35, b * 0.55, alpha);
			cr.set_source (wpat);
			cr.fill_preserve ();

			cr.set_source_rgba (1.0, 1.0, 1.0, alpha * 0.45);
			cr.set_line_width (2.0);
			cr.stroke ();
			cr.restore ();
		}
		
		void raise_and_focus_window (Gtk.Window window, uint32 event_time = 0)
		{
			window.show_all ();
			window.deiconify ();
			window.set_keep_above (true);
			uint32 time = event_time != 0 ? event_time : Gtk.get_current_event_time ();
			if (time != 0) {
				window.present_with_time (time);
			} else {
				window.present ();
			}
			var gdk_win = window.get_window ();
			if (gdk_win != null) {
				gdk_win.raise ();
				gdk_win.focus (time != 0 ? time : Gdk.CURRENT_TIME);
			}
			window.grab_focus ();

			if (!window.get_mapped ()) {
				ulong map_handler = 0;
				map_handler = window.map.connect (() => {
					if (window.get_visible ()) {
						uint32 t = event_time != 0 ? event_time : Gtk.get_current_event_time ();
						if (t != 0)
							window.present_with_time (t);
						else
							window.present ();
						window.grab_focus ();
					}
					if (map_handler != 0) {
						GLib.SignalHandler.disconnect (window, map_handler);
						map_handler = 0;
					}
				});
			}
		}

		/**
		 * Displays the preferences dialog.
		 *
		 * @param controller the dock to show preferences for
		 */
		void show_preferences (DockController controller, string? page_name = null)
		{
			uint32 click_time = Gtk.get_current_event_time ();
			if (preferences_dlg != null) {
				preferences_dlg.controller = controller;
				if (page_name != null)
					preferences_dlg.show_page (page_name);
				raise_and_focus_window (preferences_dlg, click_time);
				return;
			}
			
			preferences_dlg = new PreferencesWindow (controller);
			if (page_name != null)
				preferences_dlg.show_page (page_name);
			
			preferences_dlg.destroy.connect (() => {
				if (preferences_dlg == null)
					return;
				Gtk.Window? old = preferences_dlg;
				preferences_dlg = null;
				check_collapse_all_docks (old);
			});
			
			preferences_dlg.hide.connect (() => {
				if (preferences_dlg == null || preferences_dlg.suppress_destroy_on_hide)
					return;
				Gtk.Window? old = preferences_dlg;
				preferences_dlg = null;
				old.destroy ();
				check_collapse_all_docks (old);
			});
			
			raise_and_focus_window (preferences_dlg, click_time);
		}

		void show_help ()
		{
			uint32 click_time = Gtk.get_current_event_time ();
			if (help_dlg != null) {
				raise_and_focus_window (help_dlg, click_time);
				return;
			}

			help_dlg = new HelpWindow ();

			help_dlg.destroy.connect (() => {
				if (help_dlg == null)
					return;
				Gtk.Window? old = help_dlg;
				help_dlg = null;
				check_collapse_all_docks (old);
			});

			help_dlg.hide.connect (() => {
				if (help_dlg == null)
					return;
				Gtk.Window? old = help_dlg;
				help_dlg = null;
				old.destroy ();
				check_collapse_all_docks (old);
			});

			raise_and_focus_window (help_dlg, click_time);
		}

		void show_first_run (DockController controller)
		{
			uint32 click_time = Gtk.get_current_event_time ();
			if (first_run_dlg != null) {
				raise_and_focus_window (first_run_dlg, click_time);
				return;
			}

			first_run_dlg = new FirstRunWindow (controller);

			first_run_dlg.destroy.connect (() => {
				if (first_run_dlg == null)
					return;
				Gtk.Window? old = first_run_dlg;
				first_run_dlg = null;
				check_collapse_all_docks (old);
			});

			first_run_dlg.hide.connect (() => {
				if (first_run_dlg == null)
					return;
				Gtk.Window? old = first_run_dlg;
				first_run_dlg = null;
				old.destroy ();
				check_collapse_all_docks (old);
			});

			raise_and_focus_window (first_run_dlg, click_time);
		}

		void show_load_environment_failed (DockController controller)
		{
			string details = controller.prefs.load_environment_failed_details;
			var discarded_parts = new Gee.ArrayList<string> ();
			if (docks != null) {
				foreach (var d in docks) {
					if (d.prefs != null && d.prefs.discarded_dockitems_details != "") {
						if (docks.size > 1)
							discarded_parts.add ("%s: %s".printf (d.name, d.prefs.discarded_dockitems_details));
						else
							discarded_parts.add (d.prefs.discarded_dockitems_details);
					}
				}
			}
			string discarded = (discarded_parts.size > 0)
				? string.joinv (", ", DockPreferences.list_to_strv (discarded_parts))
				: controller.prefs.discarded_dockitems_details;
			string secondary = "";
			if (details != "" && discarded != "") {
				secondary = "%s\n%s\n\n%s\n%s".printf (
					_("Defaulting partially to default config for:"),
					details,
					_("Discarded corrupted or invalid dockitem:"),
					discarded
				);
			} else if (discarded != "") {
				secondary = "%s\n%s".printf (_("Discarded corrupted or invalid dockitem:"), discarded);
			} else {
				if (details == "")
					details = _("All settings (corrupted latch-state.ini)");
				secondary = "%s\n%s".printf (_("Defaulting partially to default config for:"), details);
			}
			warning ("Load environment failed — %s", secondary.replace ("\n", " "));

			if (Environment.get_variable ("WAYPLANK_NO_PROMPT") == "1")
				return;

			uint32 click_time = Gtk.get_current_event_time ();
			if (env_error_dlg != null) {
				raise_and_focus_window (env_error_dlg, click_time);
				return;
			}

			env_error_dlg = new Gtk.MessageDialog (
				null,
				0,
				Gtk.MessageType.WARNING,
				Gtk.ButtonsType.OK,
				"%s",
				_("Load environment failed")
			);
			env_error_dlg.secondary_text = secondary;
			env_error_dlg.set_title (_("Load environment failed"));
			env_error_dlg.set_role ("help");
			env_error_dlg.set_position (Gtk.WindowPosition.CENTER);
			env_error_dlg.set_keep_above (true);

			env_error_dlg.response.connect ((resp) => {
				if (resp == Gtk.ResponseType.OK) {
					DockPreferences.allow_disk_writes_after_user_action ();
					if (docks != null && docks.size > 0) {
						foreach (var d in docks) {
							if (d != null && d.prefs != null) {
								d.prefs.purge_discarded_dockitems (d.launchers_folder);
								d.prefs.flush_to_disk ();
							}
						}
					} else if (controller != null && controller.prefs != null) {
						controller.prefs.purge_discarded_dockitems (controller.launchers_folder);
						controller.prefs.flush_to_disk ();
					}
				}
				if (env_error_dlg != null)
					env_error_dlg.hide ();
			});

			env_error_dlg.destroy.connect (() => {
				if (env_error_dlg == null)
					return;
				Gtk.Window? old = env_error_dlg;
				env_error_dlg = null;
				check_collapse_all_docks (old);
			});

			env_error_dlg.hide.connect (() => {
				if (env_error_dlg == null)
					return;
				Gtk.Window? old = env_error_dlg;
				env_error_dlg = null;
				old.destroy ();
				check_collapse_all_docks (old);
			});

			raise_and_focus_window (env_error_dlg, click_time);
		}

		void show_guide ()
		{
			string guide_b64 = "";
			try {
				var bytes = GLib.resources_lookup_data ("/net/launchpad/plank/doc/guide.md", GLib.ResourceLookupFlags.NONE);
				if (bytes != null) {
					unowned uint8[] data = bytes.get_data ();
					guide_b64 = GLib.Base64.encode (data);
				}
			} catch (GLib.Error e) {
				warning ("Failed to load guide resource: %s", e.message);
				return;
			}

			if (guide_b64 == "")
				return;

			string banner_b64 = "";
			string banner_mime = "image/png";
			try {
				var b_bytes = GLib.resources_lookup_data ("/net/launchpad/plank/doc/banner.jpg", GLib.ResourceLookupFlags.NONE);
				if (b_bytes != null) {
					unowned uint8[] b_data = b_bytes.get_data ();
					banner_b64 = GLib.Base64.encode (b_data);
					banner_mime = "image/jpeg";
				}
			} catch (GLib.Error e) {
				try {
					var b_bytes = GLib.resources_lookup_data ("/net/launchpad/plank/doc/banner.png", GLib.ResourceLookupFlags.NONE);
					if (b_bytes != null) {
						unowned uint8[] b_data = b_bytes.get_data ();
						banner_b64 = GLib.Base64.encode (b_data);
						banner_mime = "image/png";
					}
				} catch (GLib.Error e2) { }
			}

			var guide_imgs_json = new StringBuilder ("{");
			bool first_gimg = true;
			try {
				string[] img_children = GLib.resources_enumerate_children (
					"/net/launchpad/plank/doc/images", GLib.ResourceLookupFlags.NONE);
				foreach (unowned string fname in img_children) {
					try {
						var ibytes = GLib.resources_lookup_data (
							"/net/launchpad/plank/doc/images/" + fname, GLib.ResourceLookupFlags.NONE);
						if (ibytes == null)
							continue;
						unowned uint8[] idata = ibytes.get_data ();
						string ib64 = GLib.Base64.encode (idata);
						string mime = fname.has_suffix (".png") ? "image/png" : "image/jpeg";
						string stem = fname.has_suffix (".jpg")
							? fname.substring (0, fname.length - 4)
							: (fname.has_suffix (".png") ? fname.substring (0, fname.length - 4) : fname);
						if (!first_gimg)
							guide_imgs_json.append (",");
						first_gimg = false;
						guide_imgs_json.append_printf ("\"%s.png\":\"data:%s;base64,%s\",\"%s.jpg\":\"data:%s;base64,%s\"",
							stem, mime, ib64, stem, mime, ib64);
					} catch (GLib.Error e_img) { }
				}
			} catch (GLib.Error e_dir) { }
			guide_imgs_json.append ("}");

			string cache_dir = Path.build_filename (Environment.get_user_cache_dir (), "wayplank");
			DirUtils.create_with_parents (cache_dir, 0755);
			string html_path = Path.build_filename (cache_dir, "wayplank_user_guide.html");

			var env_candidates = new Gee.ArrayList<string?> ();
			env_candidates.add (Environment.get_variable ("LANGUAGE"));
			env_candidates.add (Environment.get_variable ("LC_ALL"));
			env_candidates.add (Environment.get_variable ("LC_MESSAGES"));
			env_candidates.add (Environment.get_variable ("LANG"));
			env_candidates.add (Intl.setlocale (LocaleCategory.MESSAGES, null));
			foreach (unowned string lang_name in Intl.get_language_names ())
				env_candidates.add (lang_name);

			string sys_lang = "en";
			foreach (string? cand_raw in env_candidates) {
				if (cand_raw == null || cand_raw.strip () == "")
					continue;
				string first_tok = cand_raw.split (":")[0].strip ();
				int dot_idx = first_tok.index_of_char ('.');
				if (dot_idx >= 0)
					first_tok = first_tok.substring (0, dot_idx);
				int at_idx = first_tok.index_of_char ('@');
				if (at_idx >= 0)
					first_tok = first_tok.substring (0, at_idx);
				string norm_loc = first_tok.down ().replace ("-", "_");
				if (norm_loc == "" || norm_loc == "c" || norm_loc == "posix")
					continue;
				if (norm_loc == "en" || norm_loc.has_prefix ("en_")) {
					sys_lang = "en";
					break;
				}
				if (norm_loc == "zh_tw" || norm_loc == "zh_hk" || norm_loc == "zh_hant") {
					sys_lang = "zh-TW";
					break;
				}
				if (norm_loc.has_prefix ("zh")) {
					sys_lang = "zh-CN";
					break;
				}
				string base_lang = norm_loc.split ("_")[0];
				if (base_lang.length >= 2 && base_lang.length <= 3) {
					bool valid_iso = true;
					for (int ci = 0; ci < base_lang.length; ci++) {
						char ch = base_lang[ci];
						if (ch < 'a' || ch > 'z') {
							valid_iso = false;
							break;
						}
					}
					if (valid_iso) {
						sys_lang = base_lang;
						break;
					}
				}
			}

			var builder = new StringBuilder ();
			builder.append ("""<!DOCTYPE html>
<html lang="en" translate="yes">
<head>
  <meta charset="utf-8">
  <title>WayPlank - User Guide & Reference Manual</title>
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/github-markdown-css@5/github-markdown.min.css">
  <style>
    body {
      box-sizing: border-box;
      min-width: 200px;
      max-width: 1060px;
      margin: 0 auto;
      padding: 40px 24px;
      background-color: #0d1117;
      color: #c9d1d9;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "Noto Sans", Helvetica, Arial, sans-serif;
      scroll-behavior: smooth;
    }
    @media (prefers-color-scheme: light) {
      body { background-color: #ffffff; color: #24292f; }
    }
    .markdown-body {
      background-color: transparent !important;
    }
    .mermaid {
      background: rgba(255, 255, 255, 0.03);
      border: 1px solid rgba(255, 255, 255, 0.1);
      border-radius: 8px;
      padding: 20px;
      text-align: center;
      margin: 24px 0;
      overflow-x: auto;
    }
    h1, h2, h3, h4, h5, h6 {
      scroll-margin-top: 24px;
    }
    #wp-lang-bar {
      display: flex;
      align-items: center;
      justify-content: flex-end;
      gap: 10px;
      margin-bottom: 16px;
      padding: 8px 14px;
      border-radius: 8px;
      background: rgba(128, 128, 128, 0.10);
      border: 1px solid rgba(128, 128, 128, 0.22);
      font-size: 13px;
    }
    #wp-lang-select {
      padding: 4px 10px;
      border-radius: 6px;
      border: 1px solid rgba(128, 128, 128, 0.35);
      background: inherit;
      color: inherit;
      font-weight: 600;
      cursor: pointer;
    }
    #wp-trans-status {
      opacity: 0.78;
      font-size: 12px;
    }
  </style>
  <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js"></script>
  <script src="https://res.zvo.cn/translate/translate.js" async onerror="this.remove()"></script>
</head>
<body class="markdown-body">
  <div id="wp-lang-bar" class="notranslate" translate="no">
    <span id="wp-trans-status">🌐 Language:</span>
    <select id="wp-lang-select" aria-label="Language">
      <option value="en">English (Original)</option>
      <option value="zh-CN">中文 (简体)</option>
      <option value="it">Italiano</option>
      <option value="es">Español</option>
      <option value="fr">Français</option>
      <option value="ca">Català</option>
      <option value="de">Deutsch</option>
      <option value="uk">Українська</option>
      <option value="ru">Русский</option>
      <option value="ar">العربية</option>
    </select>
  </div>
  <div id="content">Loading user guide...</div>
  <script>
    const INITIAL_LANG = '""");
			builder.append (sys_lang);
			builder.append ("""';
    const b64 = '""");
			builder.append (guide_b64);
			builder.append ("""';
    const bannerB64 = '""");
			builder.append (banner_b64);
			builder.append ("""';
    const bannerMime = '""");
			builder.append (banner_mime);
			builder.append ("""';
    const guideImages = """);
			builder.append (guide_imgs_json.str);
			builder.append (""";
    const bytes = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
    const md = new TextDecoder().decode(bytes);

    function escapeHtml(str) {
      return str.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }

    function slugify(text) {
      return text.toLowerCase()
        .replace(/<[^>]*>/g, '')
        .replace(/[^\w\s-]/g, '')
        .trim()
        .replace(/\s+/g, '-');
    }

    try {
      if (typeof marked !== 'undefined') {
        const isDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
        if (typeof mermaid !== 'undefined') {
          mermaid.initialize({ startOnLoad: false, theme: isDark ? 'dark' : 'default' });
        }

        const renderer = new marked.Renderer();
        const origCode = renderer.code.bind(renderer);
        renderer.code = function(token, lang, escaped) {
          let codeText = typeof token === 'object' && token !== null ? token.text : token;
          let codeLang = typeof token === 'object' && token !== null ? token.lang : lang;
          if (codeLang === 'mermaid') {
            return '<pre class="mermaid notranslate" translate="no">' + codeText + '</pre>';
          }
          return origCode(token, lang, escaped);
        };

        marked.setOptions({ renderer: renderer });
        const contentDiv = document.getElementById('content');
        contentDiv.innerHTML = marked.parse(md);

        contentDiv.querySelectorAll('img').forEach(img => {
          const src = img.getAttribute('src') || '';
          const m = src.match(/(?:^|\/)images\/([^\/?#]+)$/);
          if (m && guideImages[m[1]]) {
            img.src = guideImages[m[1]];
            img.style.maxWidth = '100%';
            img.style.height = 'auto';
            img.style.borderRadius = '8px';
            img.style.boxShadow = '0 4px 16px rgba(0,0,0,0.22)';
            img.style.border = '1px solid rgba(128,128,128,0.22)';
            img.style.margin = '12px 0';
          }
        });

        contentDiv.querySelectorAll('pre, code, .mermaid, kbd, tt').forEach(el => {
          el.classList.add('notranslate');
          el.setAttribute('translate', 'no');
        });

        // Ensure every heading has matching slug IDs for navigation before any translation
        document.querySelectorAll('h1, h2, h3, h4, h5, h6').forEach(h => {
          const raw = h.textContent.trim();
          const slug = slugify(raw);
          if (!h.id) {
            h.id = slug;
          }
          h.setAttribute('data-orig-slug', slug);
          const altSlug = slug.replace(/^[0-9]+-/, '');
          if (altSlug && altSlug !== slug) {
            const anchor = document.createElement('a');
            anchor.id = altSlug;
            h.parentNode.insertBefore(anchor, h);
          }
        });

        // Add banner image right under the main title if available
        if (bannerB64) {
          const bannerDiv = document.createElement('div');
          bannerDiv.style.textAlign = 'center';
          bannerDiv.style.margin = '20px 0 35px 0';
          bannerDiv.innerHTML = '<img src="data:' + bannerMime + ';base64,' + bannerB64 + '" alt="WayPlank Release Banner" style="max-width:100%; height:auto; border-radius:10px; box-shadow:0 6px 20px rgba(0,0,0,0.35); border:1px solid rgba(255,255,255,0.15);">';
          const firstH1 = contentDiv.querySelector('h1');
          if (firstH1 && firstH1.nextSibling) {
            firstH1.parentNode.insertBefore(bannerDiv, firstH1.nextSibling);
          } else {
            contentDiv.insertBefore(bannerDiv, contentDiv.firstChild);
          }
        }

        // Intercept TOC link clicks and perform robust navigation in Chrome/Firefox
        document.addEventListener('click', function(e) {
          const link = e.target.closest('a[href^="#"]');
          if (!link) return;

          const href = link.getAttribute('href');
          if (!href || href === '#') return;

          const targetId = href.substring(1);
          let target = document.getElementById(targetId);

          if (!target) {
            const normTarget = targetId.toLowerCase().replace(/[^a-z0-9]/g, '');
            for (const h of document.querySelectorAll('h1, h2, h3, h4, h5, h6')) {
              const origSlug = (h.getAttribute('data-orig-slug') || h.textContent).toLowerCase().replace(/[^a-z0-9]/g, '');
              if (origSlug.includes(normTarget) || normTarget.includes(origSlug)) {
                target = h;
                break;
              }
            }
          }

          if (target) {
            e.preventDefault();
            target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            history.pushState(null, null, href);
          }
        });

        if (typeof mermaid !== 'undefined') {
          mermaid.run({ querySelector: '.mermaid' });
        }

        // Multi-Provider Auto-Translator (Europe Fast-Path + China-Safe Fallback)
        const textNodes = [];
        const walker = document.createTreeWalker(contentDiv, NodeFilter.SHOW_TEXT, {
          acceptNode: function(node) {
            if (!node.nodeValue || !node.nodeValue.trim()) return NodeFilter.FILTER_REJECT;
            const p = node.parentElement;
            if (!p || p.closest('pre, code, .mermaid, .notranslate, script, style, kbd, tt')) {
              return NodeFilter.FILTER_REJECT;
            }
            return NodeFilter.FILTER_ACCEPT;
          }
        });
        let n;
        while ((n = walker.nextNode())) {
          textNodes.push({ node: n, orig: n.nodeValue });
        }

        async function fetchWithTimeout(url, ms) {
          const ctrl = new AbortController();
          const id = setTimeout(() => ctrl.abort(), ms);
          try {
            const res = await fetch(url, { signal: ctrl.signal });
            if (!res.ok) throw new Error('HTTP ' + res.status);
            return await res.json();
          } finally {
            clearTimeout(id);
          }
        }

        async function translateBatchGoogle(batchText, targetLang) {
          const url = 'https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl='
            + encodeURIComponent(targetLang) + '&dt=t&q=' + encodeURIComponent(batchText);
          const data = await fetchWithTimeout(url, 2800);
          if (!Array.isArray(data) || !Array.isArray(data[0])) throw new Error('Invalid GTX response');
          return data[0].map(part => part[0] || '').join('');
        }

        async function translateBatchMyMemory(batchText, targetLang) {
          const mmLang = targetLang === 'zh-CN' ? 'zh-CN' : targetLang;
          const url = 'https://api.mymemory.translated.net/get?q='
            + encodeURIComponent(batchText) + '&langpair=en|' + encodeURIComponent(mmLang);
          const data = await fetchWithTimeout(url, 4500);
          if (!data || !data.responseData || !data.responseData.translatedText) {
            throw new Error('Invalid MyMemory response');
          }
          return data.responseData.translatedText;
        }

        async function translateChunk(lines, targetLang) {
          const joined = lines.join('\n');
          try {
            const out = await Promise.any([
              translateBatchGoogle(joined, targetLang),
              translateBatchMyMemory(joined, targetLang)
            ]);
            const split = out.split('\n');
            if (split.length === lines.length) return split;
          } catch (_) {}
          return null;
        }

        let activeTranslateToken = 0;
        async function applyGuideLanguage(targetLang) {
          const myToken = ++activeTranslateToken;
          const statusEl = document.getElementById('wp-trans-status');
          if (!targetLang || targetLang === 'en') {
            textNodes.forEach(item => { item.node.nodeValue = item.orig; });
            if (statusEl) statusEl.textContent = '🌐 Language:';
            return;
          }

          if (statusEl) statusEl.textContent = '⏳ Translating (' + targetLang + ')...';

          // If China-native ZVO translate.js is loaded and user is in zh-CN, allow fallback if chunking fails
          const SEP_CHARS = 420;
          let batchIndices = [];
          let batchLines = [];
          let curLen = 0;

          async function flushBatch() {
            if (batchIndices.length === 0 || myToken !== activeTranslateToken) return;
            const idxs = batchIndices;
            const lns = batchLines;
            batchIndices = [];
            batchLines = [];
            curLen = 0;
            const translated = await translateChunk(lns, targetLang);
            if (myToken !== activeTranslateToken) return;
            if (translated) {
              for (let i = 0; i < idxs.length; i++) {
                const origVal = textNodes[idxs[i]].orig;
                const lead = origVal.match(/^\s*/)[0];
                const trail = origVal.match(/\s*$/)[0];
                textNodes[idxs[i]].node.nodeValue = lead + translated[i].trim() + trail;
              }
            } else if (window.translate && typeof window.translate.execute === 'function') {
              try {
                const zvoMap = {
                  'zh-CN': 'chinese_simplified',
                  'it': 'italian',
                  'es': 'spanish',
                  'fr': 'french',
                  'ca': 'catalan',
                  'de': 'german',
                  'uk': 'ukrainian',
                  'ru': 'russian',
                  'ar': 'arabic'
                };
                if (zvoMap[targetLang]) {
                  window.translate.selectLanguageTag.show = false;
                  window.translate.changeLanguage(zvoMap[targetLang]);
                }
              } catch (_) {}
            }
          }

          for (let i = 0; i < textNodes.length; i++) {
            const clean = textNodes[i].orig.replace(/\s+/g, ' ').trim();
            if (!clean || /^[0-9.\-+/*=()[\]{}:;,\s]+$/.test(clean)) continue;
            if (curLen + clean.length > SEP_CHARS && batchLines.length > 0) {
              await flushBatch();
              if (myToken !== activeTranslateToken) return;
            }
            batchIndices.push(i);
            batchLines.push(clean);
            curLen += clean.length + 1;
          }
          await flushBatch();
          if (myToken === activeTranslateToken && statusEl) {
            statusEl.textContent = '🌐 Language (' + targetLang + '):';
          }
        }

        const langSel = document.getElementById('wp-lang-select');
        if (langSel) {
          if (INITIAL_LANG && !Array.from(langSel.options).some(o => o.value === INITIAL_LANG)) {
            const customOpt = document.createElement('option');
            customOpt.value = INITIAL_LANG;
            customOpt.textContent = INITIAL_LANG.toUpperCase();
            langSel.appendChild(customOpt);
          }
          langSel.value = INITIAL_LANG;
          langSel.addEventListener('change', function() {
            applyGuideLanguage(this.value);
          });
          if (INITIAL_LANG && INITIAL_LANG !== 'en') {
            applyGuideLanguage(INITIAL_LANG);
          }
        }
      } else {
        document.getElementById('content').innerHTML = '<div style="padding:15px; background:rgba(255,165,0,0.1); border:1px solid orange; border-radius:6px; margin-bottom:20px;"><strong>Notice:</strong> Offline mode active (CDN unreachable). Displaying raw documentation below.</div><pre style="white-space: pre-wrap; font-family: monospace;">' + escapeHtml(md) + '</pre>';
      }
    } catch (e) {
      document.getElementById('content').innerHTML = '<div style="color:red; padding:20px;">Error rendering guide: ' + e.message + '</div><pre style="white-space: pre-wrap; font-family: monospace;">' + escapeHtml(md) + '</pre>';
    }
  </script>
</body>
</html>
""");

			try {
				FileUtils.set_contents (html_path, builder.str);
				string uri = File.new_for_path (html_path).get_uri ();
				if (!Hal.Runtime.open_uri (uri))
					System.get_default ().open_uri (uri);
			} catch (GLib.Error e) {
				warning ("Failed to save/open guide HTML: %s", e.message);
			}
		}

		uint resume_timer_id = 0U;
		bool is_reloading_for_upgrade = false;

		void setup_runtime_watchers ()
		{
			Hal.Runtime.system_resumed.connect ((delay_ms) => {
				schedule_dock_refresh (delay_ms);
			});
			Hal.Runtime.remote_action_requested.connect ((target_dock, action) => {
				if (is_shutting_down)
					return;
				if (action == "preferences")
					activate_action ("preferences", null);
				else if (action == "shortcuts")
					activate_action ("shortcuts", null);
				else
					refresh_docks ();
			});
			Hal.Runtime.binary_upgrade_detected.connect ((saved_exe) => {
				if (is_shutting_down || is_reloading_for_upgrade)
					return;
				is_reloading_for_upgrade = true;
				string? saved_dock = dock_name;
				message ("Binary upgrade detected at '%s', hot-reloading WayPlank...", saved_exe);
				perform_clean_shutdown ();
				Hal.Runtime.reexec_self_on_upgrade (saved_exe, saved_dock);
			});
			Hal.Runtime.install_session_and_upgrade_watchers ();
		}

		void schedule_dock_refresh (uint delay_ms)
		{
			if (is_shutting_down)
				return;

			if (resume_timer_id > 0U) {
				GLib.Source.remove (resume_timer_id);
				resume_timer_id = 0U;
			}

			resume_timer_id = GLib.Timeout.add (delay_ms, () => {
				resume_timer_id = 0U;
				if (is_shutting_down)
					return false;
				refresh_docks ();
				return false;
			});
		}

		public void refresh_docks ()
		{
			message ("Refreshing all docks after resume / wake-up event...");
			foreach (var dock in docks) {
				dock.handle_system_resume ();
			}
		}
	}
}
