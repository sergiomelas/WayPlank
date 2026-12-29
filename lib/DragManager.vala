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
	 * Handles all of the drag'n'drop events for a dock.
	 */
	public class DragManager : GLib.Object
	{
		weak DockController? _controller = null;
		public weak DockController controller {
			private get { return _controller; }
			construct { _controller = value; }
		}
		bool is_initialized = false;
		bool is_cleaned_up = false;
		
		public bool InternalDragActive { get; private set; default = false; }

		/**
		 * True once an internal drag has moved along the dock past another item
		 * (reorder intent). Accordions only expand for internal drags after this,
		 * so dragging a visible icon straight off the dock to remove it does not
		 * expose every hidden pinned app / docklet.
		 */
		public bool InternalReorderIntent { get; private set; default = false; }

		int drag_origin_x = 0;
		int drag_origin_y = 0;
		bool drag_origin_set = false;

		public bool RemovalActive { get; private set; default = false; }

		public bool PinAnimationActive { get; private set; default = false; }

		public string PendingRemovalLauncher { get; private set; default = ""; }

		public DockItem? DragItem { get; private set; default = null; }
		
		public bool DragNeedsCheck { get; private set; default = true; }
		
		public bool ExternalDragOverTrash { get; private set; default = false; }

		bool external_drag_active = false;
		public bool ExternalDragActive {
			get { return external_drag_active; }
			private set {
				if (external_drag_active == value)
					return;
				external_drag_active = value;
				
				if (!value) {
					ExternalDragOverTrash = false;
					drag_known = false;
					drag_data = null;
					drag_data_requested = false;
					drop_was_directly_on_item = false;
					DragNeedsCheck = true;
				}
				if (controller != null && controller.window != null)
					controller.window.set_input_mask ();
			}
		}
		
		bool dropped_on_target = false;
		bool left_dock_during_drag = false;
		bool is_outside_dock = false;
		bool reposition_mode = false;
		public bool RepositionMode {
			get { return reposition_mode; }
			private set {
				if (reposition_mode == value)
					return;
				reposition_mode = value;
				
				if (reposition_mode)
					disable_drag_to (controller.window);
				else
					enable_drag_to (controller.window);
			}
		}
		
		bool drag_canceled = false;
		bool drag_known = false;
		bool drag_data_requested = false;
		uint marker = 0U;
		uint drag_hover_timer_id = 0U;
		uint drag_leave_idle_id = 0U;
		uint external_drop_timeout_id = 0U;
		uint spring_hover_timer_id = 0U;
		uint drag_button_watchdog_id = 0U;
		DockItem? spring_hover_target = null;

		void cancel_drag_watchdog ()
		{
			if (drag_button_watchdog_id > 0U) {
				GLib.Source.remove (drag_button_watchdog_id);
				drag_button_watchdog_id = 0U;
			}
		}

		void start_drag_watchdog ()
		{
			cancel_drag_watchdog ();
			drag_button_watchdog_id = GLib.Timeout.add (80, () => {
				if (is_cleaned_up || !InternalDragActive || controller == null || controller.window == null) {
					drag_button_watchdog_id = 0U;
					return GLib.Source.REMOVE;
				}
				var gdk_win = controller.window.get_window ();
				var display = controller.window.get_display ();
				var seat = (display != null) ? display.get_default_seat () : null;
				var pointer = (seat != null) ? seat.get_pointer () : null;
				if (gdk_win == null || pointer == null)
					return GLib.Source.CONTINUE;

				int lx = 0, ly = 0;
				Gdk.ModifierType mask = 0;
				gdk_win.get_device_position (pointer, out lx, out ly, out mask);
				if ((mask & Gdk.ModifierType.BUTTON1_MASK) == 0) {
					drag_button_watchdog_id = 0U;
					var cursor_rect = controller.position_manager.get_cursor_region ();
					if (lx < cursor_rect.x || lx > cursor_rect.x + cursor_rect.width
						|| ly < cursor_rect.y || ly > cursor_rect.y + cursor_rect.height) {
						is_outside_dock = true;
						left_dock_during_drag = true;
						drag_canceled = false;
					}
					var ctx = active_drag_context;
					if (ctx != null)
						drag_end (controller.window, ctx);
					return GLib.Source.REMOVE;
				}
				return GLib.Source.CONTINUE;
			});
		}

		void cancel_drag_timers ()
		{
			if (drag_hover_timer_id > 0U) {
				GLib.Source.remove (drag_hover_timer_id);
				drag_hover_timer_id = 0U;
			}
			if (drag_leave_idle_id > 0U) {
				GLib.Source.remove (drag_leave_idle_id);
				drag_leave_idle_id = 0U;
			}
			if (external_drop_timeout_id > 0U) {
				GLib.Source.remove (external_drop_timeout_id);
				external_drop_timeout_id = 0U;
			}
		}
		
		Gee.ArrayList<string>? drag_data = null;
		
		int window_scale_factor = 1;
		ulong drag_item_redraw_handler_id = 0UL;
		// CRITICAL MEMORY SAFETY GUARD (DO NOT CHANGE TO WEAK):
		// Use strong references here with explicit null resets in drag_end ().
		// Using 'weak' references causes dangling pointer / use-after-free crashes if items
		// or windows are modified/destroyed while dragging.
		Gdk.DragContext? active_drag_context = null;
		DockItem? pending_drag_item = null;
		DockItem? drop_target_item = null;
		bool drop_was_directly_on_item = false;
		bool last_hovered_trash = false;
		bool internal_drop_handled_externally = false;
		bool hovered_item_handler_connected = false;

		static DragManager? active_drag_owner;

		public void mark_internal_drop_handled ()
		{
			internal_drop_handled_externally = true;
		}

		public DragManager? get_peer_dock_drag ()
		{
			return find_peer_dock_drag ();
		}

		DragManager? find_peer_dock_drag ()
		{
			var src_mgr = active_drag_owner;
			if (src_mgr == null || src_mgr == this || !src_mgr.InternalDragActive || src_mgr.DragItem == null)
				return null;
			return src_mgr;
		}

		public bool should_expand_drop_gap (DockItem item)
		{
			if (!ExternalDragActive || ExternalDragOverTrash || controller.prefs.LockItems)
				return false;
			if (item is PlaceholderDockItem)
				return false;

			var peer_mgr = find_peer_dock_drag ();
			if (peer_mgr != null && peer_mgr.DragItem != null) {
				if (peer_mgr.DragItem is TrayDockItem)
					return false;
				if (controller.prefs.CategorizeItems) {
					var item_cat = get_drag_category (item);
					if (peer_mgr.DragItem is FileDockItem)
						return (item_cat == DragCategory.FOLDER);
					if (DefaultApplicationDockItemProvider.is_docklet_element (peer_mgr.DragItem))
						return (item_cat == DragCategory.DOCKLET);
					if (peer_mgr.DragItem is ApplicationDockItem)
						return (item_cat == DragCategory.APP);
				}
			}

			if (FolderMenuWindow.has_active_folder_drag () && controller.prefs.CategorizeItems)
				return (get_drag_category (item) == DragCategory.APP);

			return true;
		}

		unowned DockItem? resolve_peer_drop_anchor (DockItem dragged_item, DockItem? hovered_drop_item)
		{
			unowned DefaultApplicationDockItemProvider? app_prov = controller.default_provider as DefaultApplicationDockItemProvider;
			if (app_prov == null)
				return null;

			unowned DockItem? target_anchor = null;
			if (hovered_drop_item != null && hovered_drop_item.Container == app_prov
				&& !(hovered_drop_item is TrashDockItem) && !(hovered_drop_item is TrayDockItem) && !(hovered_drop_item is PlaceholderDockItem))
				target_anchor = hovered_drop_item;
			else if (controller.renderer != null)
				target_anchor = controller.position_manager.get_nearest_item_at (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y, app_prov);
			if (target_anchor == null)
				target_anchor = controller.position_manager.get_current_target_item (app_prov);
			if (target_anchor is PlaceholderDockItem)
				target_anchor = null;

			if (target_anchor is SeparatorDockItem || target_anchor is PinnedExpanderDockItem) {
				int sep_idx = app_prov.Elements.index_of (target_anchor);
				target_anchor = null;
				if (sep_idx >= 0) {
					for (int i = sep_idx + 1; i < app_prov.Elements.size; i++) {
						var el = app_prov.Elements.get (i) as DockItem;
						if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
							target_anchor = el;
							break;
						}
					}
				}
			}

			if (!controller.prefs.CategorizeItems) {
				if (target_anchor is TrashDockItem)
					return target_anchor;
				return target_anchor;
			}

			if (dragged_item is FileDockItem) {
				if (!(target_anchor is FileDockItem)) {
					int last_folder_idx = -1;
					for (int i = 0; i < app_prov.Elements.size; i++) {
						if (app_prov.Elements.get (i) is FileDockItem)
							last_folder_idx = i;
					}
					target_anchor = null;
					if (last_folder_idx >= 0) {
						for (int i = last_folder_idx + 1; i < app_prov.Elements.size; i++) {
							var el = app_prov.Elements.get (i) as DockItem;
							if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
								target_anchor = el;
								break;
							}
						}
					} else {
						for (int i = 0; i < app_prov.Elements.size; i++) {
							var el = app_prov.Elements.get (i) as DockItem;
							if (el == null || el is SeparatorDockItem || el is PinnedExpanderDockItem
								|| el is PreferencesDockItem || (el.Prefs != null && el.Prefs.Launcher == "docklet://preferences"))
								continue;
							target_anchor = el;
							break;
						}
					}
				}
			} else if (DefaultApplicationDockItemProvider.is_docklet_element (dragged_item)) {
				if (target_anchor == null || !DefaultApplicationDockItemProvider.is_docklet_element (target_anchor)) {
					int last_docklet_idx = -1;
					for (int i = 0; i < app_prov.Elements.size; i++) {
						var el = app_prov.Elements.get (i);
						if (DefaultApplicationDockItemProvider.is_docklet_element (el) && !(el is PreferencesDockItem))
							last_docklet_idx = i;
					}
					target_anchor = null;
					if (last_docklet_idx >= 0) {
						for (int i = last_docklet_idx + 1; i < app_prov.Elements.size; i++) {
							var el = app_prov.Elements.get (i) as DockItem;
							if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
								target_anchor = el;
								break;
							}
						}
					} else if (controller.prefs.DockletsOnRight) {
						foreach (var el in app_prov.Elements) {
							if (el is TrayDockItem || el is TrashDockItem) {
								target_anchor = el as DockItem;
								break;
							}
						}
					} else {
						for (int i = 0; i < app_prov.Elements.size; i++) {
							var el = app_prov.Elements.get (i) as DockItem;
							if (el == null || el is SeparatorDockItem || el is PinnedExpanderDockItem
								|| el is PreferencesDockItem || el is FileDockItem || el is TrayDockItem)
								continue;
							target_anchor = el;
							break;
						}
					}
				}
			} else {
				bool in_non_app = (target_anchor != null && (DefaultApplicationDockItemProvider.is_docklet_element (target_anchor) || target_anchor is FileDockItem || target_anchor is TrayDockItem))
					|| (controller.renderer != null && (controller.window.is_hovering_docklets (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y)
						|| controller.window.is_hovering_tray (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y)));
				if (in_non_app) {
					target_anchor = null;
					foreach (var el in app_prov.Elements) {
						if (el is ApplicationDockItem && !(el is TransientDockItem) && !DefaultApplicationDockItemProvider.is_docklet_element (el)) {
							target_anchor = el as DockItem;
							break;
						}
					}
					if (target_anchor == null) {
						foreach (var el in app_prov.Elements) {
							if (el is TransientDockItem || el is TrayDockItem || el is TrashDockItem) {
								target_anchor = el as DockItem;
								break;
							}
						}
					}
				}
			}
			return target_anchor;
		}

		int drag_origin_icon_size = 48;
		static uint64 next_removal_tx_id = 0ULL;
		uint64 active_removal_tx_id = 0ULL;
		DockItem? pending_removal_item = null;
		DockContainer? pending_removal_container = null;
		bool pending_was_pinned = false;
		bool pending_still_running = false;
		string pending_launcher_uri = "";
		ulong poof_completed_handler_id = 0UL;
		ulong shrink_completed_handler_id = 0UL;
		ulong pin_anims_changed_handler_id = 0UL;
		DockItem? deferred_post_drag_pin_item = null;
		Gee.ArrayList<DockItem> deferred_external_pin_items = new Gee.ArrayList<DockItem> ();

		void connect_hovered_item_handler ()
		{
			if (!hovered_item_handler_connected && controller != null && controller.window != null) {
				controller.window.notify["HoveredItem"].connect (hovered_item_changed);
				hovered_item_handler_connected = true;
			}
		}

		void disconnect_hovered_item_handler ()
		{
			if (hovered_item_handler_connected && controller != null && controller.window != null) {
				controller.window.notify["HoveredItem"].disconnect (hovered_item_changed);
				hovered_item_handler_connected = false;
			}
		}
		
		/**
		 * Creates a new instance of a DragManager, which handles
		 * drag'n'drop interactions of a dock.
		 *
		 * @param controller the {@link DockController} to manage drag'n'drop for
		 */
		public DragManager (DockController controller)
		{
			GLib.Object (controller : controller);
		}
		
		/**
		 * Initializes the drag-manager.  Call after the DockWindow is constructed.
		 */
		public void initialize ()
			requires (controller.window != null)
		{
			unowned DockWindow window = controller.window;
			unowned DockPreferences prefs = controller.prefs;
			
			window.drag_motion.connect (drag_motion);
			window.drag_begin.connect (drag_begin);
			window.drag_data_received.connect (drag_data_received);
			window.drag_data_get.connect (drag_data_get);
			window.drag_drop.connect (drag_drop);
			window.drag_end.connect (drag_end);
			window.drag_leave.connect (drag_leave);
			window.drag_failed.connect (drag_failed);
			
			prefs.notify["LockItems"].connect (lock_items_changed);
			if (controller.renderer != null) {
				shrink_completed_handler_id = controller.renderer.removal_shrink_completed.connect (on_removal_shrink_completed);
				pin_anims_changed_handler_id = controller.renderer.pin_animations_changed.connect (on_pin_animations_changed);
			}
			
			enable_drag_to (window);
			if (!prefs.LockItems)
				enable_drag_from (window);
			is_initialized = true;
		}
		
		public void cleanup ()
		{
			if (is_cleaned_up)
				return;
			is_cleaned_up = true;

			flush_active_removal ();
			flush_active_pin ();
			deferred_post_drag_pin_item = null;
			deferred_external_pin_items.clear ();
			pending_drag_item = null;
			if (active_drag_context != null) {
				var ctx = active_drag_context;
				active_drag_context = null;
				InternalDragActive = false;
				InternalReorderIntent = false;
				DragItem = null;
				if (active_drag_owner == this)
					active_drag_owner = null;
				Hal.Shell.end_drag_pointer_grab (ctx);
				Gtk.drag_cancel (ctx);
			}
			if (poof_completed_handler_id > 0UL) {
				SignalHandler.disconnect (PoofWindow.get_default (), poof_completed_handler_id);
				poof_completed_handler_id = 0UL;
			}
			if (shrink_completed_handler_id > 0UL && controller != null && controller.renderer != null) {
				SignalHandler.disconnect (controller.renderer, shrink_completed_handler_id);
				shrink_completed_handler_id = 0UL;
			}
			if (pin_anims_changed_handler_id > 0UL && controller != null && controller.renderer != null) {
				SignalHandler.disconnect (controller.renderer, pin_anims_changed_handler_id);
				pin_anims_changed_handler_id = 0UL;
			}
			cancel_drag_timers ();
			cancel_drag_watchdog ();
			cancel_spring_loaded_timer ();
			disconnect_hovered_item_handler ();
			if (is_initialized && controller != null) {
				if (controller.prefs != null)
					controller.prefs.notify["LockItems"].disconnect (lock_items_changed);
				
				if (controller.window != null) {
					unowned DockWindow window = controller.window;
					window.drag_motion.disconnect (drag_motion);
					window.drag_begin.disconnect (drag_begin);
					window.drag_data_received.disconnect (drag_data_received);
					window.drag_data_get.disconnect (drag_data_get);
					window.drag_drop.disconnect (drag_drop);
					window.drag_end.disconnect (drag_end);
					window.drag_leave.disconnect (drag_leave);
					window.drag_failed.disconnect (drag_failed);
					
					disable_drag_to (window);
					disable_drag_from (window);
				}
			}
			is_initialized = false;
			_controller = null;
		}

		~DragManager ()
		{
			cleanup ();
		}
		
		void lock_items_changed ()
		{
			unowned DockWindow window = controller.window;
			
			if (controller.prefs.LockItems)
				disable_drag_from (window);
			else
				enable_drag_from (window);
		}
		
		[CCode (instance_pos = -1)]
		void drag_data_get (Gtk.Widget w, Gdk.DragContext context, Gtk.SelectionData selection_data, uint info, uint time_)
		{
			if (InternalDragActive && DragItem != null) {
				string uri = "%s\r\n".printf (DragItem.as_uri ());
				selection_data.set (selection_data.get_target (), 8, (uchar[]) uri.to_utf8 ());
			} else {
				// Always close the selection transfer cleanly with empty payload so peers
				// never block waiting for a pipe timeout during aborted drags.
				selection_data.set (selection_data.get_target (), 8, new uchar[0]);
			}
		}
		
		/**
		 * Whether the current dragged-data is accepted by the given dock-item
		 *
		 * @param item the dock-item
		 */
		public bool drop_is_accepted_by (DockItem item)
		{
			if (drag_data != null)
				return item.can_accept_drop (drag_data);

			// During drag motion (drag_data is null until drop),
			// determine acceptance based on item capability so valid drop targets are not dimmed
			if (item is TrashDockItem || item is FileDockItem || item is PlaceholderDockItem)
				return true;

			if (item is ApplicationDockItem) {
				var app_item = (ApplicationDockItem) item;
				return app_item.can_accept_any_drop ();
			}

			return false;
		}
		
		void set_drag_icon (Gdk.DragContext context, DockItem? item, double opacity = 1.0)
		{
			if (item == null) {
				Gtk.drag_set_icon_default (context);
				return;
			}

			var gdk_win = controller.window.get_window ();
			window_scale_factor = (gdk_win != null) ? gdk_win.get_scale_factor () : 1;
			var drag_icon_size = (int) (1.2 * controller.position_manager.ZoomIconSize);
			if (drag_icon_size % 2 == 1)
				drag_icon_size++;
			drag_icon_size *= window_scale_factor;
			var drag_surface = new Surface (drag_icon_size, drag_icon_size);
			drag_surface.Internal.set_device_scale (window_scale_factor, window_scale_factor);
			
			var item_surface = item.get_surface_copy (drag_icon_size, drag_icon_size, drag_surface);
			unowned Cairo.Context cr = drag_surface.Context;
			if (window_scale_factor > 1) {
				cr.save ();
				cr.scale (1.0 / window_scale_factor, 1.0 / window_scale_factor);
			}
			cr.set_operator (Cairo.Operator.OVER);
			cr.set_source_surface (item_surface.Internal, 0, 0);
			cr.paint_with_alpha (opacity);
			if (window_scale_factor > 1)
				cr.restore ();
			
			unowned Cairo.Surface surface = drag_surface.Internal;
			surface.set_device_offset (-drag_icon_size / 2.0, -drag_icon_size / 2.0);
			Gtk.drag_set_icon_surface (context, surface);
		}
		
		/**
		 * Returns true only when the given dock item can be dragged by the user.
		 */
		public bool is_item_draggable (DockItem? item)
		{
			if (item == null || controller.prefs.LockItems || RepositionMode)
				return false;
			if (item is SeparatorDockItem || item is PinnedExpanderDockItem || item is TrashDockItem
				|| item is TrayMosaicDockItem || item is PlankDockItem || item is PlaceholderDockItem)
				return false;
			if ((controller.prefs.CategorizeItems || controller.prefs.AnchorAlwaysLeft)
				&& (item is PreferencesDockItem || (item.Prefs != null && item.Prefs.Launcher == "docklet://preferences")))
				return false;
			return true;
		}

		[CCode (instance_pos = -1)]
		void drag_begin (Gtk.Widget w, Gdk.DragContext context)
		{
			flush_active_removal ();

			unowned DockWindow window = controller.window;
			window.cancel_long_press ();
			
			DragItem = (pending_drag_item != null) ? pending_drag_item : window.HoveredItem;
			pending_drag_item = null;

			if (!is_item_draggable (DragItem))
				DragItem = null;

			if (DragItem == null)
				return;

			if (controller.renderer != null)
				controller.renderer.clear_pin_animations (DragItem);
			
			connect_hovered_item_handler ();
			
			InternalReorderIntent = false;
			drag_origin_set = false;
			InternalDragActive = true;
			drag_canceled = false;
			dropped_on_target = false;
			left_dock_during_drag = false;
			is_outside_dock = false;
			last_hovered_trash = false;
			internal_drop_handled_externally = false;
			
			// Accordions are NOT expanded at drag start: expansion is deferred to
			// drag_motion () once a reorder intent is detected, so dragging a visible
			// icon off the dock to remove it stays visually calm.
			if (controller.app_provider != null)
				controller.app_provider.cancel_collapse_timer ();

			drag_origin_icon_size = controller.position_manager.IconSize;
			
			active_drag_context = context;
			active_drag_owner = this;
			set_drag_icon (context, DragItem, 0.8);
			drag_item_redraw_handler_id = DragItem.needs_redraw.connect (() => {
				set_drag_icon (context, DragItem, 0.8);
			});
			
			Hal.Shell.begin_drag_pointer_grab (window, context);
			start_drag_watchdog ();
		}

		public static string? resolve_drop_uri (string raw_str)
		{
			string cleaned = raw_str.strip ();
			if (cleaned.length == 0 || cleaned.has_prefix ("#"))
				return null;

			string lower = cleaned.ascii_down ();
			if (lower.has_prefix ("http://") || lower.has_prefix ("https://") || lower.has_prefix ("ftp://"))
				return cleaned;
			if (lower.has_prefix ("www."))
				return "https://" + cleaned;

			string resolved = Hal.Apps.resolve_launcher_uri (cleaned);
			return (resolved != "") ? resolved : null;
		}

		public static bool is_desktop_launcher_uri (string uri)
		{
			return Hal.Apps.is_launcher_uri (uri);
		}

		public static bool is_directory_uri (string uri)
		{
			string u = uri.strip ();
			string lower = u.ascii_down ();
			if (u == "" || lower.has_prefix ("http://") || lower.has_prefix ("https://") || lower.has_prefix ("ftp://"))
				return false;
			if (is_desktop_launcher_uri (u))
				return false;
			if (lower.has_prefix ("file://") || Path.is_absolute (u)) {
				var f = Path.is_absolute (u) ? File.new_for_path (u) : File.new_for_uri (u);
				return f.query_exists () && f.query_file_type (FileQueryInfoFlags.NONE, null) == FileType.DIRECTORY;
			}
			return false;
		}

		[CCode (instance_pos = -1)]
		void drag_data_received (Gtk.Widget w, Gdk.DragContext context, int x, int y, Gtk.SelectionData selection_data, uint info, uint time_)
		{
			if (external_drop_timeout_id > 0U) {
				GLib.Source.remove (external_drop_timeout_id);
				external_drop_timeout_id = 0U;
			}
			if (drag_data_requested) {
				drag_data = new Gee.ArrayList<string> ();

				foreach (var native_uri in Hal.Apps.decode_native_drop_selection (selection_data)) {
					var resolved = resolve_drop_uri (native_uri);
					if (resolved != null && !drag_data.contains (resolved))
						drag_data.add (resolved);
				}
				
				if (drag_data.size == 0) {
					string[]? raw_uris = selection_data.get_uris ();
					if (raw_uris != null && raw_uris.length > 0) {
						foreach (unowned string s in raw_uris) {
							var resolved = resolve_drop_uri (s);
							if (resolved != null && !drag_data.contains (resolved))
								drag_data.add (resolved);
						}
					}
				}
				
				if (drag_data.size == 0) {
					string target_name = selection_data.get_target ().name ();
					bool is_moz_url = (target_name == "text/x-moz-url");
					string? raw_text = is_moz_url ? null : selection_data.get_text ();
					if (raw_text == null || raw_text.length == 0) {
						unowned uint8[]? raw_bytes = selection_data.get_data ();
						int raw_len = selection_data.get_length ();
						if (raw_bytes != null && raw_len > 0 && raw_len <= 65536) {
							if (raw_len >= 2 && raw_bytes[0] == 0xFF && raw_bytes[1] == 0xFE) {
								try {
									raw_text = GLib.convert ((string) (&raw_bytes[2]), raw_len - 2, "UTF-8", "UTF-16LE");
								} catch {}
							} else if (raw_len >= 2 && raw_bytes[0] == 0xFE && raw_bytes[1] == 0xFF) {
								try {
									raw_text = GLib.convert ((string) (&raw_bytes[2]), raw_len - 2, "UTF-8", "UTF-16BE");
								} catch {}
							} else if (raw_len >= 2 && raw_bytes[1] == 0 && raw_bytes[0] != 0) {
								try {
									raw_text = GLib.convert ((string) raw_bytes, raw_len, "UTF-8", "UTF-16LE");
								} catch {}
							} else {
								int start = 0;
								if (raw_len >= 3 && raw_bytes[0] == 0xEF && raw_bytes[1] == 0xBB && raw_bytes[2] == 0xBF)
									start = 3;
								int end = raw_len;
								while (end > start && raw_bytes[end - 1] == 0)
									end--;
								if (end > start) {
									var buf = new uint8[end - start + 1];
									Memory.copy (buf, &raw_bytes[start], end - start);
									buf[end - start] = 0;
									raw_text = (string) buf;
								}
							}
						}
					}
					
					if (raw_text != null && raw_text.length > 0) {
						if (raw_text.has_prefix ("\xEF\xBB\xBF"))
							raw_text = raw_text.substring (3);
						var lines = raw_text.split ("\n");
						if (is_moz_url) {
							if (lines.length > 0) {
								var resolved = resolve_drop_uri (lines[0]);
								if (resolved != null && !drag_data.contains (resolved))
									drag_data.add (resolved);
							}
						} else {
							foreach (unowned string line in lines) {
								var resolved = resolve_drop_uri (line);
								if (resolved != null && !drag_data.contains (resolved))
									drag_data.add (resolved);
							}
						}
					}
				}
				
				drag_data_requested = false;
				
				if (drag_data.size == 0) {
					if (dropped_on_target) {
						ExternalDragActive = false;
						drag_data = null;
						dropped_on_target = false;
						drop_target_item = null;
						drop_was_directly_on_item = false;
						disconnect_hovered_item_handler ();
						Gtk.drag_finish (context, false, false, time_);
						controller.check_collapse_after_interaction ();
						if (controller.renderer != null)
							controller.renderer.animated_draw ();
						controller.hide_manager.schedule_interaction_sync ();
					} else {
						Gdk.drag_status (context, Gdk.DragAction.COPY, time_);
					}
					return;
				}
				
				bool all_launchers = (drag_data.size > 0);
				bool all_directories = (drag_data.size > 0);
				foreach (var u in drag_data) {
					if (!is_desktop_launcher_uri (u))
						all_launchers = false;
					if (!is_directory_uri (u))
						all_directories = false;
				}
				DragNeedsCheck = !(all_launchers || all_directories);
				
				controller.renderer.animated_draw ();
				hovered_item_changed ();

				if (dropped_on_target)
					accept_external_drop (context, time_);
			}
			
			Gdk.drag_status (context, Gdk.DragAction.COPY, time_);
		}

		[CCode (instance_pos = -1)]
		void accept_external_drop (Gdk.DragContext context, uint time_)
		{
			if (drag_data == null || drag_data.size == 0) {
				ExternalDragActive = false;
				dropped_on_target = false;
				drop_target_item = null;
				drop_was_directly_on_item = false;
				disconnect_hovered_item_handler ();
				Gtk.drag_finish (context, false, false, time_);
				controller.check_collapse_after_interaction ();
				if (controller.renderer != null)
					controller.renderer.animated_draw ();
				controller.hide_manager.schedule_interaction_sync ();
				return;
			}

			flush_active_removal ();
			
			unowned DockWindow window = controller.window;
			unowned DockItem? item = drop_target_item;
			if (item == null && drop_was_directly_on_item)
				item = window.HoveredItem;
			drop_target_item = null;
			
			unowned DockItemProvider? provider = window.HoveredItemProvider;
			if (provider == null && item != null)
				provider = item.Container as DockItemProvider;
			if (provider == null)
				provider = controller.default_provider;

			bool all_desktop = (drag_data.size > 0);
			bool all_directories = (drag_data.size > 0);
			bool contains_directory = false;
			foreach (string uri in drag_data) {
				string u = uri.strip ();
				if (!is_desktop_launcher_uri (u))
					all_desktop = false;

				if (is_directory_uri (u)) {
					contains_directory = true;
				} else {
					all_directories = false;
				}
			}
			
			bool handled = false;
			GLib.File? folder_drag_file = null;
			FileDockItem? folder_drag_item = null;
			bool from_folder_menu = FolderMenuWindow.consume_active_folder_drag (out folder_drag_file, out folder_drag_item);

			// Direct drop onto Trash: Trash always takes precedence
			if (item is TrashDockItem && item.can_accept_drop (drag_data)) {
				handled = item.accept_drop (drag_data);
				if (handled && from_folder_menu && folder_drag_item != null) {
					folder_drag_item.refresh_launchers ();
					ApplicationDiscovery.get_default ().refresh_index_now ();
				}
			}
			// PRIORITY 0: Launcher dragged out of FolderMenuWindow onto the dock -> relocate & pin (Folder -> Pinned)
			else if (from_folder_menu && folder_drag_file != null && all_desktop && !(item is FileDockItem)) {
				unowned DefaultApplicationDockItemProvider? app_prov = controller.default_provider as DefaultApplicationDockItemProvider;
				if (!controller.prefs.LockItems && app_prov != null) {
					unowned DockItem? target_anchor = null;
					if (item != null && item.Container == app_prov && !(item is TrashDockItem) && !(item is TrayDockItem) && !(item is PlaceholderDockItem))
						target_anchor = item;
					else
						target_anchor = controller.position_manager.get_nearest_item_at (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y, app_prov);
					if (target_anchor == null)
						target_anchor = controller.position_manager.get_current_target_item (app_prov);
					if (target_anchor is PlaceholderDockItem)
						target_anchor = null;

					if (target_anchor is SeparatorDockItem || target_anchor is PinnedExpanderDockItem) {
						int sep_idx = app_prov.Elements.index_of (target_anchor);
						target_anchor = null;
						if (sep_idx >= 0) {
							for (int i = sep_idx + 1; i < app_prov.Elements.size; i++) {
								var el = app_prov.Elements.get (i) as DockItem;
								if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
									target_anchor = el;
									break;
								}
							}
						}
					}

					if (controller.prefs.CategorizeItems) {
						bool in_non_app_zone = (target_anchor != null && (DefaultApplicationDockItemProvider.is_docklet_element (target_anchor) || target_anchor is FileDockItem || target_anchor is TrayDockItem))
							|| window.is_hovering_docklets (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y)
							|| window.is_hovering_tray (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y);
						if (in_non_app_zone) {
							target_anchor = null;
							foreach (var el in app_prov.Elements) {
								if (el is ApplicationDockItem && !(el is TransientDockItem) && !DefaultApplicationDockItemProvider.is_docklet_element (el)) {
									target_anchor = el as DockItem;
									break;
								}
							}
							if (target_anchor == null) {
								foreach (var el in app_prov.Elements) {
									if (el is TransientDockItem || el is TrayDockItem || el is TrashDockItem) {
										target_anchor = el as DockItem;
										break;
									}
								}
							}
						}
					}

					handled = app_prov.move_folder_launcher_to_dock (folder_drag_file, folder_drag_item, target_anchor, true);
				}
			}
			// PRIORITY 1a (FAT 11.6): Direct drop of folder(s) onto an application icon that explicitly accepts directories (e.g. Dolphin, Kate, VS Code)
			else if (all_directories && drop_was_directly_on_item && item is ApplicationDockItem && ((ApplicationDockItem) item).can_accept_directory () && item.can_accept_drop (drag_data)) {
				handled = item.accept_drop (drag_data);
			}
			// PRIORITY 1b: Direct drop of non-directory payloads (app launchers or files) onto an existing Folder (FileDockItem)
			else if (!all_directories && drop_was_directly_on_item && item is FileDockItem && item.can_accept_drop (drag_data)) {
				handled = item.accept_drop (drag_data);
			}
			// PRIORITY 2: When payload consists of app launchers or folders, PINNING HAS PRIORITY
			else if (all_desktop || all_directories) {
				unowned DefaultApplicationDockItemProvider? app_prov = controller.default_provider as DefaultApplicationDockItemProvider;
				if (!controller.prefs.LockItems && app_prov != null) {
					// Use hovered item as insertion anchor if it belongs to this provider and is not Trash/Tray
					unowned DockItem? target_anchor = null;
					if (item != null && item.Container == app_prov && !(item is TrashDockItem) && !(item is TrayDockItem) && !(item is PlaceholderDockItem))
						target_anchor = item;
					else
						target_anchor = controller.position_manager.get_nearest_item_at (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y, app_prov);
					if (target_anchor == null)
						target_anchor = controller.position_manager.get_current_target_item (app_prov);
					if (target_anchor is PlaceholderDockItem)
						target_anchor = null;

					// Never anchor directly onto a SeparatorDockItem or PinnedExpanderDockItem because they are generated dynamically
					if (target_anchor is SeparatorDockItem || target_anchor is PinnedExpanderDockItem) {
						int sep_idx = app_prov.Elements.index_of (target_anchor);
						target_anchor = null;
						if (sep_idx >= 0) {
							for (int i = sep_idx + 1; i < app_prov.Elements.size; i++) {
								var el = app_prov.Elements.get (i) as DockItem;
								if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
									target_anchor = el;
									break;
								}
							}
						}
					}

					// In Categorized Mode: ensure folders attach into [Folders] and app launchers attach outside [Docklets]
					if (controller.prefs.CategorizeItems) {
						if (all_directories) {
							if (!(target_anchor is FileDockItem)) {
								int last_folder_idx = -1;
								for (int i = 0; i < app_prov.Elements.size; i++) {
									if (app_prov.Elements.get (i) is FileDockItem)
										last_folder_idx = i;
								}
								target_anchor = null;
								if (last_folder_idx >= 0) {
									for (int i = last_folder_idx + 1; i < app_prov.Elements.size; i++) {
										var el = app_prov.Elements.get (i) as DockItem;
										if (el != null && !(el is SeparatorDockItem) && !(el is PinnedExpanderDockItem)) {
											target_anchor = el;
											break;
										}
									}
								} else {
									for (int i = 0; i < app_prov.Elements.size; i++) {
										var el = app_prov.Elements.get (i) as DockItem;
										if (el == null || el is SeparatorDockItem || el is PinnedExpanderDockItem || el is PreferencesDockItem || (el.Prefs != null && el.Prefs.Launcher == "docklet://preferences"))
											continue;
										target_anchor = el;
										break;
									}
								}
							}
						} else {
							bool in_docklets = false;
							if (target_anchor != null && (DefaultApplicationDockItemProvider.is_docklet_element (target_anchor) || target_anchor is TrayDockItem))
								in_docklets = true;
							else if (window.is_hovering_docklets (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y)
								|| window.is_hovering_tray (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y))
								in_docklets = true;

							if (in_docklets) {
								// Application launchers cannot live inside the docklets/tray section.
								// Natural anchor: the start of Pinned Apps (before first pinned app, or before transients/tray/trash).
								unowned DockItem? first_pinned = null;
								foreach (var el in app_prov.Elements) {
									if (el is ApplicationDockItem && !(el is TransientDockItem) && !DefaultApplicationDockItemProvider.is_docklet_element (el)) {
										first_pinned = el as DockItem;
										break;
									}
								}
								if (first_pinned != null) {
									target_anchor = first_pinned;
								} else {
									unowned DockItem? fallback = null;
									foreach (var el in app_prov.Elements) {
										if (el is TransientDockItem || el is TrayDockItem || el is TrashDockItem) {
											fallback = el as DockItem;
											break;
										}
									}
									target_anchor = fallback;
								}
							}
						}
					}

					foreach (var uri in drag_data) {
						if (!app_prov.item_exists_for_uri (uri)) {
							if (app_prov.add_item_with_uri (uri, target_anchor)) {
								handled = true;
								unowned DockItem? added_item = app_prov.item_for_uri (uri);
								if (added_item != null)
									deferred_external_pin_items.add (added_item);
							}
						} else {
							// Reposition already pinned item
							unowned DockItem? existing_item = app_prov.item_for_uri (uri);
							if (existing_item != null && target_anchor != null && existing_item != target_anchor) {
								app_prov.move_to (existing_item, target_anchor);
							}
							handled = true;
						}
					}
					if (handled && all_directories)
						ApplicationDiscovery.get_default ().refresh_index_now ();
				}
			}
			// PRIORITY 3: Direct drop onto Web Browser for Web Links / URLs
			else if (drop_was_directly_on_item && item is ApplicationDockItem && ((ApplicationDockItem) item).is_web_browser () && item.can_accept_drop (drag_data)) {
				handled = item.accept_drop (drag_data);
			}
			// PRIORITY 4: Non-desktop payloads dropped directly onto specific dock items (App)
			else if (drop_was_directly_on_item && item != null && item.can_accept_drop (drag_data)) {
				if (item is ApplicationDockItem && (!contains_directory || ((ApplicationDockItem) item).can_accept_directory ())) {
					handled = item.accept_drop (drag_data);
				}
			}
			// PRIORITY 5: Regular files dropped on empty dock space (excluding URL link shortcuts, strictly rejecting incompatible drops on an icon per FAT 11.6)
			bool any_link_shortcut = false;
			foreach (string raw_u in drag_data) {
				if (System.extract_link_shortcut_url (raw_u.strip ()) != null) {
					any_link_shortcut = true;
					break;
				}
			}
			if (!handled && !any_link_shortcut && !drop_was_directly_on_item && !controller.prefs.LockItems && provider != null && provider.can_accept_drop (drag_data)) {
				handled = provider.accept_drop (drag_data);
				if (handled && drag_data.size > 0) {
					unowned DockItemProvider? dip = provider as DockItemProvider;
					if (dip != null) {
						foreach (var uri in drag_data) {
							unowned DockItem? added = dip.item_for_uri (uri);
							if (added != null)
								deferred_external_pin_items.add (added);
						}
					}
				}
			}

			// PRIORITY 6: Web URLs dropped on dock background -> open in default browser
			if (!handled) {
				foreach (string uri in drag_data) {
					string u = uri.strip ();
					string lower = u.ascii_down ();
					string? target_url = null;
					if (lower.has_prefix ("http://") || lower.has_prefix ("https://") || lower.has_prefix ("ftp://"))
						target_url = u;
					else if (!all_desktop && !all_directories)
						target_url = System.extract_link_shortcut_url (u);

					if (target_url != null) {
						if (Hal.Runtime.open_uri (target_url, null))
							handled = true;
						else
							warning ("Failed to open URL in default browser: %s", target_url);
					}
				}
			}
			
			ExternalDragActive = false;
			drag_data = null;
			dropped_on_target = false;
			drop_was_directly_on_item = false;

			if (handled) {
				unowned DefaultApplicationDockItemProvider? def_prov = controller.default_provider as DefaultApplicationDockItemProvider;
				if (def_prov != null) {
					def_prov.refresh_separators ();
				}
				var to_animate = new Gee.ArrayList<DockItem> ();
				if (deferred_external_pin_items.size > 0) {
					to_animate.add_all (deferred_external_pin_items);
					deferred_external_pin_items.clear ();
					if (controller.prefs.PinAnimation != DockPreferences.MAX_PIN_ANIMATION) {
						// Pre-clear AddTime so the already-open zoomed drop gap never collapses and re-opens
						foreach (var ext_item in to_animate)
							ext_item.AddTime = 0;
					}
				}
				if (controller.renderer != null && controller.renderer.theme != null) {
					controller.position_manager.update (controller.renderer.theme);
				}
				// Arm in-dock pin animations BEFORE first post-drop paint (zero 1-frame icon flash)
				foreach (var ext_item in to_animate)
					animate_item_pin (ext_item, true);
				controller.schedule_serialize_item_positions ();
				if (controller.renderer != null) {
					controller.renderer.reset_buffers ();
					controller.renderer.animated_draw ();
				}
				window.update_icon_regions ();
				window.set_input_mask ();
			} else {
				deferred_external_pin_items.clear ();
			}

			Gtk.drag_finish (context, handled, false, time_);

			controller.check_collapse_after_interaction ();
			if (controller.renderer != null)
				controller.renderer.animated_draw ();
		}

		[CCode (instance_pos = -1)]
		bool drag_drop (Gtk.Widget w, Gdk.DragContext context, int x, int y, uint time_)
		{
			dropped_on_target = true;
			if (controller.renderer != null)
				controller.renderer.update_local_cursor (x, y);
			controller.hide_manager.update_hovered_with_coords (x, y);
			controller.window.update_hovered (x, y);
			drop_target_item = controller.window.HoveredItem;
			cancel_drag_timers ();
			cancel_drag_watchdog ();
			cancel_spring_loaded_timer ();
			
			if (drop_target_item == null) {
				unowned PositionManager pos_mgr = controller.position_manager;
				foreach (var el in controller.default_provider.VisibleElements) {
					var item = el as DockItem;
					if (item != null && !(item is SeparatorDockItem) && !(item is PinnedExpanderDockItem)) {
						var r = pos_mgr.get_hover_region_for_element (item);
						bool matches = false;
						if (pos_mgr.is_horizontal_dock ())
							matches = (x >= r.x && x < r.x + r.width && y >= 0 && y < pos_mgr.DockHeight);
						else
							matches = (y >= r.y && y < r.y + r.height && x >= 0 && x < pos_mgr.DockWidth);
						if (matches) {
							drop_target_item = item;
							if (item is TrashDockItem)
								last_hovered_trash = true;
							break;
						}
					}
				}
			}

			drop_was_directly_on_item = (drop_target_item != null
				&& !(drop_target_item is SeparatorDockItem)
				&& !(drop_target_item is PinnedExpanderDockItem)
				&& !(drop_target_item is PlaceholderDockItem));

			if (drop_target_item == null) {
				unowned PositionManager pos_mgr = controller.position_manager;
				var nearest = pos_mgr.get_nearest_item_at (x, y);
				if (nearest != null && nearest is TrashDockItem) {
					var r = pos_mgr.get_hover_region_for_element (nearest);
					bool matches = false;
					if (pos_mgr.is_horizontal_dock ())
						matches = (x >= r.x - 16 && x <= r.x + r.width + 16 && y >= 0 && y < pos_mgr.DockHeight);
					else
						matches = (y >= r.y - 16 && y <= r.y + r.height + 16 && x >= 0 && x < pos_mgr.DockWidth);
					if (matches) {
						drop_target_item = nearest;
						drop_was_directly_on_item = true;
						last_hovered_trash = true;
					}
				}
			}
			if (controller.window.HoveredItem is TrashDockItem || drop_target_item is TrashDockItem)
				last_hovered_trash = true;
			else if (drop_target_item != null && !(drop_target_item is SeparatorDockItem))
				last_hovered_trash = false;
			
			if (drag_hover_timer_id > 0U) {
				GLib.Source.remove (drag_hover_timer_id);
				drag_hover_timer_id = 0U;
			}
			
			var peer_mgr = find_peer_dock_drag ();
			if (peer_mgr != null && peer_mgr.DragItem != null) {
				bool peer_on_trash = (drop_target_item is TrashDockItem || controller.window.HoveredItem is TrashDockItem || last_hovered_trash);
				if (peer_on_trash) {
					ExternalDragActive = false;
					dropped_on_target = false;
					drop_target_item = null;
					drop_was_directly_on_item = false;
					Gtk.drag_finish (context, true, false, time_);
					return true;
				}

				var moving_item = peer_mgr.DragItem;
				unowned DefaultApplicationDockItemProvider? src_prov = moving_item.Container as DefaultApplicationDockItemProvider;
				bool handled_peer = false;
				if (src_prov != null && !controller.prefs.LockItems && !(moving_item is TrayDockItem)) {
					if (drop_was_directly_on_item && drop_target_item is FileDockItem && ((FileDockItem) drop_target_item).is_directory ()
						&& moving_item is ApplicationDockItem && !(moving_item is FileDockItem)) {
						peer_mgr.mark_internal_drop_handled ();
						handled_peer = src_prov.move_pinned_item_to_folder ((ApplicationDockItem) moving_item, (FileDockItem) drop_target_item);
					} else {
						unowned DockItem? anchor = resolve_peer_drop_anchor (moving_item, drop_target_item);
						peer_mgr.mark_internal_drop_handled ();
						handled_peer = src_prov.move_item_to_other_dock (moving_item, controller, anchor);
					}
				}

				ExternalDragActive = false;
				dropped_on_target = false;
				drop_target_item = null;
				drop_was_directly_on_item = false;
				Gtk.drag_finish (context, handled_peer, false, time_);
				controller.check_collapse_after_interaction ();
				if (controller.renderer != null)
					controller.renderer.animated_draw ();
				return true;
			}

			if (Gtk.drag_get_source_widget (context) == controller.window && !InternalDragActive) {
				ExternalDragActive = false;
				dropped_on_target = false;
				drop_target_item = null;
				drop_was_directly_on_item = false;
				Gtk.drag_finish (context, false, false, time_);
				return true;
			}

			if (ExternalDragActive || !InternalDragActive) {
				ExternalDragActive = true;
				drag_data = null;
				drag_data_requested = true;
				Gdk.Atom target_atom = Gtk.drag_dest_find_target (controller.window, context, null);
				if (target_atom != Gdk.Atom.NONE)
					Gtk.drag_get_data (controller.window, context, target_atom, time_);
				else
					Gtk.drag_get_data (controller.window, context, Gdk.Atom.intern ("text/uri-list", false), time_);
				external_drop_timeout_id = GLib.Timeout.add (2000, () => {
					external_drop_timeout_id = 0U;
					if (is_cleaned_up || !drag_data_requested)
						return GLib.Source.REMOVE;
					drag_data_requested = false;
					ExternalDragActive = false;
					dropped_on_target = false;
					drop_target_item = null;
					drop_was_directly_on_item = false;
					disconnect_hovered_item_handler ();
					if (controller != null) {
						controller.check_collapse_after_interaction ();
						if (controller.renderer != null)
							controller.renderer.animated_draw ();
						if (controller.hide_manager != null)
							controller.hide_manager.schedule_interaction_sync ();
					}
					return GLib.Source.REMOVE;
				});
			} else {
				Gtk.drag_finish (context, true, false, time_);
			}
			return true;
		}
		
		[CCode (instance_pos = -1)]
		void drag_end (Gtk.Widget w, Gdk.DragContext context)
		{
			if (is_cleaned_up)
				return;
			cancel_drag_timers ();
			cancel_drag_watchdog ();
			cancel_spring_loaded_timer ();
			unowned HideManager hide_manager = controller.hide_manager;
			
			if (drag_item_redraw_handler_id > 0UL) {
				if (DragItem != null)
					GLib.SignalHandler.disconnect (DragItem, drag_item_redraw_handler_id);
				drag_item_redraw_handler_id = 0UL;
			}
			
			if (!drag_canceled && DragItem != null) {
				hide_manager.update_hovered ();
				
				bool dropped_on_trash = (drop_target_item is TrashDockItem || controller.window.HoveredItem is TrashDockItem || last_hovered_trash);
				unowned FileDockItem? target_folder_drop = drop_was_directly_on_item ? (drop_target_item as FileDockItem) : null;
				if (internal_drop_handled_externally) {
					DragItem = null;
					InternalDragActive = false;
				} else if (dropped_on_target && !dropped_on_trash && !controller.prefs.LockItems
					&& target_folder_drop != null && target_folder_drop.is_directory ()
					&& DragItem is ApplicationDockItem && !(DragItem is FileDockItem)) {
					unowned DefaultApplicationDockItemProvider? ap = DragItem.Container as DefaultApplicationDockItemProvider;
					if (ap != null) {
						var moving_app = (ApplicationDockItem) DragItem;
						var dest_folder = target_folder_drop;
						DragItem = null;
						InternalDragActive = false;
						ap.move_pinned_item_to_folder (moving_app, dest_folder);
					}
				} else if (!dropped_on_target || dropped_on_trash) {
					if (DragItem.can_be_removed ()) {
						var target_item = DragItem;
						DragItem = null;
						cancel_drag_timers ();
						InternalDragActive = false;
						remove_item_with_effect (target_item, true, drag_origin_icon_size);
					}
				} else if (controller.window.HoveredItem == null) {
					if (controller.prefs.AutoPinning && DragItem is TransientDockItem) {
						unowned DefaultApplicationDockItemProvider? provider = (DragItem.Container as DefaultApplicationDockItemProvider);
						if (provider != null)
							provider.pin_item (DragItem);
					}
				}
				
				// Keep items on the correct side of the pinned/temporary divider after any
				// reorder: a temporary item resting left of it gets pinned, a pinned item
				// resting right of it gets unpinned.
				// Guard: if a running unpinned app was released inside the [Folders] or [Anchor]
				// zone without landing directly on a folder icon, never pin it into [Pinned Apps]
				// or leave it misplaced — let maintain_separator() return it cleanly to [Unpinned].
				bool dropped_in_folder_or_anchor_zone = false;
				if (controller.prefs.CategorizeItems && DragItem is TransientDockItem) {
					if (drop_target_item is FileDockItem || drop_target_item is PreferencesDockItem
						|| controller.window.HoveredItem is FileDockItem || controller.window.HoveredItem is PreferencesDockItem) {
						dropped_in_folder_or_anchor_zone = true;
					} else if (controller.renderer != null) {
						var drop_zone = get_zone_category_at (controller.renderer.local_cursor.x, controller.renderer.local_cursor.y, false);
						if (drop_zone == DragCategory.FOLDER || drop_zone == DragCategory.ANCHOR)
							dropped_in_folder_or_anchor_zone = true;
					}
				}
				if (DragItem != null && dropped_on_target && !dropped_on_trash && !controller.prefs.LockItems && !dropped_in_folder_or_anchor_zone) {
					unowned DefaultApplicationDockItemProvider? provider = (DragItem.Container as DefaultApplicationDockItemProvider);
					if (provider != null) {
						unowned Gee.ArrayList<DockElement> elements = provider.Elements;
						int drag_index = elements.index_of (DragItem);
						bool has_transient = false;
						foreach (var el in elements) {
							if (el is TransientDockItem) {
								has_transient = true;
								break;
							}
						}
						if (drag_index >= 0 && has_transient) {
							int divider_idx = -1;
							int trash_idx = -1;
							int tray_idx = -1;
							for (int i = 0; i < elements.size; i++) {
								var el = elements.get (i);
								if (tray_idx < 0 && el is TrayDockItem)
									tray_idx = i;
								if (trash_idx < 0 && el is TrashDockItem)
									trash_idx = i;
							}

							int sep_pref_idx = -1;
							if (controller.prefs.AnchorAlwaysLeft && elements.size > 1 && elements.get (1) is SeparatorDockItem) {
								var first_el = elements.get (0);
								if (first_el is PreferencesDockItem || (first_el is DockItem && ((DockItem) first_el).Prefs != null && ((DockItem) first_el).Prefs.Launcher == "docklet://preferences")) {
									sep_pref_idx = 1;
								}
							}

							int sep_trash_idx = -1;
							if (trash_idx > 0 && elements.get (trash_idx - 1) is SeparatorDockItem) {
								sep_trash_idx = trash_idx - 1;
							}

							int sep_tray_idx = -1;
							if (tray_idx > 0 && elements.get (tray_idx - 1) is SeparatorDockItem) {
								sep_tray_idx = tray_idx - 1;
							}

							// Find the separator (or Pinned Accordion expander) dividing pinned and transient items
							for (int i = 0; i < elements.size; i++) {
								var div_el = elements.get (i);
								if (div_el is PinnedExpanderDockItem) {
									var exp = (PinnedExpanderDockItem) div_el;
									if (!exp.IsDockletExpander && !exp.IsTrayExpander) {
										divider_idx = i;
										break;
									}
									continue;
								}
								if (div_el is SeparatorDockItem && i != sep_trash_idx && i != sep_tray_idx && i != sep_pref_idx) {
									bool is_before_apps = false;
									bool is_after_apps = false;
									if (controller.prefs.CategorizeItems) {
										if (i > 0) {
											var prev_el = elements.get (i - 1);
											if (prev_el is FileDockItem || prev_el is PlankDockItem ||
											    (prev_el is DockItem && ((DockItem) prev_el).Prefs != null && ((DockItem) prev_el).Prefs.Launcher != null && ((DockItem) prev_el).Prefs.Launcher.has_prefix ("docklet://"))) {
												is_before_apps = true;
											}
										}
										if (i + 1 < elements.size) {
											var next_el = elements.get (i + 1);
											if (DefaultApplicationDockItemProvider.is_docklet_element (next_el) || next_el is TrayDockItem || next_el is TrashDockItem) {
												is_after_apps = true;
											}
										}
									}
									if (!is_before_apps && !is_after_apps) {
										divider_idx = i;
										break;
									}
								}
							}

							if (divider_idx >= 0) {
								if (DragItem is TransientDockItem && drag_index < divider_idx) {
									provider.pin_item (DragItem);
								} else if (!(DragItem is TransientDockItem) && DragItem is ApplicationDockItem && !(DragItem is FileDockItem) && drag_index > divider_idx) {
									provider.pin_item (DragItem);
								}
							}
						}
					}
				}
			}
			
			cancel_drag_timers ();
			InternalDragActive = false;
			InternalReorderIntent = false;
			DragItem = null;
			if (active_drag_owner == this)
				active_drag_owner = null;
			active_drag_context = null;
			drop_target_item = null;
			dropped_on_target = false;
			left_dock_during_drag = false;
			last_hovered_trash = false;
			Hal.Shell.end_drag_pointer_grab (context);

			if (!RemovalActive) {
				unowned DefaultApplicationDockItemProvider? default_app_provider = controller.default_provider as DefaultApplicationDockItemProvider;
				if (default_app_provider != null) {
					default_app_provider.refresh_separators ();
				}
				DockItem? post_drag_pin = deferred_post_drag_pin_item;
				deferred_post_drag_pin_item = null;
				if (post_drag_pin != null)
					animate_item_pin (post_drag_pin);
				controller.check_collapse_after_interaction ();
				controller.schedule_serialize_item_positions ();
			} else {
				deferred_post_drag_pin_item = null;
			}
			
			disconnect_hovered_item_handler ();
			controller.hover.hide ();
			controller.renderer.animated_draw ();
			hide_manager.schedule_interaction_sync ();
		}

		/**
		 * Executes dock item unpin/removal through the deterministic 3-beat VSync
		 * pipeline (slot hold -> PoofWindow destruction -> smooth gap shrink) when
		 * an Unpin Effect (0..7) is active, or falls back to the classic downward
		 * dock slide-out animation when Unpin Effect is None (8).
		 */
		public void remove_item_with_effect (DockItem item, bool from_drag = false, int origin_icon_size = 0)
		{
			if (controller != null && controller.renderer != null)
				controller.renderer.clear_pin_animations (item);
			flush_active_removal ();

			unowned ApplicationDockItem? app_item = (item as ApplicationDockItem);
			var was_pinned = !(item is TransientDockItem);
			var still_running = (app_item != null && WindowManager.get_default ().window_count_for_app (item.Launcher) > 0);
			var launcher_uri = (item.Launcher != null) ? item.Launcher : "";
			unowned DockContainer? item_container = item.Container;

			int eff_mode = controller.prefs.UnpinAnimation.clamp (0, DockPreferences.MAX_UNPIN_ANIMATION);
			int eff_duration_ms = controller.prefs.EffectDuration.clamp (DockPreferences.MIN_EFFECT_DURATION, DockPreferences.MAX_EFFECT_DURATION);

			// When Unpin Effect is None (8) on non-drag removal (e.g. Keep in Dock uncheck),
			// preserve the classic downward slide-out animation (leave hidden_removal_item null).
			if (eff_mode == DockPreferences.MAX_UNPIN_ANIMATION && !from_drag) {
				controller.hover.hide ();
				if (item_container != null && item_container.Elements.contains (item))
					item_container.remove (item);
				item.delete ();
				if (was_pinned && still_running && item_container != null && launcher_uri.length > 0)
					spawn_transient_if_still_running (item_container, launcher_uri);
				commit_post_removal_cleanup ();
				return;
			}

			pending_removal_item = item;
			pending_removal_container = item_container;
			pending_was_pinned = was_pinned;
			pending_still_running = still_running;
			pending_launcher_uri = launcher_uri;
			PendingRemovalLauncher = pending_launcher_uri;
			active_removal_tx_id = ++next_removal_tx_id;
			RemovalActive = true;

			controller.hover.hide ();

			// Beat 1 (DESTROYING): hold the slot open & hide the icon immediately (no downward slide)
			controller.renderer.hold_removal_slot (pending_removal_item);

			int anchor_along = 0;
			int anchor_perp = 0;
			controller.position_manager.get_item_canonical_anchor (pending_removal_item, out anchor_along, out anchor_perp);

			var monitor = PositionManager.get_monitor_for_plug_name (controller.window.get_display (), controller.prefs.Monitor);
			var dock_pos = controller.position_manager.Position;
			bool reserve_active = controller.prefs.ReserveSpace && controller.prefs.HideMode == HideType.NONE && !controller.prefs.ZoomEnabled;
			int excl_thickness = reserve_active ? controller.position_manager.get_visual_thickness () : 0;

			int base_size = (origin_icon_size > 0) ? origin_icon_size : controller.position_manager.IconSize;
			int snap_logical = int.max (24, base_size);
			Color snap_accent = pending_removal_item.AverageIconColor;
			Cairo.Surface? icon_snap = null;

			if (eff_mode >= 1 && eff_mode <= 7) {
				int scale = (controller.window.get_window () != null) ? controller.window.get_window ().get_scale_factor () : 1;
				int snap_px = snap_logical * scale;
				var snap_surface = new Surface (snap_px, snap_px);
				snap_surface.Internal.set_device_scale (scale, scale);
				var item_surface = pending_removal_item.get_surface_copy (snap_px, snap_px, snap_surface);
				unowned Cairo.Context snap_cr = snap_surface.Context;
				if (scale > 1) {
					snap_cr.save ();
					snap_cr.scale (1.0 / scale, 1.0 / scale);
				}
				snap_cr.set_operator (Cairo.Operator.OVER);
				snap_cr.set_source_surface (item_surface.Internal, 0, 0);
				snap_cr.paint ();
				if (scale > 1)
					snap_cr.restore ();
				icon_snap = snap_surface.Internal;
			}

			if (poof_completed_handler_id == 0UL)
				poof_completed_handler_id = PoofWindow.get_default ().poof_completed.connect (on_poof_completed);

			PoofWindow.get_default ().show_for_icon_anchor (
				active_removal_tx_id, anchor_along, anchor_perp, snap_logical,
				dock_pos, reserve_active, excl_thickness, monitor,
				eff_mode, icon_snap, snap_accent, eff_duration_ms
			);
		}

		/**
		 * Queues a pin arrival animation to run as soon as the current internal drag finishes,
		 * or starts it immediately if no internal drag is in progress.
		 */
		public void schedule_or_animate_item_pin (DockItem? item)
		{
			if (item == null)
				return;
			if (InternalDragActive) {
				deferred_post_drag_pin_item = item;
				return;
			}
			animate_item_pin (item, false);
		}

		/**
		 * Triggers the live in-dock 60 FPS reversed arrival animation inside DockRenderer
		 * exclusively on explicit user pin / drop actions when Add Effect (0..7) is active.
		 */
		public void animate_item_pin (DockItem? item, bool skip_slot_expand = false)
		{
			if (item == null || controller == null || controller.prefs == null
				|| controller.renderer == null || controller.window == null)
				return;

			int eff_mode = controller.prefs.PinAnimation.clamp (0, DockPreferences.MAX_PIN_ANIMATION);
			if (eff_mode == DockPreferences.MAX_PIN_ANIMATION)
				return;

			if (!controller.window.get_mapped () || !item.IsVisible || !controller.VisibleItems.contains (item))
				return;

			int eff_duration_ms = controller.prefs.EffectDuration.clamp (DockPreferences.MIN_EFFECT_DURATION, DockPreferences.MAX_EFFECT_DURATION);
			controller.renderer.start_pin_animation (item, eff_mode, eff_duration_ms, skip_slot_expand);
		}

		void on_pin_animations_changed (bool active)
		{
			if (PinAnimationActive == active)
				return;
			PinAnimationActive = active;
			if (active) {
				if (controller != null && controller.hide_manager != null)
					controller.hide_manager.sync_disabled_now ();
			} else {
				if (controller != null)
					controller.check_collapse_after_interaction ();
				if (controller != null && controller.hide_manager != null)
					controller.hide_manager.schedule_interaction_sync ();
			}
		}

		public void flush_active_pin ()
		{
			if (controller != null && controller.renderer != null)
				controller.renderer.clear_pin_animations ();
			if (PinAnimationActive) {
				PinAnimationActive = false;
				if (controller != null && controller.hide_manager != null)
					controller.hide_manager.schedule_interaction_sync ();
			}
		}

		void on_poof_completed (uint64 tx_id)
		{
			if (!RemovalActive || tx_id == 0ULL || tx_id != active_removal_tx_id)
				return;

			// Beat 2 (SHRINKING_GAP): remove item from DockContainer while keeping its
			// visual surface hidden in DockRenderer so EASE_IN_QUINT closes the gap smoothly
			var item = pending_removal_item;
			var container = pending_removal_container;
			if (item != null && container != null && container.Elements.contains (item)) {
				container.remove (item);
			}

			bool only_placeholder_left = (controller.VisibleItems.size == 1 && controller.VisibleItems[0] is PlaceholderDockItem);
			if (item != null && controller.VisibleItems.size > 0 && !only_placeholder_left
				&& controller.renderer.watch_removal_shrink (item, tx_id)) {
				return;
			}

			on_removal_shrink_completed (tx_id);
		}

		void on_removal_shrink_completed (uint64 tx_id)
		{
			if (!RemovalActive || tx_id == 0ULL || tx_id != active_removal_tx_id)
				return;

			// Beat 3 (FINALIZE): commit deletion, spawn TransientDockItem if still running,
			// refresh separators, update regions & input mask, and release HideManager hold
			active_removal_tx_id = 0ULL;
			controller.renderer.clear_removal_hold ();

			var item = pending_removal_item;
			var container = pending_removal_container;
			var was_pinned = pending_was_pinned;
			var still_running = pending_still_running;
			var launcher_uri = pending_launcher_uri;

			pending_removal_item = null;
			pending_removal_container = null;
			pending_was_pinned = false;
			pending_still_running = false;
			pending_launcher_uri = "";
			PendingRemovalLauncher = "";
			RemovalActive = false;

			if (item != null) {
				if (container != null && container.Elements.contains (item)) {
					item.IsVisible = false;
					container.remove (item);
				}
				item.delete ();

				if (was_pinned && still_running && container != null && launcher_uri.length > 0) {
					spawn_transient_if_still_running (container, launcher_uri);
				}
			}

			commit_post_removal_cleanup ();
		}

		public void flush_active_removal ()
		{
			if (!RemovalActive && pending_removal_item == null)
				return;

			active_removal_tx_id = 0ULL;
			if (poof_completed_handler_id > 0UL)
				PoofWindow.get_default ().cancel_active ();
			if (controller != null && controller.renderer != null)
				controller.renderer.clear_removal_hold ();

			var item = pending_removal_item;
			var container = pending_removal_container;
			var was_pinned = pending_was_pinned;
			var still_running = pending_still_running;
			var launcher_uri = pending_launcher_uri;

			pending_removal_item = null;
			pending_removal_container = null;
			pending_was_pinned = false;
			pending_still_running = false;
			pending_launcher_uri = "";
			PendingRemovalLauncher = "";
			RemovalActive = false;

			if (item != null) {
				if (container != null && container.Elements.contains (item)) {
					item.IsVisible = false;
					container.remove (item);
				}
				item.delete ();

				if (was_pinned && still_running && container != null && launcher_uri.length > 0) {
					spawn_transient_if_still_running (container, launcher_uri);
				}
			}

			commit_post_removal_cleanup ();
		}

		void spawn_transient_if_still_running (DockContainer container, string launcher_uri)
		{
			unowned ApplicationDockItemProvider? app_prov = container as ApplicationDockItemProvider;
			if (app_prov != null) {
				app_prov.sync_compositor_windows ();
				if (app_prov.is_pinned_only ())
					return;
			}
			if (controller == null || controller.prefs.PinnedOnly || controller.prefs.dock_name != "dock1")
				return;

			bool exists = false;
			var windows = WindowManager.get_default ().matching_windows (launcher_uri);
			var discovery = ApplicationDiscovery.get_default ();
			foreach (var el in container.Elements) {
				unowned ApplicationDockItem? existing = el as ApplicationDockItem;
				if (existing == null)
					continue;
				if (existing.Launcher == launcher_uri) {
					exists = true;
					break;
				}
				foreach (var w in windows) {
					if (discovery.is_best_launcher_for_window (existing.Launcher, w)) {
						exists = true;
						break;
					}
				}
				if (exists)
					break;
			}

			if (!exists && WindowManager.get_default ().window_count_for_app (launcher_uri) > 0) {
				DockElement? trash_target = null;
				foreach (var el in container.Elements) {
					if (el is TrashDockItem) {
						trash_target = el;
						break;
					}
				}
				container.add (new TransientDockItem.with_launcher (launcher_uri), trash_target);
			}
		}

		void commit_post_removal_cleanup ()
		{
			if (controller == null)
				return;

			unowned DefaultApplicationDockItemProvider? default_app_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_app_provider != null) {
				default_app_provider.refresh_separators ();
			}
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			controller.check_collapse_after_interaction ();
			controller.schedule_serialize_item_positions ();
			controller.schedule_auto_delete_if_empty ();

			if (controller.window != null) {
				controller.window.update_icon_regions ();
				controller.window.set_input_mask ();
			}
			if (controller.renderer != null) {
				controller.renderer.animated_draw ();
			}
			if (controller.hide_manager != null) {
				controller.hide_manager.update_hovered ();
			}
		}

		[CCode (instance_pos = -1)]
		void drag_leave (Gtk.Widget w, Gdk.DragContext context, uint time_)
		{
			cancel_drag_timers ();
			cancel_spring_loaded_timer ();
			if (dropped_on_target)
				return;

			if (InternalDragActive) {
				left_dock_during_drag = true;
				is_outside_dock = true;
			}

			if (drag_hover_timer_id > 0U) {
				GLib.Source.remove (drag_hover_timer_id);
				drag_hover_timer_id = 0U;
			}
			
			controller.hide_manager.update_hovered_with_coords (-1, -1);
			drag_known = false;
			
			if (ExternalDragActive) {
				disconnect_hovered_item_handler ();
				if (drag_leave_idle_id > 0U) {
					GLib.Source.remove (drag_leave_idle_id);
					drag_leave_idle_id = 0U;
				}
				
				drag_leave_idle_id = GLib.Idle.add (() => {
					drag_leave_idle_id = 0U;
					if (dropped_on_target)
						return false;
					ExternalDragActive = false;
					controller.hover.hide ();
					controller.window.update_hovered (-1, -1);
					controller.check_collapse_after_interaction ();
					controller.renderer.animated_draw ();
					controller.hide_manager.update_hovered_with_coords (-1, -1);
					return false;
				});
			}
			
			if (DragItem == null)
				return;
			
			if (!controller.hide_manager.Hovered) {
				controller.window.update_hovered (-1, -1);
				controller.renderer.animated_draw ();
			}
		}
		
		[CCode (instance_pos = -1)]
		bool drag_failed (Gtk.Widget w, Gdk.DragContext context, Gtk.DragResult result)
		{
			if (!is_outside_dock && controller != null && controller.window != null) {
				var display = controller.window.get_display ();
				var seat = (display != null) ? display.get_default_seat () : null;
				var pointer = (seat != null) ? seat.get_pointer () : null;
				if (pointer != null) {
					int px = 0, py = 0;
					pointer.get_position (null, out px, out py);
					var dock_rect = controller.position_manager.get_static_dock_region ();
					if (px < dock_rect.x || px > dock_rect.x + dock_rect.width
						|| py < dock_rect.y || py > dock_rect.y + dock_rect.height) {
						is_outside_dock = true;
						left_dock_during_drag = true;
					}
				}
			}

			drag_canceled = (result == Gtk.DragResult.USER_CANCELLED
				&& !is_outside_dock
				&& !left_dock_during_drag
				&& controller.hide_manager.Hovered);
			return !drag_canceled;
		}

