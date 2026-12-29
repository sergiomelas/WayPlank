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
	 * A dock item for files or folders on the dock.
	 *
	 * Folders act like stacks and display the contents of the folder in the
	 * popup menu. Files just open the associated file.
	 */
	public class FileDockItem : DockItem
	{
		const string DEFAULT_ICONS = "inode-directory;;folder";
		
		public File OwnedFile { get; protected construct set; }
		
		FileMonitor? dir_monitor;
		uint dir_refresh_timer_id = 0U;
		bool dir_refresh_needs_discovery = false;
		Gee.ArrayList<string> contained_launchers = new Gee.ArrayList<string> ();
		string[]? cached_tile_icons = null;
		Gdk.Pixbuf?[]? cached_tile_pixbufs = null;
		bool is_window_connected = false;
		ulong custom_icon_changed_id = 0UL;
		ulong theme_changed_id = 0UL;
		
		/**
		 * {@inheritDoc}
		 */
		public FileDockItem.with_file (GLib.File file)
		{
			var prefs = new DockItemPreferences ();
			prefs.Launcher = file.get_uri ();
			
			GLib.Object (Prefs: prefs, OwnedFile: file);
		}
		
		/**
		 * {@inheritDoc}
		 */
		public FileDockItem.with_dockitem_file (GLib.File file)
		{
			var prefs = new DockItemPreferences.with_file (file);
			
			GLib.Object (Prefs: prefs, OwnedFile: File.new_for_uri (prefs.Launcher));
		}

		/**
		 * {@inheritDoc}
		 */
		public FileDockItem.with_dockitem_filename (string filename)
		{
			var prefs = new DockItemPreferences.with_filename (filename);
			
			GLib.Object (Prefs: prefs, OwnedFile: File.new_for_uri (prefs.Launcher));
		}
		
		construct
		{
			load_from_launcher ();
			if (theme_changed_id == 0UL)
				theme_changed_id = SystemTheme.get_default ().theme_changed.connect (handle_system_theme_changed);
		}
		
		~FileDockItem ()
		{
			disconnect_theme_signal ();
			stop_monitor ();
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
		}

		public override void cleanup ()
		{
			disconnect_theme_signal ();
			stop_monitor ();
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			base.cleanup ();
		}

		void disconnect_theme_signal ()
		{
			if (theme_changed_id != 0UL) {
				var sys_theme = SystemTheme.get_default ();
				if (GLib.SignalHandler.is_connected (sys_theme, theme_changed_id))
					sys_theme.disconnect (theme_changed_id);
				theme_changed_id = 0UL;
			}
		}
		
		/**
		 * {@inheritDoc}
		 */
		protected override void load_from_launcher ()
		{
			stop_monitor ();
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			
			if (Prefs.Launcher == "")
				return;
			
			OwnedFile = File.new_for_uri (Prefs.Launcher);
			Icon = resolve_folder_icon ();
			
			if (!OwnedFile.is_native ()) {
				Text = OwnedFile.get_uri ();
				return;
			}
			
			Text = get_display_name (OwnedFile);
			
			if (OwnedFile.query_file_type (0) == FileType.DIRECTORY) {
				try {
					dir_monitor = OwnedFile.monitor_directory (0);
					dir_monitor.changed.connect (handle_dir_changed);
				} catch {
					critical ("Unable to watch the stack directory '%s'.", OwnedFile.get_path () ?? "");
				}
				refresh_contained_launchers ();
				if (!is_window_connected) {
					WindowManager.get_default ().windows_refreshed.connect (update_indicator);
					is_window_connected = true;
				}
				if (custom_icon_changed_id == 0UL) {
					custom_icon_changed_id = CustomIconService.get_default ().icon_changed.connect (handle_custom_icon_changed);
				}
				update_indicator ();
			}
		}

		string resolve_folder_icon ()
		{
			if (Prefs.CustomIcon != "" && DrawingService.has_icon (Prefs.CustomIcon))
				return Prefs.CustomIcon;

			if (OwnedFile != null) {
				var resolved = DrawingService.get_icon_from_file (OwnedFile);
				if (resolved != null && DrawingService.has_icon (resolved))
					return resolved;
			}

			return is_directory () ? DEFAULT_ICONS : "text-x-generic";
		}

		public void apply_custom_icon (string new_icon)
		{
			Prefs.CustomIcon = new_icon;
			if (OwnedFile != null) {
				if (is_directory ())
					Hal.Apps.ensure_launcher_folder (OwnedFile, "", new_icon);
				try {
					var info = new FileInfo ();
					if (Path.is_absolute (new_icon) || new_icon.has_prefix ("file://")) {
						string uri = new_icon.has_prefix ("file://") ? new_icon : File.new_for_path (new_icon).get_uri ();
						info.set_attribute_string ("metadata::custom-icon", uri);
						info.set_attribute_string ("metadata::custom-icon-name", "");
					} else {
						info.set_attribute_string ("metadata::custom-icon-name", new_icon);
						info.set_attribute_string ("metadata::custom-icon", "");
					}
					OwnedFile.set_attributes_from_info (info, FileQueryInfoFlags.NONE, null);
				} catch (Error e) {
					debug ("FileDockItem: GVFS metadata::custom-icon unavailable (persisted in .dockitem): %s", e.message);
				}
			}
			Icon = new_icon;
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			reset_icon_buffer ();
		}

		/**
		 * Restores this folder item to its default icon and presentation.
		 * Clears custom icon metadata on disk when user explicitly resets in IconChooserDialog.
		 */
		public void restore_default_icon ()
		{
			Prefs.CustomIcon = "";
			if (OwnedFile != null) {
				if (is_directory ())
					Hal.Apps.ensure_launcher_folder (OwnedFile, "", "-");
				try {
					var info = new FileInfo ();
					info.set_attribute_string ("metadata::custom-icon", "");
					info.set_attribute_string ("metadata::custom-icon-name", "");
					OwnedFile.set_attributes_from_info (info, FileQueryInfoFlags.NONE, null);
				} catch (Error e) {
					debug ("Failed to clear folder custom icon metadata: %s", e.message);
				}
			}
			Icon = resolve_folder_icon ();
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			reset_icon_buffer ();
		}

		protected override void on_icon_theme_changed ()
		{
			base.on_icon_theme_changed ();
			if (OwnedFile == null)
				return;

			// Re-resolve icon from file against the newly active theme.
			// If the custom icon exists in this theme, use it. If not, fall back to DEFAULT_ICONS.
			// IMPORTANT: Never erase the folder's metadata on disk, so returning to the original theme
			// automatically restores the custom icon!
			Icon = resolve_folder_icon ();
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			reset_icon_buffer ();
		}
		
		void stop_monitor ()
		{
			if (dir_refresh_timer_id > 0U) {
				Source.remove (dir_refresh_timer_id);
				dir_refresh_timer_id = 0U;
			}
			dir_refresh_needs_discovery = false;
			if (dir_monitor != null) {
				dir_monitor.changed.disconnect (handle_dir_changed);
				dir_monitor.cancel ();
				dir_monitor = null;
			}
			if (is_window_connected) {
				WindowManager.get_default ().windows_refreshed.disconnect (update_indicator);
				is_window_connected = false;
			}
			if (custom_icon_changed_id != 0UL) {
				var icon_svc = CustomIconService.get_default ();
				if (GLib.SignalHandler.is_connected (icon_svc, custom_icon_changed_id))
					icon_svc.disconnect (custom_icon_changed_id);
				custom_icon_changed_id = 0UL;
			}
			if (Launcher != null && Launcher != "")
				AppUsageService.get_default ().unregister_folder_apps (Launcher);
		}

		void handle_custom_icon_changed (string uri)
		{
			if (!is_directory ())
				return;
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			reset_icon_buffer ();
		}
		
		[CCode (instance_pos = -1)]
		void handle_dir_changed (File f, File? other, FileMonitorEvent event)
		{
			string? bname = f.get_basename ();
			if (bname != null && Hal.Apps.is_folder_metadata_file (bname))
				return;

			if (event == FileMonitorEvent.CREATED
				|| event == FileMonitorEvent.DELETED
				|| event == FileMonitorEvent.MOVED_IN
				|| event == FileMonitorEvent.MOVED_OUT
				|| event == FileMonitorEvent.CHANGES_DONE_HINT) {
				dir_refresh_needs_discovery = true;
			}

			if (dir_refresh_timer_id > 0U) {
				Source.remove (dir_refresh_timer_id);
				dir_refresh_timer_id = 0U;
			}
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			dir_refresh_timer_id = GLib.Timeout.add (120, () => {
				var self = (FileDockItem?) weak_self.get ();
				if (self == null)
					return false;
				self.dir_refresh_timer_id = 0U;
				bool needs_disc = self.dir_refresh_needs_discovery;
				self.dir_refresh_needs_discovery = false;
				self.cached_tile_icons = null;
				self.cached_tile_pixbufs = null;
				self.reset_icon_buffer ();
				self.refresh_contained_launchers ();
				if (needs_disc) {
					ApplicationDiscovery.get_default ().schedule_refresh ();
					self.update_indicator ();
					if (AbstractMain.app_instance != null)
						AbstractMain.app_instance.sync_windows_across_all_docks ();
				} else {
					self.update_indicator ();
				}
				unowned DefaultApplicationDockItemProvider? prov = (self.Container as DefaultApplicationDockItemProvider);
				if (prov != null)
					prov.refresh_pinned_accordion ();
				return false;
			});
		}

		public void refresh_launchers ()
		{
			cached_tile_icons = null;
			cached_tile_pixbufs = null;
			reset_icon_buffer ();
			refresh_contained_launchers ();
			update_indicator ();
			if (AbstractMain.app_instance != null)
				AbstractMain.app_instance.sync_windows_across_all_docks ();
			unowned DefaultApplicationDockItemProvider? prov = (Container as DefaultApplicationDockItemProvider);
			if (prov != null)
				prov.refresh_pinned_accordion ();
			needs_redraw ();
		}

		public bool has_launcher_for_window (WindowInfo window)
		{
			if (!is_directory () || contained_launchers.size == 0)
				return false;
			var discovery = ApplicationDiscovery.get_default ();
			foreach (var uri in contained_launchers) {
				if (discovery.is_best_launcher_for_window (uri, window))
					return true;
			}
			return false;
		}

		void refresh_contained_launchers ()
		{
			contained_launchers.clear ();
			if (!is_directory ())
				return;

			try {
				var enumerator = OwnedFile.enumerate_children (
					FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_IS_HIDDEN + "," + FileAttribute.STANDARD_TYPE,
					FileQueryInfoFlags.NONE,
					null
				);
				FileInfo? info;
				while ((info = enumerator.next_file (null)) != null) {
					if (info.get_is_hidden ())
						continue;
					var name = info.get_name ();
					if (Hal.Apps.is_folder_metadata_file (name))
						continue;
					var child_file = OwnedFile.get_child (name);
					var child_uri = child_file.get_uri ();
					if (Hal.Apps.is_launcher_uri (child_uri)) {
						contained_launchers.add (child_uri);
					} else if (info.get_file_type () == FileType.DIRECTORY) {
						try {
							var sub_enum = child_file.enumerate_children (
								FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_IS_HIDDEN,
								FileQueryInfoFlags.NONE,
								null
							);
							FileInfo? sub_info;
							while ((sub_info = sub_enum.next_file (null)) != null) {
								if (sub_info.get_is_hidden ())
									continue;
								var sub_name = sub_info.get_name ();
								if (Hal.Apps.is_folder_metadata_file (sub_name))
									continue;
								var sub_uri = child_file.get_child (sub_name).get_uri ();
								if (Hal.Apps.is_launcher_uri (sub_uri))
									contained_launchers.add (sub_uri);
							}
							try { sub_enum.close (null); } catch { }
						} catch { }
					}
				}
				try { enumerator.close (null); } catch { }
			} catch (Error e) {
				debug ("FileDockItem: Failed to enumerate directory '%s': %s", OwnedFile.get_path () ?? "", e.message);
			}
			if (Launcher != null && Launcher != "")
				AppUsageService.get_default ().register_folder_apps (Launcher, contained_launchers);
		}

		public bool has_running_or_urgent_app (bool check_attention)
		{
			if (!is_directory () || contained_launchers.size == 0)
				return false;
			var wm = WindowManager.get_default ();
			foreach (var uri in contained_launchers) {
				if (wm.window_count_for_app (uri) > 0)
					return true;
				if (check_attention && wm.app_demands_attention (uri))
					return true;
			}
			return false;
		}

		public void update_indicator ()
		{
			unowned DefaultApplicationDockItemProvider? provider = (Container as DefaultApplicationDockItemProvider);
			var show_running = (provider == null || provider.Prefs.ShowRunningIndicators);
			if (!show_running || !is_directory () || contained_launchers.size == 0) {
				if (Indicator != IndicatorState.NONE)
					Indicator = IndicatorState.NONE;
				return;
			}

			var wm = WindowManager.get_default ();
			int total_windows = 0;
			int running_apps = 0;
			foreach (var uri in contained_launchers) {
				int count = wm.window_count_for_app (uri);
				if (count > 0) {
					running_apps++;
					total_windows += count;
				}
			}

			IndicatorState new_state = IndicatorState.NONE;
			if (total_windows > 1 || running_apps > 1) {
				new_state = IndicatorState.SINGLE_PLUS;
			} else if (total_windows == 1) {
				new_state = IndicatorState.SINGLE;
			}

			if (Indicator != new_state) {
				Indicator = new_state;
			}
		}
		
		bool has_default_icon_match ()
		{
			if (Icon == DEFAULT_ICONS)
				return true;
			
			var default_icons = DEFAULT_ICONS.split (";;");
			foreach (unowned string icon in Icon.split (";;"))
				if (icon in default_icons)
					return true;
			
			return false;
		}
		
		/**
		 * {@inheritDoc}
		 */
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
			
			cr.set_source_rgba (1, 1, 1, 0.6);
			cr.set_line_width (2 * line_width_half);
			cr.stroke_preserve ();
			
			var rg = new Cairo.Pattern.radial (width / 2, height, height / 8, width / 2, height, height);
			rg.add_color_stop_rgba (0, 0, 0, 0, 1);
			rg.add_color_stop_rgba (1, 0, 0, 0, 0.6);
			
			cr.set_source (rg);
			cr.fill ();
		}
		
		void handle_system_theme_changed (bool is_dark)
		{
			if (!has_default_icon_match ())
				reset_icon_buffer ();
		}

		bool resolve_dark_dock_surface ()
		{
			unowned DefaultApplicationDockItemProvider? ap = Container as DefaultApplicationDockItemProvider;
			if (ap != null && ap.Prefs != null && ap.Prefs.Theme != null) {
				if (ap.Prefs.Theme.has_suffix (" Dark"))
					return true;
				if (ap.Prefs.Theme.has_suffix (" Light"))
					return false;
			}
			return SystemTheme.get_default ().is_dark;
		}

		/**
		 * {@inheritDoc}
		 */
		protected override void draw_icon (Surface surface)
		{
			if (!is_valid ()) {
				base.draw_icon (surface);
				return;
			}
			
			if (!has_default_icon_match ()) {
				if (DrawingService.has_icon (Icon)) {
					var pb = DrawingService.load_icon (Icon, surface.Width, surface.Height);
					if (pb != null) {
						pb = DrawingService.ensure_icon_contrast (pb, resolve_dark_dock_surface ());
						unowned Cairo.Context ctx = surface.Context;
						Gdk.cairo_set_source_pixbuf (ctx, pb,
							(surface.Width - pb.width) / 2,
							(surface.Height - pb.height) / 2);
						ctx.paint ();
						return;
					}
					base.draw_icon (surface);
					return;
				}
				
				// Custom icon not available in active theme: fall back to default presentation at runtime.
				// Keep metadata intact so returning to the original theme will restore the custom icon.
			}
			
			unowned Cairo.Context cr = surface.Context;
			var width = surface.Width;
			var height = surface.Height;
			var radius = 3 + 6 * height / (128 - 48);
			
			draw_icon_fast (surface);
			
			unowned string[] tile_icons = get_cached_tile_icons ();
			var icon_width = (int) ((width - 80 * radius / 33.0) / 2.0);
			var icon_height = (int) ((height - 80 * radius / 33.0) / 2.0);
			var offset = (int) ((width - 2 * icon_width) / 3.0);
			
			if (tile_icons.length == 0) {
				// Empty folder: draw centered default folder icon on the tray instead of leaving it completely blank
				var folder_pbuf = DrawingService.load_icon (DEFAULT_ICONS, (int) (width * 0.7), (int) (height * 0.7));
				if (folder_pbuf != null) {
					Gdk.cairo_set_source_pixbuf (cr, folder_pbuf,
						(width - folder_pbuf.width) / 2,
						(height - folder_pbuf.height) / 2);
					cr.paint ();
				}
				return;
			}
			
			unowned Gdk.Pixbuf?[] tile_pbufs = get_cached_tile_pixbufs ();
			for (int pos = 0; pos < tile_pbufs.length; pos++) {
				var x = pos % 2;
				int y = pos / 2;
				var src_pbuf = tile_pbufs[pos];
				var pbuf = (src_pbuf != null && icon_width > 0 && icon_height > 0)
					? DrawingService.ar_scale (src_pbuf, icon_width, icon_height)
					: null;
				if (pbuf != null) {
					Gdk.cairo_set_source_pixbuf (cr, pbuf,
						x * (icon_width + offset) + offset + (icon_width - pbuf.width) / 2,
						y * (icon_height + offset) + offset + (icon_height - pbuf.height) / 2);
					cr.paint ();
				}
			}
		}

		unowned Gdk.Pixbuf?[] get_cached_tile_pixbufs ()
		{
			unowned string[] tile_icons = get_cached_tile_icons ();
			if (cached_tile_pixbufs != null && cached_tile_pixbufs.length == tile_icons.length)
				return cached_tile_pixbufs;

			var pbufs = new Gdk.Pixbuf?[tile_icons.length];
			for (int i = 0; i < tile_icons.length; i++) {
				var pb = DrawingService.load_icon (tile_icons[i], 128, 128);
				pbufs[i] = (pb != null) ? DrawingService.ensure_icon_contrast (pb, true) : null;
			}

			cached_tile_pixbufs = (owned) pbufs;
			return cached_tile_pixbufs;
		}

		unowned string[] get_cached_tile_icons ()
		{
			if (cached_tile_icons != null)
				return cached_tile_icons;

			var icons = new Gee.HashMap<string, string> ();
			var keys = new Gee.ArrayList<string> ();

			get_files (OwnedFile).map_iterator ().foreach ((display_name, file) => {
				string icon, text;
				var uri = file.get_uri ();
				if (Hal.Apps.is_launcher_uri (uri)) {
					ApplicationDockItem.parse_launcher (uri, out icon, out text);
					string custom_icon = CustomIconService.get_default ().get_custom_icon (uri);
					if (custom_icon != "" && DrawingService.has_icon (custom_icon))
						icon = custom_icon;
				} else {
					var link_desc = Hal.Apps.load_launcher (uri);
					if (link_desc != null && link_desc.is_non_app_launcher && link_desc.url_target != "") {
						icon = (link_desc.icon_token != "") ? link_desc.icon_token : "text-html";
						string custom_icon = CustomIconService.get_default ().get_custom_icon (uri);
						if (custom_icon != "" && DrawingService.has_icon (custom_icon))
							icon = custom_icon;
						text = (link_desc.display_name != "") ? link_desc.display_name : (display_name ?? "");
					} else {
						icon = DrawingService.get_icon_from_file (file) ?? "";
						text = display_name ?? "";
					}
				}

				var key = "%s%s".printf (text, uri);
				icons.set (key, icon);
				keys.add (key);

				return true;
			});

			keys.sort ();
			int limit = int.min (4, keys.size);
			var resolved = new string[limit];
			for (int i = 0; i < limit; i++)
				resolved[i] = icons.get (keys.get (i)) ?? "";

			cached_tile_icons = (owned) resolved;
			return cached_tile_icons;
		}
		
		/**
		 * Launches the application associated with this item.
		 */
		public void launch ()
		{
			System.get_default ().open (OwnedFile);
			ClickedAnimation = AnimationType.BOUNCE;
			LastClicked = GLib.get_monotonic_time ();
		}
		
		/**
		 * {@inheritDoc}
		 */
		protected override AnimationType on_clicked (PopupButton button, Gdk.ModifierType mod, uint32 event_time)
		{
			if (button == PopupButton.MIDDLE) {
				launch ();
				return AnimationType.BOUNCE;
			}
			
			if (button == PopupButton.LEFT) {
				if (is_directory ())
					return AnimationType.BOUNCE;
				
				launch ();
				return AnimationType.BOUNCE;
			}
			
			return AnimationType.NONE;
		}

		public bool is_directory ()
		{
			return OwnedFile.query_file_type (FileQueryInfoFlags.NONE, null) == FileType.DIRECTORY;
		}

		public override string get_drop_text ()
		{
			if (is_directory ())
				return _("Drop to copy into %s").printf (Text);
			return base.get_drop_text ();
		}

		public override bool can_accept_drop (Gee.ArrayList<string> uris)
		{
			if (uris == null || uris.size == 0)
				return false;
			
			if (!is_directory ())
				return false;
			
			if (!OwnedFile.query_exists ())
				return false;

			return true;
		}

		static void copy_file_or_dir (File src, File dest) throws Error
		{
			var type = src.query_file_type (FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null);
			if (type == FileType.DIRECTORY) {
				if (!dest.query_exists ())
					dest.make_directory_with_parents (null);
				var enumerator = src.enumerate_children (FileAttribute.STANDARD_NAME, FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null);
				FileInfo info;
				while ((info = enumerator.next_file (null)) != null) {
					var child_name = info.get_name ();
					copy_file_or_dir (src.get_child (child_name), dest.get_child (child_name));
				}
				try { enumerator.close (null); } catch { }
			} else {
				src.copy (dest, FileCopyFlags.OVERWRITE, null, null);
			}
		}

		public static bool copy_uris_into_directory (File target_dir, Gee.ArrayList<string> uris)
		{
			if (!target_dir.query_exists () || target_dir.query_file_type (FileQueryInfoFlags.NONE, null) != FileType.DIRECTORY)
				return false;

			bool any_copied = false;
			foreach (var uri in uris) {
				try {
					if (Hal.Apps.is_launcher_uri (uri)) {
						string resolved = Hal.Apps.resolve_launcher_uri (uri);
						if (resolved == "")
							resolved = uri;
						File src_launcher = resolved.has_prefix ("file://")
							? File.new_for_uri (resolved)
							: (Path.is_absolute (resolved) ? File.new_for_path (resolved) : File.new_for_commandline_arg (resolved));
						if (Hal.Apps.copy_launcher_to_directory (src_launcher, target_dir) != null)
							any_copied = true;
						continue;
					}

					File src;
					if (uri.has_prefix ("file://")) {
						src = File.new_for_uri (uri);
					} else if (Path.is_absolute (uri)) {
						src = File.new_for_path (uri);
					} else {
						src = File.new_for_commandline_arg (uri);
					}

					if (!src.query_exists ())
						continue;

					var basename = src.get_basename ();
					if (basename == null || basename == "")
						continue;

					var dest = target_dir.get_child (basename);

					// Avoid copying onto itself or copying a parent directory into its own child
					if (src.equal (dest) || dest.has_prefix (src))
						continue;

					copy_file_or_dir (src, dest);
					any_copied = true;
				} catch (Error e) {
					warning ("Failed to copy '%s' into '%s': %s", uri, target_dir.get_path () ?? "", e.message);
				}
			}
			return any_copied;
		}

		public override bool accept_drop (Gee.ArrayList<string> uris)
		{
			if (!is_directory ())
				return false;

			bool any_copied = copy_uris_into_directory (OwnedFile, uris);
			if (any_copied) {
				cached_tile_icons = null;
			cached_tile_pixbufs = null;
				reset_icon_buffer ();
				refresh_contained_launchers ();
				ApplicationDiscovery.get_default ().refresh_index_now ();
				update_indicator ();
				needs_redraw ();
				ClickedAnimation = AnimationType.BOUNCE;
				LastClicked = GLib.get_monotonic_time ();
			}

			return any_copied;
		}
		
		public override bool has_menu_for_button (PopupButton button)
		{
			if (button == PopupButton.LEFT && is_directory ())
				return true;
			return base.has_menu_for_button (button);
		}

		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items_for_button (PopupButton button)
		{
			if (button == PopupButton.LEFT && is_directory ())
				return get_launcher_popup_items ();
			return get_menu_items ();
		}

		/**
		 * {@inheritDoc}
		 */
		public override Gee.ArrayList<Gtk.MenuItem> get_menu_items ()
		{
			if (is_directory ())
				return get_dir_menu_items ();
			
			return get_file_menu_items ();
		}

		Gee.ArrayList<Gtk.MenuItem> get_launcher_popup_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();

			populate_items_from_dir (OwnedFile, items, 0);

			if (items.size == 0) {
				var empty_item = new Gtk.MenuItem.with_label (_("Empty Folder"));
				empty_item.sensitive = false;
				items.add (empty_item);
			}

			return items;
		}

		Gee.ArrayList<Gtk.MenuItem> get_dir_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();

			unowned DefaultApplicationDockItemProvider? default_provider = (Container as DefaultApplicationDockItemProvider);
			if (default_provider != null
				&& !default_provider.Prefs.LockItems) {
				var delete_item = new Gtk.CheckMenuItem.with_mnemonic (_("_Keep in Dock"));
				delete_item.active = true;
				delete_item.activate.connect (() => {
					unowned DockController? dock = get_dock ();
					if (dock != null && dock.drag_manager != null)
						dock.drag_manager.remove_item_with_effect (this, false, dock.position_manager.IconSize);
					else
						@delete ();
				});
				items.add (delete_item);
			}

			var item = create_menu_item (_("_Open in File Browser"), "gtk-open");
			item.activate.connect (() => {
				launch ();
			});
			items.add (item);

			var icon_item = create_menu_item (_("Change _Icon..."), "preferences-desktop-theme");
			icon_item.activate.connect (() => {
				IconChooserDialog.show_for_folder (this);
			});
			items.add (icon_item);

			return items;
		}

		void populate_items_from_dir (File dir, Gee.ArrayList<Gtk.MenuItem> target_list, int depth = 0, Gee.HashSet<string>? visited = null)
		{
			var visited_set = (visited != null) ? visited : new Gee.HashSet<string> ();

			var dir_path = dir.get_path ();
			if (dir_path != null) {
				string canonical_dir = Hal.Runtime.canonicalize_path (dir_path);
				if (visited_set.contains (canonical_dir))
					return;
				visited_set.add (canonical_dir);
			}

			var menu_items = new Gee.HashMap<string, Gtk.MenuItem> ();
			var keys = new Gee.ArrayList<string> ();
			uint count = 0U;

			try {
				var enumerator = dir.enumerate_children (
					FileAttribute.STANDARD_NAME + "," +
					FileAttribute.STANDARD_DISPLAY_NAME + "," +
					FileAttribute.STANDARD_IS_HIDDEN + "," +
					FileAttribute.STANDARD_TYPE + "," +
					FileAttribute.ACCESS_CAN_READ,
					0,
					null
				);

				FileInfo info;
				while ((info = enumerator.next_file ()) != null) {
					if (info.get_is_hidden ())
						continue;

					var name = info.get_name ();
					if (Hal.Apps.is_folder_metadata_file (name))
						continue;

					if (count++ >= FOLDER_MAX_FILE_COUNT) {
						critical ("There are way too many files (%u+) in '%s'.", FOLDER_MAX_FILE_COUNT, dir.get_path ());
						break;
					}

					var display_name = info.get_display_name () ?? name;
					var child = dir.get_child (name);
					var uri = child.get_uri ();
					var file_type = info.get_file_type ();

					Gtk.MenuItem item;
					string sort_key;

					if (file_type == FileType.DIRECTORY) {
						item = create_literal_menu_item (display_name, "folder");
						if (depth < 3) {
							var submenu = new Gtk.Menu ();
							var sub_items = new Gee.ArrayList<Gtk.MenuItem> ();
							populate_items_from_dir (child, sub_items, depth + 1, visited_set);

							if (sub_items.size == 0) {
								var empty_child = new Gtk.MenuItem.with_label (_("Empty"));
								empty_child.sensitive = false;
								submenu.append (empty_child);
							} else {
								foreach (var sub_it in sub_items)
									submenu.append (sub_it);
							}

							submenu.show_all ();
							item.set_submenu (submenu);
						} else {
							item.activate.connect (() => {
								System.get_default ().open (child);
								ClickedAnimation = AnimationType.BOUNCE;
								LastClicked = GLib.get_monotonic_time ();
							});
						}
						sort_key = "0_" + display_name.down ();
					} else if (Hal.Apps.is_launcher_uri (uri)) {
						string icon, text;
						ApplicationDockItem.parse_launcher (uri, out icon, out text);
						string custom_icon = CustomIconService.get_default ().get_custom_icon (uri);
						if (custom_icon != "" && DrawingService.has_icon (custom_icon))
							icon = custom_icon;
						if (text == null || text == "")
							text = display_name;
						if (icon == null || icon == "")
							icon = "application-x-executable";
						item = create_literal_menu_item (text, icon, true);
						item.activate.connect (() => {
							System.get_default ().launch (child);
							ClickedAnimation = AnimationType.BOUNCE;
							LastClicked = GLib.get_monotonic_time ();
						});
						sort_key = "1_" + text.down ();
					} else {
						var link_desc = Hal.Apps.load_launcher (uri);
						if (link_desc != null && link_desc.is_non_app_launcher && link_desc.url_target != "") {
							string link_icon = (link_desc.icon_token != "") ? link_desc.icon_token : "text-html";
							string custom_icon = CustomIconService.get_default ().get_custom_icon (uri);
							if (custom_icon != "" && DrawingService.has_icon (custom_icon))
								link_icon = custom_icon;
							string link_text = (link_desc.display_name != "") ? link_desc.display_name : display_name;
							string custom_title = CustomNameService.get_default ().get_custom_name (uri);
							if (custom_title != "")
								link_text = custom_title;
							item = create_literal_menu_item (link_text, link_icon, true);
							item.activate.connect (() => {
								System.get_default ().launch (child);
								ClickedAnimation = AnimationType.BOUNCE;
								LastClicked = GLib.get_monotonic_time ();
							});
							sort_key = "1_" + link_text.down ();
						} else {
							var icon = DrawingService.get_icon_from_file (child) ?? "text-x-generic";
							item = create_literal_menu_item (display_name, icon);
							item.activate.connect (() => {
								System.get_default ().open (child);
								ClickedAnimation = AnimationType.BOUNCE;
								LastClicked = GLib.get_monotonic_time ();
							});
							sort_key = "1_" + display_name.down ();
						}
					}

					var unique_key = "%s_%s".printf (sort_key, uri);
					menu_items.set (unique_key, item);
					keys.add (unique_key);
				}
				try { enumerator.close (null); } catch { }
			} catch (Error e) {
				debug ("Error enumerating folder '%s': %s", dir.get_path () ?? "", e.message);
			}

			keys.sort ();
			foreach (var k in keys) {
				target_list.add (menu_items.get (k));
			}
		}
		
		Gee.ArrayList<Gtk.MenuItem> get_file_menu_items ()
		{
			var items = new Gee.ArrayList<Gtk.MenuItem> ();
			
			unowned DefaultApplicationDockItemProvider? default_provider = (Container as DefaultApplicationDockItemProvider);
			if (default_provider != null
				&& !default_provider.Prefs.LockItems) {
				var delete_item = new Gtk.CheckMenuItem.with_mnemonic (_("_Keep in Dock"));
				delete_item.active = true;
				delete_item.activate.connect (() => {
					unowned DockController? dock = get_dock ();
					if (dock != null && dock.drag_manager != null)
						dock.drag_manager.remove_item_with_effect (this, false, dock.position_manager.IconSize);
					else
						@delete ();
				});
				items.add (delete_item);
			}
			
			var item = create_menu_item (_("_Open"), "gtk-open");
			item.activate.connect (launch);
			items.add (item);
			
			item = create_menu_item (_("Open Containing _Folder"), "folder");
			item.activate.connect (() => {
				System.get_default ().open (OwnedFile.get_parent ());
				ClickedAnimation = AnimationType.BOUNCE;
				LastClicked = GLib.get_monotonic_time ();
			});
			items.add (item);

			var icon_item = create_menu_item (_("Change _Icon..."), "preferences-desktop-theme");
			icon_item.activate.connect (() => {
				IconChooserDialog.show_for_folder (this);
			});
			items.add (icon_item);
			
			return items;
		}

		static Gee.HashMap<string,File> get_files (File file)
		{
			var files = new Gee.HashMap<string,File> ();
			var count = 0U;
			
			try {
				var enumerator = file.enumerate_children (FileAttribute.STANDARD_NAME + ","
					+ FileAttribute.STANDARD_DISPLAY_NAME + ","
					+ FileAttribute.STANDARD_IS_HIDDEN + ","
					+ FileAttribute.ACCESS_CAN_READ, 0);
				
				FileInfo info;
				
				while ((info = enumerator.next_file ()) != null) {
					if (info.get_is_hidden ())
						continue;

					unowned string name = info.get_name ();
					if (Hal.Apps.is_folder_metadata_file (name))
						continue;

					if (count++ >= FOLDER_MAX_FILE_COUNT) {
						critical ("There are way too many files (%u+) in '%s'.", FOLDER_MAX_FILE_COUNT, file.get_path ());
						break;
					}

					files.set (info.get_display_name () ?? name, file.get_child (name));
				}
				try { enumerator.close (null); } catch { }
			} catch { }
			
			return files;
		}
		
		static string get_display_name (File file)
		{
			string custom_folder_name = Hal.Apps.get_folder_display_name (file);
			if (custom_folder_name != "")
				return custom_folder_name;

			try {
				var info = file.query_info (FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_DISPLAY_NAME, 0);
				var raw_name = info.get_display_name () ?? info.get_name ();
				switch (raw_name) {
				case "Internet":
					return _("Internet");
				case "Office":
					return _("Office");
				case "Media":
					return _("Media");
				case "Games":
					return _("Games");
				case "Utilities":
					return _("Utilities");
				default:
					return raw_name;
				}
			} catch { }
			
			debug ("Could not get display-name for '%s'", file.get_path () ?? "");
			
			return _("Unknown");
		}
	}
}
