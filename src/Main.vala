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
    private static string extract_dock_name_from_args (string[] args)
    {
        for (int i = 1; i < args.length; i++) {
            unowned string a = args[i];
            if (a == "--")
                break;
            if ((a == "-n" || a == "--name") && i + 1 < args.length)
                return args[i + 1];
            if (a.has_prefix ("--name="))
                return a.substring ("--name=".length);
            if (a.has_prefix ("-n") && a.length > 2 && !a.has_prefix ("--"))
                return a.substring (2);
        }
        return "";
    }

    private static int run_validate_latch_cli (string path)
    {
        if (path == null || path == "")
            return 1;
        try {
            var kf = new KeyFile ();
            kf.load_from_file (path, KeyFileFlags.NONE);
            if (!kf.has_group ("LatchState") && !kf.has_group ("DockPreferences"))
                return 1;
            foreach (unowned string grp in kf.get_groups ())
                foreach (unowned string k in kf.get_keys (grp))
                    kf.get_value (grp, k);
            return 0;
        } catch (Error e) {
            return 1;
        }
    }

    public static int main (string[] argv)
    {
        for (int i = 1; i < argv.length; i++) {
            unowned string a = argv[i];
            if (a == "--")
                break;
            if (a == "--validate-latch" && i + 1 < argv.length)
                return run_validate_latch_cli (argv[i + 1]);
            if (a.has_prefix ("--validate-latch="))
                return run_validate_latch_cli (a.substring ("--validate-latch=".length));
        }

        Intl.setlocale (LocaleCategory.ALL, "");
        Intl.setlocale (LocaleCategory.NUMERIC, "C");
        PlankCompat.i18n_init ();

        bool replace_requested = false;
        bool preferences_requested = false;
        string target_dock_name = extract_dock_name_from_args (argv);
        if (target_dock_name != "")
            target_dock_name = Hal.Runtime.sanitize_dock_name (target_dock_name);

        foreach (unowned string arg in argv) {
            if (arg == "--help" || arg == "-h" || arg == "-?") {
                print_clean_help ();
                return 0;
            }
            if (arg == "--version" || arg == "-v") {
                print ("%s\n", Build.VERSION_INFO);
                return 0;
            }
            if (arg == "--shortcuts" || arg == "-s" || arg == "--gestures") {
                print_shortcuts_cheatsheet ();
                return 0;
            }
            if (arg == "--replace" || arg == "--reload" || arg == "-r") {
                replace_requested = true;
            }
            if (arg == "--preferences" || arg == "-p") {
                preferences_requested = true;
            }
        }

        string effective_dock_name = target_dock_name != "" ? target_dock_name : "dock1";
        if (!replace_requested && Hal.Runtime.uses_native_single_instance_ipc ()) {
            string action = preferences_requested ? "preferences" : "refresh";
            if (Hal.Runtime.try_forward_cli_to_running_instance (effective_dock_name, action))
                return 0;
        }

        string first_run_launchers_dir = Path.build_filename (Environment.get_user_config_dir (), "wayplank", effective_dock_name, "launchers");
        bool onboarding_first_run = !FileUtils.test (first_run_launchers_dir, FileTest.IS_DIR);

        if (replace_requested || onboarding_first_run) {
            Hal.Runtime.replace_running_instances (target_dock_name);
        }

        Hal.Runtime.prepare_process_environment ();

        Gtk.init (ref argv);
        Intl.setlocale (LocaleCategory.NUMERIC, "C");

        unowned Gdk.Display? display = Gdk.Display.get_default ();
        string display_error_msg = "";
        if (!Hal.Runtime.verify_supported_display (display, out display_error_msg)) {
            var dialog = new Gtk.MessageDialog (
                null,
                Gtk.DialogFlags.MODAL,
                Gtk.MessageType.WARNING,
                Gtk.ButtonsType.OK,
                "%s",
                display_error_msg
            );
            dialog.title = _("WayPlank - Unsupported Session");
            dialog.run ();
            dialog.destroy ();
            return 1;
        }

        var application = new Plank.Main ();
        Factory.init (application, new ItemFactory ());
        return application.run (argv);
    }

    public class Main : AbstractMain
    {
        public Main ()
        {
            var meta = ReleaseMetadata.get_default ();

            // Historic upstream Plank credits (immutable)
            var historic_authors = new string[] {
                    "Robert Dyer <psybers@gmail.com>",
                    "Rico Tzschichholz <ricotz@ubuntu.com>",
                    "Michal Hruby <michal.mhr@gmail.com>"
                };

            var historic_documenters = new string[] {
                    "Robert Dyer <psybers@gmail.com>",
                    "Rico Tzschichholz <ricotz@ubuntu.com>"
                };

            var historic_artists = new string[] {
                    "Daniel Foré <daniel@elementaryos.org>"
                };

            var authors = meta.get_authors_with_historic (historic_authors);
            var documenters = meta.get_documenters_with_historic (historic_documenters);
            var artists = meta.get_artists_with_historic (historic_artists);

            string sys_data_dir = Hal.Runtime.get_system_data_dir ();

            Object (
                build_data_dir : sys_data_dir,
                build_pkg_data_dir : Path.build_filename (sys_data_dir, "wayplank"),
                build_release_name : Build.RELEASE_NAME,
                build_version : Build.VERSION,
                build_version_info : Build.VERSION_INFO,

                program_name : meta.program_name,
                exec_name : "wayplank",

                app_copyright : "%s %s\nCopyright © 2011-2017 Plank Developers".printf (meta.year, meta.copyright_holder),
                app_namespace : "net.launchpad.plank",
                app_icon : "plank",
                app_launcher : Hal.Runtime.get_self_launcher_id (),

                main_url : meta.homepage,
                help_url : meta.issues_url,
                translate_url : meta.homepage,

                about_authors : authors,
                about_documenters : documenters,
                about_artists : artists,
                about_translators : _("translator-credits"),
                about_license_type : Gtk.License.GPL_3_0
            );
        }
    }

    static void print_clean_help ()
    {
        print ("Usage:\n  wayplank [OPTION…]\n\n");
        print ("Help Options:\n");
        print ("  -h, --help                Show help options\n");
        print ("  -s, --shortcuts           Show shortcuts and mouse gestures in terminal\n");
        print ("  -v, --version             Show application version\n\n");
        print ("Application Options:\n");
        print ("  -p, --preferences         Show preferences dialog of the running or started instance\n");
        print ("  -r, --replace, --reload   Restart and replace running dock instance\n");
        print ("  -d, --debug               Enable debug logging\n");
        print ("  -V, --verbose             Enable verbose logging\n");
        print ("  -n, --name=NAME           The name of this dock. Defaults to \"dock1\"\n\n");
    }

    static void print_shortcuts_cheatsheet ()
    {
        print ("\n=======================================================\n");
        print ("  WayPlank — Shortcuts, Mouse Controls & Gestures Guide\n");
        print ("=======================================================\n\n");
        print ("MOUSE ACTIONS ON ICONS:\n");
        print ("  Left Click                    Launch app; if running, raises or opens Multi-Window Cards\n");
        print ("  Middle Click (or Ctrl+Left)   Force launch a NEW instance of the application\n");
        print ("  Right Click                   Open context menu (Recent Documents, Quicklists, Keep in\n");
        print ("                                Dock, Change Icon, Shortcuts & Gestures, Preferences)\n");
        print ("  Mouse Scroll on App           Cycle between all open windows of this application\n");
        print ("  Docklet Expander (›| / «|)    Expand or collapse docklet accordion drawer (hover or Click-to-Expand)\n");
        print ("  Pinned Expander (›| / «|)     Expand or collapse hidden pinned apps (Auto-Fit or Top Most Used)\n");
        print ("  Accordion Auto-Retention      Drawer stays open during menus/dialogs; resets delay (0.5s–20s) on close\n\n");
        print ("MULTI-WINDOW PREVIEW CARDS:\n");
        print ("  Left Click (2+ windows)       Displays floating Cairo preview cards with live window thumbnails\n");
        print ("  Card Left Click               Brings chosen window forward and focuses it\n");
        print ("  Card Close / Middle Click     Closes the target window instance directly from the card\n");
        print ("  Preferences -> Behaviour      Toggle between Multi-Window Preview Cards and cyclic switching\n\n");
        print ("OVERFLOW & DYNAMIC ZOOM:\n");
        print ("  Mouse Scroll on Dock Body     Smoothly scroll overflowing dock items when capacity is reached\n");
        print ("  Ctrl + Mouse Scroll Up        Increase dock icon size dynamically in real-time\n");
        print ("  Ctrl + Mouse Scroll Down      Decrease dock icon size dynamically in real-time\n\n");
        print ("DRAG & DROP GESTURES:\n");
        print ("  Drag icon off dock            Unpin / remove launcher from dock (with poof animation)\n");
        print ("  Drag icon along dock          Reorder pinned items (within category in Categorized mode)\n");
        print ("  Drop file on app icon         Open the dropped file directly with that application\n");
        print ("  Drop web URL on browser       Drop http:// or https:// URL onto browser to open in new tab\n");
        print ("  Hover over icon during DND    Spring-loaded hover (500ms) raises window to foreground\n");
        print ("  Drop app launcher / folder    Pin a new application or folder drawer to the dock\n\n");
        print ("DOCK CONTROLS & THEMES:\n");
        print ("  Right Click -> Change Icon    Choose system icon or custom image for launcher or folder\n");
        print ("  Right Click -> Shortcuts      Open interactive Shortcuts & Gestures window directly\n");
        print ("  Ctrl + Right Click            Open dock preferences menu directly, even over an icon\n");
        print ("  Preferences -> Theme Manager  Install theme archives (.zip, .tar.gz) with native file chooser\n");
        print ("  Dynamic Counterpart Swapping  Real-time automatic Light/Dark mode switching on KDE and GNOME\n");
        print ("  Ctrl+Alt+Shift + Right Click  Open Developer Tools submenu (inspect launcher, config, theme)\n\n");
    }
}