[CCode (instance_pos = -1)]
		bool drag_motion (Gtk.Widget w, Gdk.DragContext context, int x, int y, uint time_)
		{
			if (drag_leave_idle_id > 0U) {
				GLib.Source.remove (drag_leave_idle_id);
				drag_leave_idle_id = 0U;
			}
			if (RepositionMode)
				return true;

			// Never treat an aborted self-drag (where Gdk.drag_abort is a no-op on Wayland)
			// as an external drag from another application
			if (Gtk.drag_get_source_widget (context) == controller.window && !InternalDragActive)
				return false;

			if (ExternalDragActive == InternalDragActive)
				ExternalDragActive = !InternalDragActive;

			if (find_peer_dock_drag () != null)
				DragNeedsCheck = false;
			
			var actions = context.get_actions ();
			var action = context.get_suggested_action ();
			if ((actions & action) == 0) {
				if ((actions & Gdk.DragAction.COPY) != 0)
					action = Gdk.DragAction.COPY;
				else if ((actions & Gdk.DragAction.LINK) != 0)
					action = Gdk.DragAction.LINK;
				else if ((actions & Gdk.DragAction.MOVE) != 0)
					action = Gdk.DragAction.MOVE;
				else if ((actions & Gdk.DragAction.ASK) != 0)
					action = Gdk.DragAction.ASK;
				else
					action = Gdk.DragAction.COPY;
			}
			if (action == 0)
				action = Gdk.DragAction.COPY;
			Gdk.drag_status (context, action, time_);

			if (marker != direct_hash (context)) {
				marker = direct_hash (context);
				drag_known = false;
			}
			
			unowned DockWindow window = controller.window;
			unowned HideManager hide_manager = controller.hide_manager;
			
			if (ExternalDragActive && !drag_known) {
				drag_known = true;
				connect_hovered_item_handler ();
			}
			
			if (ExternalDragActive) {
				controller.hover.hide ();
			}
			
			controller.renderer.update_local_cursor (x, y);
			hide_manager.update_hovered_with_coords (x, y);
			window.update_hovered (x, y);

			bool over_trash = (window.HoveredItem is TrashDockItem);
			if (!over_trash && (window.HoveredItem == null || window.HoveredItem is SeparatorDockItem)) {
				unowned PositionManager pos_mgr = controller.position_manager;
				unowned Gee.ArrayList<unowned DockItem> vis_items = controller.VisibleItems;
				bool trash_is_last = (vis_items.size > 0 && vis_items.last () is TrashDockItem);
				var dock_reg = pos_mgr.get_cursor_region ();
				int margin = int.max (24, (pos_mgr.IconSize + pos_mgr.ItemPadding) / 2);
				foreach (unowned DockItem it in vis_items) {
					if (it is TrashDockItem) {
						var r = pos_mgr.get_hover_region_for_element (it);
						if (r.width <= 0 || r.height <= 0)
							continue;
						bool matches = false;
						if (pos_mgr.is_horizontal_dock ()) {
							int max_x = trash_is_last ? int.max (r.x + r.width + margin, dock_reg.x + dock_reg.width) : (r.x + r.width + margin);
							matches = (x >= r.x - margin && x <= max_x && y >= 0 && y < pos_mgr.DockHeight);
						} else {
							int max_y = trash_is_last ? int.max (r.y + r.height + margin, dock_reg.y + dock_reg.height) : (r.y + r.height + margin);
							matches = (y >= r.y - margin && y <= max_y && x >= 0 && x < pos_mgr.DockWidth);
						}
						if (matches) {
							over_trash = true;
							break;
						}
					}
				}
			}
			ExternalDragOverTrash = (ExternalDragActive && over_trash);
			if (over_trash)
				last_hovered_trash = true;
			else if (window.HoveredItem != null)
				last_hovered_trash = false;
			
			var peer_mgr = find_peer_dock_drag ();
			unowned DockItem? peer_item = (peer_mgr != null) ? peer_mgr.DragItem : null;
			bool folder_app_drag = (peer_item == null && !InternalDragActive && FolderMenuWindow.has_active_folder_drag ());
			bool is_wayplank_item_drag = (peer_item != null || folder_app_drag);

			if (ExternalDragActive && !is_wayplank_item_drag && window.HoveredItem != null
				&& !(window.HoveredItem is PlaceholderDockItem)
				&& spring_hover_timer_id == 0U && spring_hover_target != window.HoveredItem) {
				start_spring_loaded_timer (window.HoveredItem);
			}
			
			// Reorder intent: the pointer is still over the dock (drag_motion only fires
			// inside it) and the motion from the drag origin is predominantly ALONG the
			// dock axis. Dragging straight / diagonally off the dock never sets this.
			if (InternalDragActive && !InternalReorderIntent && DragItem != null) {
				if (!drag_origin_set) {
					drag_origin_x = x;
					drag_origin_y = y;
					drag_origin_set = true;
				}
				unowned PositionManager pm = controller.position_manager;
				int dx = (x - drag_origin_x).abs ();
				int dy = (y - drag_origin_y).abs ();
				int along = pm.is_horizontal_dock () ? dx : dy;
				int perp = pm.is_horizontal_dock () ? dy : dx;
				// Direction-based intent: at least half an icon along the dock and
				// the motion predominantly along the dock axis (along >= 2 x perp, ~27 deg)
				if (2 * along >= pm.IconSize && along >= 2 * perp) {
					InternalReorderIntent = true;
				}
			}

			var zone_cat = get_zone_category_at (x, y, over_trash);
			bool external_pin_drag = (ExternalDragActive && !ExternalDragOverTrash && !controller.prefs.LockItems);
			bool dragging_docklet = (InternalDragActive && InternalReorderIntent && DragItem != null
					&& DefaultApplicationDockItemProvider.is_docklet_element (DragItem))
				|| (peer_item != null && DefaultApplicationDockItemProvider.is_docklet_element (peer_item));
			bool dragging_tray = (InternalDragActive && InternalReorderIntent && DragItem is TrayDockItem);
			bool dragging_app = (InternalDragActive && InternalReorderIntent && DragItem is ApplicationDockItem)
				|| (peer_item != null && peer_item is ApplicationDockItem)
				|| folder_app_drag
				|| external_pin_drag;

			if (controller.app_provider != null && controller.app_provider.is_tray_accordion_enabled ()) {
				if (controller.app_provider.tray_expanded) {
					controller.app_provider.cancel_collapse_timer ();
				} else if (dragging_tray && zone_cat == DragCategory.TRAY) {
					controller.app_provider.expand_tray (true);
				}
			}

			if (controller.app_provider != null && controller.app_provider.is_docklets_accordion_enabled ()) {
				if (controller.app_provider.docklets_expanded) {
					controller.app_provider.cancel_collapse_timer ();
				} else if (dragging_docklet && zone_cat == DragCategory.DOCKLET) {
					controller.app_provider.expand_docklets (false, true);
				}
			}

			// Smart Accordion: unfold when positioning an eligible item inside the target zone
			// (Categorized: apps & external drags in APP zone only; Free mode: non-Trash/non-Folder).
			if (controller.app_provider != null && controller.app_provider.is_pinned_accordion_enabled ()) {
				if (controller.app_provider.pinned_expanded) {
					controller.app_provider.cancel_collapse_timer ();
				} else if (controller.prefs.CategorizeItems) {
					if (dragging_app && zone_cat == DragCategory.APP)
						controller.app_provider.expand_pinned (false, true);
				} else {
					bool dragging_free_item = (InternalDragActive && InternalReorderIntent && DragItem != null && !(DragItem is TrashDockItem))
						|| (peer_item != null && !(peer_item is TrashDockItem))
						|| folder_app_drag
						|| (external_pin_drag && !(window.HoveredItem is FileDockItem) && !(window.HoveredItem is TrashDockItem));
					if (dragging_free_item && zone_cat != DragCategory.TRASH && zone_cat != DragCategory.FOLDER)
						controller.app_provider.expand_pinned (false, true);
				}
			}
			
			is_outside_dock = false;
			left_dock_during_drag = false;
			
			return true;
		}

		enum DragCategory {
			ANCHOR,
			FOLDER,
			DOCKLET,
			APP,
			TRAY,
			TRASH,
			SEPARATOR
		}

		DragCategory get_zone_category_at (int x, int y, bool over_trash)
		{
			if (over_trash)
				return DragCategory.TRASH;
			if (controller.window.is_hovering_tray (x, y))
				return DragCategory.TRAY;
			if (controller.window.is_hovering_docklets (x, y))
				return DragCategory.DOCKLET;

			unowned DockItem? ref_item = controller.window.HoveredItem;
			if (ref_item == null && controller.app_provider != null)
				ref_item = controller.position_manager.get_nearest_item_at (x, y, controller.app_provider);
			if (ref_item == null || ref_item is PlaceholderDockItem)
				return DragCategory.SEPARATOR;
			if (ref_item is PinnedExpanderDockItem) {
				var exp = (PinnedExpanderDockItem) ref_item;
				if (exp.IsTrayExpander)
					return DragCategory.TRAY;
				return exp.IsDockletExpander
					? DragCategory.DOCKLET
					: DragCategory.APP;
			}
			return get_drag_category (ref_item);
		}

		DragCategory get_drag_category (DockElement el)
		{
			if (el is PreferencesDockItem || (el is DockItem && ((DockItem) el).Prefs != null && ((DockItem) el).Prefs.Launcher == "docklet://preferences"))
				return DragCategory.ANCHOR;
			if (el is FileDockItem)
				return DragCategory.FOLDER;
			if (el is TrashDockItem)
				return DragCategory.TRASH;
			if (el is TrayDockItem)
				return DragCategory.TRAY;
			if (el is SeparatorDockItem || el is PinnedExpanderDockItem)
				return DragCategory.SEPARATOR;
			if (el is PlankDockItem || (el is DockItem && ((DockItem) el).Prefs != null && ((DockItem) el).Prefs.Launcher != null && ((DockItem) el).Prefs.Launcher.has_prefix ("docklet://")))
				return DragCategory.DOCKLET;
			if (el is DockItem)
				return DragCategory.APP;
			return DragCategory.APP;
		}

		void hovered_item_changed ()
		{
			unowned DockItem hovered_item = controller.window.HoveredItem;
			
			if (InternalDragActive && DragItem != null && hovered_item != null
				&& DragItem != hovered_item
				&& DragItem.Container == hovered_item.Container) {
				// Allow dropping an ApplicationDockItem (pinned or running unpinned) directly onto
				// a Folder (FileDockItem) without reordering the folder away from under the pointer.
				if (DragItem is ApplicationDockItem && !(DragItem is FileDockItem)
					&& hovered_item is FileDockItem && ((FileDockItem) hovered_item).is_directory ()) {
					return;
				}
				// No reorder until the reorder intent is decided while a collapsed
				// accordion would still expand: avoids a reorder snap followed by an
				// accordion jump (single visual transition).
				unowned DefaultApplicationDockItemProvider? ap = controller.app_provider;
				if (!InternalReorderIntent && ap != null) {
					bool pinned_pending = ap.is_pinned_accordion_enabled () && !ap.pinned_expanded
						&& (controller.prefs.CategorizeItems ? (DragItem is ApplicationDockItem) : ap.is_accordion_candidate (DragItem));
					bool docklets_pending = ap.is_docklets_accordion_enabled ()
						&& !ap.docklets_expanded && DefaultApplicationDockItemProvider.is_docklet_element (DragItem);
					bool tray_pending = ap.is_tray_accordion_enabled ()
						&& !ap.tray_expanded && (DragItem is TrayDockItem);
					if (pinned_pending || docklets_pending || tray_pending)
						return;
				}
				unowned Gee.ArrayList<DockElement> elements = DragItem.Container.Elements;
				int drag_idx = elements.index_of (DragItem);
				int hover_idx = elements.index_of (hovered_item);

				if (controller.prefs.CategorizeItems) {
					var drag_cat = get_drag_category (DragItem);
					if (drag_cat == DragCategory.TRASH)
						return;

					int first_cat_idx = -1;
					int last_cat_idx = -1;
					for (int i = 0; i < elements.size; i++) {
						if (get_drag_category (elements.get (i)) == drag_cat) {
							if (first_cat_idx < 0)
								first_cat_idx = i;
							last_cat_idx = i;
						}
					}

					if (first_cat_idx < 0 || last_cat_idx < 0)
						return;

					if (drag_cat == DragCategory.APP) {
						// Pinned and unpinned apps cannot move left into Docklets or Folders.
						// Never pull a running unpinned app to slot 0 of Pinned Apps while the
						// pointer is inside the Folders/Anchor zone (e.g. dragging onto a folder).
						if (hover_idx < first_cat_idx) {
							if (!(DragItem is TransientDockItem) && drag_idx != first_cat_idx) {
								var target = elements.get (first_cat_idx);
								if (target != DragItem && get_drag_category (target) == DragCategory.APP)
									DragItem.Container.move_to (DragItem, target);
							}
							return;
						}
						// Pinned and unpinned apps cannot move right into Docklets, Tray, or Trash:
						// clamp pinned apps strictly before the pinned/unpinned divider (Separator,
						// PinnedExpander «|/›|, or first TransientDockItem) so hovering Docklets/Tray
						// snaps a pinned app back left of the divider instead of leaving it unpinned.
						if (hover_idx > last_cat_idx) {
							int clamp_idx = last_cat_idx;
							if (!(DragItem is TransientDockItem)) {
								int last_pinned_idx = -1;
								for (int i = first_cat_idx; i <= last_cat_idx; i++) {
									var el = elements.get (i);
									if (el is SeparatorDockItem || el is PinnedExpanderDockItem || el is TransientDockItem)
										break;
									if (el != DragItem && get_drag_category (el) == DragCategory.APP)
										last_pinned_idx = i;
									else if (el == DragItem && !(first_cat_idx > 0 && elements.get (first_cat_idx - 1) is PinnedExpanderDockItem))
										last_pinned_idx = i;
								}
								if (last_pinned_idx >= 0) {
									clamp_idx = last_pinned_idx;
								} else if (first_cat_idx > 0 && (elements.get (first_cat_idx - 1) is PinnedExpanderDockItem)) {
									if (drag_idx > first_cat_idx - 1)
										DragItem.Container.move_to (DragItem, elements.get (first_cat_idx - 1));
									return;
								} else {
									return;
								}
							}
							if (drag_idx != clamp_idx) {
								var target = elements.get (clamp_idx);
								if (target != DragItem && get_drag_category (target) == DragCategory.APP)
									DragItem.Container.move_to (DragItem, target);
							}
							return;
						}
						// If hovering on the separator or expander between pinned and unpinned apps, cross it
						if (hovered_item is SeparatorDockItem || hovered_item is PinnedExpanderDockItem) {
							if (drag_idx < hover_idx) {
								for (int step = hover_idx + 1; step < elements.size; step++) {
									var target = elements.get (step);
									if (target is SeparatorDockItem || target is PinnedExpanderDockItem)
										continue;
									if (target != DragItem && get_drag_category (target) == DragCategory.APP)
										DragItem.Container.move_to (DragItem, target);
									break;
								}
							} else if (drag_idx > hover_idx) {
								for (int step = hover_idx - 1; step >= 0; step--) {
									var target = elements.get (step);
									if (target is SeparatorDockItem || target is PinnedExpanderDockItem)
										continue;
									if (target != DragItem && get_drag_category (target) == DragCategory.APP)
										DragItem.Container.move_to (DragItem, target);
									break;
								}
							}
							return;
						}
						// Moving among apps (pinned or unpinned)
						if (get_drag_category (hovered_item) == DragCategory.APP)
							DragItem.Container.move_to (DragItem, hovered_item);
						return;
					}

					// For FOLDER or DOCKLET: strictly clamped to their own category range
					if (drag_cat == DragCategory.DOCKLET && hovered_item is PreferencesDockItem)
						return;

					if (hover_idx < first_cat_idx) {
						if (drag_idx != first_cat_idx) {
							var target = elements.get (first_cat_idx);
							if (target != DragItem && get_drag_category (target) == drag_cat)
								DragItem.Container.move_to (DragItem, target);
						}
						return;
					}
					if (hover_idx > last_cat_idx) {
						if (drag_idx != last_cat_idx) {
							var target = elements.get (last_cat_idx);
							if (target != DragItem && get_drag_category (target) == drag_cat)
								DragItem.Container.move_to (DragItem, target);
						}
						return;
					}
					if (hovered_item is SeparatorDockItem || hovered_item is PinnedExpanderDockItem)
						return;

					if (get_drag_category (hovered_item) == drag_cat)
						DragItem.Container.move_to (DragItem, hovered_item);
					return;
				}
				
				// Free Mode: System Tray icons reorder strictly inside their dedicated [Tray] group
				if (DragItem is TrayDockItem) {
					int first_tray = -1;
					int last_tray = -1;
					for (int i = 0; i < elements.size; i++) {
						if (elements.get (i) is TrayDockItem) {
							if (first_tray < 0)
								first_tray = i;
							last_tray = i;
						}
					}
					if (first_tray < 0 || last_tray < 0)
						return;
					if (hover_idx < first_tray) {
						if (drag_idx != first_tray) {
							var target = elements.get (first_tray);
							if (target != DragItem && target is TrayDockItem)
								DragItem.Container.move_to (DragItem, target);
						}
						return;
					}
					if (hover_idx > last_tray) {
						if (drag_idx != last_tray) {
							var target = elements.get (last_tray);
							if (target != DragItem && target is TrayDockItem)
								DragItem.Container.move_to (DragItem, target);
						}
						return;
					}
					if (hovered_item is TrayDockItem)
						DragItem.Container.move_to (DragItem, hovered_item);
					return;
				}

				// Identify Preferences anchor, separators, and Trash markers
				int sep_pref_idx = -1;
				if (controller.prefs.AnchorAlwaysLeft && elements.size > 1 && elements.get (1) is SeparatorDockItem) {
					var first_el = elements.get (0);
					if (first_el is PreferencesDockItem || (first_el is DockItem && ((DockItem) first_el).Prefs != null && ((DockItem) first_el).Prefs.Launcher == "docklet://preferences")) {
						sep_pref_idx = 1;
					}
				}

				int right_anchor_idx = -1;
				for (int i = 0; i < elements.size; i++) {
					var el = elements.get (i);
					if (el is TrayDockItem || el is TrashDockItem) {
						right_anchor_idx = i;
						break;
					}
				}

				int sep_right_idx = -1;
				if (right_anchor_idx > 0 && elements.get (right_anchor_idx - 1) is SeparatorDockItem) {
					sep_right_idx = right_anchor_idx - 1;
				}

				int sep_transient_idx = -1;
				for (int i = 0; i < elements.size; i++) {
					if (elements.get (i) is SeparatorDockItem && i != sep_pref_idx && i != sep_right_idx) {
						if (right_anchor_idx >= 0 && i >= right_anchor_idx)
							break;
						sep_transient_idx = i;
						break;
					}
				}

				// Rule 0: No item can ever move to index 0 or before/onto the separator after Preferences.
				if (sep_pref_idx >= 0 && hover_idx <= sep_pref_idx) {
					if (sep_pref_idx + 1 < elements.size && drag_idx != sep_pref_idx + 1) {
						var target = elements.get (sep_pref_idx + 1);
						if (target != DragItem && !(target is SeparatorDockItem) && !(target is TrashDockItem) && !(target is TrayDockItem))
							DragItem.Container.move_to (DragItem, target);
					}
					return;
				}

				// Rule 1: No app/docklet can ever move to or beyond the separator before System Tray or Trash.
				// For pinned apps, clamp before sep_transient_idx (if present) so hovering System Tray never
				// pushes a pinned app across into [Running Unpinned].
				int limit_right_idx = sep_right_idx >= 0 ? sep_right_idx : right_anchor_idx;
				if (limit_right_idx >= 0 && hover_idx >= limit_right_idx) {
					int clamp_limit = (!(DragItem is TransientDockItem) && sep_transient_idx > 0)
						? sep_transient_idx : limit_right_idx;
					if (clamp_limit > 0 && drag_idx != clamp_limit - 1) {
						var target = elements.get (clamp_limit - 1);
						if (target != DragItem && !(target is SeparatorDockItem) && !(target is TrashDockItem) && !(target is TrayDockItem))
							DragItem.Container.move_to (DragItem, target);
					}
					return;
				}

				// Rule 2: Crossing separator between pinned and transient (unpinned) items:
				if (hovered_item is SeparatorDockItem) {
					if (sep_transient_idx >= 0 && hover_idx == sep_transient_idx) {
						if (drag_idx < sep_transient_idx && sep_transient_idx + 1 < elements.size) {
							// Moving right across separator into transient section
							var target = elements.get (sep_transient_idx + 1);
							if (target != DragItem && !(target is SeparatorDockItem) && !(target is TrashDockItem) && !(target is TrayDockItem))
								DragItem.Container.move_to (DragItem, target);
						} else if (drag_idx > sep_transient_idx && sep_transient_idx > 0) {
							// Moving left across separator into pinned section
							var target = elements.get (sep_transient_idx - 1);
							if (target != DragItem && !(target is SeparatorDockItem))
								DragItem.Container.move_to (DragItem, target);
						}
					}
					return;
				}

				// Rule 3: Ordinary item hover within allowed bounds
				if (!(hovered_item is PinnedExpanderDockItem))
					DragItem.Container.move_to (DragItem, hovered_item);
			}
			
			if (drag_hover_timer_id > 0U) {
				GLib.Source.remove (drag_hover_timer_id);
				drag_hover_timer_id = 0U;
			}
			
			bool is_wayplank_drag = (find_peer_dock_drag () != null || FolderMenuWindow.has_active_folder_drag ());
			if (ExternalDragActive && !is_wayplank_drag && drag_data != null)
				drag_hover_timer_id = GLib.Timeout.add (1500, () => {
					unowned DockItem item = controller.window.HoveredItem;
					if (item != null)
						item.scrolled (Gdk.ScrollDirection.DOWN, 0, Gtk.get_current_event_time ());
					else
						drag_hover_timer_id = 0U;
					return item != null;
				});

			if (ExternalDragActive && !is_wayplank_drag) {
				unowned DockItem? target = controller.window.HoveredItem;
				if (target != null && !(target is PlaceholderDockItem)) {
					if (target != spring_hover_target)
						start_spring_loaded_timer (target);
				} else {
					cancel_spring_loaded_timer ();
				}
			} else if (is_wayplank_drag) {
				cancel_spring_loaded_timer ();
			}
		}

		void start_spring_loaded_timer (DockItem target)
		{
			cancel_spring_loaded_timer ();
			
			spring_hover_target = target;
			spring_hover_timer_id = GLib.Timeout.add (500, () => {
				spring_hover_timer_id = 0U;
				if (ExternalDragActive && spring_hover_target != null && controller.window.HoveredItem == spring_hover_target) {
					handle_spring_loaded_hover (spring_hover_target);
				}
				return GLib.Source.REMOVE;
			});
		}

		void cancel_spring_loaded_timer ()
		{
			if (spring_hover_timer_id > 0U) {
				GLib.Source.remove (spring_hover_timer_id);
				spring_hover_timer_id = 0U;
			}
			spring_hover_target = null;
		}

		void handle_spring_loaded_hover (DockItem item)
		{
			item.trigger_bounce ();

			var launcher = item.Launcher;
			if (launcher != null && launcher != "") {
				var windows = WindowManager.get_default ().matching_windows (launcher);
				if (windows.size > 0) {
					message ("Wayplank: spring-loaded hover on '%s' -> activate window %s", item.Text, windows[0].Id);
					Hal.Windows.perform_window_action (windows[0].Id, WindowAction.ACTIVATE);
				}
			}
		}

		void enable_drag_to (DockWindow window)
		{
			string[] core_atoms = {
				"text/uri-list",
				"text/plank-uri-list",
				"text/plain;charset=utf-8",
				"UTF8_STRING",
				"text/plain",
				"STRING",
				"text/x-moz-url",
				"text/html"
			};
			string[] extra_atoms = Hal.Apps.get_extra_drop_target_atoms ();
			var entries = new Gtk.TargetEntry[core_atoms.length + extra_atoms.length];
			int idx = 0;
			foreach (unowned string atom in core_atoms)
				entries[idx++] = { atom, 0, 0 };
			foreach (unowned string atom in extra_atoms)
				entries[idx++] = { atom, 0, 0 };

			Gtk.drag_dest_set (window, Gtk.DestDefaults.MOTION | Gtk.DestDefaults.DROP,
				entries,
				Gdk.DragAction.COPY | Gdk.DragAction.MOVE | Gdk.DragAction.LINK | Gdk.DragAction.ASK);
		}
		
		void disable_drag_to (DockWindow window)
		{
			Gtk.drag_dest_unset (window);
		}
		
		public void cancel_stale_internal_drag_if_released (Gdk.ModifierType state)
		{
			if (!InternalDragActive)
				return;
			if ((state & Gdk.ModifierType.BUTTON1_MASK) != 0)
				return;

			cancel_drag_timers ();
			cancel_drag_watchdog ();
			cancel_spring_loaded_timer ();
			if (drag_item_redraw_handler_id > 0UL) {
				if (DragItem != null)
					GLib.SignalHandler.disconnect (DragItem, drag_item_redraw_handler_id);
				drag_item_redraw_handler_id = 0UL;
			}
			var stale_ctx = active_drag_context;
			active_drag_context = null;
			InternalDragActive = false;
			InternalReorderIntent = false;
			DragItem = null;
			if (active_drag_owner == this)
				active_drag_owner = null;
			drop_target_item = null;
			dropped_on_target = false;
			left_dock_during_drag = false;
			last_hovered_trash = false;
			if (stale_ctx != null)
				Hal.Shell.end_drag_pointer_grab (stale_ctx);

			unowned DefaultApplicationDockItemProvider? default_app_provider = controller.default_provider as DefaultApplicationDockItemProvider;
			if (default_app_provider != null)
				default_app_provider.refresh_separators ();
			controller.check_collapse_after_interaction ();
			controller.schedule_serialize_item_positions ();
			disconnect_hovered_item_handler ();
			if (controller.renderer != null)
				controller.renderer.animated_draw ();
			if (controller.hide_manager != null)
				controller.hide_manager.update_hovered ();
		}

		public void start_drag (DockWindow window, DockItem item, Gdk.EventMotion event, int start_x, int start_y)
		{
			if (is_cleaned_up || InternalDragActive || ExternalDragActive || !is_item_draggable (item))
				return;

			pending_drag_item = item;
			Gtk.TargetEntry te = { "text/plank-uri-list", Gtk.TargetFlags.SAME_APP, 0 };
			var targets = new Gtk.TargetList ({ te });
			Gtk.drag_begin_with_coordinates (window, targets, Gdk.DragAction.MOVE | Gdk.DragAction.PRIVATE,
				(int) Gdk.BUTTON_PRIMARY, (Gdk.Event) event, start_x, start_y);
		}

		void enable_drag_from (DockWindow window)
		{
		}
		
		void disable_drag_from (DockWindow window)
		{
			pending_drag_item = null;
			window.disarm_drag_candidate ();
		}
	}
}

