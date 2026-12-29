# 📦 SUBMISSION FOR CONFORMANCE PASS 1 (`dcaef56..42e8710` — Sub-Gates `P1`, `P2` & `P3`)

> **Milestone:** `V0.7.5` (`MOC-0.7.5-HAL-PARITY-001` — Full-HAL Zero-Stub Convergence, 36/36 Items)  
> **Author & Maintainer:** Sergio Melas (`sergiomelas@gmail.com`)  
> **Date:** 2026-12-05  
> **Commits Submitted for Audit:**
> - `47ce7e7` — `V0.7.5: P1-Windows AppSystem, Shell & Runtime Parity (11/11 Zero-Stub)`
> - `264f6fa` — `V0.7.5: P2-Windows Bus, Compositor & Telemetry Parity (14/14 Zero-Stub)`
> - `42e8710` — `V0.7.5: P3-Freedesktop, Linux & FreeBSD HAL Parity (11/11 Zero-Stub) - Before FAT`

## Engineering Delivery Summary Submitted to Pass 1
- **Zone 1 / Zone 2 Purity:** `0` edits to `src/`, `lib/`, `vapi/core/`, `hal/Interfaces/`, and `0` edits to GNOME Mutter (`MutterBackend.vala`, `wayplank-bridge@wayplank.org/`).
- **Sub-Gate `P1` (`11/11` — Windows AppSystem, Shell & Runtime):** Nested wrapper-script unwrapping (`.bat`/`.cmd`/`.ps1`/`.vbs`/`.wsf`/`.js`), `GFileMonitor` directory watching, `Win32Shell` `primary_monitor_changed` & AppBar self-strut compensation, `SetConsoleCtrlHandler` + `WM_ENDSESSION`, `.wayplank-folder` metadata + `custom-icons.ini`, multi-family browser profile watching, Jump List Recent Files, native drop URI decoding, and canonical pin deduplication.
- **Sub-Gate `P2` (`14/14` — Windows Bus, Compositor & Telemetry):** `HSHELL_FLASH` `DemandsAttention`, off-thread FIFO `Win32ThumbnailProvider`, PEB cmdline/CWD inspection, Named Pipe Dock IPC server/client, HKCU Notifications DND write/watch, `GLib.NetworkMonitor`, `Win32TrayBus` `_Quit`/UWP/restore, Recycle Bin `DateDeleted` + `SHChangeNotifyRegister`, USB drive ejector (`CM_Request_Device_EjectW`), WTS lock/unlock, `Win32DesktopThemeBus`, and `pdh.dll` teardown.
- **Sub-Gate `P3` (`11/11` — Freedesktop, Linux & FreeBSD HAL):** KWin per-dock reserve & KDE Plasma 6 DND, Labwc `ext-image-copy-capture-v1` all 8 buffer transforms & `wlr-toplevel-bridge.c` output matching, `StatusNotifierHost` Menu/SecondaryActivate/Scroll fallback, `DesktopThemeDbusService.get_font_scale_factor()`, `BrightnessControl` FreeBSD hardware backlight fallback, ConsoleKit2 session power & signals, `XdgAppSystem` per-family browser watch, FreeBSD Wi-Fi RSSI (`IEEE80211_IOC_STA_INFO`), and Linux `amixer` read fallback.
- **Packaging:** Built across all 4 targets (`BuildDeb.sh`, `BuildRpm.sh`, `BuildNsis.sh`, FreeBSD `BuildPkg.sh`), `671/671` across 8 `.po` catalogs, Zero-DLL Gate `GREEN` (`25` evergreen Windows OS DLLs).

---

# 🔍 INDEPENDENT PEER FORENSIC AUDIT REPORT (`dcaef56..42e8710` — P1, P2 & P3)

Full line-by-line review of commits `47ce7e7` (P1), `264f6fa` (P2), and `42e8710` (P3) across all 59 modified files (`+6,081 / -987` LOC).

