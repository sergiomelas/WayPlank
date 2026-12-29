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
	 * Compositor-neutral application window policy and grouping.
	 */
	public class WindowManager : GLib.Object
	{
		static WindowManager? instance;
		
		public static unowned WindowManager get_default ()
		{
			if (instance == null)
				instance = new WindowManager ();
			return instance;
		}

		public static void cleanup_if_active ()
		{
			if (instance != null) {
				instance.cleanup ();
				instance = null;
			}
		}

		public signal void windows_refreshed ();
		public signal void captions_updated ();

		bool cleaned_up = false;

		WindowManager ()
		{
			matches_cache = new Gee.HashMap<string, Gee.ArrayList<WindowInfo>> ();
			known_window_ids = new Gee.HashSet<string> ();
			ApplicationIdentity.init_browser_profile_tracking ();
			cached_windows = Hal.Windows.get_windows ();
			sync_window_profiles ();
			Hal.Windows.state_changed.connect (refresh_windows);
			ApplicationDiscovery.get_default ().changed.connect (on_discovery_changed);
		}

		void cleanup ()
		{
			if (cleaned_up)
				return;
			cleaned_up = true;
			Hal.Windows.state_changed.disconnect (refresh_windows);
			ApplicationDiscovery.get_default ().changed.disconnect (on_discovery_changed);
		}

		void on_discovery_changed ()
		{
			cached_windows = Hal.Windows.get_windows ();
			sync_window_profiles ();
			matches_cache.clear ();
			windows_refreshed ();
		}

		~WindowManager ()
		{
			cleanup ();
		}

		Gee.ArrayList<WindowInfo> cached_windows;
		Gee.HashMap<string, Gee.ArrayList<WindowInfo>> matches_cache;
		Gee.HashSet<string> known_window_ids;
		bool initial_browser_scan_done = false;
		bool _filter_current_workspace = false;

		public bool filter_current_workspace {
			get { return _filter_current_workspace; }
			set {
				bool effective = value && Hal.Capabilities.supports_workspace_filtering;
				if (_filter_current_workspace == effective)
					return;
				_filter_current_workspace = effective;
				matches_cache.clear ();
				windows_refreshed ();
			}
		}

		public void clear_matches_cache ()
		{
			ApplicationDiscovery.get_default ().invalidate_window_eval_cache ();
			matches_cache.clear ();
		}

		public void on_browser_profile_resolved ()
		{
			ApplicationDiscovery.get_default ().invalidate_window_eval_cache ();
			if (cached_windows != null) {
				foreach (var w in cached_windows) {
					if (w.Id != "")
						ApplicationIdentity.get_locked_window_launcher_uri (w);
				}
			}
			matches_cache.clear ();
			windows_refreshed ();
		}

		void sync_window_profiles ()
		{
			if (!initial_browser_scan_done && cached_windows.size > 0) {
				initial_browser_scan_done = true;
				foreach (var w in cached_windows) {
					if (w.Id != "")
						known_window_ids.add (w.Id);
				}
				ApplicationIdentity.scan_initial_windows (cached_windows);
				return;
			}

			var current_ids = new Gee.HashSet<string> ();
			var pid_counts = new Gee.HashMap<int, int> ();
			var pid_indices = new Gee.HashMap<int, int> ();

			foreach (var w in cached_windows) {
				if (w.Id != "")
					current_ids.add (w.Id);
				if (w.Pid > 0)
					pid_counts.set (w.Pid, (pid_counts.has_key (w.Pid) ? pid_counts.get (w.Pid) : 0) + 1);
			}

			var removed_ids = new Gee.ArrayList<string> ();
			foreach (var old_id in known_window_ids) {
				if (!current_ids.contains (old_id))
					removed_ids.add (old_id);
			}
			foreach (var rem_id in removed_ids) {
				known_window_ids.remove (rem_id);
				ApplicationIdentity.on_window_closed (rem_id);
			}

			foreach (var w in cached_windows) {
				int idx = pid_indices.has_key (w.Pid) ? pid_indices.get (w.Pid) : 0;
				pid_indices.set (w.Pid, idx + 1);
				if (w.Id != "" && !known_window_ids.contains (w.Id)) {
					known_window_ids.add (w.Id);
					int total = pid_counts.has_key (w.Pid) ? pid_counts.get (w.Pid) : 1;
					ApplicationIdentity.on_window_opened (w, false, total, idx);
				}
			}
			ApplicationIdentity.resolve_unresolved_browser_windows ();
		}

		static bool is_same_structural_state (Gee.ArrayList<WindowInfo>? prev, Gee.ArrayList<WindowInfo> next)
		{
			if (prev == null || prev.size != next.size)
				return false;
			for (int i = 0; i < prev.size; i++) {
				var a = prev[i];
				var b = next[i];
				if (a.Id != b.Id
					|| a.Active != b.Active
					|| a.Minimized != b.Minimized
					|| a.Maximized != b.Maximized
					|| a.Fullscreen != b.Fullscreen
					|| a.DemandsAttention != b.DemandsAttention
					|| a.CurrentDesktop != b.CurrentDesktop
					|| a.IsDialog != b.IsDialog
					|| a.MinimizedSequence != b.MinimizedSequence
					|| a.Pid != b.Pid
					|| a.ApplicationId != b.ApplicationId
					|| a.DesktopFileName != b.DesktopFileName
					|| a.ResourceClass != b.ResourceClass
					|| a.ResourceName != b.ResourceName)
					return false;
			}
			return true;
		}

		void refresh_windows ()
		{
			var next_windows = Hal.Windows.get_windows ();
			if (initial_browser_scan_done && is_same_structural_state (cached_windows, next_windows)) {
				bool caption_changed = false;
				for (int i = 0; i < cached_windows.size; i++) {
					cached_windows[i].Geometry = next_windows[i].Geometry;
					if (cached_windows[i].Caption != next_windows[i].Caption) {
						cached_windows[i].Caption = next_windows[i].Caption;
						caption_changed = true;
					}
				}
				if (caption_changed)
					captions_updated ();
				return;
			}
			cached_windows = next_windows;
			ApplicationDiscovery.get_default ().invalidate_window_eval_cache ();
			sync_window_profiles ();
			matches_cache.clear ();
			windows_refreshed ();
		}
		
		static string normalize_id (string id)
		{
			return Hal.Apps.strip_launcher_extension (id).down ();
		}
		
		static bool matches_app (WindowInfo window, string app_id)
		{
			var normalized = normalize_id (app_id);
			if (normalized == "")
				return false;
			if (window.ApplicationId == normalized || normalize_id (window.DesktopFileName) == normalized)
				return true;
			var separator = window.ApplicationId.last_index_of_char ('.');
			return separator >= 0 && window.ApplicationId.substring (separator + 1) == normalized;
		}

		ApplicationIdentity? identity_for_launcher (string launcher_uri)
		{
			return ApplicationDiscovery.get_default ().identity_for_launcher (launcher_uri);
		}
		
		public Gee.ArrayList<WindowInfo> matching_windows (string launcher_uri)
		{
			if (matches_cache.has_key (launcher_uri))
				return matches_cache.get (launcher_uri);

			var result = new Gee.ArrayList<WindowInfo> ();
			var app_id = Hal.Apps.launcher_id_stem (launcher_uri);
			var discovery = ApplicationDiscovery.get_default ();
			var identity = identity_for_launcher (launcher_uri);
			foreach (var window in cached_windows) {
				if (_filter_current_workspace && !window.CurrentDesktop)
					continue;
				if (identity != null) {
					if (discovery.is_best_launcher_for_window (launcher_uri, window))
						result.add (window);
				} else if (app_id != null && matches_app (window, app_id)) {
					result.add (window);
				}
			}
			matches_cache.set (launcher_uri, result);
			return result;
		}
		
		public int window_count_for_app (string launcher_uri)
		{
			return matching_windows (launcher_uri).size;
		}
		
		public bool app_demands_attention (string launcher_uri)
		{
			foreach (var window in matching_windows (launcher_uri))
				if (window.DemandsAttention && !window.Active)
					return true;
			return false;
		}
		
		public bool resolve_click_command (string launcher_uri, int click_behavior, bool restore_minimized,
			out string? target, out string action)
		{
			target = null;
			action = "activate";
			var matches = matching_windows (launcher_uri);
			if (matches.size == 0)
				return false;
			
			if (matches.size == 1) {
				target = matches[0].Id;
				if (click_behavior == 1) {
					// 1 = Focus: Raise active window to front, never minimize
					action = "activate";
				} else {
					// 0 = Smart, 2 = Cycle: toggle (minimize if active, activate if inactive)
					action = "toggle";
				}
				return true;
			}
			
			if (click_behavior == 1) {
				// Focus: keep focus on currently active window, or raise first window
				foreach (var w in matches) {
					if (w.Active) {
						target = w.Id;
						action = "activate";
						return true;
					}
				}
				target = matches[0].Id;
				action = "activate";
				return true;
			}

			if (restore_minimized) {
				bool all_minimized = true;
				foreach (var w in matches) {
					if (!w.Minimized) {
						all_minimized = false;
						break;
					}
				}
				if (all_minimized) {
					WindowInfo? newest = null;
					foreach (var w in matches) {
						if (newest == null || w.MinimizedSequence > newest.MinimizedSequence)
							newest = w;
					}
					if (newest != null) {
						target = newest.Id;
						action = "activate";
						return true;
					}
				}
			}
			
			cycle_window (launcher_uri, true, out target);
			action = "activate";
			return target != null;
		}

		public bool cycle_window (string launcher_uri, bool forward, out string? target)
		{
			target = null;
			var matches = matching_windows (launcher_uri);
			if (matches.size == 0)
				return false;

			if (matches.size == 1) {
				target = matches[0].Id;
				return true;
			}

			var list = new Gee.ArrayList<WindowInfo> ();
			list.add_all (matches);
			list.sort ((a, b) => GLib.strcmp (a.Id, b.Id));

			var active_index = -1;
			for (var i = 0; i < list.size; i++) {
				if (list[i].Active) {
					active_index = i;
					break;
				}
			}

			int next_index;
			if (active_index < 0) {
				next_index = forward ? 0 : list.size - 1;
			} else {
				if (forward)
					next_index = (active_index + 1) % list.size;
				else
					next_index = (active_index - 1 + list.size) % list.size;
			}

			target = list[next_index].Id;
			return true;
		}

		public bool app_is_active (string launcher_uri)
		{
			foreach (var w in matching_windows (launcher_uri)) {
				if (w.Active)
					return true;
			}
			return false;
		}
	}
}
