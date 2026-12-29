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
	public class BatteryDockItem : DockItem
	{
		uint timer_id = 0;
		int percentage = 100;
		bool is_charging = false;
		bool is_full = false;
		bool has_bat = false;
		string status_desc = "Unknown";

		const string RES_PREFIX = "resource://" + Plank.G_RESOURCE_PATH + "/docklets/";

		public BatteryDockItem ()
		{
			GLib.Object (Prefs: new DockItemPreferences ());
		}

		public BatteryDockItem.with_dockitem_file (GLib.File file)
		{
			GLib.Object (Prefs: new DockItemPreferences.with_file (file));
		}

		construct
		{
			Text = _("Battery");
			Icon = RES_PREFIX + "battery-full.svg";
			Button = PopupButton.RIGHT;

			refresh_battery_status ();
			notify["IsAttached"].connect (on_attached_changed);
			if (has_bat)
				start_timer ();
		}

		private bool cleaned_up = false;

		~BatteryDockItem ()
		{
			if (!cleaned_up) {
				cleaned_up = true;
				notify["IsAttached"].disconnect (on_attached_changed);
			}
			stop_timer ();
		}

		public override void cleanup ()
		{
			if (!cleaned_up) {
				cleaned_up = true;
				notify["IsAttached"].disconnect (on_attached_changed);
			}
			stop_timer ();
			base.cleanup ();
		}

		void on_attached_changed ()
		{
			if (IsAttached && has_bat)
				refresh_battery_status ();
		}

		void start_timer ()
		{
			if (timer_id != 0)
				return;

			timer_id = Timeout.add_seconds (3, on_timer_tick);
		}

		void stop_timer ()
		{
			if (timer_id != 0) {
				Source.remove (timer_id);
				timer_id = 0;
			}
		}

		public override bool is_valid ()
		{
			return true;
		}

		public override void @delete ()
		{
			stop_timer ();
			base.@delete ();
		}

		void refresh_battery_status ()
		{
			var st = Hal.Telemetry.Battery.query_state ();
			has_bat = st.has_battery;

			if (has_bat) {
				percentage = st.percentage;
				is_charging = st.is_charging;
				is_full = st.is_full;
				string s = st.raw_status;
				if (s == "Discharging")
					status_desc = _("Discharging");
				else if (s == "Not charging")
					status_desc = _("Not charging");
				else if (s == "Unknown" || s == "")
					status_desc = _("Unknown");
				else
					status_desc = s;
			} else {
				percentage = 100;
				is_charging = false;
				is_full = true;
				status_desc = _("AC Power");
			}

			if (is_charging) {
				Text = _("Battery: %d%% (Charging)").printf (percentage);
			} else if (is_full) {
				Text = _("Battery: %d%% (Full)").printf (percentage);
			} else {
				Text = _("Battery: %d%% (%s)").printf (percentage, status_desc);
			}

			if (!has_bat) {
				Icon = RES_PREFIX + "battery-ac-adapter.svg;;" + RES_PREFIX + "battery-missing.svg";
			} else if (is_charging) {
				if (percentage < 20)
					Icon = RES_PREFIX + "battery-caution-charging.svg;;" + RES_PREFIX + "battery-empty-charging.svg";
				else if (percentage < 50)
					Icon = RES_PREFIX + "battery-low-charging.svg;;" + RES_PREFIX + "battery-good-charging.svg";
				else if (percentage < 85)
					Icon = RES_PREFIX + "battery-good-charging.svg";
				else
					Icon = RES_PREFIX + "battery-full-charging.svg";
			} else {
				if (percentage < 15)
					Icon = RES_PREFIX + "battery-empty.svg;;" + RES_PREFIX + "battery-caution.svg";
				else if (percentage < 35)
					Icon = RES_PREFIX + "battery-caution.svg";
				else if (percentage < 65)
					Icon = RES_PREFIX + "battery-low.svg";
				else if (percentage < 90)
					Icon = RES_PREFIX + "battery-good.svg";
				else
					Icon = RES_PREFIX + "battery-full.svg";
			}

			Count = has_bat ? 1 : 0;
			BadgeText = has_bat ? "%d%%".printf (percentage) : null;
			CountVisible = has_bat;
		}

		bool on_timer_tick ()
		{
			if (!IsAttached)
				return true;
			refresh_battery_status ();
			return true;
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.LEFT) {
				if (Hal.Runtime.open_system_utility (DesktopUtilityKind.POWER_SETTINGS))
					return AnimationType.BOUNCE;
			}

			return AnimationType.NONE;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();

			var status_item = new Gtk.MenuItem.with_label (Text);
			status_item.sensitive = false;
			items.add (status_item);

			items.add (new Gtk.SeparatorMenuItem ());

			var settings_item = create_menu_item (_("_Power Settings..."), "preferences-system-power", true);
			settings_item.activate.connect (() => {
				on_clicked (PopupButton.LEFT, 0, 0);
			});
			items.add (settings_item);

			if (!is_dock_locked ()) {
				items.add (new Gtk.SeparatorMenuItem ());

				var remove_item = create_menu_item (_("_Remove from Dock"), "edit-delete", true);
				remove_item.activate.connect (() => {
					this.@delete ();
				});
				items.add (remove_item);
			}

			return items;
		}
	}
}
