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
	public class DefaultApplicationDockItemProvider : ApplicationDockItemProvider
	{
		public DockPreferences Prefs { get; construct; }
		public bool docklets_expanded { get; protected set; default = false; }
		public bool docklets_drag_expanded { get; private set; default = false; }
		uint docklets_collapse_timer_id = 0U;

		/**
		 * Whether the Smart Pinned Accordion is currently expanded (all pinned apps shown).
		 * Independent from docklets_expanded, but both share the collapse timer and delay.
		 */
		public bool pinned_expanded { get; protected set; default = false; }
		public bool pinned_drag_expanded { get; private set; default = false; }

		/**
		 * Whether the dedicated System Tray group is currently expanded.
		 */
		public bool tray_expanded { get; protected set; default = false; }
		public bool tray_drag_expanded { get; private set; default = false; }
		bool tray_manual_expanded = false;

		public bool has_drag_expansion ()
		{
			return docklets_drag_expanded || pinned_drag_expanded || tray_drag_expanded;
		}

		/**
		 * How many pinned apps the Smart Pinned Accordion is currently hiding.
		 */
		public int pinned_hidden_count { get; private set; default = 0; }

		/**
		 * How many docklets the Smart Docklet Accordion is currently hiding.
		 */
		public int docklets_hidden_count { get; private set; default = 0; }

		/**
		 * How many System Tray icons are currently hidden behind the tray expander.
		 */
		public int tray_hidden_count { get; private set; default = 0; }

		bool refreshing_pinned = false;
		bool refreshing_docklets = false;
		bool refreshing_tray = false;

		/**
		 * Pinned apps are the regular launcher items: not transient (unpinned running)
		 * apps, folders, docklets, separators or the trash.
		 */
		public static bool is_pinned_app_element (DockElement el)
		{
			return (el is ApplicationDockItem) && !(el is TransientDockItem);
		}

		/**
		 * Whether the Smart Accordion is active (works in both Categorized and Free mode).
		 */
		public bool is_pinned_accordion_enabled ()
		{
			return Prefs.PinnedAccordionMode != DockPreferences.PINNED_ACCORDION_OFF;
		}

		/**
		 * Whether the Smart Docklet Accordion is active (Categorized mode only).
		 */
		public bool is_docklets_accordion_enabled ()
		{
			return Prefs.CategorizeItems && Prefs.DockletAccordionMode != DockPreferences.PINNED_ACCORDION_OFF;
		}

		/**
		 * Whether an element belongs to the set of items managed by the Smart Accordion:
		 * - Categorized mode: pinned applications only.
		 * - Free mode: all pinned dock items (apps, folders, docklets), excluding
		 *   transients, trash, separators, expanders, placeholders and the Preferences anchor.
		 */
		public bool is_accordion_candidate (DockElement el)
		{
			if (Prefs.CategorizeItems)
				return is_pinned_app_element (el);
			if (el is SeparatorDockItem || el is PinnedExpanderDockItem || el is PlaceholderDockItem
				|| el is TransientDockItem || el is TrashDockItem || el is TrayDockItem)
				return false;
			unowned DockItem? item = el as DockItem;
			if (item == null || item.Prefs == null)
				return false;
			if (el is PreferencesDockItem || item.Prefs.Launcher == "docklet://preferences")
				return false;
			return true;
		}

		bool has_non_tray_real_items ()
		{
			foreach (var el in internal_elements) {
				if (el is SeparatorDockItem || el is PinnedExpanderDockItem || el is PlaceholderDockItem || el is TrayDockItem)
					continue;
				return true;
			}
			return false;
		}

		/**
		 * Whether the dedicated System Tray group should collapse to 1 visible icon + expander:
		 * - On a mixed dock: active whenever > 1 tray icons are present.
		 * - On a dedicated Tray-only dock: active only when DockletAccordionMode != OFF.
		 */
		public bool is_tray_accordion_enabled ()
		{
			int tray_count = 0;
			foreach (var el in internal_elements) {
				if (el is TrayDockItem)
					tray_count++;
			}
			if (tray_count <= 1)
				return false;
			if (has_non_tray_real_items ())
				return true;
			return (Prefs != null && Prefs.DockletAccordionMode != DockPreferences.PINNED_ACCORDION_OFF);
		}

		/**
		 * Whether any accordion (docklets, smart accordion, or tray) is active: they share the
		 * Click to Expand and Collapse Delay preferences.
		 */
		public bool is_accordion_enabled ()
		{
			return is_docklets_accordion_enabled () || is_pinned_accordion_enabled () || is_tray_accordion_enabled ();
		}

		/**
		 * Whether any accordion is currently expanded.
		 */
		public bool is_any_expanded ()
		{
			return docklets_expanded || pinned_expanded || tray_expanded;
		}

		public static bool is_docklet_element (DockElement el)
		{
			if (el is TrashDockItem || el is SeparatorDockItem || el is PlankDockItem || el is TrayDockItem)
				return false;
			var item = el as DockItem;
			if (item != null && item.Prefs != null && item.Prefs.Launcher != null)
				return item.Prefs.Launcher.has_prefix ("docklet://");
			return false;
		}

		public bool is_accordion_docklet (DockElement el)
		{
			if (!is_docklet_element (el))
				return false;
			if (Prefs != null && Prefs.AnchorAlwaysLeft) {
				unowned DockItem? item = el as DockItem;
				if (el is PreferencesDockItem || (item != null && item.Prefs != null && item.Prefs.Launcher == "docklet://preferences"))
					return false;
			}
			return true;
		}

		public DefaultApplicationDockItemProvider (DockPreferences prefs, File launchers_dir)
		{
			Object (Prefs : prefs, LaunchersDir : launchers_dir);
		}

		construct
		{
			if (Prefs != null && Prefs.AccordionClickToExpand) {
				docklets_expanded = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
				pinned_expanded = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
			}
			Prefs.notify["CurrentWorkspaceOnly"].connect (handle_setting_changed);
			WindowManager.get_default ().filter_current_workspace = is_current_workspace_only ();
			Prefs.notify["PinnedOnly"].connect (handle_pinned_only_changed);
			Prefs.notify["CategorizeItems"].connect (handle_categorize_items_changed);
			Prefs.notify["AnchorAlwaysLeft"].connect (handle_category_layout_changed);
			Prefs.notify["DockletsOnRight"].connect (handle_category_layout_changed);
			Prefs.notify["DockletAccordionMode"].connect (handle_accordion_docklets_changed);
			Prefs.notify["DockletAccordionCount"].connect (handle_accordion_docklets_changed);
			Prefs.notify["SystemMenuAccess"].connect (handle_system_menu_access_changed);
			Prefs.notify["ShowRunningIndicators"].connect (handle_running_indicators_changed);
			Prefs.notify["ShowAttentionIndicators"].connect (handle_running_indicators_changed);
			Prefs.notify["PinnedAccordionMode"].connect (handle_pinned_accordion_changed);
			Prefs.notify["PinnedAccordionCount"].connect (handle_pinned_accordion_changed);
			Prefs.notify["AccordionClickToExpand"].connect (handle_click_to_expand_changed);
			Prefs.notify["IconSize"].connect (handle_icon_size_changed);
			WindowManager.get_default ().windows_refreshed.connect (on_windows_refreshed);
		}

		bool has_non_preferences_real_items ()
		{
			foreach (var el in internal_elements) {
				if (el is SeparatorDockItem || el is PinnedExpanderDockItem || el is PlaceholderDockItem)
					continue;
				unowned DockItem? it = el as DockItem;
				if (el is PreferencesDockItem || (it != null && it.Prefs != null && it.Prefs.Launcher == "docklet://preferences"))
					continue;
				return true;
			}
			return false;
		}

		public void ensure_preferences_dockitem ()
		{
			if (Prefs.dock_name == "dock1" && Prefs.SystemMenuAccess != 4
				&& !has_non_preferences_real_items ()
				&& !(Prefs.ShowTray && Hal.Capabilities.supports_system_tray)) {
				Prefs.SystemMenuAccess = 4;
			}

			if (Prefs.SystemMenuAccess == 4 && Prefs.dock_name == "dock1") {
				if (item_for_uri ("docklet://preferences") == null) {
					add_item_with_uri ("docklet://preferences");
				}
			} else {
				DockItem? di = item_for_uri ("docklet://preferences");
				if (di != null) {
					if (internal_elements.contains (di))
						remove (di);
					else
						disconnect_element (di);
					di.Container = null;
					di.delete ();
				}
			}
		}

		void handle_system_menu_access_changed ()
		{
			ensure_preferences_dockitem ();
			refresh_separators ();
			update_visible_elements ();
			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.refresh_visible_elements ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
				dock.renderer.animated_draw ();
			}
		}

		public void deduplicate_items ()
		{
			var seen_uris = new Gee.HashSet<string> ();
			var duplicates = new Gee.ArrayList<DockElement> ();
			
			for (int i = 0; i < internal_elements.size; i++) {
				var el = internal_elements.get (i);
				if (el is SeparatorDockItem)
					continue;
				unowned DockItem? item = el as DockItem;
				if (item != null && item.Launcher != null && item.Launcher != "") {
					if (seen_uris.contains (item.Launcher)) {
						duplicates.add (el);
					} else {
						seen_uris.add (item.Launcher);
					}
				}
			}
			
			foreach (var dup in duplicates) {
				warning ("DefaultApplicationDockItemProvider: Removing duplicate element '%s'", dup.Text);
				disconnect_element (dup);
				internal_elements.remove (dup);
				dup.Container = null;
				if (dup is DockItem)
					((DockItem) dup).cleanup ();
			}
		}

		bool is_def_provider_cleaned_up = false;

		public override void cleanup ()
		{
			if (is_def_provider_cleaned_up)
				return;
			is_def_provider_cleaned_up = true;

			cancel_collapse_timer ();
			if (Prefs != null) {
				Prefs.notify["CurrentWorkspaceOnly"].disconnect (handle_setting_changed);
				Prefs.notify["PinnedOnly"].disconnect (handle_pinned_only_changed);
				Prefs.notify["CategorizeItems"].disconnect (handle_categorize_items_changed);
				Prefs.notify["AnchorAlwaysLeft"].disconnect (handle_category_layout_changed);
				Prefs.notify["DockletsOnRight"].disconnect (handle_category_layout_changed);
				Prefs.notify["DockletAccordionMode"].disconnect (handle_accordion_docklets_changed);
				Prefs.notify["DockletAccordionCount"].disconnect (handle_accordion_docklets_changed);
				Prefs.notify["SystemMenuAccess"].disconnect (handle_system_menu_access_changed);
				Prefs.notify["ShowRunningIndicators"].disconnect (handle_running_indicators_changed);
				Prefs.notify["ShowAttentionIndicators"].disconnect (handle_running_indicators_changed);
				Prefs.notify["PinnedAccordionMode"].disconnect (handle_pinned_accordion_changed);
				Prefs.notify["PinnedAccordionCount"].disconnect (handle_pinned_accordion_changed);
				Prefs.notify["AccordionClickToExpand"].disconnect (handle_click_to_expand_changed);
				Prefs.notify["IconSize"].disconnect (handle_icon_size_changed);
			}
			WindowManager.get_default ().windows_refreshed.disconnect (on_windows_refreshed);
			if (pinned_expander != null) {
				disconnect_element (pinned_expander);
				internal_elements.remove (pinned_expander);
				pinned_expander.Container = null;
				pinned_expander.cleanup ();
				pinned_expander = null;
			}
			if (docklets_expander != null) {
				disconnect_element (docklets_expander);
				internal_elements.remove (docklets_expander);
				docklets_expander.Container = null;
				docklets_expander.cleanup ();
				docklets_expander = null;
			}
			if (tray_expander != null) {
				disconnect_element (tray_expander);
				internal_elements.remove (tray_expander);
				tray_expander.Container = null;
				tray_expander.cleanup ();
				tray_expander = null;
			}

			base.cleanup ();
		}

		~DefaultApplicationDockItemProvider ()
		{
			cleanup ();
		}

		void handle_running_indicators_changed ()
		{
			foreach (var element in internal_elements) {
				unowned ApplicationDockItem? app_item = (element as ApplicationDockItem);
				if (app_item != null) {
					app_item.refresh_indicator ();
					continue;
				}
				unowned FileDockItem? file_item = (element as FileDockItem);
				if (file_item != null)
					file_item.update_indicator ();
			}
			unowned DockController? dock = get_dock ();
			if (dock != null) {
				if (dock.folder_menu != null)
					dock.folder_menu.refresh_if_visible ();
				if (dock.renderer != null)
					dock.renderer.animated_draw ();
			}
			refresh_pinned_accordion ();
		}

		void handle_category_layout_changed ()
		{
			cancel_collapse_timer ();
			docklets_drag_expanded = false;
			pinned_drag_expanded = false;
			tray_drag_expanded = false;
			if (Prefs.AccordionClickToExpand) {
				docklets_expanded = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
				pinned_expanded = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
				tray_expanded = is_tray_accordion_enabled () && tray_manual_expanded;
			} else {
				docklets_expanded = false;
				pinned_expanded = false;
				tray_expanded = false;
			}
			foreach (var element in internal_elements) {
				element.IsAttached = true;
				element.AddTime = 0;
				element.RemoveTime = 0;
			}
			refresh_separators ();

			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.update_items ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.renderer.animated_draw ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
			}
		}

		void handle_accordion_docklets_changed ()
		{
			cancel_collapse_timer ();
			docklets_drag_expanded = false;
			tray_drag_expanded = false;
			docklets_expanded = (is_docklets_accordion_enabled () && Prefs.AccordionClickToExpand)
				? Prefs.docklets_expanded_latch
				: false;
			tray_expanded = (is_tray_accordion_enabled () && Prefs.AccordionClickToExpand)
				? tray_manual_expanded
				: false;
			foreach (var element in internal_elements) {
				element.IsAttached = true;
				element.AddTime = 0;
				element.RemoveTime = 0;
			}
			refresh_separators ();

			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.update_items ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.renderer.animated_draw ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
			}
		}

		public void expand_docklets (bool save_latch = false, bool for_drag = false)
		{
			cancel_collapse_timer ();
			if (!is_docklets_accordion_enabled ())
				return;
			if (!for_drag && docklets_hidden_count <= 0)
				return;
			if (!for_drag)
				docklets_drag_expanded = false;
			if (save_latch && Prefs.AccordionClickToExpand)
				Prefs.update_docklets_expanded_latch (true);
			if (docklets_expanded)
				return;
			if (for_drag)
				docklets_drag_expanded = true;
			docklets_expanded = true;
			refresh_separators ();
			refresh_dock_layout ();
		}

		public void collapse_docklets (bool save_latch = false)
		{
			cancel_collapse_timer ();
			docklets_drag_expanded = false;
			if (save_latch && Prefs.AccordionClickToExpand)
				Prefs.update_docklets_expanded_latch (false);
			if (!docklets_expanded)
				return;
			docklets_expanded = false;
			refresh_separators ();
			refresh_dock_layout ();
		}

		public void expand_tray (bool for_drag = false)
		{
			cancel_collapse_timer ();
			if (!is_tray_accordion_enabled ())
				return;
			if (!for_drag && tray_hidden_count <= 0)
				return;
			if (!for_drag) {
				tray_drag_expanded = false;
				if (Prefs != null && Prefs.AccordionClickToExpand)
					tray_manual_expanded = true;
			}
			if (tray_expanded)
				return;
			if (for_drag)
				tray_drag_expanded = true;
			tray_expanded = true;
			refresh_separators ();
			refresh_dock_layout ();
		}

		public void collapse_tray ()
		{
			cancel_collapse_timer ();
			tray_drag_expanded = false;
			tray_manual_expanded = false;
			if (!tray_expanded)
				return;
			tray_expanded = false;
			refresh_separators ();
			refresh_dock_layout ();
		}

		public void restore_click_to_expand_latches ()
		{
			docklets_drag_expanded = false;
			pinned_drag_expanded = false;
			tray_drag_expanded = false;
			if (Prefs == null || !Prefs.AccordionClickToExpand)
				return;
			bool target_docklets = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
			bool target_pinned = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
			bool target_tray = is_tray_accordion_enabled () && tray_manual_expanded;
			if (docklets_expanded == target_docklets && pinned_expanded == target_pinned && tray_expanded == target_tray)
				return;
			docklets_expanded = target_docklets;
			pinned_expanded = target_pinned;
			tray_expanded = target_tray;
			refresh_separators ();
			refresh_dock_layout ();
		}

		public void cancel_collapse_timer ()
		{
			if (docklets_collapse_timer_id != 0U) {
				Source.remove (docklets_collapse_timer_id);
				docklets_collapse_timer_id = 0U;
			}
		}

		public void schedule_collapse_docklets (uint delay_ms = 0U, Gtk.Window? closing_win = null)
		{
			if (!is_accordion_enabled () || (Prefs != null && Prefs.AccordionClickToExpand && !has_drag_expansion ())) {
				cancel_collapse_timer ();
				return;
			}
			unowned DockController? dock = get_dock ();
			if (dock != null && (dock.drag_manager.InternalDragActive || dock.drag_manager.ExternalDragActive))
				return;
			if (dock != null && dock.is_interaction_active (closing_win))
				return;
			if (!docklets_expanded && !pinned_expanded && !tray_expanded)
				return;
			if (docklets_collapse_timer_id != 0U)
				return;
			uint timeout_ms = delay_ms;
			if (timeout_ms == 0U) {
				timeout_ms = (Prefs != null && Prefs.AccordionDelay >= DockPreferences.MIN_ACCORDION_DELAY) ? Prefs.AccordionDelay : DockPreferences.DEFAULT_ACCORDION_DELAY;
			}
			docklets_collapse_timer_id = Timeout.add (timeout_ms, () => {
				docklets_collapse_timer_id = 0U;
				if (!is_accordion_enabled ()) {
					docklets_drag_expanded = false;
					pinned_drag_expanded = false;
					tray_drag_expanded = false;
					tray_expanded = false;
					foreach (var element in internal_elements) {
						element.IsAttached = true;
						element.AddTime = 0;
						element.RemoveTime = 0;
					}
					return Source.REMOVE;
				}
				unowned DockController? d = get_dock ();
				if (d != null && (d.drag_manager.InternalDragActive || d.drag_manager.ExternalDragActive))
					return Source.REMOVE;
				if (d != null && d.is_interaction_active ())
					return Source.REMOVE;

				if (has_drag_expansion ()) {
					bool click_mode = (Prefs != null && Prefs.AccordionClickToExpand);
					bool changed = false;
					if (docklets_drag_expanded) {
						docklets_drag_expanded = false;
						bool target_d = click_mode ? (is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch) : false;
						if (docklets_expanded != target_d) {
							docklets_expanded = target_d;
							changed = true;
						}
					}
					if (pinned_drag_expanded) {
						pinned_drag_expanded = false;
						bool target_p = click_mode ? (is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch) : false;
						if (pinned_expanded != target_p) {
							pinned_expanded = target_p;
							changed = true;
						}
					}
					if (tray_drag_expanded) {
						tray_drag_expanded = false;
						bool target_t = click_mode ? (is_tray_accordion_enabled () && tray_manual_expanded) : false;
						if (tray_expanded != target_t) {
							tray_expanded = target_t;
							changed = true;
						}
					}
					if (!click_mode && (d == null || !d.hide_manager.Hovered)) {
						if (docklets_expanded || pinned_expanded || tray_expanded) {
							docklets_expanded = false;
							pinned_expanded = false;
							tray_expanded = false;
							changed = true;
						}
					}
					if (changed) {
						refresh_separators ();
						refresh_dock_layout ();
					}
					return Source.REMOVE;
				}

				if (Prefs != null && Prefs.AccordionClickToExpand)
					return Source.REMOVE;
				if (d != null && d.hide_manager.Hovered)
					return Source.REMOVE;
				if (docklets_expanded || pinned_expanded || tray_expanded) {
					docklets_expanded = false;
					pinned_expanded = false;
					tray_expanded = false;
					refresh_separators ();
					refresh_dock_layout ();
				}
				return Source.REMOVE;
			});
		}

		void refresh_dock_layout ()
		{
			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.update_items ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.animated_draw ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
			}
		}

		/**
		 * Expands the Smart Pinned Accordion: all pinned apps become visible until the
		 * shared collapse timer (or an explicit collapse) hides the unused ones again.
		 */
		public void expand_pinned (bool save_latch = false, bool for_drag = false)
		{
			cancel_collapse_timer ();
			if (!is_pinned_accordion_enabled ())
				return;
			if (!for_drag && pinned_hidden_count <= 0)
				return;
			if (!for_drag)
				pinned_drag_expanded = false;
			if (save_latch && Prefs.AccordionClickToExpand)
				Prefs.update_pinned_expanded_latch (true);
			if (pinned_expanded)
				return;
			if (for_drag)
				pinned_drag_expanded = true;
			pinned_expanded = true;
			refresh_separators ();
			refresh_dock_layout ();
		}

		/**
		 * An item is never hidden by the Smart Accordion while it was marked "Keep Always Visible",
		 * is a running or urgent app, or is a folder containing a running or urgent app.
		 */
		bool is_accordion_item_always_visible (DockItem item)
		{
			if (item.Prefs != null && item.Prefs.KeepVisible)
				return true;
			unowned ApplicationDockItem? app = item as ApplicationDockItem;
			if (app != null) {
				var window_manager = WindowManager.get_default ();
				if (window_manager.window_count_for_app (app.Launcher) > 0)
					return true;
				if (!Hal.Windows.has_state () && app.running_for_accordion)
					return true;
				if (Prefs.ShowAttentionIndicators && window_manager.app_demands_attention (app.Launcher))
					return true;
				return false;
			}
			unowned FileDockItem? file_item = item as FileDockItem;
			if (file_item != null) {
				if (file_item.has_running_or_urgent_app (Prefs.ShowAttentionIndicators))
					return true;
			}
			return false;
		}

		/**
		 * Decides which items the Smart Accordion hides right now.
		 *
		 * - Running / urgent apps, folders with running/urgent apps, and Keep Always Visible
		 *   items always stay (additively).
		 * - The remaining candidates are ranked by the single expanded global usage vector
		 *   (apps + docklets + damped-Euclidean aggregated folders); ties (and cold start,
		 *   all 0.0) are broken by the manual left-to-right dock order.
		 * - The N best stay: N is the user's count (Top Most Used) or what still fits on
		 *   screen at the preferred icon size (Auto-Fit Capacity).
		 * - Visible items keep their manual order: nothing is ever reshuffled.
		 *
		 * Pure computation: no IPC, no layout mutation, no timers.
		 *
		 * @param as_collapsed evaluate as if the accordion were collapsed (ignores the
		 *        expanded state and running drags): tells how many items a collapse would hide
		 */
		Gee.HashSet<DockElement> compute_hidden_pinned_apps (bool as_collapsed = false)
		{
			var hidden = new Gee.HashSet<DockElement> ();
			if (!is_pinned_accordion_enabled () || (pinned_expanded && !as_collapsed))
				return hidden;

			unowned DockController? dock = get_dock ();
			if (!as_collapsed && pinned_drag_expanded)
				return hidden;

			var pinned = new Gee.ArrayList<DockItem> ();
			foreach (var element in internal_elements) {
				if (is_accordion_candidate (element))
					pinned.add ((DockItem) element);
			}
			if (pinned.size == 0)
				return hidden;

			var usage = AppUsageService.get_default ();
			if (Prefs.PinnedAccordionMode == DockPreferences.PINNED_ACCORDION_TOP_N) {
				int top_n = Prefs.PinnedAccordionCount;
				if (pinned.size <= top_n)
					return hidden;

				var ranked = new Gee.ArrayList<DockItem> ();
				ranked.add_all (pinned);
				ranked.sort ((a, b) => {
					int64 bucket_a = usage.get_global_rank_bucket_for_item (a);
					int64 bucket_b = usage.get_global_rank_bucket_for_item (b);
					if (bucket_a != bucket_b)
						return (bucket_a > bucket_b) ? -1 : 1;
					return pinned.index_of (a) - pinned.index_of (b);
				});

				for (int i = top_n; i < ranked.size; i++) {
					var item = ranked.get (i);
					if (!is_accordion_item_always_visible (item))
						hidden.add (item);
				}
				return hidden;
			}

			var candidates = new Gee.ArrayList<DockItem> ();
			int always_visible = 0;
			foreach (var item in pinned) {
				if (is_accordion_item_always_visible (item))
					always_visible++;
				else
					candidates.add (item);
			}

			if (dock == null)
				return hidden;
			double capacity = dock.position_manager.get_preferred_slot_capacity ();
			// Geometry not ready yet (startup): show everything, we are re-run afterwards
			if (capacity < 0.0)
				return hidden;

			// Slots taken by everything which is not an accordion candidate (+0.5 for the expander).
			// Separators are counted structurally so that the result does not depend on
			// the separator clean-up pass.
			double used = 0.5 + always_visible;
			foreach (var element in internal_elements) {
				if (is_accordion_candidate (element))
					continue;
				if (element is PinnedExpanderDockItem) {
					if (element == pinned_expander)
						continue;
					if (element.IsAttached)
						used += 0.5;
					continue;
				}
				if (element is SeparatorDockItem)
					used += 0.5;
				else if (element is TrayDockItem && element.IsAttached)
					used += ((TrayDockItem) element).IconScale.clamp (0.5, 1.0);
				else if (element.IsAttached)
					used += 1.0;
			}
			int habitual = int.max (1, (int) Math.floor (capacity - used));

			if (candidates.size <= habitual)
				return hidden;

			candidates.sort ((a, b) => {
				int64 bucket_a = usage.get_global_rank_bucket_for_item (a);
				int64 bucket_b = usage.get_global_rank_bucket_for_item (b);
				if (bucket_a != bucket_b)
					return (bucket_a > bucket_b) ? -1 : 1;
				return pinned.index_of (a) - pinned.index_of (b);
			});

			for (int i = habitual; i < candidates.size; i++)
				hidden.add (candidates.get (i));
			return hidden;
		}

		/**
		 * Applies the accordion decision to the IsAttached flags. Called from
		 * update_visible_elements () which has just reset every flag.
		 */
		void apply_pinned_accordion ()
		{
			var hidden = compute_hidden_pinned_apps ();
			// How many items a collapse hides: drives the expander (also while expanded or during drag)
			var collapsed_hidden = compute_hidden_pinned_apps (true);

			if (collapsed_hidden.size != pinned_hidden_count) {
				var names = new StringBuilder ();
				foreach (var element in collapsed_hidden) {
					if (names.len > 0)
						names.append (", ");
					names.append (element.Text);
				}
				debug ("SmartAccordion: %d item(s) hideable%s%s", collapsed_hidden.size,
					collapsed_hidden.size > 0 ? ": " : "", names.str);
				pinned_hidden_count = collapsed_hidden.size;
			}

			if (pinned_hidden_count == 0 && pinned_expanded && !Prefs.AccordionClickToExpand)
				pinned_expanded = false;

			foreach (var element in internal_elements) {
				if (!is_accordion_candidate (element) || !hidden.contains (element))
					continue;
				element.IsAttached = false;
			}

			sync_pinned_expander ();
		}

		bool is_accordion_docklet_always_visible (DockItem item)
		{
			return (item.Prefs != null && item.Prefs.KeepVisible);
		}

		/**
		 * Decides which docklets the Smart Docklet Accordion hides right now (Categorized mode).
		 *
		 * - Docklets marked "Keep Always Visible" always stay (additively).
		 * - Remaining docklets are ranked by AppUsageService; ties (and cold start) are broken
		 *   from the outer anchor edge (right-to-left when DockletsOnRight, left-to-right otherwise)
		 *   so Top Most Used N=1 matches the classic single-edge anchor docklet identically.
		 * - Pure computation: no IPC, no layout mutation, no timers.
		 */
		Gee.HashSet<DockElement> compute_hidden_docklets (bool as_collapsed = false)
		{
			var hidden = new Gee.HashSet<DockElement> ();
			if (!is_docklets_accordion_enabled () || (docklets_expanded && !as_collapsed))
				return hidden;
			if (!as_collapsed && docklets_drag_expanded)
				return hidden;

			var docklets = new Gee.ArrayList<DockItem> ();
			foreach (var element in internal_elements) {
				if (is_accordion_docklet (element))
					docklets.add ((DockItem) element);
			}
			if (docklets.size <= 1)
				return hidden;

			var usage = AppUsageService.get_default ();
			bool on_right = (Prefs != null && Prefs.DockletsOnRight);

			if (Prefs.DockletAccordionMode == DockPreferences.PINNED_ACCORDION_TOP_N) {
				int top_n = Prefs.DockletAccordionCount;
				if (docklets.size <= top_n)
					return hidden;

				var ranked = new Gee.ArrayList<DockItem> ();
				ranked.add_all (docklets);
				ranked.sort ((a, b) => {
					int64 bucket_a = usage.get_global_rank_bucket_for_item (a);
					int64 bucket_b = usage.get_global_rank_bucket_for_item (b);
					if (bucket_a != bucket_b)
						return (bucket_a > bucket_b) ? -1 : 1;
					return on_right ? (docklets.index_of (b) - docklets.index_of (a)) : (docklets.index_of (a) - docklets.index_of (b));
				});

				for (int i = top_n; i < ranked.size; i++) {
					var item = ranked.get (i);
					if (!is_accordion_docklet_always_visible (item))
						hidden.add (item);
				}
				return hidden;
			}

			var candidates = new Gee.ArrayList<DockItem> ();
			int always_visible = 0;
			foreach (var item in docklets) {
				if (is_accordion_docklet_always_visible (item))
					always_visible++;
				else
					candidates.add (item);
			}
			if (candidates.size == 0)
				return hidden;

			unowned DockController? dock = get_dock ();
			if (dock == null)
				return hidden;
			double capacity = dock.position_manager.get_preferred_slot_capacity ();
			if (capacity < 0.0)
				return hidden;

			double used = 0.5 + always_visible;
			foreach (var element in internal_elements) {
				if (is_accordion_docklet (element))
					continue;
				if (element is PinnedExpanderDockItem) {
					if (element == docklets_expander)
						continue;
					if (element.IsAttached)
						used += 0.5;
					continue;
				}
				if (element is SeparatorDockItem)
					used += 0.5;
				else if (element is TrayDockItem && element.IsAttached)
					used += ((TrayDockItem) element).IconScale.clamp (0.5, 1.0);
				else if (element.IsAttached)
					used += 1.0;
			}
			int habitual = int.max (1, (int) Math.floor (capacity - used));
			if (candidates.size <= habitual)
				return hidden;

			candidates.sort ((a, b) => {
				int64 bucket_a = usage.get_global_rank_bucket_for_item (a);
				int64 bucket_b = usage.get_global_rank_bucket_for_item (b);
				if (bucket_a != bucket_b)
					return (bucket_a > bucket_b) ? -1 : 1;
				return on_right ? (docklets.index_of (b) - docklets.index_of (a)) : (docklets.index_of (a) - docklets.index_of (b));
			});

			for (int i = habitual; i < candidates.size; i++)
				hidden.add (candidates.get (i));
			return hidden;
		}

		void apply_docklets_accordion ()
		{
			var hidden = compute_hidden_docklets ();
			var collapsed_hidden = compute_hidden_docklets (true);

			if (collapsed_hidden.size != docklets_hidden_count) {
				docklets_hidden_count = collapsed_hidden.size;
			}

			if (docklets_hidden_count == 0 && docklets_expanded && !Prefs.AccordionClickToExpand)
				docklets_expanded = false;

			foreach (var element in internal_elements) {
				if (!is_accordion_docklet (element) || !hidden.contains (element))
					continue;
				element.IsAttached = false;
			}

			sync_docklets_expander ();
		}

		public void refresh_docklets_accordion ()
		{
			if (refreshing_docklets)
				return;

			unowned DockController? dock = get_dock ();
			if (dock == null || dock.renderer == null || dock.renderer.theme == null)
				return;

			var hidden = compute_hidden_docklets ();
			bool changed = false;
			foreach (var element in internal_elements) {
				if (!is_accordion_docklet (element))
					continue;
				if (element.IsAttached == hidden.contains (element)) {
					changed = true;
					break;
				}
			}
			var collapsed_count = docklets_expanded ? compute_hidden_docklets (true).size : hidden.size;
			if (collapsed_count != docklets_hidden_count)
				changed = true;
			if (!changed)
				return;

			refreshing_docklets = true;
			refresh_separators ();
			refresh_dock_layout ();
			refreshing_docklets = false;
		}

		Gee.HashSet<DockElement> compute_hidden_tray_items (bool as_collapsed = false)
		{
			var hidden = new Gee.HashSet<DockElement> ();
			if (!is_tray_accordion_enabled () || (tray_expanded && !as_collapsed))
				return hidden;
			if (!as_collapsed && tray_drag_expanded)
				return hidden;

			var tray_list = new Gee.ArrayList<TrayDockItem> ();
			foreach (var element in internal_elements) {
				if (element is TrayDockItem)
					tray_list.add ((TrayDockItem) element);
			}
			if (tray_list.size <= 1)
				return hidden;

			// Show 1 representative icon at rest: prefer the first icon demanding attention, else the first stable icon
			TrayDockItem visible_one = tray_list.get (0);
			foreach (var ti in tray_list) {
				if (ti.NeedsAttention) {
					visible_one = ti;
					break;
				}
			}
			foreach (var ti in tray_list) {
				if (ti != visible_one)
					hidden.add (ti);
			}
			return hidden;
		}

		void apply_tray_accordion ()
		{
			var hidden = compute_hidden_tray_items ();
			var collapsed_hidden = compute_hidden_tray_items (true);

			if (collapsed_hidden.size != tray_hidden_count)
				tray_hidden_count = collapsed_hidden.size;

			if (tray_hidden_count == 0 && tray_expanded)
				tray_expanded = false;

			foreach (var element in internal_elements) {
				if (!(element is TrayDockItem) || !hidden.contains (element))
					continue;
				element.IsAttached = false;
			}

			sync_tray_expander ();
		}

		public void refresh_tray_accordion ()
		{
			if (refreshing_tray)
				return;

			unowned DockController? dock = get_dock ();
			if (dock == null || dock.renderer == null || dock.renderer.theme == null)
				return;

			var hidden = compute_hidden_tray_items ();
			bool changed = false;
			foreach (var element in internal_elements) {
				if (!(element is TrayDockItem))
					continue;
				if (element.IsAttached == hidden.contains (element)) {
					changed = true;
					break;
				}
			}
			var collapsed_count = tray_expanded ? compute_hidden_tray_items (true).size : hidden.size;
			if (collapsed_count != tray_hidden_count)
				changed = true;
			bool should_have_expander = is_tray_accordion_enabled ();
			bool has_expander = (tray_expander != null && tray_expander.IsAttached);
			if (should_have_expander != has_expander)
				changed = true;
			if (!changed)
				return;

			refreshing_tray = true;
			refresh_separators ();
			refresh_dock_layout ();
			refreshing_tray = false;
		}

		PinnedExpanderDockItem? pinned_expander = null;
		PinnedExpanderDockItem? docklets_expander = null;
		PinnedExpanderDockItem? tray_expander = null;

		void update_expander_text ()
		{
			if (pinned_expander != null) {
				string new_pinned_text;
				if (pinned_expanded && pinned_hidden_count > 0) {
					new_pinned_text = Prefs.CategorizeItems
						? _("Collapse pinned apps")
						: _("Collapse hidden items");
				} else {
					var hidden_text = Prefs.CategorizeItems
						? _("Hidden pinned apps: %d").printf (pinned_hidden_count)
						: _("Hidden items: %d").printf (pinned_hidden_count);
					new_pinned_text = (Prefs.AccordionClickToExpand && pinned_hidden_count > 0)
						? "%s (%s)".printf (hidden_text, _("Click to expand"))
						: hidden_text;
				}
				if (pinned_expander.Text != new_pinned_text)
					pinned_expander.Text = new_pinned_text;
			}
			if (docklets_expander != null) {
				string new_docklets_text;
				if (docklets_expanded && docklets_hidden_count > 0) {
					new_docklets_text = _("Collapse docklets");
				} else {
					var hidden_text = _("Hidden docklets: %d").printf (docklets_hidden_count);
					new_docklets_text = (Prefs.AccordionClickToExpand && docklets_hidden_count > 0)
						? "%s (%s)".printf (hidden_text, _("Click to expand"))
						: hidden_text;
				}
				if (docklets_expander.Text != new_docklets_text)
					docklets_expander.Text = new_docklets_text;
			}
			if (tray_expander != null) {
				string new_tray_text;
				if (tray_expanded && tray_hidden_count > 0) {
					new_tray_text = _("System Tray");
				} else {
					var hidden_text = "%s (+%d)".printf (_("System Tray"), tray_hidden_count);
					new_tray_text = (Prefs.AccordionClickToExpand && tray_hidden_count > 0)
						? "%s (%s)".printf (hidden_text, _("Click to expand"))
						: hidden_text;
				}
				if (tray_expander.Text != new_tray_text)
					tray_expander.Text = new_tray_text;
			}
		}

		void handle_click_to_expand_changed ()
		{
			cancel_collapse_timer ();
			if (!Prefs.AccordionClickToExpand) {
				unowned DockController? dock = get_dock ();
				if (dock != null && dock.hide_manager != null && dock.hide_manager.Hovered) {
					// Pointer is on the dock: keep current state until pointer leaves
				} else {
					docklets_expanded = false;
					pinned_expanded = false;
					tray_expanded = false;
				}
			} else {
				docklets_expanded = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
				pinned_expanded = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
				tray_expanded = is_tray_accordion_enabled () && tray_manual_expanded;
			}
			update_expander_text ();
			refresh_separators ();
			refresh_dock_layout ();
		}

		void sync_tray_expander ()
		{
			if (tray_expander != null) {
				var old_index = internal_elements.index_of (tray_expander);
				if (old_index >= 0)
					internal_elements.remove_at (old_index);
				tray_expander.IsAttached = false;
			}

			if (!is_tray_accordion_enabled ())
				return;

			int last_tray = -1;
			for (int i = 0; i < internal_elements.size; i++) {
				if (internal_elements.get (i) is TrayDockItem)
					last_tray = i;
			}
			if (last_tray < 0)
				return;

			if (tray_expander == null) {
				tray_expander = new PinnedExpanderDockItem ();
				tray_expander.IsTrayExpander = true;
				tray_expander.Container = this;
				connect_element (tray_expander);
			}

			tray_expander.IsAttached = true;
			tray_expander.AddTime = 0;
			tray_expander.RemoveTime = 0;
			internal_elements.insert (last_tray + 1, tray_expander);

			bool show_tray_open = tray_expanded && tray_hidden_count > 0;
			if (tray_expander.Expanded != show_tray_open)
				tray_expander.Expanded = show_tray_open;
			update_expander_text ();
		}

		void sync_docklets_expander ()
		{
			if (docklets_expander != null) {
				var old_index = internal_elements.index_of (docklets_expander);
				if (old_index >= 0)
					internal_elements.remove_at (old_index);
				docklets_expander.IsAttached = false;
			}

			if (!is_docklets_accordion_enabled ())
				return;

			int last_docklet = -1;
			for (int i = 0; i < internal_elements.size; i++) {
				if (is_accordion_docklet (internal_elements.get (i)))
					last_docklet = i;
			}
			if (last_docklet < 0)
				return;

			if (docklets_expander == null) {
				docklets_expander = new PinnedExpanderDockItem ();
				docklets_expander.IsDockletExpander = true;
				docklets_expander.Container = this;
				connect_element (docklets_expander);
			}

			docklets_expander.IsAttached = true;
			docklets_expander.AddTime = 0;
			docklets_expander.RemoveTime = 0;
			internal_elements.insert (last_docklet + 1, docklets_expander);

			bool show_docklets_open = docklets_expanded && docklets_hidden_count > 0;
			if (docklets_expander.Expanded != show_docklets_open)
				docklets_expander.Expanded = show_docklets_open;
			update_expander_text ();
		}

		/**
		 * Keeps the expander item right after the last pinned app while the accordion is
		 * active (also acting as an active-accordion indicator when 0 items are hidden),
		 * and removes it when Off or when the group is empty.
		 */
		void sync_pinned_expander ()
		{
			if (pinned_expander != null) {
				var old_index = internal_elements.index_of (pinned_expander);
				if (old_index >= 0)
					internal_elements.remove_at (old_index);
				pinned_expander.IsAttached = false;
			}

			if (!is_pinned_accordion_enabled ())
				return;

			int last_pinned = -1;
			for (int i = 0; i < internal_elements.size; i++) {
				if (is_accordion_candidate (internal_elements.get (i)))
					last_pinned = i;
			}
			if (last_pinned < 0)
				return;

			if (pinned_expander == null) {
				pinned_expander = new PinnedExpanderDockItem ();
				pinned_expander.Container = this;
				connect_element (pinned_expander);
			}

			pinned_expander.IsAttached = true;
			pinned_expander.AddTime = 0;
			pinned_expander.RemoveTime = 0;
			internal_elements.insert (last_pinned + 1, pinned_expander);

			bool show_pinned_open = pinned_expanded && pinned_hidden_count > 0;
			if (pinned_expander.Expanded != show_pinned_open)
				pinned_expander.Expanded = show_pinned_open;
			update_expander_text ();
		}

		/**
		 * Collapses the Smart Pinned Accordion right away (click on the expander).
		 */
		public void collapse_pinned (bool save_latch = false)
		{
			cancel_collapse_timer ();
			pinned_drag_expanded = false;
			if (save_latch && Prefs.AccordionClickToExpand)
				Prefs.update_pinned_expanded_latch (false);
			if (!pinned_expanded)
				return;
			pinned_expanded = false;
			refresh_separators ();
			refresh_dock_layout ();
		}

		/**
		 * Re-evaluates the accordion and, only if the set of hidden apps changed, rebuilds
		 * the dock layout. Cheap enough to call on every window refresh.
		 */
		public void refresh_pinned_accordion ()
		{
			if (refreshing_pinned)
				return;

			unowned DockController? dock = get_dock ();
			if (dock == null || dock.renderer == null || dock.renderer.theme == null)
				return;

			var hidden = compute_hidden_pinned_apps ();
			bool changed = false;
			foreach (var element in internal_elements) {
				if (!is_accordion_candidate (element))
					continue;
				// An element must be attached exactly when it is not hidden
				if (element.IsAttached == hidden.contains (element)) {
					changed = true;
					break;
				}
			}
			// The expander follows the number of apps a collapse would hide
			var collapsed_count = pinned_expanded ? compute_hidden_pinned_apps (true).size : hidden.size;
			if (collapsed_count != pinned_hidden_count)
				changed = true;
			if (!changed)
				return;

			refreshing_pinned = true;
			refresh_separators ();
			refresh_dock_layout ();
			refreshing_pinned = false;
		}

		void handle_pinned_accordion_changed ()
		{
			cancel_collapse_timer ();
			pinned_drag_expanded = false;
			pinned_expanded = (is_pinned_accordion_enabled () && Prefs.AccordionClickToExpand)
				? Prefs.pinned_expanded_latch
				: false;
			refreshing_pinned = true;
			refresh_separators ();
			refresh_dock_layout ();
			refreshing_pinned = false;
		}

		void handle_icon_size_changed ()
		{
			refresh_pinned_accordion ();
			refresh_docklets_accordion ();
		}

		void handle_keep_visible_changed ()
		{
			refresh_pinned_accordion ();
			refresh_docklets_accordion ();
		}

		/**
		 * Feeds the usage tracker with the app owning the focused window and re-evaluates
		 * the accordion (an app which just started running must not stay hidden).
		 */
		void on_windows_refreshed ()
		{
			string? active_launcher = null;
			if (AbstractMain.app_instance != null) {
				active_launcher = AbstractMain.app_instance.resolve_global_active_launcher ();
			} else {
				var window_manager = WindowManager.get_default ();
				foreach (var element in internal_elements) {
					unowned ApplicationDockItem? app = (element as ApplicationDockItem);
					if (app != null && app.Launcher != "" && window_manager.app_is_active (app.Launcher)) {
						active_launcher = app.Launcher;
						break;
					}
				}
			}
			AppUsageService.get_default ().note_active_launcher (active_launcher);

			refresh_pinned_accordion ();
			refresh_docklets_accordion ();
		}

		void handle_categorize_items_changed ()
		{
			cancel_collapse_timer ();
			if (Prefs.AccordionClickToExpand) {
				docklets_expanded = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
				pinned_expanded = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
				tray_expanded = is_tray_accordion_enabled () && tray_manual_expanded;
			} else {
				docklets_expanded = false;
				pinned_expanded = false;
				tray_expanded = false;
			}
			deduplicate_items ();
			ensure_preferences_dockitem ();
			foreach (var element in internal_elements) {
				element.IsAttached = true;
				element.AddTime = 0;
				element.RemoveTime = 0;
			}
			if (!Prefs.CategorizeItems) {
				save_current_order_to (false);
				restore_order_from (Prefs.FreeDockItems);
			} else {
				save_current_order_to (true);
				if (Prefs.CategorizedDockItems.length > 0) {
					restore_order_from (Prefs.CategorizedDockItems);
				}
			}
			update_visible_elements ();

			unowned DockController? dock = get_dock ();
			// CRITICAL RENDERER READY GUARD:
			// During initial startup, add_default_provider () runs before renderer.initialize ().
			// If a category setting triggers this callback early, dock.renderer or its theme may be null.
			// Guarding against null prevents assertion failures (plank_dock_renderer_reset_buffers: assertion 'self != NULL').
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.refresh_visible_elements ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
				dock.renderer.animated_draw ();
			}
		}

		void save_current_order_to (bool is_free)
		{
			var item_list = new Gee.ArrayList<string> ();
			var seen = new Gee.HashSet<string> ();
			foreach (var element in internal_elements) {
				unowned DockItem? item = (element as DockItem);
				if (item != null && !(item is TransientDockItem) && !(item is SeparatorDockItem) && item.DockItemFilename.length > 0) {
					if (!seen.contains (item.DockItemFilename)) {
						seen.add (item.DockItemFilename);
						item_list.add (item.DockItemFilename);
					}
				}
			}
			if (item_list.size == 0)
				return;
			var serialized_items = DockPreferences.list_to_strv (item_list);
			if (is_free)
				Prefs.FreeDockItems = serialized_items;
			else
				Prefs.CategorizedDockItems = serialized_items;
		}

		void restore_order_from (string[] target_items)
		{
			if (target_items == null || target_items.length == 0)
				return;

			var ordered_elements = new Gee.ArrayList<DockElement> ();
			var remaining_elements = new Gee.ArrayList<DockElement> ();
			TrashDockItem? trash_item = null;
			var transient_items = new Gee.ArrayList<DockElement> ();
			var tray_items = new Gee.ArrayList<DockElement> ();

			for (int i = 0; i < internal_elements.size; i++) {
				var el = internal_elements.get (i);
				if (el is SeparatorDockItem || el is PinnedExpanderDockItem) {
					continue;
				} else if (el is TrashDockItem) {
					trash_item = (TrashDockItem) el;
				} else if (el is TrayDockItem) {
					tray_items.add (el);
				} else if (el is TransientDockItem) {
					transient_items.add (el);
				} else {
					remaining_elements.add (el);
				}
			}

			var seen_targets = new Gee.HashSet<string> ();
			foreach (var fn in target_items) {
				if (seen_targets.contains (fn))
					continue;
				seen_targets.add (fn);
				for (int i = 0; i < remaining_elements.size; i++) {
					var el = remaining_elements.get (i);
					unowned DockItem? item = el as DockItem;
					if (item != null && item.DockItemFilename == fn) {
						ordered_elements.add (el);
						remaining_elements.remove_at (i);
						break;
					}
				}
			}

			var rem_folders = new Gee.ArrayList<DockElement> ();
			var rem_docklets = new Gee.ArrayList<DockElement> ();
			var rem_apps = new Gee.ArrayList<DockElement> ();
			foreach (var el in remaining_elements) {
				if (el is FileDockItem)
					rem_folders.add (el);
				else if (is_docklet_element (el))
					rem_docklets.add (el);
				else
					rem_apps.add (el);
			}
			foreach (var el in rem_folders) ordered_elements.add (el);
			if (!Prefs.DockletsOnRight) {
				foreach (var el in rem_docklets) ordered_elements.add (el);
			}
			foreach (var el in rem_apps) ordered_elements.add (el);

			foreach (var el in transient_items) {
				ordered_elements.add (el);
			}

			if (Prefs.DockletsOnRight) {
				foreach (var el in rem_docklets) ordered_elements.add (el);
			}

			foreach (var el in tray_items) {
				ordered_elements.add (el);
			}

			if (trash_item != null) {
				ordered_elements.add (trash_item);
			}

			internal_elements.clear ();
			foreach (var el in ordered_elements) {
				internal_elements.add (el);
			}
		}

		Gee.ArrayList<DockElement> sort_bucket_by_target (Gee.ArrayList<DockElement> bucket, string[] targets)
		{
			var result = new Gee.ArrayList<DockElement> ();
			foreach (var fn in targets) {
				for (int i = 0; i < bucket.size; i++) {
					var el = bucket.get (i);
					unowned DockItem? item = el as DockItem;
					if (item != null && item.DockItemFilename == fn) {
						result.add (el);
						bucket.remove_at (i);
						break;
					}
				}
			}
			foreach (var el in bucket) {
				result.add (el);
			}
			return result;
		}

		public void reorder_free_items_by_category ()
		{
			cancel_collapse_timer ();
			if (Prefs != null && Prefs.AccordionClickToExpand) {
				docklets_expanded = is_docklets_accordion_enabled () && Prefs.docklets_expanded_latch;
				pinned_expanded = is_pinned_accordion_enabled () && Prefs.pinned_expanded_latch;
				tray_expanded = is_tray_accordion_enabled () && tray_manual_expanded;
			} else {
				docklets_expanded = false;
				pinned_expanded = false;
				tray_expanded = false;
			}
			deduplicate_items ();
			ensure_preferences_dockitem ();

			var folders = new Gee.ArrayList<DockElement> ();
			var docklets = new Gee.ArrayList<DockElement> ();
			DockElement? preferences_docklet = null;
			var pinned_apps = new Gee.ArrayList<DockElement> ();
			var transients = new Gee.ArrayList<DockElement> ();
			var tray_items = new Gee.ArrayList<DockElement> ();
			TrashDockItem? trash_item = null;

			for (int i = 0; i < internal_elements.size; i++) {
				var el = internal_elements.get (i);
				if (el is SeparatorDockItem || el is PinnedExpanderDockItem)
					continue;
				if (el is TrashDockItem) {
					trash_item = (TrashDockItem) el;
				} else if (el is TrayDockItem) {
					tray_items.add (el);
				} else if (el is TransientDockItem) {
					transients.add (el);
				} else if (el is FileDockItem) {
					folders.add (el);
				} else if (is_docklet_element (el)) {
					unowned DockItem? item = el as DockItem;
					if (el is PreferencesDockItem || (item != null && item.Prefs != null && item.Prefs.Launcher == "docklet://preferences")) {
						if (Prefs.dock_name == "dock1" && preferences_docklet == null)
							preferences_docklet = el;
					} else {
						docklets.add (el);
					}
				} else {
					pinned_apps.add (el);
				}
			}

			// Preserve user's relative order within each category if CategorizedDockItems exists
			if (Prefs.CategorizedDockItems != null && Prefs.CategorizedDockItems.length > 0) {
				folders = sort_bucket_by_target (folders, Prefs.CategorizedDockItems);
				docklets = sort_bucket_by_target (docklets, Prefs.CategorizedDockItems);
				pinned_apps = sort_bucket_by_target (pinned_apps, Prefs.CategorizedDockItems);
			}

			// Ordered according to user layout preferences
			var new_order = new Gee.ArrayList<DockElement> ();
			if (Prefs.AnchorAlwaysLeft && preferences_docklet != null)
				new_order.add (preferences_docklet);
			foreach (var f in folders) new_order.add (f);
			if (!Prefs.DockletsOnRight) {
				if (!Prefs.AnchorAlwaysLeft && preferences_docklet != null)
					new_order.add (preferences_docklet);
				foreach (var d in docklets) new_order.add (d);
			}
			foreach (var p in pinned_apps) new_order.add (p);
			foreach (var t in transients) new_order.add (t);
			if (Prefs.DockletsOnRight) {
				foreach (var d in docklets) new_order.add (d);
				if (!Prefs.AnchorAlwaysLeft && preferences_docklet != null)
					new_order.add (preferences_docklet);
			}
			foreach (var tr in tray_items) new_order.add (tr);
			if (trash_item != null) new_order.add (trash_item);

			internal_elements.clear ();
			foreach (var el in new_order) {
				internal_elements.add (el);
			}

			// Persist the clean sequence into FreeDockItems
			save_current_order_to (true);

			refresh_separators ();

			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.update_items ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.renderer.animated_draw ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
			}
		}

		public int get_docklet_count ()
		{
			int count = 0;
			foreach (var element in internal_elements) {
				if (is_accordion_docklet (element)) {
					count++;
				}
			}
			return count;
		}

		public DockElement? get_anchor_docklet ()
		{
			// Always anchor to the outer edge of the docklets group:
			// - Rightmost docklet when DockletsOnRight is true (so docklets expand Right -> Left)
			// - Leftmost docklet when DockletsOnRight is false (so docklets expand Left -> Right)
			if (Prefs != null && Prefs.DockletsOnRight) {
				for (int i = internal_elements.size - 1; i >= 0; i--) {
					var element = internal_elements.get (i);
					if (is_accordion_docklet (element)) {
						return element;
					}
				}
			} else {
				foreach (var element in internal_elements) {
					if (is_accordion_docklet (element)) {
						return element;
					}
				}
			}
			return null;
		}

		bool updating_visible_elements = false;

		protected override void update_visible_elements ()
		{
			unowned DockController? dock = get_dock ();
			bool can_animate_accordion = (dock != null && dock.renderer != null && dock.renderer.theme != null && visible_elements.size > 0);
			var prev_attached = new Gee.HashSet<DockElement> ();
			if (can_animate_accordion) {
				foreach (var item in visible_elements)
					prev_attached.add (item);
			}

			foreach (var item in internal_elements) {
				item.IsAttached = !(is_pinned_only () && item is TransientDockItem);
			}
			
			if (!updating_visible_elements) {
				updating_visible_elements = true;
				maintain_separator ();
				updating_visible_elements = false;
			}

			if (!Prefs.AccordionClickToExpand) {
				if (docklets_drag_expanded && is_docklets_accordion_enabled ())
					docklets_expanded = true;
				if (pinned_drag_expanded && is_pinned_accordion_enabled ())
					pinned_expanded = true;
				if (tray_drag_expanded && is_tray_accordion_enabled ())
					tray_expanded = true;
			}

			// Apply the dedicated System Tray accordion first so Auto-Fit capacity calculations
			// for Pinned Apps and Docklets see the exact resting Tray slot footprint.
			apply_tray_accordion ();

			// Apply both smart accordions deterministically before separator clean-up:
			// - When Docklet Accordion is TOP_N (fixed count), compress docklets first so
			//   Smart Accordion Auto-Fit sees exact remaining monitor capacity.
			// - Otherwise compress pinned items first so Docklet Accordion Auto-Fit only
			//   hides docklets for any remaining overflow (single pass, zero oscillation).
			if (Prefs.CategorizeItems && Prefs.DockletAccordionMode == DockPreferences.PINNED_ACCORDION_TOP_N) {
				apply_docklets_accordion ();
				apply_pinned_accordion ();
			} else {
				apply_pinned_accordion ();
				apply_docklets_accordion ();
			}

			// Clean up consecutive, leading, and trailing separators
			bool prev_was_sep = true; // Start true so any leading separator is suppressed
			SeparatorDockItem? last_sep = null;
			foreach (var element in internal_elements) {
				if (!element.IsAttached)
					continue;
				if (element is SeparatorDockItem) {
					var sep = (SeparatorDockItem) element;
					if (prev_was_sep) {
						sep.IsAttached = false;
					} else {
						prev_was_sep = true;
						last_sep = sep;
					}
				} else if (element is PinnedExpanderDockItem) {
					// PinnedExpanderDockItem draws its own trailing bar (›| / «|), so it acts as
					// the separator after the group: drop any separator right before or right
					// after it.
					if (prev_was_sep && last_sep != null) {
						last_sep.IsAttached = false;
					}
					prev_was_sep = true;
					last_sep = null;
				} else {
					prev_was_sep = false;
				}
			}
			if (prev_was_sep && last_sep != null) {
				last_sep.IsAttached = false;
			}

			if (can_animate_accordion) {
				var now = GLib.get_monotonic_time ();
				foreach (var item in internal_elements) {
					if (item is SeparatorDockItem || item is PinnedExpanderDockItem)
						continue;
					bool was_att = prev_attached.contains (item);
					if (item.IsAttached && !was_att) {
						item.AddTime = now;
						item.RemoveTime = 0;
					} else if (!item.IsAttached && was_att) {
						item.RemoveTime = now;
						item.AddTime = 0;
					}
				}
			} else {
				foreach (var item in internal_elements) {
					if (item.IsAttached)
						item.RemoveTime = 0;
				}
			}

			base.update_visible_elements ();
		}

		public void refresh_separators ()
		{
			update_visible_elements ();
			unowned DockController? dock = get_dock ();
			if (dock != null) {
				dock.refresh_visible_elements ();
			}
		}
		
		/**
		 * Keeps a real SeparatorDockItem present exactly between the pinned and
		 * temporary items, so its layout/animation is handled by the normal
		 * per-item positioning instead of derived overlay coordinates.
		/**
		 * Maintains clean grouping and dynamic separators:
		 * - Pinned items (apps, folders, docklets) are grouped on the left.
		 * - Transient (running unpinned) items are grouped in the middle.
		 * - TrashDockItem is permanently anchored at the far right.
		 * - Dynamic separators:
		 *     * With Trash:
		 *         - If transient items exist: 2 separators [Pinned] | [Transient] | [Trash]
		 *         - If no transient items:    1 separator  [Pinned] | [Trash]
		 *     * Without Trash:
		 *         - If transient items exist: 1 separator  [Pinned] | [Transient]
		 *         - If no transient items:    0 separators [Pinned]
		 */
		void maintain_separator ()
		{
			unowned DockController? dock = get_dock ();
			unowned DockItem? dragging_item = (dock != null && dock.drag_manager.InternalDragActive)
				? dock.drag_manager.DragItem : null;
			if (dragging_item != null)
				return;

			// Step 1: Collect existing separators and identify Trash item
			var existing_separators = new Gee.ArrayList<SeparatorDockItem> ();
			TrashDockItem? trash_item = null;

			for (int i = 0; i < internal_elements.size; i++) {
				var el = internal_elements.get (i);
				if (el is SeparatorDockItem) {
					existing_separators.add ((SeparatorDockItem) el);
				} else if (el is TrashDockItem) {
					trash_item = (TrashDockItem) el;
				}
			}

			// Step 2: Keep existing separators connected so they remain stable and flicker-free

			// Step 3: Anchor Trash permanently at the very end of internal_elements
			if (trash_item != null && dragging_item == null) {
				int trash_idx = internal_elements.index_of (trash_item);
				if (trash_idx >= 0 && trash_idx != internal_elements.size - 1) {
					move_element (internal_elements, trash_idx, internal_elements.size - 1);
				}
			}

			// Step 4: Categorized Grouping or Classic Plank Arrangement
			if (Prefs.CategorizeItems) {
				var orphan_transients = new Gee.ArrayList<TransientDockItem> ();
				var folders = new Gee.ArrayList<DockElement> ();
				var pinned_apps = new Gee.ArrayList<DockElement> ();
				var docklets = new Gee.ArrayList<DockElement> ();
				DockElement? preferences_docklet = null;
				var other_docklets = new Gee.ArrayList<DockElement> ();
				var transients = new Gee.ArrayList<DockElement> ();
				var tray_items = new Gee.ArrayList<DockElement> ();

				var orphan_prefs = new Gee.ArrayList<DockElement> ();
				for (int i = 0; i < internal_elements.size; i++) {
					var el = internal_elements.get (i);
					if (el is TrashDockItem || el is SeparatorDockItem || el is PinnedExpanderDockItem)
						continue;
					if (el is TrayDockItem) {
						tray_items.add (el);
					} else if (el is TransientDockItem) {
						var trans = (TransientDockItem) el;
						var win_count = WindowManager.get_default ().window_count_for_app (trans.Launcher);
						if ((win_count <= 0 && !trans.is_running ()) || (is_pinned_only () && dragging_item == null)) {
							orphan_transients.add (trans);
							continue;
						}
						if (!is_pinned_only ())
							transients.add (el);
					} else if (el is FileDockItem) {
						folders.add (el);
					} else if (is_docklet_element (el)) {
						unowned DockItem? item = el as DockItem;
						if (el is PreferencesDockItem || (item != null && item.Prefs != null && item.Prefs.Launcher == "docklet://preferences")) {
							if (Prefs.dock_name == "dock1" && preferences_docklet == null)
								preferences_docklet = el;
							else
								orphan_prefs.add (el);
						} else {
							other_docklets.add (el);
						}
					} else {
						pinned_apps.add (el);
					}
				}

				foreach (var op in orphan_prefs) {
					disconnect_element (op);
					internal_elements.remove (op);
					op.Container = null;
					if (op is DockItem)
						((DockItem) op).delete ();
				}

				if (Prefs.SystemMenuAccess == 4 && Prefs.dock_name == "dock1" && preferences_docklet == null && dragging_item == null) {
					ensure_preferences_dockitem ();
					preferences_docklet = item_for_uri ("docklet://preferences");
				}

				if (!Prefs.DockletsOnRight && !Prefs.AnchorAlwaysLeft && preferences_docklet != null)
					docklets.add (preferences_docklet);
				foreach (var od in other_docklets)
					docklets.add (od);
				if (Prefs.DockletsOnRight && !Prefs.AnchorAlwaysLeft && preferences_docklet != null)
					docklets.add (preferences_docklet);

				foreach (var orphan in orphan_transients) {
					disconnect_element (orphan);
					internal_elements.remove (orphan);
					orphan.Container = null;
					orphan.delete ();
				}

				// Build ordered non-empty category groups:
				// - AnchorAlwaysLeft: [WayPlank] | at index 0
				// - DockletsOnRight = false: Folders -> Docklets -> Pinned Apps -> Unpinned Transients -> Trash
				// - DockletsOnRight = true:  Folders -> Pinned Apps -> Unpinned Transients -> Docklets -> Trash
				var groups = new Gee.ArrayList<Gee.ArrayList<DockElement>> ();

				if (Prefs.AnchorAlwaysLeft && preferences_docklet != null) {
					var anchor_group = new Gee.ArrayList<DockElement> ();
					anchor_group.add (preferences_docklet);
					groups.add (anchor_group);
				}

				if (folders.size > 0)
					groups.add (folders);

				if (!Prefs.DockletsOnRight && docklets.size > 0)
					groups.add (docklets);

				if (pinned_apps.size > 0)
					groups.add (pinned_apps);

				if (transients.size > 0)
					groups.add (transients);

				if (Prefs.DockletsOnRight && docklets.size > 0)
					groups.add (docklets);

				if (tray_items.size > 0)
					groups.add (tray_items);

				if (trash_item != null) {
					var trash_group = new Gee.ArrayList<DockElement> ();
					trash_group.add (trash_item);
					groups.add (trash_group);
				}

				// Rebuild internal_elements with dynamic separators between adjacent non-empty groups
				internal_elements.clear ();
				int sep_pool_idx = 0;
				for (int g = 0; g < groups.size; g++) {
					if (g > 0) {
						SeparatorDockItem sep;
						if (sep_pool_idx < existing_separators.size) {
							sep = existing_separators.get (sep_pool_idx++);
						} else {
							sep = new SeparatorDockItem ();
							sep.Container = this;
							connect_element (sep);
						}
						sep.AddTime = 0;
						sep.RemoveTime = 0;
						sep.IsAttached = true;
						internal_elements.add (sep);
					}
					foreach (var item in groups.get (g)) {
						internal_elements.add (item);
					}
				}

				// Clean up any remaining unused separators in the pool to prevent leaks
				while (sep_pool_idx < existing_separators.size) {
					var unused_sep = existing_separators.get (sep_pool_idx++);
					disconnect_element (unused_sep);
					unused_sep.Container = null;
					unused_sep.cleanup ();
				}
				return;
			}

			// Step 4b (Classic / Free Mode): Deterministic grouping of [Preferences] | Pinned | [Transient] | [Tray] | [Trash]
			DockElement? preferences_item = null;
			var pinned = new Gee.ArrayList<DockElement> ();
			var transients = new Gee.ArrayList<DockElement> ();
			var tray_items = new Gee.ArrayList<DockElement> ();
			var orphan_transients = new Gee.ArrayList<TransientDockItem> ();

			var orphan_prefs = new Gee.ArrayList<DockElement> ();
			for (int i = 0; i < internal_elements.size; i++) {
				var el = internal_elements.get (i);
				if (el is SeparatorDockItem || el is TrashDockItem || el is PinnedExpanderDockItem)
					continue;
				if (el is TrayDockItem) {
					tray_items.add (el);
				} else if (el is TransientDockItem) {
					var trans = (TransientDockItem) el;
					var win_count = WindowManager.get_default ().window_count_for_app (trans.Launcher);
					if ((win_count <= 0 && !trans.is_running () || is_pinned_only ()) && dragging_item == null) {
						orphan_transients.add (trans);
						continue;
					}
					if (!is_pinned_only ())
						transients.add (el);
				} else {
					unowned DockItem? item = el as DockItem;
					if (el is PreferencesDockItem || (item != null && item.Prefs != null && item.Prefs.Launcher == "docklet://preferences")) {
						if (Prefs.dock_name == "dock1" && preferences_item == null) {
							preferences_item = el;
							if (!Prefs.AnchorAlwaysLeft)
								pinned.add (el);
						} else {
							orphan_prefs.add (el);
						}
					} else {
						pinned.add (el);
					}
				}
			}

			foreach (var op in orphan_prefs) {
				disconnect_element (op);
				internal_elements.remove (op);
				op.Container = null;
				if (op is DockItem)
					((DockItem) op).delete ();
			}

			if (Prefs.SystemMenuAccess == 4 && Prefs.dock_name == "dock1" && preferences_item == null && dragging_item == null) {
				ensure_preferences_dockitem ();
				preferences_item = item_for_uri ("docklet://preferences");
				if (preferences_item != null && !Prefs.AnchorAlwaysLeft)
					pinned.insert (0, preferences_item);
			}

			foreach (var orphan in orphan_transients) {
				disconnect_element (orphan);
				internal_elements.remove (orphan);
				orphan.Container = null;
				orphan.delete ();
			}

			internal_elements.clear ();
			int sep_pool_idx = 0;

			// 1. Anchor Preferences strictly at index 0 when AnchorAlwaysLeft is enabled
			if (Prefs.AnchorAlwaysLeft && preferences_item != null)
				internal_elements.add (preferences_item);

			// 2. Add separator after Preferences anchor only if there are other items following it
			if (Prefs.AnchorAlwaysLeft && preferences_item != null && (pinned.size > 0 || transients.size > 0)) {
				SeparatorDockItem sep;
				if (sep_pool_idx < existing_separators.size) {
					sep = existing_separators.get (sep_pool_idx++);
				} else {
					sep = new SeparatorDockItem ();
					sep.Container = this;
					connect_element (sep);
				}
				sep.AddTime = 0;
				sep.RemoveTime = 0;
				sep.IsAttached = true;
				internal_elements.add (sep);
			}

			// 3. Add all user pinned items (preserving free-placement sequence)
			foreach (var p in pinned)
				internal_elements.add (p);

			// 4. Core separator between Pinned and Transients (unpinned running apps)
			if (pinned.size > 0 && transients.size > 0) {
				SeparatorDockItem sep;
				if (sep_pool_idx < existing_separators.size) {
					sep = existing_separators.get (sep_pool_idx++);
				} else {
					sep = new SeparatorDockItem ();
					sep.Container = this;
					connect_element (sep);
				}
				sep.AddTime = 0;
				sep.RemoveTime = 0;
				sep.IsAttached = true;
				internal_elements.add (sep);
			}

			// 5. Add unpinned running apps
			foreach (var t in transients)
				internal_elements.add (t);

			// 5b. Dedicated rightmost System Tray group (before Trash)
			if (tray_items.size > 0 && (pinned.size > 0 || transients.size > 0 || preferences_item != null)) {
				SeparatorDockItem sep;
				if (sep_pool_idx < existing_separators.size) {
					sep = existing_separators.get (sep_pool_idx++);
				} else {
					sep = new SeparatorDockItem ();
					sep.Container = this;
					connect_element (sep);
				}
				sep.AddTime = 0;
				sep.RemoveTime = 0;
				sep.IsAttached = true;
				internal_elements.add (sep);
			}
			foreach (var tr in tray_items)
				internal_elements.add (tr);

			// 6. Core separator before Trash
			if (trash_item != null && (pinned.size > 0 || transients.size > 0 || tray_items.size > 0 || preferences_item != null)) {
				SeparatorDockItem sep;
				if (sep_pool_idx < existing_separators.size) {
					sep = existing_separators.get (sep_pool_idx++);
				} else {
					sep = new SeparatorDockItem ();
					sep.Container = this;
					connect_element (sep);
				}
				sep.AddTime = 0;
				sep.RemoveTime = 0;
				sep.IsAttached = true;
				internal_elements.add (sep);
			}

			// 7. Add Trash at the end
			if (trash_item != null)
				internal_elements.add (trash_item);

			// Clean up any remaining unused separators in the pool to prevent leaks
			while (sep_pool_idx < existing_separators.size) {
				var unused_sep = existing_separators.get (sep_pool_idx++);
				disconnect_element (unused_sep);
				unused_sep.Container = null;
				unused_sep.cleanup ();
			}
		}

		public override void prepare ()
		{
			base.prepare ();

			var favs = new Gee.ArrayList<string> ();

			foreach (var element in internal_elements) {
				unowned ApplicationDockItem? item = (element as ApplicationDockItem);
				if (item != null)
					favs.add (item.Launcher);
			}

			Matcher.get_default ().set_favorites (favs);
		}

		public override bool is_pinned_only ()
		{
			return Prefs.PinnedOnly || Prefs.dock_name != "dock1";
		}

		protected override void app_opened (string app_id)
		{
			if (Hal.Windows.has_state () || is_pinned_only ())
				return;

			unowned ApplicationDockItem? found = item_for_application_id (app_id);
			if (found != null) {
				return;
			}

			// Resolve the corresponding launcher URI via HAL to create the transient icon on the fly
			string resolved_uri = Hal.Apps.resolve_launcher_uri (app_id);
			if (resolved_uri != "") {
				var new_item = new TransientDockItem.with_launcher (resolved_uri);
				add (new_item);
			}
		}

		public override bool is_current_workspace_only ()
		{
			return Hal.Capabilities.supports_workspace_filtering && Prefs != null && Prefs.CurrentWorkspaceOnly;
		}

		void handle_setting_changed ()
		{
			WindowManager.get_default ().filter_current_workspace = is_current_workspace_only ();
			sync_compositor_windows ();
			update_visible_elements ();

			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.refresh_visible_elements ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
				dock.renderer.animated_draw ();
			}
		}

		void handle_pinned_only_changed ()
		{
			sync_compositor_windows ();
			update_visible_elements ();

			unowned DockController? dock = get_dock ();
			if (dock != null && dock.renderer != null && dock.renderer.theme != null) {
				dock.refresh_visible_elements ();
				dock.position_manager.update (dock.renderer.theme);
				dock.renderer.reset_buffers ();
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.set_input_mask ();
				}
				dock.renderer.animated_draw ();
			}
		}

		protected override void connect_element (DockElement element)
		{
			base.connect_element (element);

			unowned DockItem? ditem = (element as DockItem);
			if (ditem != null && ditem.Prefs != null)
				ditem.Prefs.notify["KeepVisible"].connect (handle_keep_visible_changed);

			unowned ApplicationDockItem? appitem = (element as ApplicationDockItem);
			if (appitem != null) {
				appitem.pin_launcher.connect (pin_item);
			}
		}

		protected override void disconnect_element (DockElement element)
		{
			base.disconnect_element (element);

			unowned DockItem? ditem = (element as DockItem);
			if (ditem != null && ditem.Prefs != null)
				ditem.Prefs.notify["KeepVisible"].disconnect (handle_keep_visible_changed);

			unowned ApplicationDockItem? appitem = (element as ApplicationDockItem);
			if (appitem != null) {
				appitem.pin_launcher.disconnect (pin_item);
			}
		}

		public void pin_item (DockItem item)
		{
			if (!internal_elements.contains (item))
				return;

			unowned ApplicationDockItem? app_item = (item as ApplicationDockItem);
			if (app_item == null)
				return;

			delay_items_monitor ();

			DockItem? newly_pinned_item = null;
			if (item is TransientDockItem) {
				var dockitem_file = Factory.item_factory.make_dock_item (item.Launcher, LaunchersDir);
				if (dockitem_file != null) {
					var new_item = new ApplicationDockItem.with_dockitem_file (dockitem_file);
					item.copy_values_to (new_item);
					if (item.Prefs.CustomIcon != "")
						new_item.Prefs.CustomIcon = item.Prefs.CustomIcon;
					if (item.Prefs.BrowserProfile != "")
						new_item.Prefs.BrowserProfile = item.Prefs.BrowserProfile;
					replace (new_item, item);
					newly_pinned_item = new_item;
				}
			} else {
				unowned DockController? dock_ctrl = get_dock ();
				if (dock_ctrl != null && dock_ctrl.drag_manager != null && !dock_ctrl.drag_manager.InternalDragActive) {
					resume_items_monitor ();
					dock_ctrl.drag_manager.remove_item_with_effect (item, false, dock_ctrl.position_manager.IconSize);
					return;
				}

				var launcher_uri = item.Launcher;
				var win_count = WindowManager.get_default ().window_count_for_app (item.Launcher);
				bool still_running = (win_count > 0);
				if (internal_elements.contains (item))
					remove (item);
				item.delete ();
				
				// Re-add as a temporary item only if the app has active open windows or running process
				if (still_running) {
					DockElement? trash_target = null;
					foreach (var el in internal_elements) {
						if (el is TrashDockItem) {
							trash_target = el;
							break;
						}
					}
					var new_item = new TransientDockItem.with_launcher (launcher_uri);
					add (new_item, trash_target);
				}
			}

			resume_items_monitor ();
			refresh_separators ();
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			unowned DockController? dock = get_dock ();
			if (dock != null) {
				if (newly_pinned_item != null && dock.drag_manager != null)
					dock.drag_manager.schedule_or_animate_item_pin (newly_pinned_item);
				dock.schedule_serialize_item_positions ();
			}
		}

		public Gee.ArrayList<FileDockItem> get_folder_items ()
		{
			var list = new Gee.ArrayList<FileDockItem> ();
			foreach (var el in internal_elements) {
				unowned FileDockItem? f = el as FileDockItem;
				if (f != null && f.is_directory ())
					list.add (f);
			}
			return list;
		}

		static bool is_launcher_pinned_on_any_dock_bar (string launcher_uri)
		{
			if (launcher_uri == "" || !Paths.AppConfigFolder.query_exists ())
				return false;
			try {
				var d_enum = Paths.AppConfigFolder.enumerate_children (FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NONE);
				FileInfo? d_info = null;
				while ((d_info = d_enum.next_file ()) != null) {
					var l_dir = Paths.AppConfigFolder.get_child (d_info.get_name ()).get_child ("launchers");
					if (!l_dir.query_exists ())
						continue;
					var l_enum = l_dir.enumerate_children (FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NONE);
					FileInfo? l_info = null;
					while ((l_info = l_enum.next_file ()) != null) {
						if (!l_info.get_name ().has_suffix (".dockitem"))
							continue;
						var item_file = l_dir.get_child (l_info.get_name ());
						string? item_path = item_file.get_path ();
						if (item_path == null)
							continue;
						var kf = new KeyFile ();
						try {
							kf.load_from_file (item_path, KeyFileFlags.NONE);
							if (kf.has_key ("PlankDockItemPreferences", "Launcher")) {
								string cand = kf.get_string ("PlankDockItemPreferences", "Launcher");
								if (cand != null && DockItemProvider.uri_matches (cand, launcher_uri)) {
									try { l_enum.close (null); } catch { }
									try { d_enum.close (null); } catch { }
									return true;
								}
							}
						} catch { }
					}
					try { l_enum.close (null); } catch { }
				}
				try { d_enum.close (null); } catch { }
			} catch { }
			return false;
		}

		void sync_dock_layout_after_mutation ()
		{
			refresh_separators ();
			unowned DockController? dock = get_dock ();
			if (dock != null) {
				if (dock.renderer != null && dock.renderer.theme != null) {
					dock.update_items ();
					dock.position_manager.update (dock.renderer.theme);
					dock.renderer.reset_buffers ();
					dock.renderer.animated_draw ();
				}
				dock.schedule_serialize_item_positions ();
				if (dock.window != null) {
					dock.window.update_size_and_position ();
					dock.window.update_icon_regions ();
					dock.window.set_input_mask ();
				}
			}
		}

		public bool move_pinned_item_to_folder (ApplicationDockItem app_item, FileDockItem? folder_item, GLib.File? explicit_dest_dir = null)
		{
			if (Prefs.LockItems || app_item == null || app_item.is_window () || !app_item.has_executable_launcher ())
				return false;

			bool is_transient = (app_item is TransientDockItem);

			GLib.File? target_dir = explicit_dest_dir;
			if (target_dir == null && folder_item != null && folder_item.is_directory ())
				target_dir = folder_item.OwnedFile;
			if (target_dir == null || !target_dir.query_exists ())
				return false;

			string launcher_uri = (app_item.Launcher != null) ? app_item.Launcher : "";
			if (launcher_uri == "")
				return false;

			string resolved = Hal.Apps.resolve_launcher_uri (launcher_uri);
			if (resolved == "")
				resolved = launcher_uri;

			GLib.File src_file = resolved.has_prefix ("file://")
				? File.new_for_uri (resolved)
				: (Path.is_absolute (resolved) ? File.new_for_path (resolved) : File.new_for_commandline_arg (resolved));

			var dst_file = Hal.Apps.copy_launcher_to_directory (src_file, target_dir);
			if (dst_file == null)
				return false;

			string dst_uri = dst_file.get_uri ();
			CustomNameService.get_default ().transfer_custom_name (launcher_uri, dst_uri);
			string custom_icon = CustomIconService.get_default ().get_custom_icon (launcher_uri);
			if (custom_icon == "" && app_item.Prefs.CustomIcon != "")
				custom_icon = app_item.Prefs.CustomIcon;
			if (custom_icon != "") {
				CustomIconService.get_default ().set_custom_icon (dst_uri, custom_icon);
				if (launcher_uri.strip ().down () != dst_uri.strip ().down ())
					CustomIconService.get_default ().set_custom_icon (launcher_uri, "");
			}

			delay_items_monitor ();

			if (internal_elements.contains (app_item))
				remove (app_item);
			if (!is_transient)
				app_item.delete ();

			var synth_dirs = Hal.Apps.discover_launcher_dirs ();
			bool in_synth_dir = (synth_dirs.size > 0 && src_file.get_parent () != null && src_file.get_parent ().equal (synth_dirs[0]));
			if (in_synth_dir && !src_file.equal (dst_file)
				&& Hal.Apps.is_synthetic_launcher (launcher_uri)
				&& !is_launcher_pinned_on_any_dock_bar (launcher_uri))
				Hal.Apps.delete_synthetic_launcher (launcher_uri, true);

			ApplicationDiscovery.get_default ().refresh_index_now ();

			DockPreferences.allow_disk_writes_after_user_action ();
			if (folder_item != null) {
				folder_item.refresh_launchers ();
				folder_item.ClickedAnimation = AnimationType.BOUNCE;
				folder_item.LastClicked = GLib.get_monotonic_time ();
				unowned DefaultApplicationDockItemProvider? f_prov = folder_item.Container as DefaultApplicationDockItemProvider;
				if (f_prov != null && f_prov != this)
					f_prov.sync_dock_layout_after_mutation ();
			}

			resume_items_monitor ();
			sync_compositor_windows ();
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			sync_dock_layout_after_mutation ();
			return true;
		}

		public bool move_folder_launcher_to_dock (GLib.File folder_launcher, FileDockItem? source_folder = null, DockItem? target_anchor = null, bool from_drag = false)
		{
			if (Prefs.LockItems || folder_launcher == null || !folder_launcher.query_exists ())
				return false;

			var pin_file = Hal.Apps.relocate_launcher_for_dock_pin (folder_launcher);
			if (pin_file == null)
				return false;

			string pin_uri = pin_file.get_uri ();
			CustomNameService.get_default ().transfer_custom_name (folder_launcher.get_uri (), pin_uri);
			CustomIconService.get_default ().transfer_custom_icon (folder_launcher.get_uri (), pin_uri);

			unowned DockItem? existing = item_for_uri (pin_uri);
			if (existing is TransientDockItem && existing.Prefs != null && existing.Prefs.Launcher != pin_uri)
				existing.Prefs.Launcher = pin_uri;

			bool pinned_ok = true;
			if (!item_exists_for_uri (pin_uri)) {
				pinned_ok = add_item_with_uri (pin_uri, target_anchor);
			} else if (target_anchor != null) {
				unowned DockItem? already = item_for_uri (pin_uri);
				if (already != null && already != target_anchor && internal_elements.contains (target_anchor))
					move_to (already, target_anchor);
			}

			if (!pinned_ok)
				return false;

			if (!folder_launcher.equal (pin_file)) {
				try {
					folder_launcher.delete (null);
				} catch { }
			}

			if (source_folder != null)
				source_folder.refresh_launchers ();

			ApplicationDiscovery.get_default ().refresh_index_now ();
			sync_compositor_windows ();
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			sync_dock_layout_after_mutation ();
			unowned DockController? pin_dock = get_dock ();
			if (pin_dock != null && pin_dock.drag_manager != null)
				pin_dock.drag_manager.animate_item_pin (item_for_uri (pin_uri), from_drag);
			return true;
		}

		public bool pin_folder_directory (GLib.File folder_dir, string display_name = "")
		{
			if (Prefs.LockItems || folder_dir == null)
				return false;

			if (!Hal.Apps.ensure_launcher_folder (folder_dir, display_name, ""))
				return false;

			string folder_uri = folder_dir.get_uri ();
			if (item_exists_for_uri (folder_uri)) {
				unowned FileDockItem? existing_f = item_for_uri (folder_uri) as FileDockItem;
				if (existing_f != null)
					existing_f.refresh_launchers ();
				return true;
			}

			DockItem? target_anchor = null;
			int last_folder_idx = -1;
			for (int i = 0; i < internal_elements.size; i++) {
				if (internal_elements.get (i) is FileDockItem)
					last_folder_idx = i;
			}
			if (last_folder_idx >= 0) {
				for (int i = last_folder_idx + 1; i < internal_elements.size; i++) {
					var cand = internal_elements.get (i) as DockItem;
					if (cand != null && !(cand is SeparatorDockItem) && !(cand is PinnedExpanderDockItem)) {
						target_anchor = cand;
						break;
					}
				}
			} else {
				for (int i = 0; i < internal_elements.size; i++) {
					var cand = internal_elements.get (i) as DockItem;
					if (cand == null || cand is SeparatorDockItem || cand is PinnedExpanderDockItem
						|| cand is PreferencesDockItem || (cand.Prefs != null && cand.Prefs.Launcher == "docklet://preferences"))
						continue;
					target_anchor = cand;
					break;
				}
			}

			bool added = add_item_with_uri (folder_uri, target_anchor);
			if (added) {
				ApplicationDiscovery.get_default ().refresh_index_now ();
				sync_dock_layout_after_mutation ();
				unowned DockController? folder_dock = get_dock ();
				if (folder_dock != null && folder_dock.drag_manager != null)
					folder_dock.drag_manager.animate_item_pin (item_for_uri (folder_uri));
			}
			return added;
		}

		public bool move_item_to_other_dock (DockItem? src_item, DockController? dest_dock, DockItem? target_anchor = null)
		{
			if (src_item == null || dest_dock == null || Prefs.LockItems || dest_dock.prefs == null || dest_dock.prefs.LockItems)
				return false;
			if (src_item is SeparatorDockItem || src_item is PinnedExpanderDockItem
				|| src_item is TrashDockItem || src_item is TrayDockItem || src_item is PlankDockItem || src_item is PreferencesDockItem
				|| (src_item.Prefs != null && src_item.Prefs.Launcher == "docklet://preferences"))
				return false;

			unowned DefaultApplicationDockItemProvider? dest_prov = dest_dock.default_provider as DefaultApplicationDockItemProvider;
			if (dest_prov == null || dest_prov == this)
				return false;

			string uri = src_item.Launcher ?? "";
			if (uri == "")
				return false;

			DockPreferences.allow_disk_writes_after_user_action ();

			// Cross-dock pinning: dragging an unpinned running TransientDockItem from dock A onto dock B pins it onto dock B
			if (src_item is TransientDockItem) {
				if (!dest_prov.item_exists_for_uri (uri)) {
					if (!dest_prov.add_item_with_uri (uri, target_anchor))
						return false;
				} else if (target_anchor != null) {
					unowned DockItem? ex = dest_prov.item_for_uri (uri);
					if (ex != null && ex != target_anchor && dest_prov.Elements.contains (target_anchor))
						dest_prov.move_to (ex, target_anchor);
				}
				dest_prov.sync_compositor_windows ();
				dest_prov.sync_dock_layout_after_mutation ();
				if (dest_dock.drag_manager != null)
					dest_dock.drag_manager.animate_item_pin (dest_prov.item_for_uri (uri), true);
				sync_compositor_windows ();
				if (AbstractMain.app_instance != null)
					AbstractMain.app_instance.sync_windows_across_all_docks ();
				sync_dock_layout_after_mutation ();
				return true;
			}

			bool was_folder = (src_item is FileDockItem);
			bool placed_on_dest = false;

			if (!dest_prov.item_exists_for_uri (uri)) {
				string src_fname = src_item.DockItemFilename;
				if (src_fname != "" && LaunchersDir != null && dest_prov.LaunchersDir != null) {
					var src_file = LaunchersDir.get_child (src_fname);
					if (src_file.query_exists ()) {
						Paths.ensure_directory_exists (dest_prov.LaunchersDir);
						var dest_file = dest_prov.LaunchersDir.get_child (src_fname);
						if (dest_file.query_exists ()) {
							string stem = src_fname.has_suffix (".dockitem")
								? src_fname.substring (0, src_fname.length - ".dockitem".length)
								: src_fname;
							int n = 2;
							while (dest_file.query_exists ()) {
								dest_file = dest_prov.LaunchersDir.get_child ("%s-%d.dockitem".printf (stem, n));
								n++;
							}
						}
						dest_prov.delay_items_monitor ();
						try {
							src_file.copy (dest_file, FileCopyFlags.OVERWRITE, null, null);
							var prev_factory_dir = Factory.item_factory.launchers_dir;
							Factory.item_factory.launchers_dir = dest_prov.LaunchersDir;
							var cloned_el = Factory.item_factory.make_element (dest_file);
							Factory.item_factory.launchers_dir = prev_factory_dir;
							var cloned_item = cloned_el as DockItem;
							if (cloned_item != null) {
								unowned DockItem? pre_trans = dest_prov.item_for_uri (uri);
								if (pre_trans is TransientDockItem)
									dest_prov.remove (pre_trans);
								dest_prov.add (cloned_item, target_anchor);
								placed_on_dest = true;
							} else {
								try { dest_file.delete (null); } catch { }
							}
						} catch { }
						dest_prov.resume_items_monitor ();
					}
				}
				if (!placed_on_dest)
					placed_on_dest = dest_prov.add_item_with_uri (uri, target_anchor);
			} else {
				placed_on_dest = true;
				if (target_anchor != null) {
					unowned DockItem? existing = dest_prov.item_for_uri (uri);
					if (existing != null && existing != target_anchor && dest_prov.Elements.contains (target_anchor))
						dest_prov.move_to (existing, target_anchor);
				}
			}

			if (!placed_on_dest)
				return false;

			delay_items_monitor ();
			if (internal_elements.contains (src_item))
				remove (src_item);
			src_item.delete ();
			resume_items_monitor ();

			if (was_folder)
				ApplicationDiscovery.get_default ().refresh_index_now ();

			dest_prov.sync_compositor_windows ();
			dest_prov.sync_dock_layout_after_mutation ();
			if (dest_dock.drag_manager != null)
				dest_dock.drag_manager.animate_item_pin (dest_prov.item_for_uri (uri), true);
			sync_compositor_windows ();
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			sync_dock_layout_after_mutation ();
			return true;
		}
	}
}
