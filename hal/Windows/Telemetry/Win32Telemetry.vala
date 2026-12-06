//
//  Copyright (C) 2026 Sergio Melas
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
	class Win32SessionPowerProvider : GLib.Object, ISessionPowerProvider
	{
		public void get_session_user_and_host (out string user, out string host)
		{
			string? u = null;
			string? h = null;
			Win32SysBridge.get_user_and_host (out u, out h);
			user = u ?? Environment.get_user_name ();
			host = h ?? Environment.get_host_name ();
		}

		public bool can_hibernate ()
		{
			int hib = 0, hyb = 0;
			Win32SysBridge.query_power_caps (out hib, out hyb);
			return hib != 0;
		}
		public bool can_hybrid_sleep ()
		{
			int hib = 0, hyb = 0;
			Win32SysBridge.query_power_caps (out hib, out hyb);
			return hyb != 0;
		}
		public bool can_reboot_to_firmware ()
		{
			return Win32SysBridge.can_reboot_to_firmware () != 0;
		}

		public void lock_screen ()
		{
			Win32SysBridge.lock_workstation ();
		}

		public void switch_user ()
		{
			if (Win32SysBridge.switch_user () == 0)
				Win32AppBridge.shell_execute ("tsdiscon.exe", null, null);
		}

		public void suspend ()
		{
			Win32SysBridge.suspend (0);
		}

		public void hibernate ()
		{
			Win32SysBridge.suspend (1);
		}

		public void hybrid_sleep ()
		{
			Win32SysBridge.suspend (0);
		}

		public void reboot_to_firmware ()
		{
			Win32AppBridge.shell_execute ("shutdown.exe", "/r /fw /t 0", null);
		}

		public void logout ()
		{
			Win32SysBridge.logout ();
		}

		public void restart ()
		{
			Win32AppBridge.shell_execute ("shutdown.exe", "/r /t 0", null);
		}

		public void shutdown ()
		{
			Win32AppBridge.shell_execute ("shutdown.exe", "/s /t 0", null);
		}
	}

	class Win32BatteryProvider : GLib.Object, IBatteryProvider
	{
		public BatteryState query_state ()
		{
			int present = 0, pct = 100, charging = 0, full = 1, ac_online = 1;
			Win32SysBridge.query_battery (out present, out pct, out charging, out full, out ac_online);
			string status_str = (charging != 0) ? "Charging"
				: ((full != 0) ? "Full" : ((ac_online != 0) ? "Not charging" : "Discharging"));
			return BatteryState () {
				has_battery = (present != 0),
				percentage = pct,
				is_charging = (charging != 0),
				is_full = (full != 0),
				raw_status = status_str
			};
		}

		public bool has_battery ()
		{
			int present = 0, pct = 100, charging = 0, full = 1, ac_online = 1;
			Win32SysBridge.query_battery (out present, out pct, out charging, out full, out ac_online);
			return present != 0;
		}
	}

	class Win32BrightnessProvider : GLib.Object, IBrightnessProvider
	{
		const int CAPS_PROBE_VERSION = 2;
		const int64 SET_CACHE_WINDOW_US = 1500000LL;

		int cached_percent = 100;
		bool probed = false;
		bool probe_in_flight = false;
		bool reprobe_needed = false;
		bool available = true;
		bool has_cached_availability = false;
		bool is_cleaned_up = false;
		bool watchers_connected = false;
		ulong monitor_added_id = 0UL;
		ulong monitor_removed_id = 0UL;
		ulong resume_handler_id = 0UL;
		IPlatformRuntime? connected_runtime = null;

		Mutex set_mutex = Mutex ();
		bool set_worker_running = false;
		bool has_pending_set = false;
		int pending_set_percent = 100;
		int64 last_set_us = 0LL;
		bool refresh_in_flight = false;
		int64 last_refresh_us = 0LL;

		~Win32BrightnessProvider ()
		{
			cleanup ();
		}

		void ensure_watchers_connected ()
		{
			if (watchers_connected || is_cleaned_up)
				return;
			watchers_connected = true;

			GLib.WeakRef weak_self = GLib.WeakRef (this);
			var display = Gdk.Display.get_default ();
			if (display != null) {
				monitor_added_id = display.monitor_added.connect ((m) => {
					var self = (Win32BrightnessProvider?) weak_self.get ();
					if (self != null && !self.is_cleaned_up)
						self.trigger_hotplug_reprobe ();
				});
				monitor_removed_id = display.monitor_removed.connect ((m) => {
					var self = (Win32BrightnessProvider?) weak_self.get ();
					if (self != null && !self.is_cleaned_up)
						self.trigger_hotplug_reprobe ();
				});
			}

			var rt = Hal.Runtime;
			if (rt != null) {
				connected_runtime = rt;
				resume_handler_id = rt.system_resumed.connect (() => {
					var self = (Win32BrightnessProvider?) weak_self.get ();
					if (self != null && !self.is_cleaned_up)
						self.schedule_async_refresh ();
				});
			}
		}

		void trigger_hotplug_reprobe ()
		{
			if (is_cleaned_up)
				return;
			probed = false;
			if (probe_in_flight) {
				reprobe_needed = true;
				return;
			}
			start_async_probe ();
		}

		static string get_caps_cache_path ()
		{
			string? local = Win32AppBridge.get_known_folder (Win32AppBridge.FOLDER_LOCAL_APPDATA);
			if (local == null || local.length == 0)
				local = Environment.get_user_data_dir ();
			string dir = Path.build_filename (local, "WayPlank");
			DirUtils.create_with_parents (dir, 0755);
			return Path.build_filename (dir, "hw-caps-cache.ini");
		}

		public bool get_cached_availability ()
		{
			if (!has_cached_availability) {
				has_cached_availability = true;
				string path = get_caps_cache_path ();
				if (FileUtils.test (path, FileTest.IS_REGULAR)) {
					var kf = new KeyFile ();
					try {
						kf.load_from_file (path, KeyFileFlags.NONE);
						int ver = kf.has_key ("Caps", "ProbeVersion") ? kf.get_integer ("Caps", "ProbeVersion") : 0;
						if (ver >= CAPS_PROBE_VERSION && kf.has_key ("Caps", "HardwareBrightnessSupported"))
							available = kf.get_boolean ("Caps", "HardwareBrightnessSupported");
					} catch (Error e) {}
				}
			}
			return available;
		}

		static void save_cached_availability (bool supp)
		{
			string path = get_caps_cache_path ();
			var kf = new KeyFile ();
			kf.set_integer ("Caps", "ProbeVersion", CAPS_PROBE_VERSION);
			kf.set_boolean ("Caps", "HardwareBrightnessSupported", supp);
			try {
				FileUtils.set_contents (path, kf.to_data ());
			} catch (Error e) {}
		}

		public void start_async_probe ()
		{
			ensure_watchers_connected ();
			if (probed || probe_in_flight || is_cleaned_up)
				return;
			probe_in_flight = true;
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-bright-probe", () => {
				Win32AppBridge.set_thread_low_priority ();
				bool supp = (Win32SysBridge.brightness_is_available () != 0);
				int pct = supp ? Win32SysBridge.brightness_get_percent () : 100;
				GLib.Idle.add (() => {
					var self = (Win32BrightnessProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.probe_in_flight = false;
					self.probed = true;
					self.available = supp;
					self.has_cached_availability = true;
					if (self.last_set_us == 0LL)
						self.cached_percent = pct;
					Hal.Capabilities.supports_hardware_brightness = supp;
					save_cached_availability (supp);
					if (supp)
						self.brightness_changed (self.cached_percent);
					if (self.reprobe_needed && !self.is_cleaned_up) {
						self.reprobe_needed = false;
						self.probed = false;
						self.start_async_probe ();
					}
					return Source.REMOVE;
				});
				return null;
			});
		}

		public bool is_available ()
		{
			if (!probed) {
				start_async_probe ();
				return get_cached_availability ();
			}
			return available;
		}

		void schedule_async_refresh ()
		{
			if (is_cleaned_up || !probed || !available || refresh_in_flight)
				return;
			int64 now = GLib.get_monotonic_time ();
			if (last_refresh_us > 0LL && (now - last_refresh_us) < 500000LL)
				return;
			refresh_in_flight = true;
			last_refresh_us = now;
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-bright-get", () => {
				Win32AppBridge.set_thread_low_priority ();
				int pct = Win32SysBridge.brightness_get_percent ();
				GLib.Idle.add (() => {
					var self = (Win32BrightnessProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.refresh_in_flight = false;
					bool worker_busy;
					self.set_mutex.lock ();
					worker_busy = self.set_worker_running || self.has_pending_set;
					self.set_mutex.unlock ();
					if (!worker_busy && (self.last_set_us == 0LL || GLib.get_monotonic_time () - self.last_set_us >= SET_CACHE_WINDOW_US)) {
						int clamped = int.max (0, int.min (100, pct));
						if (clamped != self.cached_percent) {
							self.cached_percent = clamped;
							self.brightness_changed (clamped);
						}
					}
					return Source.REMOVE;
				});
				return null;
			});
		}

		public int get_percent ()
		{
			if (!probed) {
				start_async_probe ();
				return cached_percent;
			}
			if (!available)
				return 100;
			bool worker_busy;
			set_mutex.lock ();
			worker_busy = set_worker_running || has_pending_set;
			set_mutex.unlock ();
			if (worker_busy || (last_set_us > 0LL && GLib.get_monotonic_time () - last_set_us < SET_CACHE_WINDOW_US))
				return cached_percent;
			/* Never call WMI/DDC-CI synchronously on the GTK STA thread (causes COM STA
			 * modal-loop re-entrancy and multi-second UI freezes); return cached value
			 * immediately and refresh asynchronously on an MTA worker thread. */
			schedule_async_refresh ();
			return cached_percent;
		}

		public void set_percent (int percent, bool immediate = false)
		{
			if (is_cleaned_up)
				return;
			if (!probed && !get_cached_availability ())
				return;
			if (probed && !available)
				return;
			int clamped = int.max (5, int.min (100, percent));
			cached_percent = clamped;
			last_set_us = GLib.get_monotonic_time ();
			brightness_changed (clamped);

			bool start_worker = false;
			set_mutex.lock ();
			pending_set_percent = clamped;
			has_pending_set = true;
			if (!set_worker_running) {
				set_worker_running = true;
				start_worker = true;
			}
			set_mutex.unlock ();

			if (start_worker) {
				GLib.WeakRef weak_self = GLib.WeakRef (this);
				new Thread<void*> ("wayplank-bright-set", () => {
					while (true) {
						var self = (Win32BrightnessProvider?) weak_self.get ();
						if (self == null || self.is_cleaned_up)
							break;
						int target = 100;
						self.set_mutex.lock ();
						if (!self.has_pending_set || self.is_cleaned_up) {
							self.set_worker_running = false;
							self.set_mutex.unlock ();
							break;
						}
						target = self.pending_set_percent;
						self.has_pending_set = false;
						self.set_mutex.unlock ();
						Win32SysBridge.brightness_set_percent (target);
					}
					return null;
				});
			}
		}

		public void adjust_percent (int delta)
		{
			int cur = get_percent ();
			int target;
			if (delta > 0) {
				int step = (delta <= 5) ? 5 : (((delta + 4) / 5) * 5);
				target = (cur % 5 == 0) ? (cur + step) : (((cur / 5) + 1) * 5 + (step - 5));
			} else if (delta < 0) {
				int mag = -delta;
				int step = (mag <= 5) ? 5 : (((mag + 4) / 5) * 5);
				target = (cur % 5 == 0) ? (cur - step) : ((cur / 5) * 5 - (step - 5));
			} else {
				target = cur;
			}
			set_percent (target.clamp (5, 100), true);
		}

		public void cleanup ()
		{
			set_mutex.lock ();
			is_cleaned_up = true;
			reprobe_needed = false;
			has_pending_set = false;
			set_mutex.unlock ();

			var display = Gdk.Display.get_default ();
			if (display != null) {
				if (monitor_added_id != 0UL) {
					display.disconnect (monitor_added_id);
					monitor_added_id = 0UL;
				}
				if (monitor_removed_id != 0UL) {
					display.disconnect (monitor_removed_id);
					monitor_removed_id = 0UL;
				}
			}
			if (resume_handler_id != 0UL && connected_runtime != null) {
				connected_runtime.disconnect (resume_handler_id);
				resume_handler_id = 0UL;
			}
			connected_runtime = null;
		}
	}

	class Win32CpuMemoryProvider : GLib.Object, ICpuMemoryProvider
	{
		~Win32CpuMemoryProvider ()
		{
			cleanup ();
		}

		public CpuMemDiskSample sample ()
		{
			int cpu = 0, ram = 0;
			double used_gb = 0.0, total_gb = 0.0;
			Win32SysBridge.sample_cpu_mem (out cpu, out ram, out used_gb, out total_gb);
			int io = Win32SysBridge.sample_disk_io ();
			int max_v = int.max (int.max (cpu, ram), io);
			double mean_v = (cpu + ram + io) / 3.0;
			int pressure = ((int) Math.round (0.60 * max_v + 0.40 * mean_v)).clamp (0, 100);
			return CpuMemDiskSample () {
				cpu_pct = cpu,
				ram_pct = ram,
				io_pct = io,
				system_pressure = pressure,
				ram_used_gb = used_gb,
				ram_total_gb = total_gb
			};
		}

		public void cleanup ()
		{
			Win32SysBridge.cleanup_disk_io ();
		}
	}

	class Win32NetworkProvider : GLib.Object, INetworkProvider
	{
		ulong netmon_handler_id = 0UL;
		bool is_disposed = false;

		construct
		{
			var netmon = GLib.NetworkMonitor.get_default ();
			if (netmon != null) {
				GLib.WeakRef weak_self = GLib.WeakRef (this);
				netmon_handler_id = netmon.network_changed.connect ((available) => {
					var self = (Win32NetworkProvider?) weak_self.get ();
					if (self != null && !self.is_disposed)
						self.network_changed ();
				});
			}
		}

		~Win32NetworkProvider ()
		{
			cleanup ();
		}

		static int kind_rank (string kind)
		{
			if (kind == "wifi") return 0;
			if (kind == "ethernet") return 1;
			return 2;
		}

		public Gee.ArrayList<NetworkInterfaceInfo> list_interfaces_sync ()
		{
			var list = new Gee.ArrayList<NetworkInterfaceInfo> ();
			Win32SysBridge.network_list_interfaces ((iface_id, display_name, kind, wifi_strength, ip_address, gateway, rx_bytes, tx_bytes) => {
				var info = new NetworkInterfaceInfo ();
				info.iface_id = iface_id;
				info.display_name = display_name;
				info.kind = kind;
				info.wifi_strength = wifi_strength;
				info.ip_address = ip_address;
				info.gateway = gateway;
				info.rx_bytes = rx_bytes;
				info.tx_bytes = tx_bytes;
				list.add (info);
			});

			/* Strict priority: Wi-Fi -> Physical Ethernet -> Virtual (gateway first, signal desc) */
			list.sort ((a, b) => {
				int ra = kind_rank (a.kind);
				int rb = kind_rank (b.kind);
				if (ra != rb) return ra - rb;
				int ga = (a.gateway != "") ? 0 : 1;
				int gb = (b.gateway != "") ? 0 : 1;
				if (ga != gb) return ga - gb;
				if (ra == 0 && a.wifi_strength != b.wifi_strength)
					return b.wifi_strength - a.wifi_strength;
				return 0;
			});
			return list;
		}

		public NetworkState probe_state_sync ()
		{
			var list = list_interfaces_sync ();
			if (list.size > 0) {
				var top = list.get (0);
				return NetworkState () {
					is_connected = true,
					connection_type = top.kind,
					connection_name = top.display_name,
					wifi_strength = top.wifi_strength,
					ip_address = top.ip_address,
					gateway = top.gateway
				};
			}

			return NetworkState () {
				is_connected = false,
				connection_type = "none",
				connection_name = "",
				wifi_strength = 0,
				ip_address = "",
				gateway = ""
			};
		}

		public void cleanup ()
		{
			is_disposed = true;
			if (netmon_handler_id != 0UL) {
				var netmon = GLib.NetworkMonitor.get_default ();
				if (netmon != null)
					netmon.disconnect (netmon_handler_id);
				netmon_handler_id = 0UL;
			}
		}
	}

	class Win32AudioProvider : GLib.Object, IAudioProvider
	{
		public AudioState probe_state_sync ()
		{
			int vol = 70, muted = 0;
			int ok = Win32SysBridge.audio_probe (out vol, out muted);
			return AudioState () {
				ok = (ok != 0),
				volume_percent = vol,
				is_muted = (muted != 0)
			};
		}

		public void set_muted (bool muted)
		{
			Win32SysBridge.audio_set_muted (muted ? 1 : 0);
		}

		public void toggle_mute (bool target_muted_fallback)
		{
			var st = probe_state_sync ();
			bool next = st.ok ? !st.is_muted : target_muted_fallback;
			Win32SysBridge.audio_set_muted (next ? 1 : 0);
		}

		public void set_volume_percent (int percent)
		{
			Win32SysBridge.audio_set_volume_percent (int.max (0, int.min (100, percent)));
		}
	}

	class Win32EjectorProvider : GLib.Object, IEjectorProvider
	{
		class EjectCallbackHolder
		{
			public DriveEjectCallback cb;
			public EjectCallbackHolder (owned DriveEjectCallback c)
			{
				cb = (owned) c;
			}
		}

		string last_signature = "";
		uint init_idle_id = 0U;
		bool poll_in_flight = false;
		bool poll_rescan_needed = false;
		bool is_cleaned_up = false;
		uint next_eject_req_id = 1U;
		Gee.HashMap<uint, EjectCallbackHolder> pending_eject_cbs = new Gee.HashMap<uint, EjectCallbackHolder> ();

		construct
		{
			Win32Bridge.set_device_change_callback (on_device_changed);
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			init_idle_id = GLib.Idle.add (() => {
				var self = (Win32EjectorProvider?) weak_self.get ();
				if (self == null || self.is_cleaned_up)
					return Source.REMOVE;
				self.init_idle_id = 0U;
				self.trigger_async_poll ();
				return Source.REMOVE;
			});
		}

		~Win32EjectorProvider ()
		{
			cleanup ();
		}

		void on_device_changed ()
		{
			if (is_cleaned_up)
				return;
			if (poll_in_flight) {
				poll_rescan_needed = true;
				return;
			}
			trigger_async_poll ();
		}

		static string build_signature_sync ()
		{
			var sb = new StringBuilder ();
			Win32SysBridge.enum_removable_drives ((root, label) => {
				sb.append (root);
				sb.append_c ('|');
				sb.append (label);
				sb.append_c (';');
			});
			return sb.str;
		}

		void trigger_async_poll ()
		{
			if (is_cleaned_up || poll_in_flight)
				return;
			poll_in_flight = true;
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-eject-poll", () => {
				Win32AppBridge.set_thread_low_priority ();
				string cur = build_signature_sync ();
				GLib.Idle.add (() => {
					var self = (Win32EjectorProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.poll_in_flight = false;
					if (cur != self.last_signature) {
						self.last_signature = cur;
						self.drives_changed ();
					}
					if (self.poll_rescan_needed && !self.is_cleaned_up) {
						self.poll_rescan_needed = false;
						self.trigger_async_poll ();
					}
					return Source.REMOVE;
				});
				return null;
			});
		}

		public Gee.ArrayList<RemovableDriveInfo> get_removable_drives ()
		{
			var list = new Gee.ArrayList<RemovableDriveInfo> ();
			Win32SysBridge.enum_removable_drives ((root, label) => {
				var info = new RemovableDriveInfo ();
				info.id = root;
				info.display_name = "%s (%s)".printf (label, root.substring (0, int.min (2, root.length)));
				info.icon_name = "media-eject";
				list.add (info);
			});
			return list;
		}

		public void eject_drive (string id, owned DriveEjectCallback? callback = null)
		{
			if (is_cleaned_up)
				return;
			string target_id = id;
			string display_name = target_id;
			Win32SysBridge.enum_removable_drives ((root, label) => {
				if (root.down () == target_id.down ())
					display_name = "%s (%s)".printf (label, root.substring (0, int.min (2, root.length)));
			});
			uint req_id = 0U;
			if (callback != null) {
				req_id = next_eject_req_id++;
				pending_eject_cbs.set (req_id, new EjectCallbackHolder ((owned) callback));
			}
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-eject-one", () => {
				bool ok = Win32SysBridge.eject_drive (target_id) != 0;
				string sig = build_signature_sync ();
				GLib.Idle.add (() => {
					var self = (Win32EjectorProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.last_signature = sig;
					EjectCallbackHolder? holder = null;
					if (req_id != 0U && self.pending_eject_cbs.has_key (req_id)) {
						holder = self.pending_eject_cbs.get (req_id);
						self.pending_eject_cbs.unset (req_id);
					}
					if (holder != null)
						holder.cb (ok, display_name, ok ? "" : _("Drive not available"));
					if (ok)
						self.drives_changed ();
					return Source.REMOVE;
				});
				return null;
			});
		}

		public void eject_all (owned DriveEjectCallback? per_drive_callback = null)
		{
			if (is_cleaned_up)
				return;
			uint req_id = 0U;
			if (per_drive_callback != null) {
				req_id = next_eject_req_id++;
				pending_eject_cbs.set (req_id, new EjectCallbackHolder ((owned) per_drive_callback));
			}
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-eject-all", () => {
				var results_ok = new Gee.ArrayList<bool> ();
				var results_name = new Gee.ArrayList<string> ();
				var ids = new Gee.ArrayList<string> ();
				Win32SysBridge.enum_removable_drives ((root, label) => {
					ids.add (root);
					results_name.add ("%s (%s)".printf (label, root.substring (0, int.min (2, root.length))));
				});
				for (int i = 0; i < ids.size; i++) {
					results_ok.add (Win32SysBridge.eject_drive (ids.get (i)) != 0);
				}
				string sig = build_signature_sync ();
				GLib.Idle.add (() => {
					var self = (Win32EjectorProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.last_signature = sig;
					EjectCallbackHolder? holder = null;
					if (req_id != 0U && self.pending_eject_cbs.has_key (req_id)) {
						holder = self.pending_eject_cbs.get (req_id);
						self.pending_eject_cbs.unset (req_id);
					}
					if (holder != null) {
						for (int i = 0; i < results_ok.size; i++) {
							bool ok = results_ok.get (i);
							holder.cb (ok, results_name.get (i), ok ? "" : _("Drive not available"));
						}
					}
					self.drives_changed ();
					return Source.REMOVE;
				});
				return null;
			});
		}

		public void cleanup ()
		{
			is_cleaned_up = true;
			poll_rescan_needed = false;
			Win32Bridge.set_device_change_callback (null);
			pending_eject_cbs.clear ();
			if (init_idle_id != 0U) {
				Source.remove (init_idle_id);
				init_idle_id = 0U;
			}
		}
	}

	class Win32ScreenshotProvider : GLib.Object, IScreenshotProvider
	{
		static string ensure_dir ()
		{
			string? dir = Win32SysBridge.get_screenshots_dir ();
			if (dir == null || dir.length == 0)
				dir = Path.build_filename (Environment.get_home_dir (), "Pictures", "Screenshots");
			DirUtils.create_with_parents (dir, 0755);
			return dir;
		}

		public void capture_interactive_region ()
		{
			if (Win32AppBridge.shell_execute ("ms-screenclip:", null, null) == 0)
				Win32AppBridge.shell_execute ("SnippingTool.exe", "/clip", null);
		}

		static void save_rgba_png (uint8* rgba, int w, int h, string prefix)
		{
			int rowstride = w * 4;
			int total = rowstride * h;
			uint8[] pixels = new uint8[total];
			Memory.copy (pixels, rgba, total);
			Win32Bridge.free_buffer (rgba);

			var pixbuf = new Gdk.Pixbuf.from_data ((owned) pixels, Gdk.Colorspace.RGB, true, 8, w, h, rowstride);
			var now = new DateTime.now_local ();
			string fname = "%s_%s.png".printf (prefix, now.format ("%Y%m%d_%H%M%S"));
			string out_path = Path.build_filename (ensure_dir (), fname);
			try {
				pixbuf.save (out_path, "png");
				string saved_path = out_path;
				GLib.Idle.add (() => {
					Hal.Bus.Notifications.send_toast (_("Screenshot"), saved_path, "applets-screenshooter");
					return Source.REMOVE;
				});
			} catch (Error e) {
				warning ("Win32ScreenshotProvider: failed to save screenshot: %s", e.message);
			}
		}

		static void capture_full_screen_worker ()
		{
			uint8* rgba = null;
			int w = 0, h = 0;
			if (Win32SysBridge.capture_screen_rgba (out rgba, out w, out h) == 0 || rgba == null || w <= 0 || h <= 0) {
				if (rgba != null) Win32Bridge.free_buffer (rgba);
				return;
			}
			save_rgba_png (rgba, w, h, "WayPlank");
		}

		public void capture_full_screen ()
		{
			new Thread<void*> ("wayplank-shot-full", () => {
				capture_full_screen_worker ();
				return null;
			});
		}

		public void capture_active_window ()
		{
			uint64 target_hwnd = 0;
			foreach (var w in Hal.Windows.get_windows ()) {
				if (w.Active && !w.Minimized && Win32Backend.parse_hwnd (w.Id, out target_hwnd) && target_hwnd != 0)
					break;
			}
			if (target_hwnd == 0) {
				capture_full_screen ();
				return;
			}

			new Thread<void*> ("wayplank-shot-win", () => {
				uint8* rgba = null;
				int w = 0, h = 0;
				if (Win32Bridge.capture_window_rgba (target_hwnd, 0, 0, out rgba, out w, out h) == 0
					|| rgba == null || w <= 0 || h <= 0) {
					if (rgba != null) Win32Bridge.free_buffer (rgba);
					capture_full_screen_worker ();
					return null;
				}
				save_rgba_png (rgba, w, h, "WayPlank_Window");
				return null;
			});
		}

		public void open_screenshots_folder ()
		{
			Win32AppBridge.shell_execute (ensure_dir (), null, null);
		}
	}

	class Win32TrashProvider : GLib.Object, ITrashProvider
	{
		uint last_count = 0;
		uint init_idle_id = 0U;
		uint fs_debounce_id = 0U;
		bool poll_in_flight = false;
		bool poll_rescan_needed = false;
		bool is_cleaned_up = false;
		Gee.ArrayList<FileMonitor> bin_monitors = new Gee.ArrayList<FileMonitor> ();
		Gee.ArrayList<ulong> bin_monitor_handlers = new Gee.ArrayList<ulong> ();

		construct
		{
			Win32Bridge.set_trash_change_callback (on_os_trash_changed);
			install_recycle_bin_monitors ();
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			init_idle_id = GLib.Idle.add (() => {
				var self = (Win32TrashProvider?) weak_self.get ();
				if (self == null || self.is_cleaned_up)
					return Source.REMOVE;
				self.init_idle_id = 0U;
				self.trigger_async_poll ();
				return Source.REMOVE;
			});
		}

		void install_recycle_bin_monitors ()
		{
			string dirs_raw = Win32SysBridge.trash_get_watch_dirs ();
			if (dirs_raw.length == 0)
				return;
			foreach (unowned string dir in dirs_raw.split ("|")) {
				if (dir.length == 0)
					continue;
				try {
					var f = File.new_for_path (dir);
					var mon = f.monitor_directory (FileMonitorFlags.NONE, null);
					ulong hid = mon.changed.connect ((file, other, ev) => {
						schedule_fs_trash_refresh ();
					});
					bin_monitors.add (mon);
					bin_monitor_handlers.add (hid);
				} catch (Error e) {
					// Ignore drives without accessible $Recycle.Bin\<SID>
				}
			}
		}

		void schedule_fs_trash_refresh ()
		{
			if (is_cleaned_up)
				return;
			if (fs_debounce_id != 0U) {
				Source.remove (fs_debounce_id);
				fs_debounce_id = 0U;
			}
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			fs_debounce_id = Timeout.add (150, () => {
				var self = (Win32TrashProvider?) weak_self.get ();
				if (self == null || self.is_cleaned_up)
					return Source.REMOVE;
				self.fs_debounce_id = 0U;
				self.on_os_trash_changed ();
				return Source.REMOVE;
			});
		}

		~Win32TrashProvider ()
		{
			cleanup ();
		}

		void on_os_trash_changed ()
		{
			if (is_cleaned_up)
				return;
			if (poll_in_flight) {
				poll_rescan_needed = true;
				return;
			}
			trigger_async_poll ();
		}

		void trigger_async_poll ()
		{
			if (is_cleaned_up || poll_in_flight)
				return;
			poll_in_flight = true;
			GLib.WeakRef weak_self = GLib.WeakRef (this);
			new Thread<void*> ("wayplank-trash-poll", () => {
				Win32AppBridge.set_thread_low_priority ();
				uint cur = Win32SysBridge.trash_get_count ();
				GLib.Idle.add (() => {
					var self = (Win32TrashProvider?) weak_self.get ();
					if (self == null || self.is_cleaned_up)
						return Source.REMOVE;
					self.poll_in_flight = false;
					if (cur != self.last_count) {
						self.last_count = cur;
						self.trash_changed ();
					}
					if (self.poll_rescan_needed && !self.is_cleaned_up) {
						self.poll_rescan_needed = false;
						self.trigger_async_poll ();
					}
					return Source.REMOVE;
				});
				return null;
			});
		}

		public uint get_item_count ()
		{
			return last_count;
		}

		public Gee.ArrayList<TrashItemInfo> list_items ()
		{
			var list = new Gee.ArrayList<TrashItemInfo> ();
			Win32SysBridge.trash_list_items ((id, display_name, original_path, deleted_at, is_directory) => {
				var info = new TrashItemInfo ();
				info.id = id;
				info.display_name = display_name;
				info.original_path = original_path;
				info.deletion_date = deleted_at;
				info.is_directory = (is_directory != 0);
				list.add (info);
			});
			return list;
		}

		public bool move_uri_to_trash (string uri)
		{
			string path = uri;
			if (uri.has_prefix ("file://")) {
				string? p = File.new_for_uri (uri).get_path ();
				if (p != null) path = p;
			}
			bool ok = Win32SysBridge.trash_move_path (path) != 0;
			if (ok) {
				last_count = Win32SysBridge.trash_get_count ();
				trash_changed ();
			}
			return ok;
		}

		public bool restore_item (string id)
		{
			bool ok = Win32SysBridge.trash_restore_item (id) != 0;
			if (ok) {
				last_count = Win32SysBridge.trash_get_count ();
				trash_changed ();
			}
			return ok;
		}

		public bool delete_item_permanently (string id)
		{
			bool ok = Win32SysBridge.trash_delete_item (id) != 0;
			if (ok) {
				last_count = Win32SysBridge.trash_get_count ();
				trash_changed ();
			}
			return ok;
		}

		public bool empty_trash ()
		{
			bool ok = Win32SysBridge.trash_empty () != 0;
			last_count = Win32SysBridge.trash_get_count ();
			trash_changed ();
			return ok;
		}

		public void open_trash_ui ()
		{
			Win32SysBridge.trash_open_ui ();
		}

		public void cleanup ()
		{
			is_cleaned_up = true;
			poll_rescan_needed = false;
			Win32Bridge.set_trash_change_callback (null);
			if (init_idle_id != 0U) {
				Source.remove (init_idle_id);
				init_idle_id = 0U;
			}
			if (fs_debounce_id != 0U) {
				Source.remove (fs_debounce_id);
				fs_debounce_id = 0U;
			}
			for (int i = 0; i < bin_monitors.size; i++) {
				var mon = bin_monitors.get (i);
				if (i < bin_monitor_handlers.size) {
					ulong hid = bin_monitor_handlers.get (i);
					if (hid != 0UL && SignalHandler.is_connected (mon, hid))
						SignalHandler.disconnect (mon, hid);
				}
				mon.cancel ();
			}
			bin_monitors.clear ();
			bin_monitor_handlers.clear ();
		}
	}

	/**
	 * Native Windows implementation of `ISystemTelemetry` powering all hardware
	 * and system docklets via pure evergreen Win32 APIs.
	 */
	public class Win32Telemetry : GLib.Object, ISystemTelemetry
	{
		Win32SessionPowerProvider session_power = new Win32SessionPowerProvider ();
		Win32BatteryProvider battery = new Win32BatteryProvider ();
		Win32BrightnessProvider brightness = new Win32BrightnessProvider ();
		Win32CpuMemoryProvider cpu_memory = new Win32CpuMemoryProvider ();
		Win32NetworkProvider network = new Win32NetworkProvider ();
		Win32AudioProvider audio = new Win32AudioProvider ();
		Win32EjectorProvider ejector = new Win32EjectorProvider ();
		Win32ScreenshotProvider screenshot = new Win32ScreenshotProvider ();
		Win32TrashProvider trash = new Win32TrashProvider ();

		public bool get_cached_brightness_available ()
		{
			return brightness.get_cached_availability ();
		}

		public void start_async_probes ()
		{
			brightness.start_async_probe ();
		}

		public ISessionPowerProvider SessionPower { get { return session_power; } }
		public IBatteryProvider Battery { get { return battery; } }
		public IBrightnessProvider Brightness { get { return brightness; } }
		public ICpuMemoryProvider CpuMemory { get { return cpu_memory; } }
		public INetworkProvider Network { get { return network; } }
		public IAudioProvider Audio { get { return audio; } }
		public IEjectorProvider Ejector { get { return ejector; } }
		public IScreenshotProvider Screenshot { get { return screenshot; } }
		public ITrashProvider Trash { get { return trash; } }

		~Win32Telemetry ()
		{
			cleanup ();
		}

		public void cleanup ()
		{
			brightness.cleanup ();
			cpu_memory.cleanup ();
			network.cleanup ();
			ejector.cleanup ();
			trash.cleanup ();
		}
	}
}
