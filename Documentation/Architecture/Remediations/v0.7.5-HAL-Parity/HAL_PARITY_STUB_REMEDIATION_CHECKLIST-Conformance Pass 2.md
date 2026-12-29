# 🔧 REMEDIATION SUBMISSION FOR CONFORMANCE PASS 2 (Pass-1 40-Finding Remediation Wave)

> **Milestone:** `V0.7.5` (`MOC-0.7.5-HAL-PARITY-001` — Pass-1 Remediation)  
> **Author & Maintainer:** Sergio Melas (`sergiomelas@gmail.com`)  
> **Date:** 2026-12-06  
> **Scope Submitted for Audit:** Working-tree remediation above `42e8710` addressing all 5 CRITICAL (`C1`–`C5`), 15 HIGH (`H1`–`H15`), 11 MEDIUM (`M1`–`M11`), and 9 LOW (`L1`–`L9`) findings from Pass 1.

## Engineering Remediation Summary Submitted to Pass 2
- **CRITICAL (`C1`–`C5`):**
  - `[C1]` Split `enqueue_reserve_space_command()` out of `KWinBridge.set_reserve_space_for()` (eliminating `Gee.HashMap` mutation-during-iteration `SIGABRT` in `replay_active_reserves()`) and removed duplicate replay in `KWinBackend.forward_bridge_reconnected()`.
  - `[C2]`–`[C5]` Hardened `win32-sys-bridge.c` Named Pipe IPC: blocking `GetOverlappedResult(..., TRUE)` after `CancelIoEx`, removed blocking `FlushFileBuffers()`, refcounted `Win32SysIpcServer` (`g_atomic_int`), tri-state `ipc_wait_overlapped()`, `g_idle_add_full` ref/unref lifecycle, and `FILE_FLAG_FIRST_PIPE_INSTANCE` + `PIPE_REJECT_REMOTE_CLIENTS` + owner-only SID DACL (`[H6]`).
- **HIGH (`H1`–`H15`):** Fixed `LinuxAudioTelemetry.vala` `amixer` `[` parsing (`[H1]`), aligned `union` + `i_len` check in `bsd-kernel-bridge.c` (`[H2]`), `G_LOCK(terminate_lock)` + teardown completion event in `win32-bridge.c` (`[H3]`), decoupled `g_shell_hook_hwnd` & `TaskbarCreated` guard (`[H4]`), refcounted `DndWatchCtx` (`[H5]`), WOW64 `PEB32` CWD in `win32-app-bridge.c` (`[H7]`), 1:1 `child_pids` pairing (`[H8]`), direct-path wrapper handling (`[H9]`), `CommandLineToArgvW` quoting (`[H10]`), `Start-Process -ArgumentList` & `start "" /B` (`[H11]`), `Win32TrayBus` `visible_exes` check (`[H12]`) + event-driven `win32_sys_watch_pid_exit` (`RegisterWaitForSingleObject`, `[H13]`), O(1) cached `show_launcher_badges` & thread-safe `probe_dnd_inhibited_sync` (`[H14]`), and `dir_monitors` filename filter + 250 ms coalesce + URI-owned `delete_synthetic_launcher` (`[H15]`).
- **MEDIUM & LOW (`M1`–`M11`, `L1`–`L9`):** Monitor-aware KWin reserve (`[M1]`), DE/WM logout ordering (`[M2]`), `_snwprintf` bounds (`[M3]`), visible top-level `quit_pid_window_proc` (`[M4]`), USB drive eject guard (`[M5]`), dead-HWND urgent compaction (`[M6]`), `NMPWAIT_NOWAIT` (`[M7]`), fixed-drive UNC guards (`[M8]`), `win32_bridge_is_appbar_registered()` (`[M9]`), signal cleanup (`[M10]`), VBS/JS quote parser (`[M11]`), ISA-88 FAT reset (`[L1]`), `short_cls.length >= 3` (`[L2]`), `showing_desktop` cleanup (`[L3]`), `DBusCallFlags.NO_AUTO_START` (`[L4]`), `VariantType("(b)")` guards (`[L5]`), `g_once_init_enter` lazy API loading (`[L6]`–`[L7]`), `WM_ENDSESSION` latch (`[L8]`), and JSON/brightness safety (`[L9]`).
- **Initial Gate Check:** Rebuilt Linux `.deb` (`BuildDeb.sh` 8/8 Firewall `GREEN`, `0` warnings) prior to Pass-2 cross-verification.

