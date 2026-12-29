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
	 * Window preview thumbnails on wlroots-style compositors that implement
	 * ext-image-copy-capture for single windows (labwc >= 0.20, niri-git, ...).
	 */
	public class WlrootsThumbnailService : GLib.Object, IThumbnailProvider
	{
		static WlrootsThumbnailService? instance = null;

		public static WlrootsThumbnailService get_default ()
		{
			if (instance == null)
				instance = new WlrootsThumbnailService ();
			return instance;
		}

		/** Binds the capture protocols; true when this compositor can capture single windows. */
		public static bool probe ()
		{
			return ExtCapture.init (on_capture_ready);
		}

		const int64 CACHE_TTL_USEC = 1000000;

		class CallbackHolder
		{
			public ThumbnailReadyCallback cb;
			public CallbackHolder (owned ThumbnailReadyCallback c)
			{
				cb = (owned) c;
			}
		}

		class QueuedCapture
		{
			public string win_id;
			public int target_w;
			public int target_h;
			public QueuedCapture (string id, int w, int h)
			{
				win_id = id;
				target_w = w;
				target_h = h;
			}
		}

		Gee.HashMap<string, Gdk.Pixbuf> cache = new Gee.HashMap<string, Gdk.Pixbuf> ();
		Gee.HashMap<string, int64?> cache_time = new Gee.HashMap<string, int64?> ();
		Gee.HashMap<string, Gee.ArrayList<CallbackHolder>> pending = new Gee.HashMap<string, Gee.ArrayList<CallbackHolder>> ();
		Gee.HashMap<uint, string> request_window = new Gee.HashMap<uint, string> ();
		Gee.ArrayList<QueuedCapture> queued_captures = new Gee.ArrayList<QueuedCapture> ();

		void drain_queued_captures ()
		{
			while (queued_captures.size > 0) {
				var job = queued_captures.get (0);
				if (!pending.has_key (job.win_id)) {
					queued_captures.remove_at (0);
					continue;
				}
				uint id = ExtCapture.request (job.win_id, job.target_w, job.target_h);
				if (id == 0) {
					// Still at bridge concurrency cap if other requests are in-flight; otherwise fail cleanly.
					if (request_window.size > 0)
						break;
					queued_captures.remove_at (0);
					var waiters = pending[job.win_id];
					pending.unset (job.win_id);
					if (waiters != null) {
						foreach (var w in waiters)
							w.cb (cache[job.win_id]);
					}
					continue;
				}
				queued_captures.remove_at (0);
				request_window[id] = job.win_id;
			}
		}

		static void on_capture_ready (uint request_id, Gdk.Pixbuf? pixbuf)
		{
			if (instance != null)
				instance.capture_ready (request_id, pixbuf);
		}

		void capture_ready (uint request_id, Gdk.Pixbuf? pixbuf)
		{
			string? win_id = request_window[request_id];
			if (win_id == null)
				return;
			request_window.unset (request_id);

			if (pixbuf != null) {
				cache[win_id] = pixbuf;
				cache_time[win_id] = GLib.get_monotonic_time ();
			}
			var waiters = pending[win_id];
			pending.unset (win_id);
			if (waiters != null) {
				foreach (var w in waiters)
					w.cb (pixbuf ?? cache[win_id]);
			}
			drain_queued_captures ();
		}

		void prune_closed_windows ()
		{
			var live = new Gee.HashSet<string> ();
			foreach (var w in WindowControl.get_windows ())
				live.add (w.Id);
			foreach (var key in cache.keys.to_array ()) {
				if (!live.contains (key))
					evict (key);
			}
		}

		public Gdk.Pixbuf? get_cached (string win_id)
		{
			return cache[win_id];
		}

		public bool is_stale (string win_id)
		{
			int64? ts = cache_time[win_id];
			return ts == null || (GLib.get_monotonic_time () - ts) >= CACHE_TTL_USEC;
		}

		public void request_thumbnail (string win_id, int target_w, int target_h, owned ThumbnailReadyCallback cb)
		{
			prune_closed_windows ();
			if (!is_stale (win_id)) {
				cb (cache[win_id]);
				return;
			}
			if (pending.has_key (win_id)) {
				pending[win_id].add (new CallbackHolder ((owned) cb));
				return;
			}

			var waiters = new Gee.ArrayList<CallbackHolder> ();
			waiters.add (new CallbackHolder ((owned) cb));
			pending[win_id] = waiters;

			uint id = ExtCapture.request (win_id, target_w, target_h);
			if (id == 0) {
				if (request_window.size > 0) {
					queued_captures.add (new QueuedCapture (win_id, target_w, target_h));
					return;
				}
				pending.unset (win_id);
				foreach (var w in waiters)
					w.cb (cache[win_id]);
				return;
			}
			request_window[id] = win_id;
		}

		public void evict (string win_id)
		{
			cache.unset (win_id);
			cache_time.unset (win_id);
		}

		public void cleanup ()
		{
			ExtCapture.cleanup ();
			cache.clear ();
			cache_time.clear ();
			pending.clear ();
			request_window.clear ();
			queued_captures.clear ();
		}
	}
}