## ✅ Verified Clean Gates (Zero Action Needed)
- **Zone 1 / Zone 2 Purity:** `0` edits in `src/`, `lib/`, `vapi/core/`, `hal/Interfaces/`.
- **Windows Zero-DLL Gate:** `GREEN` — `25` evergreen stock Windows OS DLLs only (`0` third-party/GTK/MinGW DLLs).
- **Linux Pitfall #14 UAF Check:** `0` non-`_full` `gdk_threads_add_*` calls in `build/linux/wayplank` or `hal/Windows/`.
- **Translations & Hygiene:** `671/671` translated (`0` fuzzy/untranslated) across all 8 `.po` files; `0` private/AI path leaks; `MAXLEN <= 88` (`OVER88 = 0`) on both `FAT/2026-12-05 FAT 0.7.5.txt` and `HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt`; all COM GUIDs/`PROPERTYKEY`s/Win7 dynamic APIs verified against MinGW headers.
- **Verified Clean Modules:** `ext-capture-bridge.c` (`apply_frame_transform` all 8 transforms), `Win32ThumbnailProvider.vala` (FIFO queue + WeakRef), `Win32Backend.vala`, `LabwcBackend.vala`, `KWinBridge.loadScript/isScriptLoaded` (Pitfall #17 intact), `FreedesktopPlatformRuntime.vala` ConsoleKit2 signals, `XdgAppSystem.vala` per-family browser watch, `DND` registry polarity (`0`/`1`).

---

## 🚨 CRITICAL — Must Fix Before Any Live FAT (5 Findings)

### [C1] Guaranteed `SIGABRT` Crash in `KWinBridge.replay_active_reserves()` (HashMap Mutation During Iteration)
- **Location:** `hal/Freedesktop/KWin/KWinBridge.vala:859-866` (calls `:826-841`; triggered at `:1023`, `:1043`)
- **Bug:** `foreach (var entry in reserve_states.entries)` calls `set_reserve_space_for()`, which unconditionally calls `reserve_states.set (key, new ReserveEntry (...))` (L829). In `libgee 0.20.6` (`gee/hashmap.vala:225-236, 507-508`), `HashMap.set()` ALWAYS increments `_stamp++` even on existing keys, and `NodeIterator.next()` executes `assert (_stamp == _map._stamp)` → **guaranteed `SIGABRT` crash** (even with 1 dock!) on KWin restart, suspend/resume, or delayed KWin startup whenever `ReserveSpace` is enabled. (Also, `reload_script()`/`schedule_reload_retry()` call `replay_active_reserves()` AND emit `bridge_reconnected()`, causing `KWinBackend.forward_bridge_reconnected()` at `KWinBackend.vala:56-59` to replay every reserve a second time.)
- **Fix:** Split `enqueue_reserve_space_command (key, enabled, thickness, position)` out of `set_reserve_space_for()` so `replay_active_reserves()` only appends to `pending_commands` and never mutates `reserve_states`. Deduplicate with `KWinBackend.forward_bridge_reconnected()`.

### [C2] Asynchronous `CancelIoEx` Without `GetOverlappedResult(..., TRUE)` → Kernel Heap UAF & Stack Corruption
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3152-3155`, `3183`, `3198`, `3240-3243`
- **Bug:** `CancelIoEx (h_pipe, ov)` is **asynchronous**: it returns before the kernel finishes writing `IO_STATUS_BLOCK` into stack-allocated `ov` or reading `resp` / `req_buf[8192]`. On `h_stop_event`, `ipc_wait_overlapped()` returns `0` immediately, `:3243` calls `g_free (resp)` while the kernel IRP still references `resp` and `&ov`, and `:3183`/`:3198` unwind the thread stack while the cancelled IRP is still completing in kernel space.
- **Fix:** After `CancelIoEx (h_pipe, ov)` returns `TRUE` (or `GetLastError () != ERROR_NOT_FOUND`), block until kernel IRP completion with `DWORD dummy = 0; GetOverlappedResult (h_pipe, ov, &dummy, TRUE);` before returning or freeing `resp`/`ov`.

### [C3] Blocking `FlushFileBuffers(h_pipe)` + Ignored `WaitForSingleObject(2000)` Timeout → `Win32SysIpcServer *srv` UAF
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3226-3244`, `3332-3351`
- **Bug:** `FlushFileBuffers (srv->h_pipe)` (`:3242`) is a **synchronous blocking call** waiting for the remote client to read/disconnect, and `:3226` doesn't re-check `srv->stopped` before writing. If a client stalls past 2000 ms, `win32_sys_ipc_server_stop()` (`:3337`) ignores `WaitForSingleObject` returning `WAIT_TIMEOUT`, closes all handles, clears `srv->lock`, and calls `g_free (srv)` while `ipc_server_thread_proc` is still running and dereferencing `srv`.
- **Fix:** Remove `FlushFileBuffers (srv->h_pipe)`, check `srv->stopped` before `WriteFile`, and refcount `Win32SysIpcServer` (`g_atomic_int` refcount = 2: owner + worker thread; thread unrefs & frees `srv` only when refcount hits 0; use `CancelSynchronousIo` if needed).

### [C4] Orphaned `g_idle_add(ipc_dispatch_idle, srv)` UAF on 3 s Reply Timeout or Re-Entrant Stop
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3118-3145`, `3216-3225`, `3326-3351`
- **Bug:** If `WaitForMultipleObjects(..., 3000)` at `:3225` times out, the first `ipc_dispatch_idle` stays queued in GLib; the next request overwrites `srv->pending_idle_id` (`:3221`), leaking the first GSource ID. `stop()` only cancels the second ID and frees `srv`, so the orphaned first idle fires with a dangling `srv` → immediate UAF on `g_mutex_lock (&srv->lock)`. Also if `fn(sid, req)` (`:3135`) triggers `stop()` re-entrantly, `:3138` UAFs freed `srv`.
- **Fix:** Use `ipc_server_ref` / `ipc_server_unref` with `g_idle_add_full (G_PRIORITY_DEFAULT_IDLE, ipc_dispatch_idle, ipc_server_ref (srv), (GDestroyNotify) ipc_server_unref)` and cancel any prior `pending_idle_id` under `srv->lock` before queuing a new one.

### [C5] Transient Client Disconnect or `> 8191`-Byte Request Permanently Kills Named Pipe IPC Server Thread
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3156`, `3183-3186`, `3194-3206`
- **Bug:** `ipc_wait_overlapped()` returns `0` for BOTH `h_stop_event` AND any I/O error (`ERROR_BROKEN_PIPE`, `ERROR_NO_DATA`, `ERROR_MORE_DATA`). When any client disconnects early or sends > 8191 bytes, `:3198-3201` executes `break;` and permanently exits `ipc_server_thread_proc` for the rest of the dock's lifetime. Also `:3194` reads `nread` directly from `ReadFile` on an overlapped handle when `ERROR_MORE_DATA` occurs instead of `GetOverlappedResult`.
- **Fix:** Return tri-state from `ipc_wait_overlapped()` (`1` = OK, `0` = stop signaled, `-1` = transient I/O error; treat `ERROR_MORE_DATA` with `*out_bytes > 0` as truncated OK or drain). Only `break` on `0` (stop); on `-1`, `DisconnectNamedPipe (srv->h_pipe); continue;`.

---

## 🔴 HIGH — Real Functional Bugs & Regressions (15 Findings)

### Unix / Freedesktop / Linux / BSD (2 HIGH)
1. **[H1] Dead `amixer` Volume Parser (`last_index_of` arg bug) — `hal/Linux/LinuxAudioTelemetry.vala:103-107`**
   - `output.last_index_of ("[", pct_end)` uses `pct_end` as `start_index` (Vala `glib-2.0.vapi:1194`), NOT an upper bound → `pct_start >= 0 && pct_start + 1 < pct_end` is mathematically impossible; `amixer` read probe is completely dead code.
   - **Fix:** `int pct_start = output.slice (0, pct_end).last_index_of ("[");` (matching `pactl` at L85-86).

2. **[H2] FreeBSD `IEEE80211_IOC_STA_INFO` Length Check Double-Counts `sizeof(ieee80211req_sta_info)` — `hal/BSD/bsd-kernel-bridge.c:997-1008`**
   - `struct ieee80211req_sta_req` already embeds `struct ieee80211req_sta_info info[1]`. Requiring `ireq.i_len >= sizeof(ieee80211req_sta_req) + sizeof(ieee80211req_sta_info)` (~360–400+ bytes) silently fails on normal APs so Wi-Fi stays stuck at `75`. Also `uint8_t stabuf[...]` has 1-byte alignment (UB when cast to 8-byte-aligned `ieee80211req_sta_req*`) and `+256` slack is tight for Wi-Fi 6/7 IEs.
   - **Fix:** Use `union { struct ieee80211req_sta_req sr; uint8_t raw[4096]; } u;` and check `ireq.i_len >= (int) sizeof (struct ieee80211req_sta_info)`.

### Windows C Bridges (5 HIGH)
3. **[H3] `SetConsoleCtrlHandler` Cross-Thread Races + Premature OS Exit — `hal/Windows/Compositor/win32-bridge.c:628-668, 1134-1162`**
   - `wayplank_console_ctrl_handler` runs on a dedicated OS thread: `g_terminate_idle_id = g_idle_add(...)` races with `dispatch_terminate_idle` clearing it on the main thread (stale GSource ID → `g_source_remove` kills an unrelated source), `g_terminate_cb`/`user_data` are unsynchronized across threads, and returning `TRUE` immediately on `CTRL_CLOSE`/`CTRL_LOGOFF`/`CTRL_SHUTDOWN` lets Windows kill the process before `dispatch_terminate_idle` runs.
   - **Fix:** Protect `g_terminate_*` with `G_LOCK_DEFINE_STATIC(terminate_lock)` across `g_idle_add`, `dispatch_terminate_idle`, and `set_terminate_callback`; for `CTRL_CLOSE`/`LOGOFF`/`SHUTDOWN`, wait up to ~2000 ms on a completion event signaled by teardown before returning `TRUE`.

4. **[H4] `win32_bridge_start_window_hooks()` Permanently Kills `HSHELL_FLASH` & Recycle Bin Watcher — `hal/Windows/Compositor/win32-bridge.c:948, 1015-1019, 2134-2137, 2406-2412`**
   - `start_window_hooks()` calls `stop_window_hooks()`, which unregisters `SHChangeNotifyRegister` (`g_trash_notify_id`) and `DeregisterShellHookWindow(g_shell_hook_hwnd)` and nulls `g_shell_hook_hwnd`. If `configure_window()` ran first (or hooks restart), both `HSHELL_FLASH` urgency and Trash live updates are permanently dead. Also on `TaskbarCreated` (`:2134`), every subclassed HWND redundantly re-registers them.
   - **Fix:** Keep `g_shell_hook_hwnd` and `g_trash_notify_id` tied strictly to dock HWND `configure_window` / `WM_NCDESTROY` (remove from `stop_window_hooks()`), and guard `:2134` with `if (hwnd == g_shell_hook_hwnd)`.

5. **[H5] DND Watcher Multi-Thread Races & Timeout Handle Close — `hal/Windows/Telemetry/win32-sys-bridge.c:2025-2056, 2140-2196, 2208-2255`**
   - `wnf_resolved = 1` and `sh_resolved = 1` are set *before* assigning `pNtWnf` / `pQuns` while called concurrently from `dnd_watch_thread_proc` and the main thread.
   - `stop_dnd_watcher_internal()` closes `g_dnd_stop_event`/`g_dnd_reg_event`/`g_dnd_reg_key` even if `WaitForSingleObject(h_thr, 2000)` returns `WAIT_TIMEOUT`.
   - If `RegNotifyChangeKeyValue` fails and the thread exits early (`:2150`), `g_dnd_thread` stays non-NULL so future `set_dnd_callback` calls think the watcher is still running.
   - **Fix:** Use `g_once_init_enter`/`leave` for dynamic API caches; own handles via refcounted context or wait `INFINITE` after `SetEvent` + `RegCloseKey`; check `WaitForSingleObject(g_dnd_thread, 0) == WAIT_TIMEOUT` before assuming alive.

6. **[H6] Named Pipe IPC Security Exposure — `hal/Windows/Telemetry/win32-sys-bridge.c:3266-3275`**
   - Missing `PIPE_REJECT_REMOTE_CLIENTS`, `FILE_FLAG_FIRST_PIPE_INSTANCE`, and owner-only `SECURITY_ATTRIBUTES` DACL (remote SMB clients can attempt connection; local process can squat/MITM the pipe).
   - **Fix:** Add `FILE_FLAG_FIRST_PIPE_INSTANCE`, `PIPE_REJECT_REMOTE_CLIENTS`, and an owner-only SID DACL via `ConvertStringSecurityDescriptorToSecurityDescriptorW` (or explicit ACL).

7. **[H7] WOW64 (32-bit Target) Stale `CurrentDirectory` in PEB64 + Wrong Return When `out_cmdline == NULL` — `hal/Windows/AppSystem/win32-app-bridge.c:1944-1993`**
   - 32-bit WOW64 processes update `PEB32->ProcessParameters->CurrentDirectory` at runtime, NOT `PEB64`. Also `ok = 1;` only runs inside `if (out_cmdline != NULL)` (`:1983`), returning `0` when called for `out_cwd` alone.
   - **Fix:** Query `ProcessWow64Information (26)`; if `peb32 != 0`, read `PEB32+0x10` → `UNICODE_STRING32` at `+0x24` for `out_cwd`. Set `ok = 1` when `out_cwd` succeeds.

### Windows Vala Drivers (8 HIGH)
8. **[H8] `Win32AppSystem.inspect_process()` Never Populates `snap.child_pids` — `hal/Windows/AppSystem/Win32AppSystem.vala:3471-3485`**
   - Populates `snap.child_cmdlines` but leaves `snap.child_pids` empty (`{}`). Both Zone 1 consumers (`ApplicationIdentity.vala:2072,2108` terminal-hosted matching and `HideManager.vala:596` `is_process_child_of()`) iterate `snap.child_pids` in lockstep with `snap.child_cmdlines[ci]` → dead data on Windows.
   - **Fix:** Populate `snap.child_pids` and `snap.child_cmdlines` in 1:1 lockstep (matching `LinuxProcessInspector.vala:368-371`).

9. **[H9] `peel_win_invocation()` Splits `cmd /c` and `powershell -File` Paths Containing Spaces — `hal/Windows/AppSystem/Win32AppSystem.vala:3066-3071, 3081-3108`**
   - Re-running `parse_command_argv (tokens[ci])` on `cmd.exe /c "C:\Program Files\My App\launch.bat"` or `powershell.exe -File "C:\Users\John Doe\launch.ps1"` splits the already-unquoted spaced path into `"C:\Program"` / `"C:\Users\John"`, breaking both `read_wrapper_script()` and Tier-2 icon extraction.
   - **Fix:** Track `is_command_flag` in PowerShell (`true` only for `-Command`/`-c`, NEVER re-split `-File`/`-f`); for `cmd /c` / `-Command`, check if `tokens[ci]` is already a direct script/`.exe` path before re-parsing.

10. **[H10] `quote_win_arg()` Corrupts Trailing-Backslash Paths + `inspect_script_recursive()` Triggers POSIX `\` Line-Continuation in Zone 1 — `hal/Windows/AppSystem/Win32AppSystem.vala:197-204, 3173-3174, 3253-3257, 3287-3290`**
    - `local_vars["~dp0"]` ends in `\`. Emitting `APPDIR=C:\Tools\MyApp\` into `out_lines` causes Zone 1 `ApplicationIdentity.inspect_script_content()` (`:749-756`) to treat the trailing `\` as a POSIX line continuation and **merge the next `exec "..."` line into `APPDIR=...`**, dropping the executable!
    - `quote_win_arg()` emits `"C:\Program Files\My App\"` without doubling trailing `\` before `"`, corrupting `CommandLineToArgvW` parsing.
    - **Fix:** Implement full `CommandLineToArgvW` backslash doubling in `quote_win_arg()` (matching `append_quoted_win_arg_w`), and never emit an unquoted trailing `\` in `VAR=VAL` lines (quote or normalize `\` → `/` in non-`exec` var hints).

11. **[H11] `peel_win_invocation()` Drops `-`/`--` Flags in PowerShell `Start-Process -ArgumentList` & Drops Batch `start "" /B ...` Targets — `hal/Windows/AppSystem/Win32AppSystem.vala:2977-2999, 3020-3045`**
    - `Start-Process -ArgumentList "--profile-directory=Work", "--incognito"` stops on the first `-`-prefixed arg and discards all app flags!
    - Batch `start "" /B "C:\...\app.exe"` only skips `/flags` *before* `"title"`, so `/B` becomes `out_target` and drops the invocation.
    - **Fix:** In `Start-Process -ArgumentList`, break only on known `Start-Process` parameter names; in Batch `start`, skip `/flags` both before AND after the optional `"title"`.

12. **[H12] `Win32TrayBus.refresh()` Surfaces Visible Packaged/MSIX Apps as Tray Icons — `hal/Windows/Bus/Win32TrayBus.vala:330-349`**
    - Visible MSIX/Store apps whose `win.DesktopFileName` is empty (Store Spotify, Teams, Notepad, Paint, WhatsApp) fall through to L337, call `get_process_aumid(pid)` on the main thread, match `apps_by_aumid`, and appear in the System Tray while visibly open!
    - **Fix:** Restore `if (visible_exes.contains (exe_base)) continue;` before both `apps_by_exe` and `apps_by_aumid`.

13. **[H13] `Win32TrayBus`: Removed Poll/Debounce Causes Ghost Icons After `_Quit`, Main-Thread Scan Storms, Worker-PID `_Quit` Misfires & Suspended-UWP Flooding — `hal/Windows/Bus/Win32TrayBus.vala:74-83, 174-200, 279-284, 325-336`**
    - Deleting the 3 s poll leaves `_Quit`ted or silently exited background apps stuck as ghost tray icons forever (since 0-window apps don't fire `Hal.Windows.state_changed`).
    - 0 ms `GLib.Idle.add` runs synchronous `scan_user_processes()` on the main thread on every window focus/title/move burst.
    - `active_pids` picks the first PID (often Electron `--type=renderer`/`gpu-process` worker).
    - Suspended Windows Store OS apps (Calculator, Photos, Settings, Store, Notepad) stay alive with 0 visible windows and flood the tray.
    - **Fix:** Restore 400 ms `Timeout.add` debounce + delayed post-`_Quit` refresh + low-frequency poll (ideally worker-thread scan); deprioritize `--type=`/`crashpad` PIDs for `active_pids`; exclude built-in Windows Store OS AUMIDs.

14. **[H14] `Win32NotificationBus`: Pitfall #8 60-FPS Syscalls in Render Loop + Missing `show_launcher_badges_changed()` + Dead `probe_dnd_inhibited_sync()` Check — `hal/Windows/Bus/Win32BusBroker.vala:167-213`**
    - `show_launcher_badges` (`:167`) calls `RegGetValueW` + `NtQueryWnfStateData` on every animation frame from `DockRenderer.initialize_frame()` (`lib/DockRenderer.vala:631`) — direct Pitfall #8 violation.
    - Never emits `show_launcher_badges_changed ()`, so `DockRenderer` never redraws badges on DND toggle.
    - `probe_dnd_inhibited_sync()` calls `get_instant_dnd_inhibited()` which overwrites `last_inhibited = os_dnd` first, making `if (cur != last_inhibited)` dead code — and emits GTK-bound `dnd_state_changed()` off-thread when called from `DoNotDisturbDockItem`'s worker thread!
    - **Fix:** Return cached `!last_inhibited` in `show_launcher_badges`; emit `show_launcher_badges_changed ()` alongside every `dnd_state_changed`; remove mutation from `get_instant_dnd_inhibited()`; keep `probe_dnd_inhibited_sync()` pure/thread-safe (marshal signals to main loop via `Idle.add` + `WeakRef`).

15. **[H15] `Win32AppSystem` `dir_monitors`: Unfiltered Events + 0 ms `Idle.add` + Self-Triggering + Stale Synthetic Cache on Delete — `hal/Windows/AppSystem/Win32AppSystem.vala:904-994, 2223-2229`**
    - Every Desktop write (`.crdownload`, `.wayplank-folder`, `.wayplank-app`) triggers `0 ms` `Idle.add` (not 250 ms debounce as documented in `HAL_WINDOWS_BACKEND.md:288`), clearing `lnk_cache` + emitting double `apps_changed()` + spawning delta workers in storms.
    - `delete_synthetic_launcher()` never prunes `cached_apps`/`apps_by_id`/`custom_icon_overrides`.
    - **Fix:** Ignore `is_folder_metadata_file()` and non-launcher filenames in `mon.changed`; use resettable `GLib.Timeout.add (250, ...)` debounce; prune caches in `delete_synthetic_launcher()`.

---

## 🟡 MEDIUM Findings (11 Findings)

1. **[M1] KWin Multi-Monitor Reserve Collision — `hal/Freedesktop/KWin/KWinBridge.vala:38-53, 64-97, 484-507`:** `wayplankReserves` entries lack monitor/output identity; `findWayplankDockOutput()` grabs only the first dock's output and applies *all* docks' reserves to Monitor A while Monitor B gets none. Include monitor coords/output name in `set_reserve` and match `client.output.geometry`.
2. **[M2] ConsoleKit2 `CloseSession` Permission Rejection on FreeBSD — `hal/Freedesktop/Dbus/FreedesktopSessionPower.vala:505-527`:** ConsoleKit2 rejects `CloseSession` from non-session-leader processes. Add native DE/WM logout commands (`xfce4-session-logout`, `swaymsg exit`, `hyprctl dispatch exit`, `riverctl exit`, `lxqt-leave`) before `CloseSession`.
3. **[M3] `_snwprintf` Missing NUL-Terminator at Exact 512 WCHARs + Missing Headers — `hal/Windows/AppSystem/win32-app-bridge.c:1265-1270` (+ `<stdio.h>`/`<wctype.h>`):** Guard `n > 0 && n < 512` and force `ua_key[511] = L'\0'`.
4. **[M4] `win32_app_quit_process` Posts `WM_CLOSE` to Hidden IME/OLE Helper Windows — `hal/Windows/AppSystem/win32-app-bridge.c:2081-2105`:** Causes `qctx->posted > 0` on headless tray apps so `TerminateProcess` fallback never triggers. Filter to `IsWindowVisible(hwnd) && GetWindow(hwnd, GW_OWNER) == NULL`.
5. **[M5] Removable Drive Eject Edge Cases — `hal/Windows/Telemetry/win32-sys-bridge.c:478-482, 496-501, 561-576`:** Check `req_sz >= sizeof(SP_DEVICE_INTERFACE_DETAIL_DATA_W)`, validate ASCII drive letter, fall back to `GENERIC_READ` for CD-ROM / write-protected SD cards, and verify removable capability before calling `CM_Request_Device_EjectW` on `parent_inst`.
6. **[M6] `g_urgent_hwnds[64]` Never Compacts Dead HWNDs When Full — `hal/Windows/Compositor/win32-bridge.c:160-172`:** Compact `!IsWindow()` entries (or evict index `0`) when full.
7. **[M7] `WaitNamedPipeW(pipe_name, 0)` Uses 50 ms Default Wait & False-Disconnects When Busy — `hal/Windows/Telemetry/win32-sys-bridge.c:3358-3368`:** Pass `NMPWAIT_NOWAIT` (`1`) and treat `ERROR_SEM_TIMEOUT` as connected (server busy).
8. **[M8] Missing `Win32AppBridge.is_fixed_local_drive()` Guards Before `FileUtils.test()` — `hal/Windows/AppSystem/Win32AppSystem.vala:1101, 1454, 1700, 1910, 2082, 3636, 4209, 4259`:** Risk of 20–45 s SMB freezes on UNC / offline mapped drives.
9. **[M9] `Win32Shell.active_appbars` Tracks Unconditionally — `hal/Windows/Compositor/Win32Shell.vala:393-414, 689-724`:** If `ABM_NEW` fails or `TaskbarCreated` clears `st->appbar_registered`, `get_effective_monitor_geometry()` over-expands `workarea` behind the Windows Taskbar. Query real `appbar_registered` state from `win32-bridge.c`, and also remove evicted keys from `tracked_appbar_windows`.
10. **[M10] Missing Destructors + Strong `window` Captures in `Win32Shell` & `Win32BootstrapRuntime` — `Win32Shell.vala:118,244,303,738`; `WindowsHalBootstrap.vala:352,435`:** Add `~Win32Shell () { cleanup (); }` and `~Win32BootstrapRuntime () { cleanup (); }`, and use `(w) =>` in signal handlers at L244, L303.
11. **[M11] `extract_vbs_js_run_command()` Breaks on Escaped Quotes (`""` in VBS, `\"` in JS) — `hal/Windows/AppSystem/Win32AppSystem.vala:3134-3152`:** Parse character-by-character handling `""` (VBS) and `\"`/`\\` (JS).

---

## 🟢 LOW & Governance Items (9 Findings)
1. **`FAT/2026-12-05 FAT 0.7.5.txt` ISA-88 Gate 1 State Violation (Governance):** Touching previously `[ok]` items (`~64` points across Win/Linux/BSD) moved them to `[ko->test]` instead of `[  ]`. Per Global SOP `§3.2` Phase A/Gate 1, touching `[ok]` forces `[ok] -> [  ]` (and `[  ]` stays `[  ]`); ONLY items that were previously `[ko]`, `[ko->ok]`, or `[ko->imp]` transition to `[ko->test]`. Please reconcile the state tokens with Maintainer authorization.
2. **`LinuxProcessInspector.vala:526-528`:** Add `short_cls.length >= 3` guard on line 527 (`exe_base == short_cls`) matching lines 529 & 537.
3. **`wlr-toplevel-bridge.c:240-241, 413-458`:** Reset `showing_desktop = FALSE` in `wlr_toplevel_bridge_cleanup()`.
4. **`BrightnessControl.vala:876, 926, 938`:** Use `DBusCallFlags.NO_AUTO_START` on `gsd-power`/`login1` calls; add `&& max_raw_brightness > 0` guard on line 938.
5. **`FreedesktopPlatformRuntime.vala:317`:** Guard `parameters.get ("(b)", ...)` with `parameters.is_of_type (new VariantType ("(b)"))`; in `XdgAppSystem.vala:2580` skip `"crash reports"`/`"pending pings"` in dynamic Firefox dir callback.
6. **`win32-app-bridge.c:1925` & `win32-sys-bridge.c:441,1806,1892`:** Replace non-atomic `static int *_loaded = 1` lazy `GetProcAddress` with `g_once_init_enter`/`leave`.
7. **`win32-sys-bridge.c:736,789`:** Store `HMODULE g_pdh_mod` so `win32_sys_cleanup_disk_io()` doesn't leak `pdh.dll` refcount on re-init.
8. **`win32-bridge.c:2144-2157`:** Invoke `g_terminate_cb` synchronously on `WM_ENDSESSION (wParam == TRUE)` (Windows may terminate before `g_idle_add` runs).
9. **`Win32Telemetry.vala:384,927` & `Win32BusBroker.vala:254,447` & `win32-sys-bridge.vapi:131`:** Prevent redundant double worker spawn in `Win32TrashProvider.get_item_count()`, honor `|delta|` magnitude in `Win32BrightnessProvider.adjust_percent()`, check `Json.NodeType` before `get_object_member`/`get_string_member`, add `cname = "Win32SysDndCallback"` in VAPI.