---

# 🔍 PASS-2 CONFORMANCE VERIFICATION REPORT (`42e8710..working-tree`)

## 📊 Scorecard vs Pass-1 (40 Findings)
- **FIXED (28/40):** `C1`, `C2`, `C4`, `C5`, `H1`, `H2`, `H3`, `H4`, `H5`, `H7`, `H8`, `H10`, `H11`, `H12`, `H14`, `M4`, `M6`, `M7`, `M9`, `M10`, `M11`, `L1` (FAT ISA-88 now 100% clean: `10 [ko->test] | 96 [  ]`, `MAXLEN=88`), `L2`, `L3`, `L7`, `L8`, `L9`, plus new `win32_sys_watch_pid_exit` & `win32_bridge_is_appbar_registered` verified clean.
- **PARTIAL (11/40):** `C3`, `H6`, `H9`, `H13`, `H15`, `M1`, `M2`, `M3`, `M5`, `M8`, `L4`, `L5`, `L6` (details below).
- **STILL BROKEN:** `0`.
- **Build deliverables status:** Only `build/linux/wayplank_0.7.5_amd64.deb` (`06:58`) was rebuilt; `build/windows/{wayplank.exe,WayPlank-0.7.5-Setup.exe}` (`22:28`), `build/linux/wayplank-0.7.5-1.x86_64.rpm` (`23:40`), and `build/bsd/wayplank-0.7.5.pkg` (`23:44`) are still stale pre-remediation builds.

---

## 🚨 CRITICAL — Must Fix Before Rebuilding (2 New Findings)

### [P2-C1] Hard MinGW Compile Error in `win32-sys-bridge.c` (`[H6]`)
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3175, 3444`
- **Proof:** Verified with `x86_64-w64-mingw32-gcc -fsyntax-only`: fails exit `1` with `error: implicit declaration of function '_snwprintf'` because `#include <stdio.h>` is missing in the `#ifdef _WIN32` block (L20-49). (Both `win32-app-bridge.c` and `win32-bridge.c` pass MinGW syntax check cleanly.)
- **Fix:** Add `#include <stdio.h>` under `#ifdef _WIN32` in `win32-sys-bridge.c`.

### [P2-C2] Concurrent `Gee.HashMap` Data Race / Crash in `Win32TrayBus` Worker Thread (`[H13]`)
- **Location:** `hal/Windows/Bus/Win32TrayBus.vala:458-464` → `hal/Windows/AppSystem/Win32AppSystem.vala:3565-3646`
- **Proof:** `wayplank-tray-scan` worker thread calls `app_sys.scan_user_processes()`, which calls `inspect_process(pid, false)`, mutating unsynchronized `Win32AppSystem.pid_snapshot_cache` (`unset`/`has_key`/`get`/`clear`/`set`) concurrently with GTK main-thread calls to `inspect_process()`, `evict_process_cache()`, and `cleanup()` → heap corruption / `SIGSEGV`.
- **Fix:** Guard `pid_snapshot_cache` with a `GLib.Mutex` in `Win32AppSystem` AND/OR enumerate directly via `Win32AppBridge.enum_processes()` inside the tray worker thread (which also avoids 200+ wasted PEB reads on excluded/visible processes).

---

## 🔴 HIGH — Regressions & Safety Bugs Introduced in Pass-2 (3 Findings)

