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
	public enum XdgSessionClass
	{
		USER,
		GREETER,
		LOCK_SCREEN,
		BACKGROUND;

		public static XdgSessionClass from_string (string s)
		{
			XdgSessionClass result;

			switch (s.down ()) {
			default:
			case "user": result = XdgSessionClass.USER; break;
			case "greeter": result = XdgSessionClass.GREETER; break;
			case "lock-screen": result = XdgSessionClass.LOCK_SCREEN; break;
			case "background": result = XdgSessionClass.BACKGROUND; break;
			}

			return result;
		}
	}

	[Flags]
	public enum XdgSessionDesktop
	{
		GNOME = 1 << 0,
		KDE = 1 << 1,
		LXDE = 1 << 2,
		MATE = 1 << 3,
		RAZOR = 1 << 4,
		ROX = 1 << 5,
		TDE = 1 << 6,
		UNITY = 1 << 7,
		XFCE = 1 << 8,
		EDE = 1 << 9,
		CINNAMON = 1 << 10,
		PANTHEON = 1 << 11,
		OLD = 1 << 12,
		UBUNTU = 1 << 13;

		static XdgSessionDesktop from_single_string (string s)
		{
			XdgSessionDesktop result;

			switch (s.down ().strip ()) {
			case "gnome":
			case "gnome-xorg":
			case "gnome-wayland":
			case "gnome-classic":
			case "gnome-classic-wayland":
			case "gnome-flashback":
				result = XdgSessionDesktop.GNOME; break;
			case "ubuntu":
			case "ubuntu-xorg":
			case "ubuntu-wayland":
				result = XdgSessionDesktop.UBUNTU; break;
			case "kde": result = XdgSessionDesktop.KDE; break;
			case "plasma": result = XdgSessionDesktop.KDE; break;
			case "plasmawayland": result = XdgSessionDesktop.KDE; break;
			case "lxde": result = XdgSessionDesktop.LXDE; break;
			case "mate": result = XdgSessionDesktop.MATE; break;
			case "razor": result = XdgSessionDesktop.RAZOR; break;
			case "rox": result = XdgSessionDesktop.ROX; break;
			case "tde": result = XdgSessionDesktop.TDE; break;
			case "unity": result = XdgSessionDesktop.UNITY; break;
			case "xfce": result = XdgSessionDesktop.XFCE; break;
			case "ede": result = XdgSessionDesktop.EDE; break;
			case "cinnamon": result = XdgSessionDesktop.CINNAMON; break;
			case "pantheon": result = XdgSessionDesktop.PANTHEON; break;
			case "old": result = XdgSessionDesktop.OLD; break;
			default: result = 0; break;
			}

			return result;
		}

		public static XdgSessionDesktop from_string (string s)
		{
			XdgSessionDesktop result = 0;

			string normalized = s.replace (":", ";");
			if (normalized.contains (";")) {
				foreach (unowned string e in normalized.split (";"))
					if (e != null && e.strip () != "")
						result |= from_single_string (e.strip ());
			} else {
				result = from_single_string (s.strip ());
			}

			return result;
		}
	}

	public enum XdgSessionType
	{
		UNSPECIFIED,
		TTY,
		WAYLAND;

		public static XdgSessionType from_string (string s)
		{
			XdgSessionType result;

			switch (s.down ()) {
			default:
			case "unspecified": result = XdgSessionType.UNSPECIFIED; break;
			case "tty": result = XdgSessionType.TTY; break;
			case "wayland": result = XdgSessionType.WAYLAND; break;
			}

			return result;
		}
	}

	static XdgSessionClass session_class;
	static XdgSessionDesktop session_desktop;
	static XdgSessionType session_type;
	static bool environment_initialized = false;

	public static void environment_initialize ()
	{
		if (environment_initialized)
			return;
		environment_initialized = true;
		session_class = get_xdg_session_class ();
		session_desktop = get_xdg_session_desktop ();
		session_type = get_xdg_session_type ();
	}

	public static bool environment_is_session_class (XdgSessionClass type)
	{
		if (!environment_initialized)
			environment_initialize ();
		return (type == session_class);
	}

	public static bool environment_is_session_desktop (XdgSessionDesktop type)
	{
		if (!environment_initialized)
			environment_initialize ();
		return ((session_desktop & type) != 0);
	}

	public static bool environment_is_session_type (XdgSessionType type)
	{
		if (!environment_initialized)
			environment_initialize ();
		return (type == session_type);
	}

	static XdgSessionClass get_xdg_session_class ()
	{
		unowned string? result;

		result = Environment.get_variable ("XDG_SESSION_CLASS");
		if (result != null)
			return XdgSessionClass.from_string (result);

		warning ("XDG_SESSION_CLASS not set in this environment!");

		return XdgSessionClass.USER;
	}

	static XdgSessionDesktop get_xdg_session_desktop ()
	{
		XdgSessionDesktop result = 0;
		bool any_set = false;
		unowned string? s1 = Environment.get_variable ("XDG_SESSION_DESKTOP");
		unowned string? s2 = Environment.get_variable ("XDG_CURRENT_DESKTOP");
		unowned string? s3 = Environment.get_variable ("DESKTOP_SESSION");

		if (s1 != null && s1.strip () != "") {
			result |= XdgSessionDesktop.from_string (s1);
			any_set = true;
		}
		if (s2 != null && s2.strip () != "") {
			result |= XdgSessionDesktop.from_string (s2);
			any_set = true;
		}
		if (s3 != null && s3.strip () != "") {
			result |= XdgSessionDesktop.from_string (s3);
			any_set = true;
		}

		if (!any_set)
			debug ("Neither of XDG_SESSION_DESKTOP, XDG_CURRENT_DESKTOP or DESKTOP_SESSION is set in this environment!");

		return result;
	}

	static XdgSessionType get_xdg_session_type ()
	{
		unowned string? result;

		result = Environment.get_variable ("XDG_SESSION_TYPE");
		if (result != null)
			return XdgSessionType.from_string (result);

		if (Environment.get_variable ("WAYLAND_DISPLAY") != null)
			return XdgSessionType.WAYLAND;

		warning ("XDG_SESSION_TYPE not set in this environment!");

		return XdgSessionType.UNSPECIFIED;
	}
}
