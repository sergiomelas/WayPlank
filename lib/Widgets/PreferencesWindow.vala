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
	[GtkTemplate (ui = "/net/launchpad/plank/ui/preferences.ui")]
	public class PreferencesWindow : Gtk.Window
	{
		public static bool is_open { get; private set; default = false; }
		public static PreferencesWindow? active_instance { get; private set; default = null; }
		public bool suppress_destroy_on_hide { get; set; default = false; }

		/**
		 * The controller for this dock.
		 */
		public DockController controller { get; construct set; }
		
		DockPreferences prefs;
		weak DockController? bound_controller = null;
		weak DockPreferences? bound_prefs = null;
		weak Gdk.Screen? bound_screen = null;
		
		[GtkChild]
		unowned Gtk.ComboBoxText cb_theme;
		[GtkChild]
		unowned Gtk.Button btn_add_theme;
		[GtkChild]
		unowned Gtk.Button btn_del_theme;
		[GtkChild]
		unowned Gtk.Button btn_toggle_dark_light;
		ulong sys_theme_changed_id = 0UL;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_hidemode;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_display_plug;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_position;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_alignment;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_items_alignment;
		
		[GtkChild]
		unowned Gtk.SpinButton sp_hide_delay;
		[GtkChild]
		unowned Gtk.Scale s_hide_delay;
		[GtkChild]
		unowned Gtk.SpinButton sp_unhide_delay;
		[GtkChild]
		unowned Gtk.Scale s_unhide_delay;
		[GtkChild]
		unowned Gtk.SpinButton sp_offset;
		[GtkChild]
		unowned Gtk.Scale s_offset;
		[GtkChild]
		unowned Gtk.SpinButton sp_zoom_percent;
		[GtkChild]
		unowned Gtk.Scale s_zoom_percent;
		[GtkChild]
		unowned Gtk.Scale s_iconsize;
		[GtkChild]
		unowned Gtk.SpinButton sp_iconsize;
		[GtkChild]
		unowned Gtk.Label l_iconsize_hint;
		[GtkChild]
		unowned Gtk.Label l_position;
		[GtkChild]
		unowned Gtk.Label l_alignment;
		[GtkChild]
		unowned Gtk.Label l_icon_alignment;
		[GtkChild]
		unowned Gtk.Label l_show_trash;
		[GtkChild]
		unowned Gtk.Label l_hide_mode;
		[GtkChild]
		unowned Gtk.Label l_pressure1;
		[GtkChild]
		unowned Gtk.Label l_pressure2;
		[GtkChild]
		unowned Gtk.Label l_pressure;
		[GtkChild]
		unowned Gtk.Label l_anticipate_zoom;
		[GtkChild]
		unowned Gtk.Label l_docklets_header;
		[GtkChild]
		unowned Gtk.Label l_show_tray;
		
		[GtkChild]
		unowned Gtk.Adjustment adj_hide_delay;
		[GtkChild]
		unowned Gtk.Adjustment adj_tray_scale;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_tray_mode;
		[GtkChild]
		unowned Gtk.Box box_tray_scale;
		[GtkChild]
		unowned Gtk.Adjustment adj_unhide_delay;
		[GtkChild]
		unowned Gtk.Adjustment adj_iconsize;
		[GtkChild]
		unowned Gtk.Adjustment adj_offset;
		[GtkChild]
		unowned Gtk.Adjustment adj_zoom_percent;
		
		[GtkChild]
		unowned Gtk.Switch sw_hide;
		[GtkChild]
		unowned Gtk.Label l_primary_display;
		[GtkChild]
		unowned Gtk.Switch sw_primary_display;
		[GtkChild]
		unowned Gtk.Label l_workspace_only;
		[GtkChild]
		unowned Gtk.Switch sw_workspace_only;
		[GtkChild]
		unowned Gtk.Label l_show_unpinned;
		[GtkChild]
		unowned Gtk.Switch sw_show_unpinned;
		[GtkChild]
		unowned Gtk.Switch sw_scroll_overflow;
		[GtkChild]
		unowned Gtk.Switch sw_lock_items;
		[GtkChild]
		unowned Gtk.Switch sw_pressure_reveal;
		[GtkChild]
		unowned Gtk.Label l_reserve_space;
		[GtkChild]
		unowned Gtk.Switch sw_reserve_space;
		[GtkChild]
		unowned Gtk.Switch sw_anticipate_zoom;
		[GtkChild]
		unowned Gtk.Switch sw_tooltips_enabled;
		[GtkChild]
		unowned Gtk.Switch sw_zoom_enabled;
		[GtkChild]
		unowned Gtk.Switch sw_categorize_items;
		[GtkChild]
		unowned Gtk.Button btn_reorder_free_items;
		[GtkChild]
		unowned Gtk.Label l_docklets_on_right;
		[GtkChild]
		unowned Gtk.Switch sw_docklets_on_right;
		[GtkChild]
		unowned Gtk.Switch sw_anchor_always_left;
		[GtkChild]
		unowned Gtk.Label l_accordion_docklets;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_docklet_accordion;
		[GtkChild]
		unowned Gtk.SpinButton sp_docklet_count;
		[GtkChild]
		unowned Gtk.Adjustment adj_docklet_count;
		[GtkChild]
		unowned Gtk.Label l_accordion_click_to_expand;
		[GtkChild]
		unowned Gtk.Switch sw_accordion_click_to_expand;
		[GtkChild]
		unowned Gtk.Label l_accordion_delay;
		[GtkChild]
		unowned Gtk.Box box_accordion_delay;
		[GtkChild]
		unowned Gtk.SpinButton sp_accordion_delay;
		[GtkChild]
		unowned Gtk.Scale s_accordion_delay;
		[GtkChild]
		unowned Gtk.Adjustment adj_accordion_delay;
		[GtkChild]
		unowned Gtk.Label l_pinned_accordion;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_pinned_accordion;
		[GtkChild]
		unowned Gtk.SpinButton sp_pinned_count;
		[GtkChild]
		unowned Gtk.Adjustment adj_pinned_count;
		[GtkChild]
		unowned Gtk.Switch sw_autostart;
		[GtkChild]
		unowned Gtk.Label l_effect_duration;
		[GtkChild]
		unowned Gtk.Box box_effect_duration;
		[GtkChild]
		unowned Gtk.SpinButton sp_effect_duration;
		[GtkChild]
		unowned Gtk.Scale s_effect_duration;
		[GtkChild]
		unowned Gtk.Adjustment adj_effect_duration;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_active_highlight;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_launch_animation;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_pin_animation;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_unpin_animation;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_system_menu_access;
		[GtkChild]
		unowned Gtk.ComboBoxText cb_window_click_behavior;
		[GtkChild]
		unowned Gtk.Switch sw_show_window_cards;
		[GtkChild]
		unowned Gtk.Switch sw_restore_minimized;
		[GtkChild]
		unowned Gtk.Switch sw_show_running_indicators;
		[GtkChild]
		unowned Gtk.Switch sw_show_attention_indicators;
		[GtkChild]
		unowned Gtk.Switch sw_show_trash;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_clock;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_digital_clock;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_battery;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_cpu;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_desktop;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_mpris;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_volume;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_screenshot;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_session;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_brightness;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_ejector;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_weather;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_network;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_dnd;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_applications;
		[GtkChild]
		unowned Gtk.Image img_docklet_applications;
		[GtkChild]
		unowned Gtk.Switch sw_docklet_worldclock;
		[GtkChild]
		unowned Gtk.Image img_docklet_worldclock;
		[GtkChild]
		unowned Gtk.Image img_docklet_cpu;
		[GtkChild]
		unowned Gtk.Image img_docklet_dnd;
		[GtkChild]
		unowned Gtk.Image img_docklet_clock;
		[GtkChild]
		unowned Gtk.Image img_docklet_desktop;
		[GtkChild]
		unowned Gtk.Image img_docklet_digital_clock;
		[GtkChild]
		unowned Gtk.Image img_docklet_mpris;
		[GtkChild]
		unowned Gtk.Image img_docklet_battery;
		[GtkChild]
		unowned Gtk.Image img_docklet_volume;
		[GtkChild]
		unowned Gtk.Image img_docklet_screenshot;
		[GtkChild]
		unowned Gtk.Image img_docklet_session;
		[GtkChild]
		unowned Gtk.Image img_docklet_brightness;
		[GtkChild]
		unowned Gtk.Image img_docklet_ejector;
		[GtkChild]
		unowned Gtk.Image img_docklet_weather;
		[GtkChild]
		unowned Gtk.Image img_docklet_network;
		[GtkChild]
		unowned Gtk.Stack dock_preferences;
		[GtkChild]
		unowned Gtk.StackSwitcher dock_preferences_switcher;
		
		bool updating_docklets = false;
		bool updating_monitors = false;
		bool in_monitor_ui_action = false;
		bool signals_connected = false;
		string previous_monitor = "";
		
		Gtk.CssProvider popup_css;
		Gdk.Screen popup_css_screen;
		
		Gtk.SizeGroup sg_appearance_spin;
		Gtk.SizeGroup sg_behaviour_spin;
		Gtk.Button? close_dock_button = null;
		Gtk.Button? delete_dock_button = null;
		Gtk.Box? title_bar_box = null;
		Gtk.ComboBoxText? dock_selector_combo = null;
		Gtk.Label? dock_scope_legend_label = null;
		bool updating_dock_selector = false;

		static string position_to_display_label (Gtk.PositionType pos)
		{
			switch (pos) {
			case Gtk.PositionType.TOP:
				return _("Top");
			case Gtk.PositionType.LEFT:
				return _("Left");
			case Gtk.PositionType.RIGHT:
				return _("Right");
			case Gtk.PositionType.BOTTOM:
			default:
				return _("Bottom");
			}
		}

		string format_dock_entry_title (DockController? target)
		{
			string raw = (target != null && target.name != null && target.name != "") ? target.name : "dock1";
			string pretty_name = raw;
			if (raw.length > 0)
				pretty_name = raw.substring (0, 1).up () + raw.substring (1);
			Gtk.PositionType pos = (target != null && target.prefs != null)
				? target.prefs.Position
				: Gtk.PositionType.BOTTOM;
			var disp = get_display ();
			int n_mon = (disp != null) ? disp.get_n_monitors () : 1;
			int scr = PositionManager.screen_index_for_monitor_token (
				disp,
				(target != null && target.prefs != null) ? target.prefs.Monitor : ""
			);
			if (n_mon > 1 || scr > 0)
				return "%s - %s - %s".printf (pretty_name, _("Screen %d").printf (scr + 1), position_to_display_label (pos));
			return "%s - %s".printf (pretty_name, position_to_display_label (pos));
		}

		string format_dock_identity_title ()
		{
			return format_dock_entry_title (controller);
		}

		void on_dock_selector_changed ()
		{
			if (updating_dock_selector || dock_selector_combo == null || AbstractMain.app_instance == null)
				return;
			var selected_name = dock_selector_combo.get_active_id ();
			if (selected_name == null || selected_name == "" || (controller != null && controller.name == selected_name))
				return;
			foreach (var d in AbstractMain.app_instance.get_ordered_docks ()) {
				if (d.name == selected_name) {
					flush_all_settings_to_disk ();
					this.controller = d;
					break;
				}
			}
		}

		bool is_multi_dock_ui_active ()
		{
			return (AbstractMain.app_instance != null && AbstractMain.app_instance.get_dock_count () > 1)
				|| (controller != null && controller.name != null && controller.name != "" && controller.name != "dock1");
		}

		static void apply_scope_dot (Gtk.Label? lbl, bool show_dot, string? override_base = null)
		{
			if (lbl == null)
				return;
			string? base_text = override_base;
			if (base_text == null) {
				base_text = lbl.get_data<string> ("wp-base-label");
				if (base_text == null) {
					base_text = lbl.get_text ();
					lbl.set_data<string> ("wp-base-label", base_text);
				}
			} else {
				lbl.set_data<string> ("wp-base-label", base_text);
			}
			if (show_dot)
				lbl.set_markup ("<span foreground=\"#3584e4\">●</span> " + Markup.escape_text (base_text));
			else
				lbl.set_text (base_text);
		}

		bool is_on_behaviour_tab ()
		{
			return (dock_preferences != null && dock_preferences.get_visible_child_name () == "grid_behaviour");
		}

		void update_per_dock_scope_indicators (bool show_dock_banner)
		{
			// Appearance (5 per-dock labels)
			apply_scope_dot (l_position, show_dock_banner);
			apply_scope_dot (l_primary_display, show_dock_banner);
			apply_scope_dot (l_alignment, show_dock_banner);
			apply_scope_dot (l_icon_alignment, show_dock_banner);
			apply_scope_dot (l_show_trash, show_dock_banner);

			// Behaviour is 100% Global (0 per-dock dots; dock selector bar hides on this tab)

			// Apps & Layout (2 per-dock accordion labels; dynamic base text synced in update_accordion_visibility)
			apply_scope_dot (l_pinned_accordion, show_dock_banner);
			apply_scope_dot (l_accordion_docklets, show_dock_banner);

			// Docklets (2 per-dock headers: Built-in Docklets & System Tray; Tray Icon Size stays global)
			apply_scope_dot (l_docklets_header, show_dock_banner);
			apply_scope_dot (l_show_tray, show_dock_banner);

			bool show_selector_bar = show_dock_banner && !is_on_behaviour_tab ();
			if (dock_scope_legend_label != null) {
				if (show_selector_bar) {
					string raw = (controller != null && controller.name != null && controller.name != "") ? controller.name : "dock1";
					string pretty = (raw.length > 0) ? (raw.substring (0, 1).up () + raw.substring (1)) : "Dock1";
					dock_scope_legend_label.set_markup (
						"<span foreground=\"#3584e4\">●</span> " +
						Markup.escape_text (_("Applies only to %s — Unmarked settings apply to all docks").printf (pretty))
					);
				}
				dock_scope_legend_label.visible = show_selector_bar;
			}
		}

		void update_window_title ()
		{
			bool show_dock_banner = is_multi_dock_ui_active ();
			bool on_behaviour = is_on_behaviour_tab ();
			string banner = format_dock_identity_title ();
			set_title ((show_dock_banner && !on_behaviour)
				? "%s — %s".printf (_("WayPlank Preferences"), banner)
				: _("WayPlank Preferences"));
			if (dock_selector_combo != null) {
				updating_dock_selector = true;
				dock_selector_combo.remove_all ();
				if (AbstractMain.app_instance != null) {
					foreach (var d in AbstractMain.app_instance.get_ordered_docks ())
						dock_selector_combo.append (d.name, format_dock_entry_title (d));
				} else if (controller != null) {
					dock_selector_combo.append (controller.name, banner);
				}
				if (controller != null && controller.name != null)
					dock_selector_combo.set_active_id (controller.name);
				updating_dock_selector = false;
			}
			update_per_dock_scope_indicators (show_dock_banner);
			if (title_bar_box != null)
				title_bar_box.visible = show_dock_banner && !on_behaviour;
		}

		public void refresh_multi_dock_controls ()
		{
			update_window_title ();
			update_placement_collision_sensitivity ();
			bool can_manage_secondary = (AbstractMain.app_instance != null && AbstractMain.app_instance.get_dock_count () > 1)
				&& (controller != null && controller.name != null && controller.name != "dock1");
			if (close_dock_button != null) {
				close_dock_button.visible = can_manage_secondary;
				close_dock_button.sensitive = can_manage_secondary;
			}
			if (delete_dock_button != null) {
				delete_dock_button.visible = can_manage_secondary;
				delete_dock_button.sensitive = can_manage_secondary;
			}
		}

		public PreferencesWindow (DockController controller)
		{
			Object (controller: controller);
		}

		public void show_page (string page_name)
		{
			dock_preferences.set_visible_child_name (page_name);
			clear_spinbutton_focus ();
		}

		void clear_spinbutton_focus ()
		{
			set_focus (null);
			if (sp_offset != null)
				sp_offset.select_region (0, 0);
			if (sp_iconsize != null)
				sp_iconsize.select_region (0, 0);
			if (sp_zoom_percent != null)
				sp_zoom_percent.select_region (0, 0);
			if (sp_hide_delay != null)
				sp_hide_delay.select_region (0, 0);
			if (sp_unhide_delay != null)
				sp_unhide_delay.select_region (0, 0);
			if (sp_effect_duration != null)
				sp_effect_duration.select_region (0, 0);
			if (sp_accordion_delay != null)
				sp_accordion_delay.select_region (0, 0);
			if (sp_pinned_count != null)
				sp_pinned_count.select_region (0, 0);
			if (sp_docklet_count != null)
				sp_docklet_count.select_region (0, 0);
		}

		void on_stack_page_changed (GLib.Object sender, ParamSpec prop)
		{
			update_window_title ();
			clear_spinbutton_focus ();
		}
		
		construct
		{
			active_instance = this;
			PlankCompat.i18n_translate_widget (this);
			update_window_title ();
			set_role ("preferences");
			configure_hide_mode_rows ();
			configure_placement_rows ();
			set_decorated (true);
			set_destroy_with_parent (true);
			set_position (Gtk.WindowPosition.CENTER);
			set_type_hint (Gdk.WindowTypeHint.DIALOG);
			set_keep_above (true);
			set_focus_on_map (true);
			set_default_size (600, 520);

			sg_appearance_spin = new Gtk.SizeGroup (Gtk.SizeGroupMode.HORIZONTAL);
			sg_appearance_spin.add_widget (sp_offset);
			sg_appearance_spin.add_widget (sp_iconsize);

			sg_behaviour_spin = new Gtk.SizeGroup (Gtk.SizeGroupMode.HORIZONTAL);
			sg_behaviour_spin.add_widget (sp_hide_delay);
			sg_behaviour_spin.add_widget (sp_unhide_delay);
			sg_behaviour_spin.add_widget (sp_zoom_percent);
			sg_behaviour_spin.add_widget (sp_effect_duration);
			
			dock_preferences.set_transition_type (Gtk.StackTransitionType.SLIDE_LEFT_RIGHT);
			dock_preferences.set_transition_duration (200);
			
			dock_preferences_switcher.set_homogeneous (true);
			dock_preferences_switcher.set_hexpand (true);
			dock_preferences_switcher.set_halign (Gtk.Align.FILL);
			foreach (var child in dock_preferences_switcher.get_children ()) {
				child.hexpand = true;
				child.halign = Gtk.Align.FILL;
			}

			foreach (var cell in cb_theme.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.ellipsize = Pango.EllipsizeMode.END;
				}
			}
			foreach (var cell in cb_active_highlight.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.ellipsize = Pango.EllipsizeMode.END;
				}
			}
			foreach (var cell in cb_launch_animation.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.ellipsize = Pango.EllipsizeMode.END;
				}
			}
			foreach (var cell in cb_pin_animation.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.ellipsize = Pango.EllipsizeMode.END;
				}
			}
			foreach (var cell in cb_unpin_animation.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.ellipsize = Pango.EllipsizeMode.END;
				}
			}
			
			popup_css = new Gtk.CssProvider ();
			try {
				popup_css.load_from_data (
					"menu > arrow.top, menu > arrow.bottom { min-height: 0; min-width: 0; padding: 0; border-width: 0; -gtk-icon-source: none; }\n" +
					"headerbar stackswitcher, headerbar .stack-switcher { margin-left: 2px; margin-right: 2px; }\n" +
					"headerbar stackswitcher button, headerbar .stack-switcher button { padding-left: 14px; padding-right: 14px; font-weight: bold; }\n"
				);
			} catch (GLib.Error e) {
				warning ("Unable to load preferences menu CSS: %s", e.message);
			}
			popup_css_screen = get_screen ();
			Gtk.StyleContext.add_provider_for_screen (popup_css_screen, popup_css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);
			
			prefs = controller.prefs;
			var stack = (get_child () as Gtk.Widget);
			remove (stack);
			var content = new Gtk.Box (Gtk.Orientation.VERTICAL, 0);

			title_bar_box = new Gtk.Box (Gtk.Orientation.VERTICAL, 4);
			title_bar_box.set_no_show_all (true);
			title_bar_box.set_margin_top (8);
			title_bar_box.set_margin_start (16);
			title_bar_box.set_margin_end (16);
			dock_selector_combo = new Gtk.ComboBoxText ();
			dock_selector_combo.set_halign (Gtk.Align.FILL);
			dock_selector_combo.set_hexpand (true);
			foreach (var cell in dock_selector_combo.get_cells ()) {
				var text_cell = cell as Gtk.CellRendererText;
				if (text_cell != null) {
					text_cell.weight = Pango.Weight.BOLD;
					text_cell.xalign = 0.5f;
				}
			}
			dock_selector_combo.changed.connect (on_dock_selector_changed);
			dock_selector_combo.show ();
			dock_scope_legend_label = new Gtk.Label ("");
			dock_scope_legend_label.get_style_context ().add_class ("dim-label");
			dock_scope_legend_label.set_xalign (0.5f);
			dock_scope_legend_label.set_ellipsize (Pango.EllipsizeMode.END);
			dock_scope_legend_label.set_margin_top (2);
			dock_scope_legend_label.set_margin_bottom (2);
			dock_scope_legend_label.show ();
			var title_sep = new Gtk.Separator (Gtk.Orientation.HORIZONTAL);
			title_sep.show ();
			title_bar_box.pack_start (dock_selector_combo, false, false, 0);
			title_bar_box.pack_start (dock_scope_legend_label, false, false, 0);
			title_bar_box.pack_start (title_sep, false, false, 2);
			update_window_title ();
			content.pack_start (title_bar_box, false, false, 0);

			content.pack_start (stack, true, true, 0);
			var actions = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
			actions.set_margin_start (12);
			actions.set_margin_end (12);
			actions.set_margin_top (8);
			actions.set_margin_bottom (12);
			actions.set_halign (Gtk.Align.FILL);
			actions.set_hexpand (true);

			close_dock_button = new Gtk.Button.with_mnemonic (_("_Close This Dock"));
			close_dock_button.set_size_request (145, 36);
			close_dock_button.set_no_show_all (true);
			close_dock_button.set_tooltip_text (_("Hide and close this dock while keeping all of its pinned items and screen settings for later"));
			close_dock_button.clicked.connect (() => {
				if (AbstractMain.app_instance != null && controller != null)
					AbstractMain.app_instance.close_dock (controller);
			});
			actions.pack_start (close_dock_button, false, false, 0);

			delete_dock_button = new Gtk.Button.with_mnemonic (_("_Delete This Dock..."));
			delete_dock_button.set_size_request (155, 36);
			delete_dock_button.set_no_show_all (true);
			delete_dock_button.set_tooltip_text (_("Permanently remove this dock and delete its pinned item configuration"));
			delete_dock_button.get_style_context ().add_class (Gtk.STYLE_CLASS_DESTRUCTIVE_ACTION);
			delete_dock_button.clicked.connect (() => {
				DockFolderDialogs.confirm_and_delete_dock (controller);
			});
			actions.pack_start (delete_dock_button, false, false, 0);

			var ok_button = new Gtk.Button.with_label (_("OK"));
			ok_button.set_size_request (160, 36);
			ok_button.get_style_context ().add_class (Gtk.STYLE_CLASS_SUGGESTED_ACTION);
			ok_button.clicked.connect (() => hide ());
			actions.pack_end (ok_button, false, false, 0);
			content.pack_end (actions, false, false, 0);
			add (content);
			ok_button.set_can_default (true);
			set_default (ok_button);
			content.show_all ();
			refresh_multi_dock_controls ();
			
			init_dock_tab ();
			init_window_tab ();
			init_docklets_tab ();
			connect_signals ();
			
			this.map.connect (() => {
				is_open = true;
				update_window_title ();
				refresh_multi_dock_controls ();
				update_effect_duration_visibility ();
				update_accordion_visibility ();
				update_icon_size_feedback ();
				clear_spinbutton_focus ();
			});
			this.map_event.connect (() => {
				clear_spinbutton_focus ();
				return false;
			});
			this.show.connect (() => {
				is_open = true;
				active_instance = this;
				update_effect_duration_visibility ();
				update_accordion_visibility ();
				update_icon_size_feedback ();
				clear_spinbutton_focus ();
			});
			this.hide.connect (() => {
				flush_all_settings_to_disk ();
				if (suppress_destroy_on_hide)
					return;
				is_open = false;
				if (active_instance == this)
					active_instance = null;
			});
			this.delete_event.connect (() => {
				flush_all_settings_to_disk ();
				return false;
			});
			
			notify["controller"].connect (controller_changed);
			destroy.connect (() => {
				flush_all_settings_to_disk ();
				is_destroyed = true;
				is_open = false;
				if (active_theme_dialog != null) {
					var d = active_theme_dialog;
					active_theme_dialog = null;
					d.destroy ();
				}
				theme_op_in_progress = false;
				if (active_instance == this)
					active_instance = null;
				disconnect_signals ();
				if (popup_css_screen != null && popup_css != null) {
					Gtk.StyleContext.remove_provider_for_screen (popup_css_screen, popup_css);
					popup_css = null;
				}
				if (s_iconsize != null && slider_css != null) {
					s_iconsize.get_style_context ().remove_provider (slider_css);
					slider_css = null;
				}
			});
		}

		bool is_destroyed = false;
		bool theme_op_in_progress = false;
		Gtk.Dialog? active_theme_dialog = null;

		void flush_all_settings_to_disk ()
		{
			if (controller != null)
				controller.flush_pending_serialization ();
			if (prefs != null)
				prefs.flush_to_disk ();
			AppUsageService.flush_if_active ();
		}

		~PreferencesWindow ()
		{
			flush_all_settings_to_disk ();
			is_destroyed = true;
			is_open = false;
			if (active_instance == this)
				active_instance = null;
			disconnect_signals ();
			if (popup_css_screen != null && popup_css != null)
				Gtk.StyleContext.remove_provider_for_screen (popup_css_screen, popup_css);
			if (s_iconsize != null && slider_css != null)
				s_iconsize.get_style_context ().remove_provider (slider_css);
		}

		static string pretty_dock_short_name (DockController d)
		{
			string raw = (d.name != null && d.name != "") ? d.name : "dock1";
			return raw.substring (0, 1).up () + raw.substring (1);
		}

		void configure_placement_rows ()
		{
			var self_ref = GLib.WeakRef (this);
			foreach (unowned Gtk.CellRenderer renderer in cb_position.get_cells ()) {
				cb_position.set_cell_data_func (renderer, (layout, cell, model, iter) => {
					var self = self_ref.get () as PreferencesWindow;
					string? base_text = null;
					string? id = null;
					model.get (iter, 0, out base_text, 1, out id);
					if (self == null || self.prefs == null || id == null || id == "" || AbstractMain.app_instance == null) {
						cell.sensitive = true;
						if (cell is Gtk.CellRendererText && base_text != null)
							((Gtk.CellRendererText) cell).text = base_text;
						return;
					}
					var cand_pos = (Gtk.PositionType) int.parse (id);
					int curr_scr = PositionManager.screen_index_for_monitor_token (self.get_display (), self.prefs.Monitor);
					var occupier = AbstractMain.app_instance.find_dock_at_placement (curr_scr, cand_pos, self.controller);
					cell.sensitive = (occupier == null);
					if (cell is Gtk.CellRendererText) {
						string clean = base_text ?? "";
						((Gtk.CellRendererText) cell).text = (occupier != null)
							? "%s (%s)".printf (clean, pretty_dock_short_name (occupier))
							: clean;
					}
				});
			}

			foreach (unowned Gtk.CellRenderer renderer in cb_display_plug.get_cells ()) {
				cb_display_plug.set_cell_data_func (renderer, (layout, cell, model, iter) => {
					var self = self_ref.get () as PreferencesWindow;
					string? base_text = null;
					string? id = null;
					model.get (iter, 0, out base_text, 1, out id);
					if (self == null || self.prefs == null || id == null || id == "" || AbstractMain.app_instance == null) {
						cell.sensitive = true;
						if (cell is Gtk.CellRendererText && base_text != null)
							((Gtk.CellRendererText) cell).text = base_text;
						return;
					}
					int cand_scr = int.parse (id).clamp (0, DockPreferences.MAX_DOCK_SLOTS - 1);
					var occupier = AbstractMain.app_instance.find_dock_at_placement (cand_scr, self.prefs.Position, self.controller);
					cell.sensitive = (occupier == null);
					if (cell is Gtk.CellRendererText) {
						string clean = base_text ?? "";
						((Gtk.CellRendererText) cell).text = (occupier != null)
							? "%s (%s)".printf (clean, pretty_dock_short_name (occupier))
							: clean;
					}
				});
			}
		}

		void update_placement_collision_sensitivity ()
		{
			if (prefs == null)
				return;
			bool primary_supported = Hal.Capabilities.supports_primary_display;
			if (!primary_supported) {
				sw_primary_display.sensitive = false;
			} else if (!sw_primary_display.get_active ()) {
				bool primary_edge_taken = (AbstractMain.app_instance != null
					&& AbstractMain.app_instance.is_placement_used (0, prefs.Position, controller));
				sw_primary_display.sensitive = !primary_edge_taken;
			} else {
				sw_primary_display.sensitive = true;
			}
			if (cb_position != null)
				cb_position.queue_draw ();
			if (cb_display_plug != null)
				cb_display_plug.queue_draw ();
		}

		void configure_hide_mode_rows ()
		{
			foreach (unowned Gtk.CellRenderer renderer in cb_hidemode.get_cells ()) {
				cb_hidemode.set_cell_data_func (renderer, (layout, cell, model, iter) => {
					string? id = null;
					model.get (iter, 1, out id);
					if (id != null && id != "") {
						var mode = (HideType) int.parse (id);
						bool supported = Hal.Capabilities.supports_hide_mode (mode);
						cell.sensitive = supported;
						string hint = Hal.Capabilities.get_unsupported_hide_mode_hint (mode);
						if (cell is Gtk.CellRendererText && !supported && hint != "") {
							string? text = null;
							model.get (iter, 0, out text);
							if (text != null && !text.contains (hint))
								((Gtk.CellRendererText) cell).text = text + hint;
						}
					}
				});
			}
		}

		void controller_changed ()
		{
			disconnect_signals ();
			
			prefs = controller.prefs;
			update_window_title ();
			refresh_multi_dock_controls ();
			
			init_dock_tab ();
			init_window_tab ();
			init_docklets_tab ();
			connect_signals ();
		}
		
		public override bool key_press_event (Gdk.EventKey event)
		{
			if (event.keyval == Gdk.Key.Escape)
				hide ();
			
			return base.key_press_event (event);
		}
		
		void prefs_changed (Object o, ParamSpec prop)
		{
			switch (prop.name) {
			case "Alignment":
				cb_alignment.active_id = ((int) prefs.Alignment).to_string ();
				update_alignment_sensitivity ();
				break;
			case "CurrentWorkspaceOnly":
				update_workspace_only_control ();
				break;
			case "IconSize":
				adj_iconsize.value = prefs.IconSize;
				update_icon_size_feedback ();
				break;
			case "ScrollOverflow":
				sw_scroll_overflow.set_active (prefs.ScrollOverflow);
				update_icon_size_feedback ();
				break;
			case "ItemsAlignment":
				cb_items_alignment.active_id = ((int) prefs.ItemsAlignment).to_string ();
				break;
			case "HideMode":
				var hide_active = (prefs.HideMode != HideType.NONE);
				if (hide_active)
					cb_hidemode.active_id = ((int) prefs.HideMode).to_string ();
				if (sw_hide.get_active () != hide_active)
					sw_hide.set_active (hide_active);
				update_hide_sensitivity ();
				break;
			case "ReserveSpace":
				sw_reserve_space.set_active (prefs.ReserveSpace);
				break;
			case "LockItems":
				sw_lock_items.set_active (prefs.LockItems);
				break;
			case "Monitor":
				if (!in_monitor_ui_action)
					rebuild_monitor_list ();
				update_window_title ();
				update_icon_size_feedback ();
				break;
			case "Offset":
				adj_offset.value = prefs.Offset;
				break;
			case "PinnedOnly":
				sw_show_unpinned.set_active (prefs.dock_name == "dock1" && !prefs.PinnedOnly);
				break;
			case "Position":
				cb_position.active_id = ((int) prefs.Position).to_string ();
				update_window_title ();
				update_placement_collision_sensitivity ();
				break;
			case "PressureReveal":
				sw_pressure_reveal.set_active (prefs.PressureReveal);
				break;
			case "Theme":
				var pos = 0;
				foreach (unowned string theme in Plank.Theme.get_theme_list ()) {
					if (theme == prefs.Theme)
						cb_theme.set_active (pos);
					pos++;
				}
				break;
			case "HideDelay":
				adj_hide_delay.value = prefs.HideDelay;
				break;
			case "UnhideDelay":
				adj_unhide_delay.value = prefs.UnhideDelay;
				break;
			case "ZoomEnabled":
				sw_zoom_enabled.set_active (prefs.ZoomEnabled);
				update_zoom_sensitivity ();
				break;
			case "AnticipateZoom":
				sw_anticipate_zoom.set_active (prefs.AnticipateZoom);
				break;
			case "TooltipsEnabled":
				sw_tooltips_enabled.set_active (prefs.TooltipsEnabled);
				break;
			case "CategorizeItems":
				sw_categorize_items.set_active (prefs.CategorizeItems);
				update_accordion_visibility ();
				break;
			case "AnchorAlwaysLeft":
				sw_anchor_always_left.set_active (prefs.AnchorAlwaysLeft);
				break;
			case "DockletsOnRight":
				sw_docklets_on_right.set_active (prefs.DockletsOnRight);
				break;
			case "ShowTray":
			case "TrayMode":
				update_tray_mode_widgets ();
				break;
			case "TrayIconScale":
				adj_tray_scale.value = prefs.TrayIconScale;
				break;
			case "AccordionDocklets":
				break;
			case "AccordionClickToExpand":
				sw_accordion_click_to_expand.set_active (prefs.AccordionClickToExpand);
				update_accordion_visibility ();
				break;
			case "AccordionDelay":
				double delay_sec = (prefs.AccordionDelay >= DockPreferences.MIN_ACCORDION_DELAY ? prefs.AccordionDelay : DockPreferences.DEFAULT_ACCORDION_DELAY) / 1000.0;
				if (Math.fabs (adj_accordion_delay.value - delay_sec) > 0.05) {
					adj_accordion_delay.value = delay_sec;
				}
				break;
			case "PinnedAccordionMode":
				cb_pinned_accordion.active_id = prefs.PinnedAccordionMode.clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N).to_string ();
				update_accordion_visibility ();
				break;
			case "PinnedAccordionCount":
				if ((int) Math.round (adj_pinned_count.value) != prefs.PinnedAccordionCount)
					adj_pinned_count.value = prefs.PinnedAccordionCount.clamp (DockPreferences.MIN_PINNED_ACCORDION_COUNT, DockPreferences.MAX_PINNED_ACCORDION_COUNT);
				break;
			case "DockletAccordionMode":
				cb_docklet_accordion.active_id = prefs.DockletAccordionMode.clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N).to_string ();
				update_accordion_visibility ();
				break;
			case "DockletAccordionCount":
				if ((int) Math.round (adj_docklet_count.value) != prefs.DockletAccordionCount)
					adj_docklet_count.value = prefs.DockletAccordionCount.clamp (DockPreferences.MIN_DOCKLET_ACCORDION_COUNT, DockPreferences.MAX_DOCKLET_ACCORDION_COUNT);
				break;
			case "ZoomPercent":
				adj_zoom_percent.value = prefs.ZoomPercent;
				break;
			case "WindowClickBehavior":
				cb_window_click_behavior.active_id = prefs.WindowClickBehavior.to_string ();
				break;
			case "SystemMenuAccess":
				update_system_menu_access_options ();
				break;
			case "ShowWindowCards":
				sw_show_window_cards.set_active (prefs.ShowWindowCards);
				break;
			case "RestoreMinimizedWindows":
				sw_restore_minimized.set_active (prefs.RestoreMinimizedWindows);
				break;
			case "ShowRunningIndicators":
				sw_show_running_indicators.set_active (prefs.ShowRunningIndicators);
				break;
			case "ShowAttentionIndicators":
				sw_show_attention_indicators.set_active (prefs.ShowAttentionIndicators);
				break;
			case "ActiveHighlight":
				cb_active_highlight.active_id = prefs.ActiveHighlight.clamp (0, DockPreferences.MAX_ACTIVE_HIGHLIGHT).to_string ();
				update_effect_duration_visibility ();
				break;
			case "LaunchAnimation":
				cb_launch_animation.active_id = prefs.LaunchAnimation.clamp (0, DockPreferences.MAX_LAUNCH_ANIMATION).to_string ();
				update_effect_duration_visibility ();
				break;
			case "PinAnimation":
				cb_pin_animation.active_id = prefs.PinAnimation.clamp (0, DockPreferences.MAX_PIN_ANIMATION).to_string ();
				update_effect_duration_visibility ();
				break;
			case "UnpinAnimation":
				cb_unpin_animation.active_id = prefs.UnpinAnimation.clamp (0, DockPreferences.MAX_UNPIN_ANIMATION).to_string ();
				update_effect_duration_visibility ();
				break;
			case "EffectDuration":
				if ((int) Math.round (adj_effect_duration.value) != prefs.EffectDuration)
					adj_effect_duration.value = prefs.EffectDuration.clamp (DockPreferences.MIN_EFFECT_DURATION, DockPreferences.MAX_EFFECT_DURATION);
				break;
			// Ignored settings
			case "DockItems":
			case "FreeDockItems":
			case "CategorizedDockItems":
			case "AutoPinning":
			case "ShowDockItem":
			case "pinned-expanded-latch":
			case "docklets-expanded-latch":
				break;
			default:
				warning ("%s not supported", prop.name);
				break;
			}
			
		}
		
		void theme_changed (Gtk.ComboBox widget)
		{
			var current_theme = ((Gtk.ComboBoxText) widget).get_active_text ();
			if (current_theme != null && current_theme != "") {
				prefs.Theme = current_theme;
				cb_theme.tooltip_text = current_theme;
				update_theme_buttons ();
			}
		}

		void rebuild_theme_list ()
		{
			cb_theme.changed.disconnect (theme_changed);
			var pos = 0;
			cb_theme.remove_all ();
			foreach (unowned string theme in Plank.Theme.get_theme_list ()) {
				cb_theme.append ("%i".printf (pos), theme);
				if (theme == prefs.Theme)
					cb_theme.set_active (pos);
				pos++;
			}
			cb_theme.tooltip_text = prefs.Theme;
			update_theme_buttons ();
			cb_theme.changed.connect (theme_changed);
		}

		void update_theme_buttons ()
		{
			string current = cb_theme.get_active_text () ?? prefs.Theme;
			bool is_user = ThemeManager.is_user_theme (current);
			btn_del_theme.sensitive = is_user;
			if (is_user) {
				btn_del_theme.tooltip_text = _("Delete user theme '%s'").printf (current);
			} else {
				btn_del_theme.tooltip_text = _("System themes cannot be deleted");
			}
			bool is_dark_now = current.has_suffix (" Dark")
				? true
				: (current.has_suffix (" Light") ? false : SystemTheme.get_default ().is_dark);
			bool has_theme_variant = (current == Plank.Theme.DEFAULT_NAME);
			if (!has_theme_variant && current.has_suffix (" Light"))
				has_theme_variant = Plank.Theme.is_valid_name (current.substring (0, current.length - 6) + " Dark");
			else if (!has_theme_variant && current.has_suffix (" Dark"))
				has_theme_variant = Plank.Theme.is_valid_name (current.substring (0, current.length - 5) + " Light");
			btn_toggle_dark_light.label = is_dark_now ? "☀️" : "🌙";
			if (has_theme_variant) {
				btn_toggle_dark_light.tooltip_text = is_dark_now
					? _("Switch to Light Theme")
					: _("Switch to Dark Theme");
			} else {
				btn_toggle_dark_light.tooltip_text = is_dark_now
					? _("Switch dock popups & tooltips to Light (this theme has no Light/Dark variant)")
					: _("Switch dock popups & tooltips to Dark (this theme has no Light/Dark variant)");
			}
		}

		void on_system_theme_changed (bool is_dark)
		{
			update_theme_buttons ();
		}

		void on_toggle_dark_light_clicked ()
		{
			string current = cb_theme.get_active_text () ?? prefs.Theme;
			bool cur_dark = current.has_suffix (" Dark")
				? true
				: (current.has_suffix (" Light") ? false : SystemTheme.get_default ().is_dark);
			bool want_dark = !cur_dark;

			if (want_dark && current.has_suffix (" Light")) {
				string counterpart = current.substring (0, current.length - 6) + " Dark";
				if (Plank.Theme.is_valid_name (counterpart))
					prefs.Theme = counterpart;
			} else if (!want_dark && current.has_suffix (" Dark")) {
				string counterpart = current.substring (0, current.length - 5) + " Light";
				if (Plank.Theme.is_valid_name (counterpart))
					prefs.Theme = counterpart;
			}

			SystemTheme.get_default ().apply_one_shot_mode (want_dark);
			update_theme_buttons ();
		}

		void install_selected_themes_async (Gee.ArrayList<ThemePackageInfo> to_install, string tmp_dir)
		{
			var self_ref = GLib.WeakRef (this);
			new GLib.Thread<void*> ("wayplank-theme-install", () => {
				string? last_installed = null;
				foreach (var t in to_install) {
					if (ThemeManager.install_theme (t, true)) {
						if (last_installed == null)
							last_installed = t.name;
					}
				}
				ThemeManager.cleanup_tmp (tmp_dir);
				GLib.Idle.add (() => {
					var self = self_ref.get () as PreferencesWindow;
					if (self != null) {
						self.theme_op_in_progress = false;
						if (!self.is_destroyed && last_installed != null) {
							self.prefs.Theme = last_installed;
							self.rebuild_theme_list ();
						}
					}
					return GLib.Source.REMOVE;
				});
				return null;
			});
		}

		void on_add_theme_clicked ()
		{
			if (theme_op_in_progress || is_destroyed) {
				if (active_theme_dialog != null)
					active_theme_dialog.present ();
				return;
			}
			theme_op_in_progress = true;

			// Temporarily hide PreferencesWindow while choosing theme archive
			suppress_destroy_on_hide = true;
			this.hide ();
			suppress_destroy_on_hide = false;

			var chooser = new Gtk.FileChooserDialog (
				_("Install WayPlank Theme"),
				null,
				Gtk.FileChooserAction.OPEN,
				_("_Cancel"), Gtk.ResponseType.CANCEL,
				_("_Open"), Gtk.ResponseType.ACCEPT
			);

			var filter_archives = new Gtk.FileFilter ();
			filter_archives.set_name (_("Theme Archives (*.zip, *.tar.gz, *.tar.xz, *.theme)"));
			filter_archives.add_pattern ("*.zip");
			filter_archives.add_pattern ("*.ZIP");
			filter_archives.add_pattern ("*.tar.gz");
			filter_archives.add_pattern ("*.tgz");
			filter_archives.add_pattern ("*.tar.xz");
			filter_archives.add_pattern ("*.txz");
			filter_archives.add_pattern ("*.tar.bz2");
			filter_archives.add_pattern ("*.theme");
			filter_archives.add_pattern ("dock.theme");
			chooser.add_filter (filter_archives);

			var filter_all = new Gtk.FileFilter ();
			filter_all.set_name (_("All Files"));
			filter_all.add_pattern ("*");
			chooser.add_filter (filter_all);

			active_theme_dialog = chooser;
			var self_ref = GLib.WeakRef (this);
			chooser.response.connect ((resp) => {
				string? selected_file = (resp == Gtk.ResponseType.ACCEPT) ? chooser.get_filename () : null;
				var self = self_ref.get () as PreferencesWindow;
				if (self != null && self.active_theme_dialog == chooser)
					self.active_theme_dialog = null;
				chooser.hide ();
				var chooser_ref = GLib.WeakRef (chooser);
				GLib.Idle.add (() => {
					var c = chooser_ref.get () as Gtk.Widget;
					if (c != null)
						c.destroy ();
					return false;
				});

				if (self == null)
					return;
				if (self.is_destroyed) {
					self.theme_op_in_progress = false;
					return;
				}

				self.show ();
				self.present ();

				if (selected_file == null || selected_file == "") {
					self.theme_op_in_progress = false;
					return;
				}

				string file_copy = selected_file;
				new GLib.Thread<void*> ("wayplank-theme-scan", () => {
					string tmp_dir;
					var themes = ThemeManager.scan_archive (file_copy, out tmp_dir);
					GLib.Idle.add (() => {
						var s = self_ref.get () as PreferencesWindow;
						if (s == null || s.is_destroyed) {
							ThemeManager.cleanup_tmp (tmp_dir);
							if (s != null)
								s.theme_op_in_progress = false;
							return GLib.Source.REMOVE;
						}
						s.handle_scanned_themes (themes, tmp_dir);
						return GLib.Source.REMOVE;
					});
					return null;
				});
			});
			chooser.destroy.connect (() => {
				var self = self_ref.get () as PreferencesWindow;
				if (self != null && self.active_theme_dialog == chooser) {
					self.active_theme_dialog = null;
					self.theme_op_in_progress = false;
					if (!self.is_destroyed) {
						self.show ();
						self.present ();
					}
				}
			});
			chooser.show_all ();
			chooser.present ();
		}

		void handle_scanned_themes (Gee.ArrayList<ThemePackageInfo> themes, string tmp_dir)
		{
			var self_ref = GLib.WeakRef (this);

			if (themes.size == 0) {
				var msg = new Gtk.MessageDialog (
					null,
					0,
					Gtk.MessageType.WARNING,
					Gtk.ButtonsType.OK,
					_("No valid WayPlank/Plank theme found in the selected file.\nA valid theme must contain a 'dock.theme' configuration file.")
				);
				msg.set_keep_above (true);
				msg.set_position (Gtk.WindowPosition.CENTER);
				this.set_keep_above (false);
				active_theme_dialog = msg;
				bool handled = false;
				msg.response.connect ((resp) => {
					if (handled)
						return;
					handled = true;
					var self = self_ref.get () as PreferencesWindow;
					if (self != null && self.active_theme_dialog == msg)
						self.active_theme_dialog = null;
					msg.destroy ();
					ThemeManager.cleanup_tmp (tmp_dir);
					if (self != null) {
						self.theme_op_in_progress = false;
						if (!self.is_destroyed)
							self.set_keep_above (true);
					}
				});
				msg.destroy.connect (() => {
					if (handled)
						return;
					handled = true;
					ThemeManager.cleanup_tmp (tmp_dir);
					var self = self_ref.get () as PreferencesWindow;
					if (self != null) {
						if (self.active_theme_dialog == msg)
							self.active_theme_dialog = null;
						self.theme_op_in_progress = false;
						if (!self.is_destroyed)
							self.set_keep_above (true);
					}
				});
				msg.show_all ();
				msg.present ();
				return;
			}

			if (themes.size == 1) {
				var t = themes.get (0);
				var dest = Paths.AppThemeFolder.get_child (t.name);
				if (dest.query_exists ()) {
					var confirm = new Gtk.MessageDialog (
						null,
						0,
						Gtk.MessageType.QUESTION,
						Gtk.ButtonsType.YES_NO,
						_("A theme named '%s' already exists.\nDo you want to replace it?").printf (t.name)
					);
					confirm.set_keep_above (true);
					confirm.set_position (Gtk.WindowPosition.CENTER);
					this.set_keep_above (false);
					active_theme_dialog = confirm;
					bool handled = false;
					confirm.response.connect ((res) => {
						if (handled)
							return;
						handled = true;
						var self = self_ref.get () as PreferencesWindow;
						if (self != null && self.active_theme_dialog == confirm)
							self.active_theme_dialog = null;
						confirm.destroy ();
						if (self == null || self.is_destroyed) {
							ThemeManager.cleanup_tmp (tmp_dir);
							if (self != null)
								self.theme_op_in_progress = false;
							return;
						}
						self.set_keep_above (true);
						if (res != Gtk.ResponseType.YES) {
							ThemeManager.cleanup_tmp (tmp_dir);
							self.theme_op_in_progress = false;
							return;
						}
						var one = new Gee.ArrayList<ThemePackageInfo> ();
						one.add (t);
						self.install_selected_themes_async (one, tmp_dir);
					});
					confirm.destroy.connect (() => {
						if (handled)
							return;
						handled = true;
						ThemeManager.cleanup_tmp (tmp_dir);
						var self = self_ref.get () as PreferencesWindow;
						if (self != null) {
							if (self.active_theme_dialog == confirm)
								self.active_theme_dialog = null;
							self.theme_op_in_progress = false;
							if (!self.is_destroyed)
								self.set_keep_above (true);
						}
					});
					confirm.show_all ();
					confirm.present ();
					return;
				}

				var one = new Gee.ArrayList<ThemePackageInfo> ();
				one.add (t);
				install_selected_themes_async (one, tmp_dir);
				return;
			}

			// Multiple themes found in archive: show non-modal selection dialog
			var select_dialog = new Gtk.Dialog.with_buttons (
				_("Install Themes"),
				null,
				0,
				_("_Cancel"), Gtk.ResponseType.CANCEL,
				_("_Install"), Gtk.ResponseType.ACCEPT
			);
			select_dialog.set_keep_above (true);
			select_dialog.set_position (Gtk.WindowPosition.CENTER);
			select_dialog.set_default_size (360, 260);

			var content_area = select_dialog.get_content_area ();
			var label = new Gtk.Label (_("The archive contains multiple themes. Select which ones to install:"));
			label.set_halign (Gtk.Align.START);
			label.margin = 12;
			content_area.pack_start (label, false, false, 0);

			var scrolled = new Gtk.ScrolledWindow (null, null);
			scrolled.set_policy (Gtk.PolicyType.AUTOMATIC, Gtk.PolicyType.AUTOMATIC);
			scrolled.margin_start = 12;
			scrolled.margin_end = 12;
			scrolled.margin_bottom = 12;

			var box_checks = new Gtk.Box (Gtk.Orientation.VERTICAL, 6);
			var check_buttons = new Gee.ArrayList<Gtk.CheckButton> ();

			foreach (var t in themes) {
				var chk = new Gtk.CheckButton.with_label (t.name);
				chk.active = true;
				box_checks.pack_start (chk, false, false, 0);
				check_buttons.add (chk);
			}

			scrolled.add (box_checks);
			content_area.pack_start (scrolled, true, true, 0);

			this.set_keep_above (false);
			active_theme_dialog = select_dialog;
			bool sel_handled = false;
			select_dialog.response.connect ((sel_res) => {
				if (sel_handled)
					return;
				sel_handled = true;
				var chosen = new Gee.ArrayList<ThemePackageInfo> ();
				if (sel_res == Gtk.ResponseType.ACCEPT) {
					for (int i = 0; i < themes.size; i++) {
						if (check_buttons.get (i).active)
							chosen.add (themes.get (i));
					}
				}
				var self = self_ref.get () as PreferencesWindow;
				if (self != null && self.active_theme_dialog == select_dialog)
					self.active_theme_dialog = null;
				select_dialog.destroy ();
				if (self == null || self.is_destroyed) {
					ThemeManager.cleanup_tmp (tmp_dir);
					if (self != null)
						self.theme_op_in_progress = false;
					return;
				}
				self.set_keep_above (true);
				if (chosen.size == 0) {
					ThemeManager.cleanup_tmp (tmp_dir);
					self.theme_op_in_progress = false;
					return;
				}
				self.install_selected_themes_async (chosen, tmp_dir);
			});
			select_dialog.destroy.connect (() => {
				if (sel_handled)
					return;
				sel_handled = true;
				ThemeManager.cleanup_tmp (tmp_dir);
				var self = self_ref.get () as PreferencesWindow;
				if (self != null) {
					if (self.active_theme_dialog == select_dialog)
						self.active_theme_dialog = null;
					self.theme_op_in_progress = false;
					if (!self.is_destroyed)
						self.set_keep_above (true);
				}
			});
			select_dialog.show_all ();
			select_dialog.present ();
		}

		void on_del_theme_clicked ()
		{
			if (theme_op_in_progress || is_destroyed) {
				if (active_theme_dialog != null)
					active_theme_dialog.present ();
				return;
			}
			string? current_theme = cb_theme.get_active_text ();
			if (current_theme == null || !ThemeManager.is_user_theme (current_theme))
				return;

			theme_op_in_progress = true;
			string target_theme = current_theme;
			var confirm = new Gtk.MessageDialog (
				null,
				0,
				Gtk.MessageType.QUESTION,
				Gtk.ButtonsType.YES_NO,
				_("Are you sure you want to delete the theme '%s'?\nThis will remove it from ~/.local/share/wayplank/themes/.").printf (target_theme)
			);
			confirm.set_keep_above (true);
			confirm.set_position (Gtk.WindowPosition.CENTER);

			this.set_keep_above (false);
			active_theme_dialog = confirm;
			var self_ref = GLib.WeakRef (this);
			bool del_handled = false;
			confirm.response.connect ((res) => {
				if (del_handled)
					return;
				del_handled = true;
				var self = self_ref.get () as PreferencesWindow;
				if (self != null && self.active_theme_dialog == confirm)
					self.active_theme_dialog = null;
				confirm.destroy ();
				if (self == null || self.is_destroyed) {
					if (self != null)
						self.theme_op_in_progress = false;
					return;
				}
				self.set_keep_above (true);
				if (res != Gtk.ResponseType.YES) {
					self.theme_op_in_progress = false;
					return;
				}
				new GLib.Thread<void*> ("wayplank-theme-del", () => {
					bool ok = ThemeManager.delete_user_theme (target_theme);
					GLib.Idle.add (() => {
						var s = self_ref.get () as PreferencesWindow;
						if (s != null) {
							s.theme_op_in_progress = false;
							if (!s.is_destroyed && ok) {
								if (Plank.Theme.is_valid_name (target_theme))
									s.prefs.notify_property ("Theme");
								else
									s.prefs.Theme = Plank.Theme.DEFAULT_NAME;
								s.rebuild_theme_list ();
							}
						}
						return GLib.Source.REMOVE;
					});
					return null;
				});
			});
			confirm.destroy.connect (() => {
				if (del_handled)
					return;
				del_handled = true;
				var self = self_ref.get () as PreferencesWindow;
				if (self != null) {
					if (self.active_theme_dialog == confirm)
						self.active_theme_dialog = null;
					self.theme_op_in_progress = false;
					if (!self.is_destroyed)
						self.set_keep_above (true);
				}
			});
			confirm.show_all ();
			confirm.present ();
		}
		
		void hidemode_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			var mode = (HideType) int.parse (active_id);
			if (Hal.Capabilities.supports_hide_mode (mode))
				prefs.HideMode = mode;
			else
				cb_hidemode.active_id = ((int) Hal.Capabilities.fallback_hide_mode).to_string ();
		}
		
		void retain_preferences_focus (Gtk.Widget? preferred_widget = null)
		{
			if (is_destroyed || !get_visible ())
				return;
			if (preferred_widget != null && preferred_widget.get_visible () && preferred_widget.sensitive)
				preferred_widget.grab_focus ();
			uint32 ev_time = Gtk.get_current_event_time ();
			if (ev_time != Gdk.CURRENT_TIME)
				present_with_time (ev_time);
			else
				present ();
		}

		void position_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			var cand_pos = (Gtk.PositionType) int.parse (active_id);
			int curr_scr = PositionManager.screen_index_for_monitor_token (get_display (), prefs.Monitor);
			if (AbstractMain.app_instance != null && AbstractMain.app_instance.is_placement_used (curr_scr, cand_pos, controller)) {
				cb_position.changed.disconnect (position_changed);
				cb_position.active_id = ((int) prefs.Position).to_string ();
				cb_position.changed.connect (position_changed);
				return;
			}
			prefs.Position = cand_pos;
			update_placement_collision_sensitivity ();
			retain_preferences_focus (widget);
		}
		
		void update_alignment_sensitivity ()
		{
			bool fill_active = (prefs.Alignment == Gtk.Align.FILL);
			l_icon_alignment.sensitive = fill_active;
			cb_items_alignment.sensitive = fill_active;

			bool offset_active = (prefs.Alignment == Gtk.Align.CENTER);
			sp_offset.sensitive = offset_active;
			s_offset.sensitive = offset_active;
		}

		void update_hide_sensitivity ()
		{
			bool hide_active = (prefs.HideMode != HideType.NONE);
			l_hide_mode.sensitive = hide_active;
			cb_hidemode.sensitive = hide_active;
			l_pressure1.sensitive = hide_active;
			sp_hide_delay.sensitive = hide_active;
			s_hide_delay.sensitive = hide_active;
			l_pressure2.sensitive = hide_active;
			sp_unhide_delay.sensitive = hide_active;
			s_unhide_delay.sensitive = hide_active;
			l_pressure.sensitive = hide_active;
			sw_pressure_reveal.sensitive = hide_active;
		}

		void update_zoom_sensitivity ()
		{
			bool active = prefs.ZoomEnabled;
			sp_zoom_percent.sensitive = active;
			s_zoom_percent.sensitive = active;
			l_anticipate_zoom.sensitive = active;
			sw_anticipate_zoom.sensitive = active;
		}

		void alignment_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			prefs.Alignment = (Gtk.Align) int.parse (active_id);
			update_alignment_sensitivity ();
		}
		
		void items_alignment_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			prefs.ItemsAlignment = (Gtk.Align) int.parse (active_id);
		}
		
		void hide_toggled (GLib.Object widget, ParamSpec param)
		{
			if (((Gtk.Switch) widget).get_active ()) {
				var active_id = cb_hidemode.get_active_id ();
				var mode = (active_id != null && active_id != "") ? (HideType) int.parse (active_id) : HideType.INTELLIGENT;
				if (mode == HideType.NONE)
					mode = HideType.INTELLIGENT;
				if (Hal.Capabilities.supports_hide_mode (mode))
					prefs.HideMode = mode;
				else
					prefs.HideMode = Hal.Capabilities.fallback_hide_mode;
				cb_hidemode.active_id = ((int) prefs.HideMode).to_string ();
			} else {
				if (prefs.HideMode != HideType.NONE)
					prefs.HideMode = HideType.NONE;
			}
			update_hide_sensitivity ();
		}

		void reserve_space_toggled (GLib.Object widget, ParamSpec param)
		{
			bool active = ((Gtk.Switch) widget).get_active ();
			if (prefs.ReserveSpace != active)
				prefs.ReserveSpace = active;
		}
		
		void primary_display_toggled (GLib.Object widget, ParamSpec param)
		{
			if (updating_monitors)
				return;
			in_monitor_ui_action = true;
			try {
				var is_primary = ((Gtk.Switch) widget).get_active ();
				var display = get_display ();
				var labels = Plank.PositionManager.get_logical_screen_labels (display);

				if (is_primary) {
					if (AbstractMain.app_instance != null && AbstractMain.app_instance.is_placement_used (0, prefs.Position, controller)) {
						updating_monitors = true;
						sw_primary_display.set_active (false);
						sw_primary_display.sensitive = false;
						updating_monitors = false;
						return;
					}
					if (prefs.Monitor != "") {
						previous_monitor = prefs.Monitor;
						if (controller != null)
							controller.last_explicit_monitor = prefs.Monitor;
					}
					prefs.Monitor = "";
					updating_monitors = true;
					cb_display_plug.active_id = "0";
					cb_display_plug.sensitive = false;
					updating_monitors = false;
					update_window_title ();
					update_placement_collision_sensitivity ();
					update_icon_size_feedback ();
				} else {
					cb_display_plug.sensitive = true;
					string target_tok = (previous_monitor != "") ? previous_monitor
						: ((controller != null) ? controller.last_explicit_monitor : "");
					int target_scr = Plank.PositionManager.screen_index_for_monitor_token (display, target_tok);
					if (target_scr <= 0 && labels.length > 1)
						target_scr = 1;
					target_scr = target_scr.clamp (0, int.max (0, labels.length - 1));
					if (AbstractMain.app_instance != null && AbstractMain.app_instance.is_placement_used (target_scr, prefs.Position, controller)) {
						int max_scr = int.max (1, labels.length);
						int free_scr = 0;
						for (int s = 0; s < max_scr; s++) {
							if (!AbstractMain.app_instance.is_placement_used (s, prefs.Position, controller)) {
								free_scr = s;
								break;
							}
						}
						target_scr = free_scr;
					}

					string new_tok = (target_scr == 0) ? "SCREEN:0" : Plank.PositionManager.monitor_token_for_screen_index (target_scr);
					updating_monitors = true;
					cb_display_plug.active_id = target_scr.to_string ();
					prefs.Monitor = new_tok;
					previous_monitor = new_tok;
					if (controller != null)
						controller.last_explicit_monitor = new_tok;
					updating_monitors = false;
					update_window_title ();
					update_placement_collision_sensitivity ();
					update_icon_size_feedback ();
				}
			} finally {
				in_monitor_ui_action = false;
			}
			retain_preferences_focus (sw_primary_display);
		}
		
		void update_workspace_only_control ()
		{
			bool ws_supported = Hal.Capabilities.supports_workspace_filtering;
			sw_workspace_only.sensitive = ws_supported;
			l_workspace_only.sensitive = ws_supported;
			sw_workspace_only.set_active (ws_supported && prefs.CurrentWorkspaceOnly);
			string tip;
			if (ws_supported) {
				tip = _("Show only windows and running indicators from the current workspace");
			} else {
				string reason = Hal.Capabilities.workspace_filtering_unavailable_reason;
				tip = (reason.length > 0)
					? reason
					: _("Workspace filtering is not supported by this compositor");
			}
			sw_workspace_only.tooltip_text = tip;
			l_workspace_only.tooltip_text = tip;
		}

		void workspace_only_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.CurrentWorkspaceOnly = ((Gtk.Switch) widget).get_active ();
		}

		void autostart_toggled (GLib.Object widget, ParamSpec param)
		{
			var enabled = ((Gtk.Switch) widget).get_active ();
			if (!Hal.Runtime.set_autostart_enabled (enabled)) {
				sw_autostart.notify["active"].disconnect (autostart_toggled);
				sw_autostart.set_active (!enabled);
				sw_autostart.notify["active"].connect (autostart_toggled);
			}
		}
		
		void show_unpinned_toggled (GLib.Object widget, ParamSpec param)
		{
			if (prefs.dock_name != "dock1")
				return;
			prefs.PinnedOnly = !((Gtk.Switch) widget).get_active ();
		}
		
		void lock_items_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.LockItems = ((Gtk.Switch) widget).get_active ();
		}
		
		void pressure_reveal_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.PressureReveal = ((Gtk.Switch) widget).get_active ();
		}

		void window_click_behavior_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			prefs.WindowClickBehavior = int.parse (active_id);
		}

		void active_highlight_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id != null && active_id != "") {
				prefs.ActiveHighlight = int.parse (active_id).clamp (0, DockPreferences.MAX_ACTIVE_HIGHLIGHT);
				update_effect_duration_visibility ();
			}
		}

		void launch_animation_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id != null && active_id != "") {
				prefs.LaunchAnimation = int.parse (active_id).clamp (0, DockPreferences.MAX_LAUNCH_ANIMATION);
				update_effect_duration_visibility ();
			}
		}

		void pin_animation_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id != null && active_id != "") {
				prefs.PinAnimation = int.parse (active_id).clamp (0, DockPreferences.MAX_PIN_ANIMATION);
				update_effect_duration_visibility ();
			}
		}

		void unpin_animation_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id != null && active_id != "") {
				prefs.UnpinAnimation = int.parse (active_id).clamp (0, DockPreferences.MAX_UNPIN_ANIMATION);
				update_effect_duration_visibility ();
			}
		}

		void effect_duration_changed (Gtk.Adjustment adj)
		{
			int val = ((int) Math.round (adj.value)).clamp (DockPreferences.MIN_EFFECT_DURATION, DockPreferences.MAX_EFFECT_DURATION);
			if (prefs.EffectDuration != val)
				prefs.EffectDuration = val;
		}

		void update_effect_duration_visibility ()
		{
			bool any_effect_active = (prefs.LaunchAnimation != DockPreferences.MAX_LAUNCH_ANIMATION
				|| prefs.ActiveHighlight != DockPreferences.MAX_ACTIVE_HIGHLIGHT
				|| prefs.PinAnimation != DockPreferences.MAX_PIN_ANIMATION
				|| prefs.UnpinAnimation != DockPreferences.MAX_UNPIN_ANIMATION);
			l_effect_duration.sensitive = any_effect_active;
			box_effect_duration.sensitive = any_effect_active;
			sp_effect_duration.sensitive = any_effect_active;
			s_effect_duration.sensitive = any_effect_active;
		}

		void show_window_cards_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.ShowWindowCards = ((Gtk.Switch) widget).get_active ();
		}

		void restore_minimized_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.RestoreMinimizedWindows = ((Gtk.Switch) widget).get_active ();
		}

		void show_running_indicators_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.ShowRunningIndicators = ((Gtk.Switch) widget).get_active ();
		}

		void show_attention_indicators_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.ShowAttentionIndicators = ((Gtk.Switch) widget).get_active ();
		}
		
		void zoom_enabled_toggled (GLib.Object widget, ParamSpec param)
		{
			bool active = ((Gtk.Switch) widget).get_active ();
			if (prefs.ZoomEnabled != active)
				prefs.ZoomEnabled = active;
			update_zoom_sensitivity ();
		}

		void anticipate_zoom_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.AnticipateZoom = ((Gtk.Switch) widget).get_active ();
			if (controller != null && controller.window != null) {
				controller.window.set_input_mask ();
			}
		}

		void tooltips_enabled_toggled (GLib.Object widget, ParamSpec param)
		{
			bool active = ((Gtk.Switch) widget).get_active ();
			if (prefs.TooltipsEnabled != active)
				prefs.TooltipsEnabled = active;
			// Dismiss any tooltip currently on screen as soon as the option is turned off
			if (!active && controller != null && controller.hover != null)
				controller.hover.hide ();
		}

		void categorize_items_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.CategorizeItems = ((Gtk.Switch) widget).get_active ();
			update_accordion_visibility ();
		}

		void docklets_on_right_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.DockletsOnRight = ((Gtk.Switch) widget).get_active ();
		}

		void update_tray_mode_widgets ()
		{
			int mode = prefs.TrayMode.clamp (DockPreferences.TRAY_MODE_OFF, DockPreferences.TRAY_MODE_POPUP);
			cb_tray_mode.active_id = mode.to_string ();
			cb_tray_mode.sensitive = Hal.Capabilities.supports_system_tray;
			bool show_scale = Hal.Capabilities.supports_system_tray && (mode == DockPreferences.TRAY_MODE_INLINE);
			box_tray_scale.visible = show_scale;
			box_tray_scale.sensitive = show_scale;
		}

		void tray_mode_changed ()
		{
			if (cb_tray_mode.active_id == null)
				return;
			int mode = int.parse (cb_tray_mode.active_id).clamp (DockPreferences.TRAY_MODE_OFF, DockPreferences.TRAY_MODE_POPUP);
			if (prefs.TrayMode != mode)
				prefs.TrayMode = mode;
			update_tray_mode_widgets ();
		}

		void tray_scale_changed (Gtk.Adjustment adj)
		{
			prefs.TrayIconScale = (int) Math.round (adj.value);
		}

		void anchor_always_left_toggled (GLib.Object widget, ParamSpec param)
		{
			bool active = ((Gtk.Switch) widget).get_active ();
			if (prefs.AnchorAlwaysLeft != active)
				prefs.AnchorAlwaysLeft = active;
		}

		void accordion_click_to_expand_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.AccordionClickToExpand = ((Gtk.Switch) widget).get_active ();
			update_accordion_visibility ();
		}

		void update_system_menu_access_options ()
		{
			cb_system_menu_access.changed.disconnect (system_menu_access_changed);

			cb_system_menu_access.remove_all ();
			cb_system_menu_access.append ("1", _("Docklets Only"));
			cb_system_menu_access.append ("2", _("Docklets Only (with fallback)"));
			cb_system_menu_access.append ("3", _("All Icons (integrated)"));
			cb_system_menu_access.append ("4", _("Dedicated Icon (on dock)"));

			cb_system_menu_access.active_id = prefs.SystemMenuAccess.clamp (1, 4).to_string ();
			cb_system_menu_access.changed.connect (system_menu_access_changed);
		}

		void update_accordion_visibility ()
		{
			bool cat_active = prefs.CategorizeItems;
			bool acc_active = cat_active && (prefs.DockletAccordionMode != DockPreferences.PINNED_ACCORDION_OFF);
			bool pin_active = prefs.PinnedAccordionMode != DockPreferences.PINNED_ACCORDION_OFF;
			// Click to Expand and Collapse Delay are shared by both accordions
			bool any_acc_active = acc_active || pin_active;

			btn_reorder_free_items.sensitive = !cat_active;

			// Smart Accordion (Pinned / All) works in both Categorized and Free mode
			bool multi_dock_ui = is_multi_dock_ui_active ();
			apply_scope_dot (l_pinned_accordion, multi_dock_ui, cat_active ? _("Accordion (Pinned):") : _("Accordion (All):"));
			l_pinned_accordion.sensitive = true;
			cb_pinned_accordion.sensitive = true;
			sp_pinned_count.sensitive = true;
			sp_pinned_count.visible = (prefs.PinnedAccordionMode == DockPreferences.PINNED_ACCORDION_TOP_N);

			// Smart Accordion (Docklets) is Categorized-only (entire row greyed out in Free mode)
			apply_scope_dot (l_accordion_docklets, multi_dock_ui, cat_active ? _("Accordion (Docklets):") : _("Accordion (N/A):"));
			l_accordion_docklets.sensitive = cat_active;
			cb_docklet_accordion.sensitive = cat_active;
			sp_docklet_count.sensitive = cat_active;
			sp_docklet_count.visible = (prefs.DockletAccordionMode == DockPreferences.PINNED_ACCORDION_TOP_N);

			bool delay_active = any_acc_active && !prefs.AccordionClickToExpand;
			l_accordion_delay.sensitive = delay_active;
			box_accordion_delay.sensitive = delay_active;
			sp_accordion_delay.sensitive = delay_active;
			s_accordion_delay.sensitive = delay_active;

			l_accordion_click_to_expand.sensitive = any_acc_active;
			sw_accordion_click_to_expand.sensitive = any_acc_active;
			l_docklets_on_right.sensitive = cat_active;
			sw_docklets_on_right.sensitive = cat_active;
		}

		void pinned_accordion_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			prefs.PinnedAccordionMode = int.parse (active_id).clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N);
			update_accordion_visibility ();
		}

		void pinned_count_changed (Gtk.Adjustment adj)
		{
			int val = ((int) Math.round (adj.value)).clamp (DockPreferences.MIN_PINNED_ACCORDION_COUNT, DockPreferences.MAX_PINNED_ACCORDION_COUNT);
			if (prefs.PinnedAccordionCount != val)
				prefs.PinnedAccordionCount = val;
		}

		void docklet_accordion_changed (Gtk.ComboBox widget)
		{
			var active_id = widget.get_active_id ();
			if (active_id == null || active_id == "")
				return;
			prefs.DockletAccordionMode = int.parse (active_id).clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N);
			update_accordion_visibility ();
		}

		void docklet_count_changed (Gtk.Adjustment adj)
		{
			int val = ((int) Math.round (adj.value)).clamp (DockPreferences.MIN_DOCKLET_ACCORDION_COUNT, DockPreferences.MAX_DOCKLET_ACCORDION_COUNT);
			if (prefs.DockletAccordionCount != val)
				prefs.DockletAccordionCount = val;
		}

		void accordion_delay_changed (Gtk.Adjustment adj)
		{
			prefs.AccordionDelay = (uint) Math.round (adj.value * 1000.0);
		}

		void reorder_free_items_clicked ()
		{
			if (controller != null && controller.default_provider != null) {
				unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
				if (default_provider != null) {
					default_provider.reorder_free_items_by_category ();
				}
			}
		}
		
		void iconsize_changed (Gtk.Adjustment adj)
		{
			int even_val = (((int) Math.round (adj.value / 2.0)) * 2).clamp (DockPreferences.MIN_ICON_SIZE, DockPreferences.MAX_ICON_SIZE);
			if ((int) adj.value != even_val)
				adj.value = even_val;
			if (prefs.IconSize != even_val)
				prefs.IconSize = even_val;
			update_icon_size_feedback ();
		}

		void scroll_overflow_toggled (GLib.Object widget, ParamSpec param)
		{
			prefs.ScrollOverflow = ((Gtk.Switch) widget).get_active ();
			update_icon_size_feedback ();
		}

		void system_menu_access_changed ()
		{
			var active_id = cb_system_menu_access.active_id;
			if (active_id != null && active_id != "") {
				int val = int.parse (active_id);
				if (val >= 1 && val <= 4 && prefs.SystemMenuAccess != val) {
					prefs.SystemMenuAccess = val;
				}
			}
		}

		Gtk.CssProvider? slider_css = null;
		int last_fit_size = -1;
		int last_scroll_mode = -1;
		int last_val_rendered = -1;

		void update_icon_size_feedback ()
		{
			if (s_iconsize == null || adj_iconsize == null || controller == null || controller.position_manager == null)
				return;

			int fit_size = controller.position_manager.get_max_screen_fit_icon_size ();
			int current_val = (int) adj_iconsize.value;
			bool scroll_mode = prefs.ScrollOverflow;
			int current_scroll_mode_int = scroll_mode ? 1 : 0;
			bool exceeded = (current_val > fit_size);

			bool structure_changed = (fit_size != last_fit_size || current_scroll_mode_int != last_scroll_mode
				|| (exceeded && current_val != last_val_rendered)
				|| (!exceeded && last_val_rendered > fit_size));

			if (structure_changed) {
				last_fit_size = fit_size;
				last_scroll_mode = current_scroll_mode_int;
				last_val_rendered = current_val;

				s_iconsize.clear_marks ();

				if (scroll_mode) {
					s_iconsize.get_style_context ().remove_class ("slider-has-limit");
					if (slider_css != null) {
						s_iconsize.get_style_context ().remove_provider (slider_css);
					}
				} else {
					s_iconsize.get_style_context ().add_class ("slider-has-limit");

					if (fit_size < DockPreferences.MAX_ICON_SIZE) {
						s_iconsize.add_mark (fit_size, Gtk.PositionType.BOTTOM, 
							"<small><span color='#e06c75'><b>%dpx</b></span></small>".printf (fit_size));
					}

					double min_sz = DockPreferences.MIN_ICON_SIZE;
					double max_sz = DockPreferences.MAX_ICON_SIZE;
					double pct = ((fit_size - min_sz) / (max_sz - min_sz)) * 100.0;
					pct = pct.clamp (0.0, 100.0);

					double hl_pct = 100.0;
					if (exceeded && current_val > min_sz) {
						hl_pct = ((fit_size - min_sz) / (double) (current_val - min_sz)) * 100.0;
						hl_pct = hl_pct.clamp (0.0, 100.0);
					}

					if (slider_css == null) {
						slider_css = new Gtk.CssProvider ();
					} else {
						s_iconsize.get_style_context ().remove_provider (slider_css);
					}

					try {
						char pct_buf[double.DTOSTR_BUF_SIZE];
						char hl_buf[double.DTOSTR_BUF_SIZE];
						string pct_str = pct.format (pct_buf, "%.1f");
						string hl_str = hl_pct.format (hl_buf, "%.1f");
						string css = "trough {\n" +
						             "    background-image: linear-gradient(to right, rgba(120, 120, 120, 0.25) 0%, rgba(120, 120, 120, 0.25) %s%%, rgba(224, 27, 36, 0.50) %s%%, rgba(224, 27, 36, 0.85) 100%%);\n".printf (pct_str, pct_str) +
						             "}\n" +
						             "scale.slider-exceeded highlight {\n" +
						             "    background-color: transparent;\n" +
						             "    background-image: linear-gradient(to right, #3584e4 0%, #3584e4 %s%%, #e01b24 %s%%, #e01b24 100%%);\n".printf (hl_str, hl_str) +
						             "}\n" +
						             "scale.slider-exceeded.marks-after slider {\n" +
						             "    background-color: transparent;\n" +
						             "    background-image: url('resource:///net/launchpad/plank/ui/slider-marks-below-red.svg');\n" +
						             "    background-repeat: no-repeat;\n" +
						             "    background-position: center bottom;\n" +
						             "    box-shadow: none;\n" +
						             "    border: none;\n" +
						             "}\n" +
						             "scale.slider-exceeded:not(.marks-after) slider {\n" +
						             "    background-color: #e01b24;\n" +
						             "    background-image: none;\n" +
						             "    border-radius: 50%;\n" +
						             "    border: 2px solid #b71c1c;\n" +
						             "}\n";
						slider_css.load_from_data (css);
						s_iconsize.get_style_context ().add_provider (slider_css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);
					} catch (GLib.Error e) {
						warning ("Unable to apply slider CSS: %s", e.message);
					}
				}
			}

			if (scroll_mode) {
				s_iconsize.get_style_context ().remove_class ("slider-exceeded");
				if (l_iconsize_hint != null) {
					l_iconsize_hint.set_markup ("<small><span alpha='75%%'>%s</span></small>".printf (
						_("Scroll on Overflow active: %dpx preserved").printf (current_val)));
				}

				string tt = _("Target icon size: %dpx.\n'Scroll on Overflow' is enabled in Behaviour: icons will never shrink, and the dock smoothly scrolls with mouse wheel when items exceed screen space.").printf (current_val);
				s_iconsize.tooltip_text = tt;
				sp_iconsize.tooltip_text = tt;
				return;
			}

			if (exceeded) {
				s_iconsize.get_style_context ().add_class ("slider-exceeded");
				if (l_iconsize_hint != null) {
					l_iconsize_hint.set_markup (
						"<small><span foreground='#e01b24'><b>%s</b></span></small>".printf (
							_("⚠️ Limited to %dpx by screen space (auto-shrunk)").printf (fit_size)));
				}
				string tt = _("⚠️ Icon size set to %dpx, but clamped to %dpx by screen space.\nIcons will auto-shrink to fit on screen.\nTo unlock larger sizes without shrinking, enable 'Scroll on Overflow' in Behaviour.").printf (current_val, fit_size);
				s_iconsize.tooltip_text = tt;
				sp_iconsize.tooltip_text = tt;
			} else {
				s_iconsize.get_style_context ().remove_class ("slider-exceeded");
				if (l_iconsize_hint != null) {
					l_iconsize_hint.set_markup (
						"<small><span alpha='75%%'>%s</span></small>".printf (
							_("Fits on screen without shrinking (limit: %dpx)").printf (fit_size)));
				}
				string tt = _("Target icon size: %dpx.\nFits comfortably on screen (screen capacity limit: %dpx before auto-shrinking activates).").printf (current_val, fit_size);
				s_iconsize.tooltip_text = tt;
				sp_iconsize.tooltip_text = tt;
			}
		}
		
		void offset_changed (Gtk.Adjustment adj)
		{
			prefs.Offset = (int) adj.value;
		}
		
		void hide_delay_changed (Gtk.Adjustment adj)
		{
			prefs.HideDelay = (uint) Math.round (double.max (0.0, adj.value));
		}
		
		void unhide_delay_changed (Gtk.Adjustment adj)
		{
			prefs.UnhideDelay = (uint) Math.round (double.max (0.0, adj.value));
		}
		
		void zoom_percent_changed (Gtk.Adjustment adj)
		{
			prefs.ZoomPercent = (uint) Math.round (double.max (100.0, adj.value));
		}
		
		void monitor_changed (Gtk.ComboBox widget)
		{
			if (updating_monitors)
				return;
			var active_id = widget.get_active_id ();
			if (active_id != null && active_id != "") {
				int scr_idx = int.parse (active_id).clamp (0, DockPreferences.MAX_DOCK_SLOTS - 1);
				if (AbstractMain.app_instance != null && AbstractMain.app_instance.is_placement_used (scr_idx, prefs.Position, controller)) {
					int curr_scr = Plank.PositionManager.screen_index_for_monitor_token (get_display (), prefs.Monitor);
					updating_monitors = true;
					cb_display_plug.active_id = curr_scr.to_string ();
					updating_monitors = false;
					return;
				}
				string new_tok = (scr_idx == 0) ? "SCREEN:0" : Plank.PositionManager.monitor_token_for_screen_index (scr_idx);
				in_monitor_ui_action = true;
				try {
					previous_monitor = new_tok;
					if (controller != null)
						controller.last_explicit_monitor = new_tok;
					prefs.Monitor = new_tok;
					updating_monitors = true;
					sw_primary_display.set_active (false);
					cb_display_plug.sensitive = true;
					updating_monitors = false;
					update_window_title ();
					update_placement_collision_sensitivity ();
					update_icon_size_feedback ();
				} finally {
					in_monitor_ui_action = false;
				}
				retain_preferences_focus (cb_display_plug);
			}
		}
		
		void on_position_manager_icon_size_changed (GLib.Object sender, ParamSpec prop)
		{
			update_icon_size_feedback ();
		}

		void connect_signals ()
		{
			if (signals_connected)
				return;
			signals_connected = true;

			bound_controller = controller;
			bound_prefs = prefs;
			bound_screen = get_screen ();

			if (bound_prefs != null)
				bound_prefs.notify.connect (prefs_changed);
			
			cb_theme.changed.connect (theme_changed);
			btn_add_theme.clicked.connect (on_add_theme_clicked);
			btn_del_theme.clicked.connect (on_del_theme_clicked);
			btn_toggle_dark_light.clicked.connect (on_toggle_dark_light_clicked);
			if (sys_theme_changed_id == 0UL)
				sys_theme_changed_id = SystemTheme.get_default ().theme_changed.connect (on_system_theme_changed);
			cb_hidemode.changed.connect (hidemode_changed);
			cb_position.changed.connect (position_changed);
			adj_hide_delay.value_changed.connect (hide_delay_changed);
			adj_unhide_delay.value_changed.connect (unhide_delay_changed);
			cb_display_plug.changed.connect (monitor_changed);
			adj_iconsize.value_changed.connect (iconsize_changed);
			adj_offset.value_changed.connect (offset_changed);
			adj_zoom_percent.value_changed.connect (zoom_percent_changed);
			adj_accordion_delay.value_changed.connect (accordion_delay_changed);
			cb_pinned_accordion.changed.connect (pinned_accordion_changed);
			adj_pinned_count.value_changed.connect (pinned_count_changed);
			cb_docklet_accordion.changed.connect (docklet_accordion_changed);
			adj_docklet_count.value_changed.connect (docklet_count_changed);
			cb_window_click_behavior.changed.connect (window_click_behavior_changed);
			cb_active_highlight.changed.connect (active_highlight_changed);
			cb_launch_animation.changed.connect (launch_animation_changed);
			cb_pin_animation.changed.connect (pin_animation_changed);
			cb_unpin_animation.changed.connect (unpin_animation_changed);
			adj_effect_duration.value_changed.connect (effect_duration_changed);
			cb_system_menu_access.changed.connect (system_menu_access_changed);
			sw_hide.notify["active"].connect (hide_toggled);
			sw_primary_display.notify["active"].connect (primary_display_toggled);
			sw_workspace_only.notify["active"].connect (workspace_only_toggled);
			sw_autostart.notify["active"].connect (autostart_toggled);
			sw_show_unpinned.notify["active"].connect (show_unpinned_toggled);
			sw_scroll_overflow.notify["active"].connect (scroll_overflow_toggled);
			sw_lock_items.notify["active"].connect (lock_items_toggled);
			sw_pressure_reveal.notify["active"].connect (pressure_reveal_toggled);
			sw_reserve_space.notify["active"].connect (reserve_space_toggled);
			sw_anticipate_zoom.notify["active"].connect (anticipate_zoom_toggled);
			sw_tooltips_enabled.notify["active"].connect (tooltips_enabled_toggled);
			sw_zoom_enabled.notify["active"].connect (zoom_enabled_toggled);
			sw_categorize_items.notify["active"].connect (categorize_items_toggled);
			btn_reorder_free_items.clicked.connect (reorder_free_items_clicked);
			sw_docklets_on_right.notify["active"].connect (docklets_on_right_toggled);
			cb_tray_mode.changed.connect (tray_mode_changed);
			adj_tray_scale.value_changed.connect (tray_scale_changed);
			sw_anchor_always_left.notify["active"].connect (anchor_always_left_toggled);
			sw_accordion_click_to_expand.notify["active"].connect (accordion_click_to_expand_toggled);
			sw_show_window_cards.notify["active"].connect (show_window_cards_toggled);
			sw_restore_minimized.notify["active"].connect (restore_minimized_toggled);
			sw_show_running_indicators.notify["active"].connect (show_running_indicators_toggled);
			sw_show_attention_indicators.notify["active"].connect (show_attention_indicators_toggled);
			sw_show_trash.notify["active"].connect (docklet_trash_toggled);
			sw_docklet_clock.notify["active"].connect (docklet_clock_toggled);
			sw_docklet_digital_clock.notify["active"].connect (docklet_digital_clock_toggled);
			sw_docklet_battery.notify["active"].connect (docklet_battery_toggled);
			sw_docklet_cpu.notify["active"].connect (docklet_cpu_toggled);
			sw_docklet_desktop.notify["active"].connect (docklet_desktop_toggled);
			sw_docklet_mpris.notify["active"].connect (docklet_mpris_toggled);
			sw_docklet_volume.notify["active"].connect (docklet_volume_toggled);
			sw_docklet_screenshot.notify["active"].connect (docklet_screenshot_toggled);
			sw_docklet_session.notify["active"].connect (docklet_session_toggled);
			sw_docklet_brightness.notify["active"].connect (docklet_brightness_toggled);
			sw_docklet_ejector.notify["active"].connect (docklet_ejector_toggled);
			sw_docklet_weather.notify["active"].connect (docklet_weather_toggled);
			sw_docklet_network.notify["active"].connect (docklet_network_toggled);
			sw_docklet_dnd.notify["active"].connect (docklet_dnd_toggled);
			sw_docklet_applications.notify["active"].connect (docklet_applications_toggled);
			sw_docklet_worldclock.notify["active"].connect (docklet_worldclock_toggled);
			if (bound_controller != null && bound_controller.default_provider != null)
				bound_controller.default_provider.elements_changed.connect (default_provider_elements_changed);
			cb_alignment.changed.connect (alignment_changed);
			cb_items_alignment.changed.connect (items_alignment_changed);
			if (bound_screen != null)
				bound_screen.monitors_changed.connect (rebuild_monitor_list);
			Hal.Shell.primary_monitor_changed.connect (rebuild_monitor_list);
			dock_preferences.notify["visible-child"].connect (on_stack_page_changed);
			dock_preferences.notify["transition-running"].connect (on_stack_page_changed);
			if (bound_controller != null && bound_controller.position_manager != null) {
				bound_controller.position_manager.notify["icon-size"].connect (on_position_manager_icon_size_changed);
				bound_controller.position_manager.notify["max-icon-size"].connect (on_position_manager_icon_size_changed);
			}
		}
		
		void disconnect_signals ()
		{
			if (!signals_connected)
				return;
			signals_connected = false;

			if (bound_prefs != null)
				bound_prefs.notify.disconnect (prefs_changed);
			
			cb_theme.changed.disconnect (theme_changed);
			btn_add_theme.clicked.disconnect (on_add_theme_clicked);
			btn_del_theme.clicked.disconnect (on_del_theme_clicked);
			btn_toggle_dark_light.clicked.disconnect (on_toggle_dark_light_clicked);
			if (sys_theme_changed_id != 0UL) {
				SignalHandler.disconnect (SystemTheme.get_default (), sys_theme_changed_id);
				sys_theme_changed_id = 0UL;
			}
			cb_hidemode.changed.disconnect (hidemode_changed);
			cb_position.changed.disconnect (position_changed);
			adj_hide_delay.value_changed.disconnect (hide_delay_changed);
			adj_unhide_delay.value_changed.disconnect (unhide_delay_changed);
			cb_display_plug.changed.disconnect (monitor_changed);
			adj_iconsize.value_changed.disconnect (iconsize_changed);
			adj_offset.value_changed.disconnect (offset_changed);
			adj_zoom_percent.value_changed.disconnect (zoom_percent_changed);
			adj_accordion_delay.value_changed.disconnect (accordion_delay_changed);
			cb_pinned_accordion.changed.disconnect (pinned_accordion_changed);
			adj_pinned_count.value_changed.disconnect (pinned_count_changed);
			cb_docklet_accordion.changed.disconnect (docklet_accordion_changed);
			adj_docklet_count.value_changed.disconnect (docklet_count_changed);
			cb_window_click_behavior.changed.disconnect (window_click_behavior_changed);
			cb_active_highlight.changed.disconnect (active_highlight_changed);
			cb_launch_animation.changed.disconnect (launch_animation_changed);
			cb_pin_animation.changed.disconnect (pin_animation_changed);
			cb_unpin_animation.changed.disconnect (unpin_animation_changed);
			adj_effect_duration.value_changed.disconnect (effect_duration_changed);
			cb_system_menu_access.changed.disconnect (system_menu_access_changed);
			sw_hide.notify["active"].disconnect (hide_toggled);
			sw_primary_display.notify["active"].disconnect (primary_display_toggled);
			sw_workspace_only.notify["active"].disconnect (workspace_only_toggled);
			sw_autostart.notify["active"].disconnect (autostart_toggled);
			sw_show_unpinned.notify["active"].disconnect (show_unpinned_toggled);
			sw_scroll_overflow.notify["active"].disconnect (scroll_overflow_toggled);
			sw_lock_items.notify["active"].disconnect (lock_items_toggled);
			sw_pressure_reveal.notify["active"].disconnect (pressure_reveal_toggled);
			sw_reserve_space.notify["active"].disconnect (reserve_space_toggled);
			sw_anticipate_zoom.notify["active"].disconnect (anticipate_zoom_toggled);
			sw_tooltips_enabled.notify["active"].disconnect (tooltips_enabled_toggled);
			sw_zoom_enabled.notify["active"].disconnect (zoom_enabled_toggled);
			sw_categorize_items.notify["active"].disconnect (categorize_items_toggled);
			btn_reorder_free_items.clicked.disconnect (reorder_free_items_clicked);
			sw_docklets_on_right.notify["active"].disconnect (docklets_on_right_toggled);
			cb_tray_mode.changed.disconnect (tray_mode_changed);
			adj_tray_scale.value_changed.disconnect (tray_scale_changed);
			sw_anchor_always_left.notify["active"].disconnect (anchor_always_left_toggled);
			sw_accordion_click_to_expand.notify["active"].disconnect (accordion_click_to_expand_toggled);
			sw_show_window_cards.notify["active"].disconnect (show_window_cards_toggled);
			sw_restore_minimized.notify["active"].disconnect (restore_minimized_toggled);
			sw_show_running_indicators.notify["active"].disconnect (show_running_indicators_toggled);
			sw_show_attention_indicators.notify["active"].disconnect (show_attention_indicators_toggled);
			sw_show_trash.notify["active"].disconnect (docklet_trash_toggled);
			sw_docklet_clock.notify["active"].disconnect (docklet_clock_toggled);
			sw_docklet_digital_clock.notify["active"].disconnect (docklet_digital_clock_toggled);
			sw_docklet_battery.notify["active"].disconnect (docklet_battery_toggled);
			sw_docklet_cpu.notify["active"].disconnect (docklet_cpu_toggled);
			sw_docklet_desktop.notify["active"].disconnect (docklet_desktop_toggled);
			sw_docklet_mpris.notify["active"].disconnect (docklet_mpris_toggled);
			sw_docklet_volume.notify["active"].disconnect (docklet_volume_toggled);
			sw_docklet_screenshot.notify["active"].disconnect (docklet_screenshot_toggled);
			sw_docklet_session.notify["active"].disconnect (docklet_session_toggled);
			sw_docklet_brightness.notify["active"].disconnect (docklet_brightness_toggled);
			sw_docklet_ejector.notify["active"].disconnect (docklet_ejector_toggled);
			sw_docklet_weather.notify["active"].disconnect (docklet_weather_toggled);
			sw_docklet_network.notify["active"].disconnect (docklet_network_toggled);
			sw_docklet_dnd.notify["active"].disconnect (docklet_dnd_toggled);
			sw_docklet_applications.notify["active"].disconnect (docklet_applications_toggled);
			sw_docklet_worldclock.notify["active"].disconnect (docklet_worldclock_toggled);
			if (bound_controller != null && bound_controller.default_provider != null)
				bound_controller.default_provider.elements_changed.disconnect (default_provider_elements_changed);
			cb_alignment.changed.disconnect (alignment_changed);
			cb_items_alignment.changed.disconnect (items_alignment_changed);
			if (bound_screen != null)
				bound_screen.monitors_changed.disconnect (rebuild_monitor_list);
			Hal.Shell.primary_monitor_changed.disconnect (rebuild_monitor_list);
			dock_preferences.notify["visible-child"].disconnect (on_stack_page_changed);
			dock_preferences.notify["transition-running"].disconnect (on_stack_page_changed);
			if (bound_controller != null && bound_controller.position_manager != null) {
				bound_controller.position_manager.notify["icon-size"].disconnect (on_position_manager_icon_size_changed);
				bound_controller.position_manager.notify["max-icon-size"].disconnect (on_position_manager_icon_size_changed);
			}

			bound_controller = null;
			bound_prefs = null;
			bound_screen = null;
		}
		
		void rebuild_monitor_list ()
		{
			bool plug_had_focus = (get_focus () != null && (get_focus () == cb_display_plug || get_focus ().is_ancestor (cb_display_plug)));
			updating_monitors = true;
			cb_display_plug.remove_all ();
			
			var display = get_display ();
			var labels = Plank.PositionManager.get_logical_screen_labels (display);
			int cfg_scr = Plank.PositionManager.screen_index_for_monitor_token (display, prefs.Monitor);
			int count = int.max (labels.length, cfg_scr + 1);
			count = int.min (count, DockPreferences.MAX_DOCK_SLOTS);

			for (int s = 0; s < count; s++) {
				string lbl = (s < labels.length)
					? labels[s]
					: _("Screen %d (Disconnected)").printf (s + 1);
				cb_display_plug.append (s.to_string (), lbl);
			}
			
			bool primary_supported = Hal.Capabilities.supports_primary_display;
			string primary_tt = primary_supported
				? _("Automatically display the dock on the primary monitor; disable to choose a logical multi-seat screen index")
				: _("Not supported by this compositor");
			sw_primary_display.tooltip_text = primary_tt;
			l_primary_display.tooltip_text = primary_tt;
			if (!primary_supported) {
				sw_primary_display.set_active (false);
				sw_primary_display.sensitive = false;
				cb_display_plug.sensitive = true;
				cb_display_plug.active_id = cfg_scr.to_string ();
			} else if (prefs.Monitor == "" || prefs.Monitor == "primary") {
				cb_display_plug.active_id = "0";
				sw_primary_display.set_active (true);
				sw_primary_display.sensitive = true;
				cb_display_plug.sensitive = false;
			} else {
				cb_display_plug.active_id = cfg_scr.to_string ();
				sw_primary_display.set_active (false);
				sw_primary_display.sensitive = true;
				cb_display_plug.sensitive = true;
			}
			if (plug_had_focus) {
				if (cb_display_plug.sensitive)
					cb_display_plug.grab_focus ();
				else if (sw_primary_display.sensitive)
					sw_primary_display.grab_focus ();
			}
			
			updating_monitors = false;
			update_window_title ();
			update_placement_collision_sensitivity ();
			update_icon_size_feedback ();
		}

		void init_dock_tab ()
		{
			if (prefs.Monitor != "") {
				previous_monitor = prefs.Monitor;
				if (controller != null)
					controller.last_explicit_monitor = prefs.Monitor;
			} else if (controller != null && controller.last_explicit_monitor != "") {
				previous_monitor = controller.last_explicit_monitor;
			}

			var pos = 0;
			cb_theme.remove_all ();
			foreach (unowned string theme in Plank.Theme.get_theme_list ()) {
				cb_theme.append ("%i".printf (pos), theme);
				if (theme == prefs.Theme)
					cb_theme.set_active (pos);
				pos++;
			}
			cb_theme.tooltip_text = prefs.Theme;
			update_theme_buttons ();

			var effective_mode = (prefs.HideMode != HideType.NONE && !Hal.Capabilities.supports_hide_mode (prefs.HideMode))
				? Hal.Capabilities.fallback_hide_mode
				: prefs.HideMode;
			cb_hidemode.active_id = ((int) effective_mode).to_string ();
			cb_position.active_id = ((int) prefs.Position).to_string ();
			adj_hide_delay.value = prefs.HideDelay;
			adj_unhide_delay.value = prefs.UnhideDelay;

			rebuild_monitor_list ();
			
			adj_iconsize.value = prefs.IconSize;
			adj_offset.value = prefs.Offset;
			adj_zoom_percent.value = prefs.ZoomPercent;
			sw_hide.set_active (prefs.HideMode != HideType.NONE);
			bool primary_supported = Hal.Capabilities.supports_primary_display;
			sw_primary_display.set_active (primary_supported && prefs.Monitor == "");
			update_placement_collision_sensitivity ();
			update_workspace_only_control ();
			sw_autostart.set_active (Hal.Runtime.is_autostart_enabled ());
			bool can_show_unpinned = (prefs.dock_name == "dock1");
			l_show_unpinned.sensitive = can_show_unpinned;
			sw_show_unpinned.sensitive = can_show_unpinned;
			sw_show_unpinned.set_active (can_show_unpinned && !prefs.PinnedOnly);
			sw_scroll_overflow.set_active (prefs.ScrollOverflow);
			update_system_menu_access_options ();
			sw_lock_items.set_active (prefs.LockItems);
			sw_pressure_reveal.set_active (prefs.PressureReveal);
			sw_pressure_reveal.tooltip_text = _("Requires touching the physical screen edge (1px) to reveal the dock, preventing accidental triggers; when disabled, reveals 10px before the edge for fluid unhiding");
			sw_reserve_space.set_active (prefs.ReserveSpace);
			sw_reserve_space.sensitive = true;
			l_reserve_space.sensitive = true;
			sw_reserve_space.tooltip_text = _("Reserve screen space matching the dock thickness (Panel Mode) so maximized windows tile without overlapping the dock; enabling this automatically turns off Hide Dock and Icon Zoom, and enabling either automatically turns off Reserve Screen Space");
			l_reserve_space.tooltip_text = sw_reserve_space.tooltip_text;
			sw_anticipate_zoom.set_active (prefs.AnticipateZoom);
			sw_anticipate_zoom.tooltip_text = _("Begins icon magnification as the cursor approaches the dock for a fluid, magnetic feel; disable to strictly pass mouse clicks through to windows positioned immediately behind or above the dock");
			sw_zoom_enabled.set_active (prefs.ZoomEnabled);
			sw_tooltips_enabled.set_active (prefs.TooltipsEnabled);
			sw_categorize_items.set_active (prefs.CategorizeItems);
			sw_docklets_on_right.set_active (prefs.DockletsOnRight);
			update_tray_mode_widgets ();
			adj_tray_scale.value = prefs.TrayIconScale;
			sw_anchor_always_left.set_active (prefs.AnchorAlwaysLeft);
			sw_accordion_click_to_expand.set_active (prefs.AccordionClickToExpand);
			adj_accordion_delay.value = (prefs.AccordionDelay >= DockPreferences.MIN_ACCORDION_DELAY ? prefs.AccordionDelay : DockPreferences.DEFAULT_ACCORDION_DELAY) / 1000.0;
			cb_pinned_accordion.active_id = prefs.PinnedAccordionMode.clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N).to_string ();
			adj_pinned_count.value = prefs.PinnedAccordionCount.clamp (DockPreferences.MIN_PINNED_ACCORDION_COUNT, DockPreferences.MAX_PINNED_ACCORDION_COUNT);
			cb_docklet_accordion.active_id = prefs.DockletAccordionMode.clamp (DockPreferences.PINNED_ACCORDION_OFF, DockPreferences.PINNED_ACCORDION_TOP_N).to_string ();
			adj_docklet_count.value = prefs.DockletAccordionCount.clamp (DockPreferences.MIN_DOCKLET_ACCORDION_COUNT, DockPreferences.MAX_DOCKLET_ACCORDION_COUNT);
			update_accordion_visibility ();
			cb_alignment.active_id = ((int) prefs.Alignment).to_string ();
			cb_items_alignment.active_id = ((int) prefs.ItemsAlignment).to_string ();
			update_alignment_sensitivity ();
			update_hide_sensitivity ();
			update_zoom_sensitivity ();
			cb_active_highlight.active_id = prefs.ActiveHighlight.clamp (0, DockPreferences.MAX_ACTIVE_HIGHLIGHT).to_string ();
			cb_launch_animation.active_id = prefs.LaunchAnimation.clamp (0, DockPreferences.MAX_LAUNCH_ANIMATION).to_string ();
			cb_pin_animation.active_id = prefs.PinAnimation.clamp (0, DockPreferences.MAX_PIN_ANIMATION).to_string ();
			cb_unpin_animation.active_id = prefs.UnpinAnimation.clamp (0, DockPreferences.MAX_UNPIN_ANIMATION).to_string ();
			adj_effect_duration.value = prefs.EffectDuration.clamp (DockPreferences.MIN_EFFECT_DURATION, DockPreferences.MAX_EFFECT_DURATION);
			update_effect_duration_visibility ();
			update_icon_size_feedback ();
			clear_spinbutton_focus ();
		}

		void init_window_tab ()
		{
			cb_window_click_behavior.active_id = prefs.WindowClickBehavior.to_string ();
			sw_show_window_cards.set_active (prefs.ShowWindowCards);
			sw_restore_minimized.set_active (prefs.RestoreMinimizedWindows);
			sw_show_running_indicators.set_active (prefs.ShowRunningIndicators);
			sw_show_attention_indicators.set_active (prefs.ShowAttentionIndicators);
		}
		
		void toggle_docklet_uri (GLib.Object widget, string uri)
		{
			if (updating_docklets)
				return;
			var enabled = ((Gtk.Switch) widget).get_active ();
			unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_provider == null)
				return;
			if (enabled) {
				if (default_provider.item_for_uri (uri) == null)
					default_provider.add_item_with_uri (uri);
			} else {
				var to_remove = new Gee.ArrayList<DockItem> ();
				foreach (var el in default_provider.Elements) {
					unowned DockItem? item = el as DockItem;
					if (item == null)
						continue;
					if (DockItemProvider.uri_matches (item.Launcher, uri) || (uri == "docklet://trash" && item is TrashDockItem))
						to_remove.add (item);
				}
				foreach (var di in to_remove) {
					if (default_provider.Elements.contains (di))
						default_provider.remove (di);
					di.delete ();
				}
			}
			default_provider.refresh_separators ();
			if (controller.renderer != null && controller.renderer.theme != null) {
				controller.update_items ();
				controller.position_manager.update (controller.renderer.theme);
				controller.renderer.reset_buffers ();
				controller.renderer.animated_draw ();
				controller.schedule_serialize_item_positions ();
				if (controller.window != null) {
					controller.window.update_icon_regions ();
					controller.window.set_input_mask ();
				}
			}
		}

		void docklet_trash_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://trash");
		}

		void docklet_clock_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://clock");
		}

		void docklet_digital_clock_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://digital-clock");
		}

		void docklet_battery_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://battery");
		}

		void docklet_cpu_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://cpu");
		}

		void docklet_desktop_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://desktop");
		}

		void docklet_mpris_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://mpris");
		}

		void docklet_volume_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://volume");
		}

		void docklet_screenshot_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://screenshot");
		}

		void docklet_session_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://session");
		}

		void docklet_brightness_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://brightness");
		}

		void docklet_ejector_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://ejector");
		}

		void docklet_weather_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://weather");
		}

		void docklet_network_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://network");
		}

		void docklet_dnd_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://dnd");
		}

		void docklet_applications_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://applications");
		}

		void docklet_worldclock_toggled (GLib.Object widget, ParamSpec param)
		{
			toggle_docklet_uri (widget, "docklet://worldclock");
		}

		void default_provider_elements_changed (Gee.List<DockElement> added, Gee.List<DockElement> removed)
		{
			init_docklets_tab ();
			update_icon_size_feedback ();
		}

		void init_docklets_tab ()
		{
			updating_docklets = true;
			unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_provider != null) {
				sw_show_trash.set_active (default_provider.item_for_uri ("docklet://trash") != null);
				sw_docklet_clock.set_active (default_provider.item_for_uri ("docklet://clock") != null);
				sw_docklet_digital_clock.set_active (default_provider.item_for_uri ("docklet://digital-clock") != null);
				sw_docklet_battery.set_active (default_provider.item_for_uri ("docklet://battery") != null);
				sw_docklet_cpu.set_active (default_provider.item_for_uri ("docklet://cpu") != null);
				sw_docklet_desktop.set_active (default_provider.item_for_uri ("docklet://desktop") != null);
				sw_docklet_mpris.set_active (default_provider.item_for_uri ("docklet://mpris") != null);
				sw_docklet_volume.set_active (default_provider.item_for_uri ("docklet://volume") != null);
				sw_docklet_screenshot.set_active (default_provider.item_for_uri ("docklet://screenshot") != null);
				sw_docklet_session.set_active (default_provider.item_for_uri ("docklet://session") != null);
				bool brightness_active = (default_provider.item_for_uri ("docklet://brightness") != null);
				sw_docklet_brightness.set_active (brightness_active);
				sw_docklet_brightness.set_sensitive (Hal.Telemetry.Brightness.is_available () || brightness_active);
				sw_docklet_ejector.set_active (default_provider.item_for_uri ("docklet://ejector") != null);
				sw_docklet_weather.set_active (default_provider.item_for_uri ("docklet://weather") != null);
				sw_docklet_network.set_active (default_provider.item_for_uri ("docklet://network") != null);
				sw_docklet_dnd.set_active (default_provider.item_for_uri ("docklet://dnd") != null);
				sw_docklet_applications.set_active (default_provider.item_for_uri ("docklet://applications") != null);
				sw_docklet_worldclock.set_active (default_provider.item_for_uri ("docklet://worldclock") != null);
			} else {
				sw_show_trash.set_active (false);
				sw_docklet_clock.set_active (false);
				sw_docklet_digital_clock.set_active (false);
				sw_docklet_battery.set_active (false);
				sw_docklet_cpu.set_active (false);
				sw_docklet_desktop.set_active (false);
				sw_docklet_mpris.set_active (false);
				sw_docklet_volume.set_active (false);
				sw_docklet_screenshot.set_active (false);
				sw_docklet_session.set_active (false);
				sw_docklet_brightness.set_active (false);
				sw_docklet_ejector.set_active (false);
				sw_docklet_weather.set_active (false);
				sw_docklet_network.set_active (false);
				sw_docklet_dnd.set_active (false);
				sw_docklet_applications.set_active (false);
				sw_docklet_worldclock.set_active (false);
			}
			
			update_docklet_icons ();
			updating_docklets = false;
		}

		void ensure_docklet_icon (Gtk.Image? img, string docklet_uri, string system_icon_names)
		{
			if (img == null)
				return;

			string spec = system_icon_names;
			if (controller != null && controller.default_provider != null) {
				unowned DefaultApplicationDockItemProvider? default_provider = controller.default_provider as DefaultApplicationDockItemProvider;
				if (default_provider != null) {
					var active = default_provider.item_for_uri (docklet_uri);
					if (active != null && active.Icon != null && active.Icon != "")
						spec = active.Icon;
				}
			}

			int scale = int.max (1, get_scale_factor ());
			int px = 36 * scale;
			var pb = DrawingService.load_icon (spec, px, px);
			if (pb != null) {
				var surf = Gdk.cairo_surface_create_from_pixbuf (pb, scale, img.get_window ());
				if (surf != null)
					img.set_from_surface (surf);
				else
					img.set_from_pixbuf (pb);
			}
		}

		void update_docklet_icons ()
		{
			ensure_docklet_icon (img_docklet_cpu, "docklet://cpu", "utilities-system-monitor");
			ensure_docklet_icon (img_docklet_clock, "docklet://clock", "preferences-system-time");
			ensure_docklet_icon (img_docklet_desktop, "docklet://desktop", "user-desktop;;desktop;;user-home;;computer");
			ensure_docklet_icon (img_docklet_digital_clock, "docklet://digital-clock", "org.kde.plasma.digitalclock;;preferences-system-time");
			ensure_docklet_icon (img_docklet_mpris, "docklet://mpris", "gnome-mplayer;;applications-multimedia;;audio-player;;multimedia-player");
			ensure_docklet_icon (img_docklet_battery, "docklet://battery", "battery-full");
			ensure_docklet_icon (img_docklet_volume, "docklet://volume", "audio-volume-high;;volume-level-high;;stock_volume-max");
			ensure_docklet_icon (img_docklet_screenshot, "docklet://screenshot", "applets-screenshooter;;accessories-screenshot-tool;;spectacle;;org.kde.spectacle;;camera-photo;;screengrab");
			ensure_docklet_icon (img_docklet_session, "docklet://session", "system-shutdown;;system-shutdown-symbolic;;xfsm-shutdown;;application-exit");
			ensure_docklet_icon (img_docklet_brightness, "docklet://brightness", BrightnessDockItem.get_brightness_icon_name (100));
			ensure_docklet_icon (img_docklet_ejector, "docklet://ejector", "media-eject;;drive-removable-media;;media-eject-symbolic");
			ensure_docklet_icon (img_docklet_weather, "docklet://weather", "weather-few-clouds;;weather-clear;;weather");
			ensure_docklet_icon (img_docklet_network, "docklet://network", "network-wireless-signal-good;;network-wireless-80;;network-wireless-signal-good-symbolic;;network-wired");
			ensure_docklet_icon (img_docklet_dnd, "docklet://dnd", "preferences-desktop-notification-bell;;notifications;;preferences-system-notifications;;notification-symbolic");
			ensure_docklet_icon (img_docklet_applications, "docklet://applications", ApplicationsDockItem.ICON_NAMES);
			ensure_docklet_icon (img_docklet_worldclock, "docklet://worldclock", WorldClockDockItem.ICON_NAMES);
		}
	}
}
