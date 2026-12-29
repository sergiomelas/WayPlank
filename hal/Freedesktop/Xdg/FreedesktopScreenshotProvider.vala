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
	 * Southbound Wayland / Freedesktop screen, window, and region capture provider (`IScreenshotProvider`).
	 */
	public class FreedesktopScreenshotProvider : GLib.Object, IScreenshotProvider
	{
		static FreedesktopScreenshotProvider? default_instance = null;

		public static FreedesktopScreenshotProvider get_default ()
		{
			if (default_instance == null)
				default_instance = new FreedesktopScreenshotProvider ();
			return default_instance;
		}

		static bool is_kde_session ()
		{
			var desktop = GLib.Environment.get_variable ("XDG_CURRENT_DESKTOP") ?? "";
			return desktop.down ().contains ("kde") || desktop.down ().contains ("plasma");
		}

		static bool is_gnome_session ()
		{
			var desktop = GLib.Environment.get_variable ("XDG_CURRENT_DESKTOP") ?? "";
			return desktop.down ().contains ("gnome") || desktop.down ().contains ("ubuntu");
		}

		static string build_default_screenshot_path ()
		{
			var base_dir = Environment.get_user_special_dir (UserDirectory.PICTURES) ?? Environment.get_home_dir ();
			var screenshots_dir = Path.build_filename (base_dir, "Screenshots");
			DirUtils.create_with_parents (screenshots_dir, 0755);
			string dir_to_use = FileUtils.test (screenshots_dir, FileTest.IS_DIR) ? screenshots_dir : base_dir;
			var time_str = new DateTime.now_local ().format ("%Y-%m-%d_%H-%M-%S");
			return Path.build_filename (dir_to_use, "Screenshot_%s.png".printf (time_str));
		}

		delegate void ScreenshotFallbackFunc ();

		static bool invoke_gnome_bridge_screenshot (string mode, string filepath = "", owned ScreenshotFallbackFunc? on_fallback = null)
		{
			var bus = DbusBroker.get_default ().get_session_bus ();
			if (bus == null)
				return false;
			if (!WindowControl.is_mutter ())
				return false;
			string m = mode;
			string fp = filepath;
			ScreenshotFallbackFunc? fb = (owned) on_fallback;
			// Defer 1 idle tick so any triggering Gtk.Menu releases its Wayland grab before Main.pushModal().
			GLib.Idle.add (() => {
				bus.call.begin (
					"org.wayplank.GnomeBridge",
					"/org/wayplank/GnomeBridge",
					"org.wayplank.GnomeBridge",
					"TakeScreenshot",
					new Variant ("(ss)", m, fp),
					new VariantType ("(b)"),
					DBusCallFlags.NO_AUTO_START,
					4000,
					null,
					(obj, res) => {
						bool ok = false;
						try {
							var reply = bus.call.end (res);
							reply.get ("(b)", out ok);
							if (ok && fp != "" && FileUtils.test (fp, FileTest.IS_REGULAR))
								NotificationDbusService.get_default ().send_toast (_("Screenshot"), fp, "applets-screenshooter");
						} catch (Error e) {
							debug ("GnomeBridge.TakeScreenshot unavailable (%s): %s", m, e.message);
						}
						if (!ok && fb != null)
							fb ();
					}
				);
				return GLib.Source.REMOVE;
			});
			return true;
		}

		static bool invoke_portal_screenshot (bool interactive)
		{
			var bus = DbusBroker.get_default ().get_session_bus ();
			if (bus == null)
				return false;
			GLib.Idle.add (() => {
				var builder = new VariantBuilder (new VariantType ("a{sv}"));
				builder.add ("{sv}", "interactive", new Variant.boolean (interactive));
				bus.call.begin (
					"org.freedesktop.portal.Desktop",
					"/org/freedesktop/portal/desktop",
					"org.freedesktop.portal.Screenshot",
					"Screenshot",
					new Variant ("(sa{sv})", "", builder),
					null,
					DBusCallFlags.NONE,
					2000,
					null,
					(obj, res) => {
						try {
							bus.call.end (res);
						} catch (Error e) {
							warning ("Failed to invoke XDG screenshot portal: %s", e.message);
						}
					}
				);
				return GLib.Source.REMOVE;
			});
			return true;
		}

		static bool launch_kde_spectacle_gui (string args)
		{
			if (Environment.find_program_in_path ("spectacle") == null)
				return false;
			string cmd = "spectacle -g " + args;
			try {
				Process.spawn_command_line_async (cmd);
				return true;
			} catch (Error e) {
				warning ("Failed to launch %s: %s", cmd, e.message);
				return false;
			}
		}

		static void launch_gnome_fallback (string cli_cmd, bool portal_interactive)
		{
			if (Environment.find_program_in_path ("gnome-screenshot") != null) {
				try {
					Process.spawn_command_line_async (cli_cmd);
					return;
				} catch (Error e) {
					warning ("Failed to launch %s: %s", cli_cmd, e.message);
				}
			}
			invoke_portal_screenshot (portal_interactive);
		}

		public void capture_interactive_region ()
		{
			if (is_gnome_session ()) {
				if (invoke_gnome_bridge_screenshot ("interactive", "", () => {
					launch_gnome_fallback ("gnome-screenshot -a", true);
				}))
					return;
				launch_gnome_fallback ("gnome-screenshot -a", true);
				return;
			}

			if (is_kde_session ()) {
				if (launch_kde_spectacle_gui ("-r"))
					return;
			}

			if (Environment.find_program_in_path ("grim") != null && Environment.find_program_in_path ("slurp") != null) {
				var pic_dir = Environment.get_user_special_dir (UserDirectory.PICTURES) ?? Environment.get_home_dir ();
				var time_str = new DateTime.now_local ().format ("%Y-%m-%d_%H-%M-%S");
				var target = Path.build_filename (pic_dir, "Screenshot_%s.png".printf (time_str));
				try {
					Process.spawn_command_line_async ("sh -c 'grim -g \"$(slurp)\" \"$1\"' sh %s".printf (Shell.quote (target)));
					return;
				} catch (Error e) {
					warning ("Failed to launch grim/slurp: %s", e.message);
				}
			}

			if (Environment.find_program_in_path ("flameshot") != null) {
				try {
					Process.spawn_command_line_async ("flameshot gui");
					return;
				} catch (Error e) {
					warning ("Failed to launch flameshot: %s", e.message);
				}
			}

			invoke_portal_screenshot (true);
		}

		public void capture_full_screen ()
		{
			if (is_gnome_session ()) {
				if (invoke_gnome_bridge_screenshot ("fullscreen", build_default_screenshot_path (), () => {
					launch_gnome_fallback ("gnome-screenshot", false);
				}))
					return;
				launch_gnome_fallback ("gnome-screenshot", false);
				return;
			}

			if (is_kde_session ()) {
				if (launch_kde_spectacle_gui ("-f"))
					return;
			}

			if (Environment.find_program_in_path ("grim") != null) {
				var pic_dir = Environment.get_user_special_dir (UserDirectory.PICTURES) ?? Environment.get_home_dir ();
				var time_str = new DateTime.now_local ().format ("%Y-%m-%d_%H-%M-%S");
				var target = Path.build_filename (pic_dir, "Screenshot_%s.png".printf (time_str));
				try {
					Process.spawn_command_line_async ("grim %s".printf (Shell.quote (target)));
					return;
				} catch (Error e) {
					warning ("Failed to launch grim: %s", e.message);
				}
			}

			if (Environment.find_program_in_path ("flameshot") != null) {
				try {
					Process.spawn_command_line_async ("flameshot full");
					return;
				} catch (Error e) {
					warning ("Failed to launch flameshot: %s", e.message);
				}
			}

			invoke_portal_screenshot (false);
		}

		public void capture_active_window ()
		{
			if (is_gnome_session ()) {
				if (invoke_gnome_bridge_screenshot ("window", build_default_screenshot_path (), () => {
					launch_gnome_fallback ("gnome-screenshot -w", true);
				}))
					return;
				launch_gnome_fallback ("gnome-screenshot -w", true);
				return;
			}

			if (is_kde_session ()) {
				if (launch_kde_spectacle_gui ("-a"))
					return;
			}

			capture_interactive_region ();
		}

		public void open_screenshots_folder ()
		{
			string target_path = Environment.get_home_dir ();
			var pic_dir = Environment.get_user_special_dir (UserDirectory.PICTURES);
			if (pic_dir != null) {
				var screenshots_dir = Path.build_filename (pic_dir, "Screenshots");
				if (FileUtils.test (screenshots_dir, FileTest.IS_DIR))
					target_path = screenshots_dir;
				else
					target_path = pic_dir;
			}

			try {
				if (Gtk.show_uri_on_window (null, Filename.to_uri (target_path), Gdk.CURRENT_TIME))
					return;
			} catch (Error e) { }

			try {
				Process.spawn_command_line_async ("xdg-open %s".printf (Shell.quote (target_path)));
			} catch (Error e) {
				warning ("Failed to open screenshots folder: %s", e.message);
			}
		}
	}
}