### [P2-H1] Wrong `CM_DEVCAP` Bitmask in Drive Eject Guard (`[M5]`)
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:502-505`
- **Proof:** Line 505 tests `0x10U /* CM_DEVCAP_SURPRISEREMOVALOK */`. Per `/usr/share/mingw-w64/include/cfgmgr32.h:705,708`, **`0x10U` is `CM_DEVCAP_UNIQUEID`** (set on fixed internal SATA/NVMe disks!), whereas **`CM_DEVCAP_SURPRISEREMOVALOK` is `0x80U`**. Also `!has_caps` at L502 fails open.
- **Fix:** Change `0x10U` → `0x80U` (`CM_DEVCAP_SURPRISEREMOVALOK`) and fail closed when `!has_caps` (except `FILE_DEVICE_CD_ROM`).

### [P2-H2] `DisconnectNamedPipe` Immediately After `WriteFile` Drops IPC Replies (`[C3]`)
- **Location:** `hal/Windows/Telemetry/win32-sys-bridge.c:3392-3407`
- **Proof:** Removing `FlushFileBuffers` fixed the teardown UAF, but calling `DisconnectNamedPipe(srv->h_pipe)` immediately after `WriteFile` races the client's `CallNamedPipeW`: `WriteFile` finishes into the 16 KB kernel outbound buffer before the client reads it, and `DisconnectNamedPipe` discards unread buffered bytes → intermittent `ERROR_BROKEN_PIPE` / empty replies on `win32_sys_ipc_client_call`.
- **Fix:** After `WriteFile` succeeds (and `!write_stopped`), perform a bounded cancellable overlapped 1-byte drain `ReadFile` waiting on `{srv->h_stop_event, srv->h_io_event}` with a ~500 ms timeout (`CallNamedPipeW` closes immediately on read completion → instant `ERROR_BROKEN_PIPE`; aborts cleanly via `CancelIoEx` + `GetOverlappedResult(..., TRUE)` on stop or timeout).

### [P2-H3] `is_direct_path` / `is_direct_ps_path` Breaks Compound `cmd /c` and `powershell -Command` Wrappers (`[H9]`)
- **Location:** `hal/Windows/AppSystem/Win32AppSystem.vala:3162-3170, 3203-3212`
- **Proof:** `is_direct_path = is_script_path(cand_low) || cand_low.has_suffix(".exe") || cand_low.has_suffix(".com")` tests the **entire unsplit command string**. Compound commands ending in `.exe`/`.bat`/`.ps1` (e.g. `cmd /c "start /B C:\Tools\app.exe"`, `cmd /c "call C:\Tools\run.bat"`, `powershell -Command "Start-Process C:\Tools\app.exe"`, `powershell -Command "& C:\Tools\run.ps1"`) are misclassified as a single path and never peeled!
- **Fix:** Keep `!is_command_flag` (`-File`/`-f`) unsplit; for `cmd /c` and `powershell -Command`, treat `cand` as a direct path ONLY if `test_local_regular_file(cand)` succeeds (or `!cand.contains("\"") && !cand.contains("&")` and the first space-delimited word is NOT a command keyword like `start`, `start-process`, `saps`, `call`, `cmd`, `powershell`, `pwsh`, `wscript`, `cscript`).

---

## 🟡 MEDIUM — Remaining Partial Items (7 Findings)

1. **[M1 — KWin Runtime Monitor Switch Leaves Reserve on Old Monitor]** `hal/Freedesktop/Shell/LayerShellDockShell.vala:329-350, 447-484`
   - Moving a dock from Monitor A to Monitor B (same `ReserveSpace`/`thickness`/`position`) hits the idempotence early return in both `DockWindow` and `LayerShellDockShell` (`DockAnchorCache` doesn't store `excl_mon_geom`), leaving KWin JS reserve stuck on Monitor A.
   - **Fix (Zone 3 only):** Store `excl_mon_geom` in `DockAnchorCache`, include it in `update_exclusive_zone()`'s idempotence guard, AND in `sync_dock_monitor()` re-send `WindowControl.set_reserve_space_for_monitor(...)` whenever `monitor.get_geometry()` differs from `cache.excl_mon_geom` while `excl_enabled`.

2. **[M2 — Unconditional `xfce4-session-logout`/`lxqt-leave` & `labwc` Shadowing Sway/Hyprland/River]** `hal/Freedesktop/Dbus/FreedesktopSessionPower.vala:482, 505-535`
   - `xfce4-session-logout` (L506) and `lxqt-leave` (L530) have no active-DE check (if installed on FreeBSD Sway/Hyprland/River/LXQt, they hijack `logout()` before reaching `swaymsg`/`hyprctl`/`riverctl`/ConsoleKit2). Also L482 (`WindowControl.is_labwc() || find_program_in_path("labwc") != null`) fires on Sway/Hyprland/River if `labwc` is installed; L524 checks case-sensitive `== "river"`.
   - **Fix:** Gate `xfce4-session-logout` on `XDG_CURRENT_DESKTOP` containing `"xfce"`, `lxqt-leave` on `"lxqt"`, `riverctl` on case-insensitive token match, check `SWAYSOCK`/`HYPRLAND_INSTANCE_SIGNATURE` `!= ""` **before** `labwc --exit`.

3. **[H13 — `Win32TrayBus` Still Missing Low-Freq Poll + Strong `this` Captures]** `hal/Windows/Bus/Win32TrayBus.vala:132, 137, 467`
   - Without a low-frequency periodic poll (e.g. 5 s), headless apps that start after WayPlank with 0 windows never appear, and elevated background apps (`OpenProcess(SYNCHRONIZE)` denied) never disappear on exit.
   - Also L467 calls instance method `is_excluded_exe()` inside the worker thread (capturing strong `this`, defeating `weak_self`), and L132/L137 use closure lambdas on singleton signals (`g_signal_connect_data` strong pin) instead of bound methods.
   - **Fix:** Restore a lightweight 5 s periodic trigger (calling the worker-thread scan), make `is_excluded_exe` `static` taking a captured `win_dir_prefix`, and use bound methods on L132/L137.

4. **[M8 — 1 Remaining Unchecked `FileUtils.test()` on Mapped Network Drives]** `hal/Windows/AppSystem/Win32AppSystem.vala:4339-4340`
   - 7/8 sites fixed; outer `p` in `get_file_icon_token()` still checks `!is_network_path(p) && FileUtils.test(p, ...)` without `Win32AppBridge.is_fixed_local_drive(p) != 0` (stalls on offline mapped `Z:\` drives).

5. **[H15 — Stale `apps_by_id[display_name.down()]` After `delete_synthetic_launcher()`]** `hal/Windows/AppSystem/Win32AppSystem.vala:2284-2293`
   - `rebuild_app_list_from_disk_cache()` (L568-572) indexes synthetic apps under both `base_id` and `display_name.down()`, while `delete_synthetic_launcher()` only unsets `base_id` (and without checking URI ownership). Unset both only when `apps_by_id.get(k) == a.uri`.

6. **[M3 — 6 Remaining `_snwprintf(..., 512, ...)` Calls in `win32_app_exe_handles_ext`]** `hal/Windows/AppSystem/win32-app-bridge.c:1151, 1164, 1193, 1194, 1217, 1227`
   - Still pass full `512` without NUL-termination guard (and L1193-1194 ignore `-1` return). Change to `511` + `[511] = L'\0'`.

7. **[L6 — Remaining Off-Thread `winhttp.dll` Race in `win32_sys_http_get_raw`]** `hal/Windows/Telemetry/win32-sys-bridge.c:2511-2516`
   - `http_loaded = 1` is still set *before* `LoadLibraryW(L"winhttp.dll")` without `g_once_init_enter`/`leave`, while `http_get_file_sync` is called concurrently from Weather Atlas workers. Wrap in `g_once_init_enter`/`leave` (along with the remaining 8 lazy-load sites at `win32-sys-bridge.c:205,1252,1489,1566` and `win32-app-bridge.c:896,1521,1618,1741`).

---

## 🟢 LOW Nits (Quick 1-Liners)
1. **`BrightnessControl.vala:247, 515, 528, 553, 926`**: Switch remaining `DBusCallFlags.NONE` (especially `login1` at L926) to `DBusCallFlags.NO_AUTO_START`.
2. **`FreedesktopPlatformRuntime.vala:362-363`**: Add `if (!parameters.is_of_type (new VariantType ("(b)"))) return;` before `parameters.get ("(b)", out is_active)` on `ScreenSaver.ActiveChanged`.
3. **`win32-sys-bridge.c:3225-3257, 3312-3317`**: Tag IPC requests with monotonic `uint64_t req_gen` so a post-3s-timeout slow reply can't cross-talk to Client #2; add `Sleep (50)` on persistent `ConnectNamedPipe` failure to prevent 100% CPU spin.
4. **`win32-bridge.c:691-711`**: Clear `g_terminate_cb = NULL` (or latch one-shot) inside `invoke_terminate_sync()` so multi-HWND `WM_ENDSESSION` broadcasts fire `termination_requested(15)` strictly once.
5. **`Win32AppSystem.vala:3079, 3461-3468`**: In `Start-Process`, skip 2 tokens for `-erroraction`/`-warningaction`/`-redirectstandard*`; ensure `exec %s %s` lines don't end with an unquoted trailing `\`.

---

## 📦 Post-Fix Build Reminder
After applying these fixes, run all 4 sequential non-interactive builds (`BuildDeb.sh` → `BuildRpm.sh` → `BuildNsis.sh` verifying `0` warnings & Zero-DLL Gate GREEN → FreeBSD `BuildPkg.sh`), then run `git checkout -- po/` if only `POT-Creation-Date` changed before committing.
