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
	 * Contains preference keys for a dock item.
	 */
	public class DockItemPreferences : Preferences
	{
		[Description(nick = "launcher", blurb = "The uri for this item.")]
		public string Launcher { get; set; }

		[Description(nick = "custom-icon", blurb = "Optional custom icon name, path, or file:// URI persisted for this item.")]
		public string CustomIcon { get; set; default = ""; }

		[Description(nick = "browser-profile", blurb = "Optional isolated browser profile token or directory associated with this item.")]
		public string BrowserProfile { get; set; default = ""; }

		[Description(nick = "keep-visible", blurb = "Whether this pinned item is always kept visible when adaptive accordion is active.")]
		public bool KeepVisible { get; set; default = false; }
		
		/**
		 * {@inheritDoc}
		 */
		public DockItemPreferences.with_launcher (string launcher)
		{
			base ();
			Launcher = launcher;
		}
		
		/**
		 * {@inheritDoc}
		 */
		public DockItemPreferences.with_file (GLib.File file)
		{
			base.with_file (file);
		}
		
		/**
		 * {@inheritDoc}
		 */
		public DockItemPreferences.with_filename (string filename)
		{
			base.with_filename (filename);
		}
		
		/**
		 * {@inheritDoc}
		 */
		public override void reset_properties ()
		{
			Launcher = "";
			CustomIcon = "";
			BrowserProfile = "";
			KeepVisible = false;
		}
		
		/**
		 * {@inheritDoc}
		 */
		protected override void verify (string prop)
		{
			switch (prop) {
			case "Launcher":
				if (Path.is_absolute (Launcher))
					try {
						Launcher = Filename.to_uri (Launcher);
					} catch (ConvertError e) {
						warning (e.message);
					}
				break;
			}
		}
	}
}
