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
	 * One system tray icon shown as a docklet. It has no .dockitem file and
	 * lives only while the owning application exposes its tray icon.
	 */
	public class TrayDockItem : DockItem
	{
		public const string URI_PREFIX = "docklet://tray/";

		static Gee.HashSet<string>? added_theme_paths = null;

		public string TrayKey { get; construct; }

		/** Fraction of the dock icon size used for the tray icon (0.5 - 1.0). */
		public double IconScale { get; set; default = 1.0; }

		/** True while the owning tray application reports Status == "NeedsAttention". */
		public bool NeedsAttention { get; private set; default = false; }

		bool opens_menu = false;
		// Bitmap icons (SNI pixmaps, PNG files) are drawn pixel-exact instead of being stretched
		Gdk.Pixbuf? raster = null;

		public TrayDockItem (string key)
		{
			var prefs = new DockItemPreferences ();
			prefs.Launcher = URI_PREFIX + key;
			GLib.Object (Prefs: prefs, TrayKey: key);
		}

		construct
		{
			notify["IconScale"].connect (reset_icon_buffer);
			disable_icon_downscaling ();
			update_from_tray ();
		}

		public override bool is_valid ()
		{
			return true;
		}

		public override bool can_be_removed ()
		{
			return false;
		}

		public override void cleanup ()
		{
			raster = null;
			base.cleanup ();
		}

		/** Whether a primary click should open the menu instead of activating the item. */
		public bool opens_menu_on_click ()
		{
			return opens_menu;
		}

		public virtual void update_from_tray ()
		{
			var info = Hal.Tray.get_item (TrayKey);
			if (info == null)
				return;

			if (info.icon_theme_path != "") {
				if (added_theme_paths == null)
					added_theme_paths = new Gee.HashSet<string> ();
				if (added_theme_paths.add (info.icon_theme_path))
					DrawingService.get_icon_theme ().append_search_path (info.icon_theme_path);
			}

			bool attention = (info.status == "NeedsAttention");
			NeedsAttention = attention;
			string name = (attention && info.attention_icon_name != "") ? info.attention_icon_name : info.icon_name;
			Gdk.Pixbuf? pixmap = (attention && info.attention_pixbuf != null) ? info.attention_pixbuf : info.icon_pixbuf;

			// Prefer a themed icon (scales cleanly), retrying with "-symbolic" for themes that only ship symbolic tray icons
			string resolved_name = "";
			if (name != "") {
				if (DrawingService.try_load_icon (name, 16, 16) != null) {
					resolved_name = name;
				} else if (!name.has_suffix ("-symbolic") && !Path.is_absolute (name) && !name.has_prefix ("file://")
					&& DrawingService.try_load_icon (name + "-symbolic", 16, 16) != null) {
					resolved_name = name + "-symbolic";
				}
			}

			raster = null;
			if (resolved_name != "") {
				ForcePixbuf = null;
				Icon = resolved_name;
				raster = load_bitmap_file (resolved_name);
			} else if (pixmap != null) {
				ForcePixbuf = pixmap;
				raster = pixmap;
			} else if (name != "") {
				ForcePixbuf = null;
				Icon = name;
				raster = load_bitmap_file (name);
			} else {
				ForcePixbuf = null;
				Icon = "image-missing";
			}

			string hover = (info.tooltip != "") ? strip_markup (info.tooltip) : (info.title != "" ? info.title : info.id);
			Text = (hover != "") ? hover : _("Tray Icon");

			opens_menu = info.item_is_menu && info.has_menu;
			Button = opens_menu ? (PopupButton.LEFT | PopupButton.RIGHT) : PopupButton.RIGHT;
			reset_icon_buffer ();
		}

		// Applications such as multiload-ng pass a PNG path as the icon name
		static Gdk.Pixbuf? load_bitmap_file (string name)
		{
			string path = name.has_prefix ("file://") ? name.substring ("file://".length) : name;
			if (!Path.is_absolute (path) || path.down ().has_suffix (".svg") || path.down ().has_suffix (".svgz"))
				return null;
			if (path.down ().has_suffix (".png")) {
				var fast = DrawingService.load_png_pixbuf_fast (path);
				if (fast != null)
					return fast;
			}
			try {
				return new Gdk.Pixbuf.from_file (path);
			} catch (Error e) {
				return null;
			}
		}

		static string strip_markup (string text)
		{
			string plain = text;
			try {
				Pango.parse_markup (text, -1, 0, null, out plain, null);
			} catch (Error e) { }
			return plain.strip ();
		}

		protected override void draw_icon (Surface surface)
		{
			double scale = IconScale.clamp (0.5, 1.0);
			if (raster != null) {
				draw_raster (surface, raster, scale);
				return;
			}
			if (scale >= 0.999) {
				base.draw_icon (surface);
				return;
			}
			int w = int.max (1, (int) Math.round (surface.Width * scale));
			int h = int.max (1, (int) Math.round (surface.Height * scale));
			var inner = new Surface.with_surface (w, h, surface);
			base.draw_icon (inner);
			unowned Cairo.Context cr = surface.Context;
			cr.set_source_surface (inner.Internal, (surface.Width - w) / 2, (surface.Height - h) / 2);
			cr.paint ();
		}

		// At the dock's resting icon size bitmaps are painted 1:1 (only shrunk if they do not fit);
		// zoomed sizes scale them proportionally
		void draw_raster (Surface surface, Gdk.Pixbuf pixbuf, double scale)
		{
			double sx = 1.0, sy = 1.0;
			surface.Internal.get_device_scale (out sx, out sy);
			int phys_w = (int) Math.round (surface.Width * sx);
			int phys_h = (int) Math.round (surface.Height * sy);

			unowned DockController? dock = get_dock ();
			int rest_size = (dock != null) ? dock.prefs.IconSize : phys_w;
			double ratio = scale * phys_w / (double) int.max (1, rest_size);
			int w = (int) Math.round (pixbuf.width * ratio);
			int h = (int) Math.round (pixbuf.height * ratio);
			double fit = double.min (1.0, double.min (phys_w * scale / double.max (1, w), phys_h * scale / double.max (1, h)));
			w = int.max (1, (int) (w * fit));
			h = int.max (1, (int) (h * fit));

			Gdk.Pixbuf? pb = (w == pixbuf.width && h == pixbuf.height)
				? pixbuf : pixbuf.scale_simple (w, h, Gdk.InterpType.BILINEAR);
			if (pb == null)
				return;

			unowned Cairo.Context cr = surface.Context;
			cr.save ();
			cr.scale (1.0 / sx, 1.0 / sy);
			Gdk.cairo_set_source_pixbuf (cr, pb, (phys_w - pb.width) / 2, (phys_h - pb.height) / 2);
			cr.paint ();
			cr.restore ();
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.LEFT)
				Hal.Tray.activate (TrayKey);
			else if (button == PopupButton.MIDDLE)
				Hal.Tray.secondary_activate (TrayKey);
			return AnimationType.NONE;
		}

		protected override AnimationType on_scrolled (Gdk.ScrollDirection direction, Gdk.ModifierType mod, uint32 event_time)
		{
			switch (direction) {
			case Gdk.ScrollDirection.UP:
				Hal.Tray.scroll (TrayKey, 1, false);
				break;
			case Gdk.ScrollDirection.DOWN:
				Hal.Tray.scroll (TrayKey, -1, false);
				break;
			case Gdk.ScrollDirection.LEFT:
				Hal.Tray.scroll (TrayKey, -1, true);
				break;
			case Gdk.ScrollDirection.RIGHT:
				Hal.Tray.scroll (TrayKey, 1, true);
				break;
			default:
				break;
			}
			return AnimationType.NONE;
		}

		public static string resolve_label_for_info (TrayItemInfo info)
		{
			string hover = (info.tooltip != "") ? strip_markup (info.tooltip) : (info.title != "" ? info.title : info.id);
			return (hover != "") ? hover : _("Tray Icon");
		}

		public static Gdk.Pixbuf? resolve_pixbuf_for_key (string key, int size, bool dark_surface)
		{
			var info = Hal.Tray.get_item (key);
			if (info == null)
				return null;
			if (info.icon_theme_path != "") {
				if (added_theme_paths == null)
					added_theme_paths = new Gee.HashSet<string> ();
				if (added_theme_paths.add (info.icon_theme_path))
					DrawingService.get_icon_theme ().append_search_path (info.icon_theme_path);
			}
			bool attention = (info.status == "NeedsAttention");
			string name = (attention && info.attention_icon_name != "") ? info.attention_icon_name : info.icon_name;
			Gdk.Pixbuf? pixmap = (attention && info.attention_pixbuf != null) ? info.attention_pixbuf : info.icon_pixbuf;

			Gdk.Pixbuf? pb = null;
			if (name != "") {
				pb = DrawingService.try_load_icon (name, size, size);
				if (pb == null && !name.has_suffix ("-symbolic") && !Path.is_absolute (name) && !name.has_prefix ("file://"))
					pb = DrawingService.try_load_icon (name + "-symbolic", size, size);
				if (pb == null)
					pb = load_bitmap_file (name);
			}
			if (pb == null && pixmap != null)
				pb = pixmap;
			if (pb == null && name != "")
				pb = DrawingService.load_icon (name, size, size);
			if (pb == null)
				pb = DrawingService.load_icon ("image-missing", size, size);
			if (pb != null) {
				pb = DrawingService.ar_scale (pb, size, size);
				if (pb != null)
					pb = DrawingService.ensure_icon_contrast (pb, dark_surface);
			}
			return pb;
		}

		public delegate void TrayMenuActionCallback ();

		public static Gee.ArrayList<Gtk.MenuItem> build_menu_items_for_key (string key, owned TrayMenuActionCallback? on_action = null)
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();
			var root = Hal.Tray.get_menu (key);
			if (root != null) {
				foreach (var node in root.children) {
					var item = build_menu_item_static (key, node, on_action);
					if (item != null)
						items.add (item);
				}
			}
			return items;
		}

		static Gtk.MenuItem? build_menu_item_static (string key, TrayMenuNode node, TrayMenuActionCallback? on_action)
		{
			if (!node.visible)
				return null;
			if (node.is_separator)
				return new Gtk.SeparatorMenuItem ();

			Gtk.MenuItem item;
			if (node.toggle_type == "checkmark" || node.toggle_type == "radio") {
				var check = new Gtk.CheckMenuItem.with_mnemonic (node.label);
				check.draw_as_radio = (node.toggle_type == "radio");
				check.active = (node.toggle_state == 1);
				item = check;
			} else if (node.icon_pixbuf != null) {
				item = create_menu_item_with_pixbuf (node.label, node.icon_pixbuf, true);
			} else {
				item = create_menu_item (node.label, node.icon_name != "" ? node.icon_name : null, node.icon_name != "");
			}
			item.sensitive = node.enabled;

			if (node.children.size > 0) {
				var submenu = new Gtk.Menu ();
				foreach (var child in node.children) {
					var sub = build_menu_item_static (key, child, on_action);
					if (sub != null) {
						sub.show_all ();
						submenu.append (sub);
					}
				}
				item.submenu = submenu;
			} else {
				string k_cap = key;
				int id = node.id;
				item.activate.connect (() => {
					Hal.Tray.menu_clicked (k_cap, id);
					if (on_action != null)
						on_action ();
				});
			}
			return item;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			return build_menu_items_for_key (TrayKey, null);
		}
	}

	/**
	 * Single 2x2 live mosaic System Tray dock tile (Option B) opening TrayPopupWindow
	 * on left-click. Subclasses TrayDockItem with IconScale = 1.0 so Provider/PositionManager
	 * automatically anchor it in the rightmost [Tray] zone before Trash.
	 */
	public class TrayMosaicDockItem : TrayDockItem
	{
		public const string MOSAIC_KEY = "__wayplank_tray_mosaic__";

		bool any_attention = false;

		public TrayMosaicDockItem ()
		{
			base (MOSAIC_KEY);
			IconScale = 1.0;
			Button = PopupButton.RIGHT;
			refresh_from_tray ();
		}

		public override void update_from_tray ()
		{
			refresh_from_tray ();
		}

		public void refresh_from_tray ()
		{
			var keys = Hal.Tray.list_items ();
			any_attention = false;
			string urgent_name = "";
			foreach (var k in keys) {
				var info = Hal.Tray.get_item (k);
				if (info != null && info.status == "NeedsAttention") {
					any_attention = true;
					if (urgent_name == "")
						urgent_name = resolve_label_for_info (info);
				}
			}

			if (keys.size == 0) {
				Text = _("System Tray");
			} else if (any_attention && urgent_name != "") {
				Text = "%s (%d) — %s".printf (_("System Tray"), keys.size, urgent_name);
			} else {
				Text = "%s (%d)".printf (_("System Tray"), keys.size);
			}

			reset_icon_buffer ();
		}

		protected override void draw_icon_fast (Surface surface)
		{
			unowned Cairo.Context cr = surface.Context;
			var width = surface.Width;
			var height = surface.Height;
			var radius = 3 + 6 * height / (128 - 48);
			double x_scale = 1.0, y_scale = 1.0;
			surface.Internal.get_device_scale (out x_scale, out y_scale);
			var line_width_half = 0.5 * (int) double.max (x_scale, y_scale);

			cr.move_to (radius, line_width_half);
			cr.arc (width - radius - line_width_half, radius + line_width_half, radius, -Math.PI_2, 0);
			cr.arc (width - radius - line_width_half, height - radius - line_width_half, radius, 0, Math.PI_2);
			cr.arc (radius + line_width_half, height - radius - line_width_half, radius, Math.PI_2, Math.PI);
			cr.arc (radius + line_width_half, radius + line_width_half, radius, Math.PI, -Math.PI_2);
			cr.close_path ();

			if (any_attention)
				cr.set_source_rgba (0.96, 0.62, 0.04, 0.92);
			else
				cr.set_source_rgba (1, 1, 1, 0.6);
			cr.set_line_width (any_attention ? 3 * line_width_half : 2 * line_width_half);
			cr.stroke_preserve ();

			var rg = new Cairo.Pattern.radial (width / 2, height, height / 8, width / 2, height, height);
			rg.add_color_stop_rgba (0, 0, 0, 0, 1);
			rg.add_color_stop_rgba (1, 0, 0, 0, 0.6);
			cr.set_source (rg);
			cr.fill ();
		}

		protected override void draw_icon (Surface surface)
		{
			unowned Cairo.Context cr = surface.Context;
			var width = surface.Width;
			var height = surface.Height;
			var radius = 3 + 6 * height / (128 - 48);

			draw_icon_fast (surface);

			var all_keys = Hal.Tray.list_items ();
			if (all_keys.size == 0) {
				var empty_pb = DrawingService.load_icon ("preferences-system-notifications;;docklet-dnd", (int) (width * 0.62), (int) (height * 0.62));
				if (empty_pb != null) {
					empty_pb = DrawingService.ensure_icon_contrast (empty_pb, true);
					Gdk.cairo_set_source_pixbuf (cr, empty_pb,
						(width - empty_pb.width) / 2,
						(height - empty_pb.height) / 2);
					cr.paint ();
				}
				return;
			}

			// Promote NeedsAttention items to slot #0 so urgent notifications are visible immediately
			var ordered = new Gee.ArrayList<string> ();
			foreach (var k in all_keys) {
				var info = Hal.Tray.get_item (k);
				if (info != null && info.status == "NeedsAttention")
					ordered.add (k);
			}
			foreach (var k in all_keys) {
				if (!ordered.contains (k))
					ordered.add (k);
			}

			var icon_width = (int) ((width - 80 * radius / 33.0) / 2.0);
			var icon_height = (int) ((height - 80 * radius / 33.0) / 2.0);
			var offset = (int) ((width - 2 * icon_width) / 3.0);
			int limit = int.min (4, ordered.size);

			for (int pos = 0; pos < limit; pos++) {
				int x = pos % 2;
				int y = pos / 2;
				if (icon_width <= 0 || icon_height <= 0)
					continue;
				var pb = resolve_pixbuf_for_key (ordered.get (pos), int.max (icon_width, icon_height), true);
				if (pb != null) {
					pb = DrawingService.ar_scale (pb, icon_width, icon_height);
					if (pb != null) {
						Gdk.cairo_set_source_pixbuf (cr, pb,
							x * (icon_width + offset) + offset + (icon_width - pb.width) / 2,
							y * (icon_height + offset) + offset + (icon_height - pb.height) / 2);
						cr.paint ();
					}
				}
			}
		}

		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			return AnimationType.NONE;
		}

		protected override AnimationType on_scrolled (Gdk.ScrollDirection direction, Gdk.ModifierType mod, uint32 event_time)
		{
			return AnimationType.NONE;
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			return new Gee.ArrayList<Gtk.MenuItem> ();
		}
	}

	/**
	 * Keeps the tray icons of one dock in sync with `Hal.Tray` and the dock settings
	 * (Option A: Inline Strip vs Option B: 2x2 Live Mosaic Icon + TrayPopupWindow).
	 */
	public class TrayManager : GLib.Object
	{
		static int active_tray_docks = 0;

		unowned DockController controller;
		Gee.HashMap<string, TrayDockItem> items = new Gee.HashMap<string, TrayDockItem> ();
		TrayMosaicDockItem? mosaic_item = null;
		bool connected = false;
		bool is_cleaning_up = false;
		int last_synced_mode = -1;
		uint mosaic_refresh_timer_id = 0U;

		public TrayManager (DockController controller)
		{
			this.controller = controller;
			controller.prefs.notify["ShowTray"].connect (sync);
			controller.prefs.notify["TrayMode"].connect (sync);
			controller.prefs.notify["TrayIconScale"].connect (apply_scale);
			sync ();
		}

		public void cleanup ()
		{
			if (is_cleaning_up)
				return;
			is_cleaning_up = true;
			last_synced_mode = -1;
			cancel_mosaic_refresh_timer ();
			controller.prefs.notify["ShowTray"].disconnect (sync);
			controller.prefs.notify["TrayMode"].disconnect (sync);
			controller.prefs.notify["TrayIconScale"].disconnect (apply_scale);
			disconnect_tray ();
			remove_all ();
			remove_mosaic_item ();
		}

		void cancel_mosaic_refresh_timer ()
		{
			if (mosaic_refresh_timer_id > 0U) {
				GLib.Source.remove (mosaic_refresh_timer_id);
				mosaic_refresh_timer_id = 0U;
			}
		}

		void schedule_mosaic_refresh ()
		{
			if (is_cleaning_up || mosaic_refresh_timer_id > 0U)
				return;
			mosaic_refresh_timer_id = GLib.Timeout.add (120, () => {
				mosaic_refresh_timer_id = 0U;
				if (is_cleaning_up || effective_tray_mode () != DockPreferences.TRAY_MODE_POPUP)
					return GLib.Source.REMOVE;
				if (mosaic_item != null)
					mosaic_item.refresh_from_tray ();
				if (controller.tray_popup != null)
					controller.tray_popup.refresh_if_visible ();
				return GLib.Source.REMOVE;
			});
		}

		void disconnect_tray ()
		{
			if (!connected)
				return;
			Hal.Tray.item_added.disconnect (add_key);
			Hal.Tray.item_removed.disconnect (remove_key);
			Hal.Tray.item_changed.disconnect (change_key);
			connected = false;
			active_tray_docks = int.max (0, active_tray_docks - 1);
			if (active_tray_docks == 0)
				Hal.Tray.cleanup ();
		}

		int effective_tray_mode ()
		{
			if (!controller.prefs.ShowTray)
				return DockPreferences.TRAY_MODE_OFF;
			int m = controller.prefs.TrayMode;
			return (m == DockPreferences.TRAY_MODE_POPUP)
				? DockPreferences.TRAY_MODE_POPUP
				: DockPreferences.TRAY_MODE_INLINE;
		}

		void sync ()
		{
			if (is_cleaning_up)
				return;
			int mode = effective_tray_mode ();
			if (mode == last_synced_mode)
				return;
			last_synced_mode = mode;
			cancel_mosaic_refresh_timer ();
			if (mode == DockPreferences.TRAY_MODE_OFF) {
				if (controller.tray_popup != null && controller.tray_popup.get_visible ())
					controller.tray_popup.close_menu (true);
				disconnect_tray ();
				remove_all ();
				remove_mosaic_item ();
				refresh ();
				controller.schedule_auto_delete_if_empty ();
				return;
			}
			if (!connected) {
				Hal.Tray.item_added.connect (add_key);
				Hal.Tray.item_removed.connect (remove_key);
				Hal.Tray.item_changed.connect (change_key);
				connected = true;
				active_tray_docks++;
			}
			Hal.Tray.start ();

			if (mode == DockPreferences.TRAY_MODE_POPUP) {
				remove_all ();
				sync_mosaic_item ();
			} else {
				if (controller.tray_popup != null && controller.tray_popup.get_visible ())
					controller.tray_popup.close_menu (true);
				remove_mosaic_item ();
				foreach (var key in Hal.Tray.list_items ())
					add_key (key);
			}
		}

		bool is_tray_only_dock ()
		{
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov == null)
				return false;
			foreach (var el in prov.Elements) {
				if (el is SeparatorDockItem || el is PinnedExpanderDockItem
					|| el is PlaceholderDockItem || el is TrayDockItem)
					continue;
				return false;
			}
			return true;
		}

		void sync_mosaic_item ()
		{
			if (is_cleaning_up)
				return;
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov == null)
				return;

			bool has_items = (Hal.Tray.list_items ().size > 0);
			bool should_show = has_items || is_tray_only_dock ();

			if (!should_show) {
				if (controller.tray_popup != null && controller.tray_popup.get_visible ())
					controller.tray_popup.close_menu (true);
				if (mosaic_item != null) {
					remove_mosaic_item ();
					refresh ();
				}
				return;
			}

			if (mosaic_item == null) {
				mosaic_item = new TrayMosaicDockItem ();
				prov.add (mosaic_item);
			} else {
				mosaic_item.refresh_from_tray ();
			}
			if (controller.tray_popup != null)
				controller.tray_popup.refresh_if_visible ();
			refresh ();
		}

		void remove_mosaic_item ()
		{
			if (mosaic_item == null)
				return;
			var old = mosaic_item;
			mosaic_item = null;
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov != null && prov.Elements.contains (old))
				prov.remove (old);
			old.cleanup ();
		}

		double scale ()
		{
			return controller.prefs.TrayIconScale / 100.0;
		}

		void apply_scale ()
		{
			if (is_cleaning_up || effective_tray_mode () != DockPreferences.TRAY_MODE_INLINE)
				return;
			double s = scale ();
			foreach (var item in items.values)
				item.IconScale = s;
			if (items.size == 0)
				return;
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov != null) {
				prov.refresh_pinned_accordion ();
				prov.refresh_docklets_accordion ();
			}
			if (controller.renderer != null && controller.renderer.theme != null) {
				controller.position_manager.update (controller.renderer.theme);
				controller.renderer.animated_draw ();
				if (controller.window != null) {
					controller.window.update_icon_regions ();
					controller.window.set_input_mask ();
				}
			}
		}

		unowned DefaultApplicationDockItemProvider? provider ()
		{
			return controller.default_provider as DefaultApplicationDockItemProvider;
		}

		void add_key (string key)
		{
			if (is_cleaning_up)
				return;
			if (effective_tray_mode () == DockPreferences.TRAY_MODE_POPUP) {
				sync_mosaic_item ();
				return;
			}
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov == null || items.has_key (key))
				return;
			var item = new TrayDockItem (key);
			item.IconScale = scale ();
			items[key] = item;

			// maintain_separator () always anchors TrayDockItem in its own rightmost group before Trash
			prov.add (item);
			refresh ();
		}

		void remove_key (string key)
		{
			if (is_cleaning_up)
				return;
			if (effective_tray_mode () == DockPreferences.TRAY_MODE_POPUP) {
				sync_mosaic_item ();
				return;
			}
			var item = items[key];
			if (item == null)
				return;
			items.unset (key);
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov != null && prov.Elements.contains (item))
				prov.remove (item);
			item.cleanup ();
			refresh ();
		}

		void change_key (string key)
		{
			if (is_cleaning_up)
				return;
			if (effective_tray_mode () == DockPreferences.TRAY_MODE_POPUP) {
				schedule_mosaic_refresh ();
				return;
			}
			var item = items[key];
			if (item != null) {
				bool was_attention = item.NeedsAttention;
				item.update_from_tray ();
				if (item.NeedsAttention != was_attention) {
					unowned DefaultApplicationDockItemProvider? prov = provider ();
					if (prov != null)
						prov.refresh_tray_accordion ();
				}
			}
		}

		void remove_all ()
		{
			foreach (var key in items.keys.to_array ()) {
				var item = items[key];
				items.unset (key);
				if (item != null) {
					unowned DefaultApplicationDockItemProvider? prov = provider ();
					if (prov != null && prov.Elements.contains (item))
						prov.remove (item);
					item.cleanup ();
				}
			}
		}

		void refresh ()
		{
			if (is_cleaning_up || controller.window == null)
				return;
			unowned DefaultApplicationDockItemProvider? prov = provider ();
			if (prov == null)
				return;
			prov.refresh_tray_accordion ();
			prov.refresh_separators ();
			if (controller.renderer != null && controller.renderer.theme != null) {
				controller.update_items ();
				controller.position_manager.update (controller.renderer.theme);
				controller.renderer.reset_buffers ();
				controller.renderer.animated_draw ();
				// The dock grows or shrinks, so its click region must follow
				if (controller.window != null) {
					controller.window.update_icon_regions ();
					controller.window.set_input_mask ();
				}
			}
		}
	}
}
