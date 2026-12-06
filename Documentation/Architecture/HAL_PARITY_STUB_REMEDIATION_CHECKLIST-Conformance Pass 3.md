# 🔧 REMEDIATION SUBMISSION FOR CONFORMANCE PASS 3 (Pass-2 17-Finding Closure, Full ISA-88 FAT Reset & 4-OS Sequential Rebuilds)

> **Milestone:** `V0.7.5` (`MOC-0.7.5-HAL-PARITY-001` — Pass-2 Final Remediation & Warning-Kill)  
> **Author & Maintainer:** Sergio Melas (`sergiomelas@gmail.com`)  
> **Date:** 2026-12-06  
> **Scope Submitted for Audit:** Closure of all 17 Pass-2 findings (`2` CRITICAL, `3` HIGH, `7` MEDIUM, `5` LOW), full ISA-88 Gate 1 audit of `FAT/2026-12-05 FAT 0.7.5.txt`, and fresh sequential builds across all 4 OS targets + remote FreeBSD VM installation.

## Engineering Remediation Summary Submitted to Pass 3
- **Pass-2 CRITICAL (`P2-C1`, `P2-C2`):**
  - Added `#include <stdio.h>` under `#ifdef _WIN32` in `hal/Windows/Telemetry/win32-sys-bridge.c` (`0` warnings / `0` errors under `x86_64-w64-mingw32-gcc -Wall -Wextra`).
  - Eliminated concurrent `Gee.HashMap` data race by guarding `Win32AppSystem.pid_snapshot_cache` with `GLib.Mutex pid_cache_mutex` and enumerating directly via `Win32AppBridge.enum_processes()` inside `Win32TrayBus`'s worker thread (preserving **zero periodic polling** with event-driven `Hal.Windows`/`Hal.Apps`/`Hal.Runtime` + `RegisterWaitForSingleObject` PID exit watchers, `static is_excluded_exe`, and bound signal handlers).
- **Pass-2 HIGH (`P2-H1`, `P2-H2`, `P2-H3`):**
  - Fixed drive eject capability bitmask in `win32-sys-bridge.c` from `0x10U` (`CM_DEVCAP_UNIQUEID`) to **`0x80U` (`CM_DEVCAP_SURPRISEREMOVALOK`)** with fail-closed `!has_caps` check (except `FILE_DEVICE_CD_ROM`).
  - Added bounded `500 ms` cancellable overlapped 1-byte drain `ReadFile` (`WaitForMultipleObjects` + `CancelIoEx` + blocking `GetOverlappedResult`) before `DisconnectNamedPipe` so replies are never truncated, plus clean thread exit after `>= 5` consecutive `ConnectNamedPipe` errors (zero `Sleep()`).
  - Replaced raw suffix test with `is_direct_target_path()` in `Win32AppSystem.vala` so compound `cmd /c` and `powershell -Command` wrappers peel cleanly while preserving spaced `-File` paths.
- **Pass-2 MEDIUM & LOW (`12/12`):** Added `excl_mon_geom` + 4-way idempotence + live `sync_dock_monitor()` re-send in `LayerShellDockShell.vala` (`[M1]`), ordered `SWAYSOCK`/`HYPRLAND_INSTANCE_SIGNATURE` ahead of `labwc` and gated DE/WM logout (`[M2]`), bounded all remaining `_snwprintf` to `511` (`[M3]`), added `is_fixed_local_drive` on `get_file_icon_token()` (`[M8]`), pruned both `base_id` and `display_name.down()` in `delete_synthetic_launcher()` (`[H15]`), wrapped all remaining lazy `LoadLibraryW`/`GetProcAddress` sites in `g_once_init_enter`/`leave` (`[L6]`), and closed all 5 LOW nits (`BrightnessControl` `NO_AUTO_START` + `max_raw_brightness > 0`, `VariantType("(b)")` on all 3 signals, monotonic `req_gen`, atomic `invoke_terminate_sync()`, `Start-Process` 2-token skips + trailing `\` strip).
- **ISA-88 FAT 0.7.5 Audit & 4-OS Sequential Rebuilds:**
  - Audited all 1,000 tests across 7 sessions against `dcaef56` (`98` + `9` `6.10a/b` Gate 1 invalidations → `771/984 = 78.4%`, `12 [ko->test]`, `201 [  ]`, `0 [ko]`, `MAXLEN = 88`, `0` illegal transitions).
  - Executed all 4 sequential non-interactive builds (`BuildDeb.sh`, `BuildRpm.sh`, `BuildNsis.sh`, FreeBSD `BuildPkg.sh` + remote `pkg add -f` on VM): `0` warnings, `0` errors, 8/8 Firewall `GREEN`, `0` Pitfall #14 UAFs, Windows Zero-DLL Gate `GREEN` (`25` stock OS DLLs), `671/671` locales (`po/` reverted clean).

---

# WayPlank V0.7.5 — HAL Parity Zero-Stub Conformance Audit (Pass 3 Final)

> **Milestone:** `V0.7.5` (`MOC-0.7.5-HAL-PARITY-001` — Sub-Gates `P1`, `P2`, `P3`)
> **Maintainer:** Sergio Melas (`sergiomelas@gmail.com`)
> **Audit Date:** 2026-12-06
> **Scope:** Read-only final verification of code remediation, warning-kill pass, 4-OS build deliverables, ISA-88 FAT state legality, and full documentation / MOC consistency
> **Git Baseline:** `dcaef56` (`V0.7.5:Before Stub Removal`) → `47ce7e7` (`P1`) → `264f6fa` (`P2`) → `42e8710` (`P3`) → working tree (Pass-1 + Pass-2 + Warning-Kill remediation)

---

## 1. Executive Verdict

| Audit Domain | Status | Summary |
| :--- | :---: | :--- |
| **Code & Pass-2 Remediation** | **PASS (17/17 FIXED)** | `0` CRITICAL, `0` HIGH, `0` MEDIUM defects remaining; `0` compiler warnings (MinGW GCC + native GCC); `0` periodic polling / `0` `Sleep()`. |
| **4-OS Build Deliverables** | **PASS (7/7 FRESH)** | All 7 binaries/installers rebuilt after latest code edit (`07:20:10`); Windows Zero-DLL Gate GREEN (`25` stock OS DLLs); Pitfall #14 UAF `0`. |
| **Zone 1 / Zone 2 Purity & i18n** | **PASS** | `0` edits in `src/`, `lib/`, `vapi/core/`, `hal/Interfaces/`; all 8 `.po` catalogs `671/671` (`0` fuzzy, `0` untranslated, `0` working-tree noise). |
| **ISA-88 FAT Double-Check** | **PASS (1 ID Alignment Pending)** | `0` illegal transitions across `1,000/1,000` tests, `MAXLEN = 88`, exact 7-session arithmetic (`771/984 = 78.4%`). One checklist test-ID typo (`7.12` vs `7.6`) left Windows `S4 7.6` at `[ok]`. |
| **Full Doc & Cat E Pre-Push** | **ACTION REQUIRED BEFORE PUSH** | `0` private paths, `0` raw LaTeX, `0` Mermaid raw HTML; `2` blocking hygiene items (2 untracked audit scratch files + 2 stale `2026-12-04` FAT links) + 4-way FAT scoreboard & MOC Architecture Spec doc-sync. |

---

## 2. Pass-2 Findings Verification Scorecard (17/17 FIXED)

| ID | Area | Verdict | Verification Evidence |
| :--- | :--- | :---: | :--- |
| **P2-C1** | `hal/Windows/Telemetry/win32-sys-bridge.c` | `FIXED` | `#include <stdio.h>` added at `L47`; MinGW GCC `-Wall -Wextra` exits `0` with `0` warnings. |
| **P2-C2** | `Win32TrayBus.vala` & `Win32AppSystem.vala` | `FIXED` | Worker enumerates directly via `Win32AppBridge.enum_processes()` (`Win32TrayBus.vala:476`); `GLib.Mutex pid_cache_mutex` (`Win32AppSystem.vala:72`) guards all `pid_snapshot_cache` touches (`L3584-3672`, `L4484-4486`). |
| **P2-H1** | `hal/Windows/Telemetry/win32-sys-bridge.c` | `FIXED` | Uses `0x80U` (`CM_DEVCAP_SURPRISEREMOVALOK`) with fail-closed `has_caps` check except `FILE_DEVICE_CD_ROM` (`L503-506`). |
| **P2-H2** | `hal/Windows/Telemetry/win32-sys-bridge.c` | `FIXED` | Bounded `500 ms` cancellable overlapped drain `ReadFile` (`WaitForMultipleObjects` + `CancelIoEx` + blocking `GetOverlappedResult`) before `DisconnectNamedPipe` (`L3432-3460`). |
| **P2-H3** | `hal/Windows/AppSystem/Win32AppSystem.vala` | `FIXED` | `is_direct_target_path()` (`L3285-3307`) rejects compound wrapper invocations (`start`, `start-process`, `saps`, `call`, `cmd*`, `powershell*`, `pwsh*`, `wscript*`, `cscript*`) while preserving spaced `-File` paths (`L3172-3219`). |
| **M1** | `hal/Freedesktop/Shell/LayerShellDockShell.vala` | `FIXED` | `excl_mon_geom` added to `DockAnchorCache` (`L44`); 4-way idempotence (`L459-502`) + `sync_dock_monitor()` re-send (`L352-362`). |
| **M2** | `hal/Freedesktop/Dbus/FreedesktopSessionPower.vala` | `FIXED` | `SWAYSOCK` and `HYPRLAND_INSTANCE_SIGNATURE` evaluated before `labwc --exit` (`L482-511`); `river`, `xfce4-session-logout`, and `lxqt-leave` gated on case-insensitive `desktop_low` (`L498-525`). |
| **H13** | `hal/Windows/Bus/Win32TrayBus.vala` | `FIXED` | Zero periodic polling per Maintainer policy (event-driven + `RegisterWaitForSingleObject` PID exit watcher `L117` + one-shot burst debounce `L268`), `static is_excluded_exe` (`L329`), `WeakRef` + copied `win_pfx` (`L465-466`), bound signal handlers disconnected in `cleanup()` (`L124-176`). |
| **M8** | `hal/Windows/AppSystem/Win32AppSystem.vala` | `FIXED` | `Win32AppBridge.is_fixed_local_drive(p) != 0` guards outer `get_file_icon_token()` (`L4385-4386`) and `decode_native_drop_selection()` (`L4445-4447`). |
| **H15** | `hal/Windows/AppSystem/Win32AppSystem.vala` | `FIXED` | `delete_synthetic_launcher()` unsets both `a.base_id` and `a.display_name.down()` from `apps_by_id` with `== a.uri` ownership guard (`L2290-2297`). |
| **M3** | `hal/Windows/AppSystem/win32-app-bridge.c` | `FIXED` | All 6 `win32_app_exe_handles_ext` calls (`L1151-1240`) + `ua_key` (`L1281-1284`) bounded to `511` + explicit NUL + range check. |
| **L6** | `win32-sys-bridge.c` & `win32-app-bridge.c` | `FIXED` | All lazy `GetProcAddress` / `LoadLibrary` sites wrapped in `g_once_init_enter` / `g_once_init_leave` (`win32-sys-bridge.c` 11 sites + `G_LOCK` on `pdh.dll`; `win32-app-bridge.c` 5 sites). |
| **LOW-1** | `hal/Freedesktop/Dbus/BrightnessControl.vala` | `FIXED` | `GLib.DBusCallFlags.NO_AUTO_START` applied across `login1`, `org.kde.Solid.PowerManagement`, and `org.gnome.SettingsDaemon.Power` (`L247, L515, L528, L553, L857, L876, L926`) + `max_raw_brightness > 0` guard (`L938`). |
| **LOW-2** | `hal/Freedesktop/Xdg/FreedesktopPlatformRuntime.vala` | `FIXED` | `parameters.is_of_type(new VariantType("(b)"))` verified on all 3 D-Bus boolean signals (`L283, L318, L362`). |
| **LOW-3** | `hal/Windows/Telemetry/win32-sys-bridge.c` | `FIXED` | Monotonic `req_gen` / `pending_req_gen` / `pending_resp_gen` eliminates stale-reply cross-talk (`L3194-3196, L3248-3264, L3379-3401`); `consecutive_connect_errors >= 5` exits cleanly (`L3301-3334`); `0` `Sleep()` calls. |
| **LOW-4** | `hal/Windows/Compositor/win32-bridge.c` | `FIXED` | `invoke_terminate_sync()` atomically latches `g_terminate_cb = NULL` under `terminate_lock` (`L691-714`) preventing duplicate multi-HWND `WM_ENDSESSION` callbacks. |
| **LOW-5** | `hal/Windows/AppSystem/Win32AppSystem.vala` | `FIXED` | `Start-Process` skips 2 tokens for `-erroraction`, `-warningaction`, `-redirectstandardoutput/error/input` (`L3069-3091`); `sanitize_exec_line()` strips trailing `\` (`L3317-3320, L3496-3503`). |

### Non-Blocking Code Nits (Informational)
1. `hal/Windows/AppSystem/win32-app-bridge.c:1102`: One pre-existing `_snwprintf` passes `512` instead of `511` (already mitigated by explicit `subkey[511] = L'\0'` at `L1104` and `<= 0` check; no buffer overrun).
2. GPLv3 contributor headers: All new WayPlank files carry strictly `Copyright (C) 2026 Sergio Melas`, and inherited Plank files preserve both `2011-2012` upstream and `2026 Sergio Melas`. Two community PR files modified in `42e8710` (`hal/Freedesktop/Dbus/StatusNotifierHost.vala:1-3`, `hal/Freedesktop/Wlroots/ext-capture-bridge.c:1-3`) currently list only `Copyright (C) 2026 sfs`; optionally add `Copyright (C) 2026 Sergio Melas` beneath.

---

## 3. Compiler, Security & 4-OS Build Deliverables Verification

### 3.1 Static & Binary Gates
- **MinGW C Cross-Check (`x86_64-w64-mingw32-gcc -fsyntax-only -Wall -Wextra -Wno-unused-parameter -Wno-cast-function-type -D_WIN32_WINNT=0x0601 -DPACKAGE_VERSION="0.7.5"`):**
  - `hal/Windows/Telemetry/win32-sys-bridge.c`: **`0` warnings / `0` errors**
  - `hal/Windows/AppSystem/win32-app-bridge.c`: **`0` warnings / `0` errors**
  - `hal/Windows/Compositor/win32-bridge.c`: **`0` warnings / `0` errors**
- **Native GCC C Check (`gcc -fsyntax-only -Wall -Wextra -Wno-unused-parameter`):**
  - `hal/Freedesktop/Wlroots/wlr-toplevel-bridge.c`: **`0` warnings / `0` errors**
- **Zone 1 / Zone 2 Purity Firewall:** `0` modified files in `src/`, `lib/`, `vapi/core/`, `hal/Interfaces/`.
- **Zero-Polling / Zero-`Sleep` Audit:** `0` `Timeout.add_seconds`, `0` `g_timeout_add_seconds`, `0` `Sleep()`, `0` `POLL_INTERVAL` added across `hal/`.
- **Windows Zero-DLL Gate (`objdump -p build/windows/wayplank.exe`):** **`25` evergreen stock Windows OS DLLs only** (`ADVAPI32`, `COMCTL32`, `comdlg32`, `DNSAPI`, `dwmapi`, `DWrite`, `GDI32`, `HID`, `IMM32`, `IPHLPAPI`, `KERNEL32`, `MSIMG32`, `msvcrt`, `ole32`, `OLEAUT32`, `OPENGL32`, `RPCRT4`, `SETUPAPI`, `SHELL32`, `SHLWAPI`, `USER32`, `USP10`, `WINMM`, `WINSPOOL`, `WS2_32`).
- **Pitfall #14 Closure UAF Gate (`objdump -d`):** **`0` non-`_full` `gdk_threads_add_*` hits** in both `build/linux/wayplank` and `usr/bin/wayplank` extracted from `build/linux/wayplank_0.7.5_amd64.deb`.
- **Translations (`msgfmt --statistics`):** All 8 `.po` catalogs (`ca`, `de`, `es`, `fr`, `it`, `ru`, `uk`, `zh_CN`) verified at **`671` translated messages** (`0` fuzzy, `0` untranslated, `0` uncommitted noise).

### 3.2 Deliverable Freshness Matrix (Latest Source Edit: `2026-12-06 07:20:10`)

| Target | Deliverable Path | Build Timestamp | Status |
| :--- | :--- | :---: | :---: |
| **Linux Debian/Ubuntu** | `build/linux/wayplank_0.7.5_amd64.deb` | `2026-12-06 07:41:13` | **FRESH** |
| **Linux Monolith** | `build/linux/wayplank` | `2026-12-06 07:43:05` | **FRESH** |
| **Linux Fedora/RHEL** | `build/linux/wayplank-0.7.5-1.x86_64.rpm` | `2026-12-06 07:43:15` | **FRESH** |
| **Windows Monolith** | `build/windows/wayplank.exe` | `2026-12-06 07:44:11` | **FRESH** |
| **Windows Installer** | `build/windows/WayPlank-0.7.5-Setup.exe` | `2026-12-06 07:44:29` | **FRESH** |
| **FreeBSD Monolith** | `build/bsd/wayplank` | `2026-12-06 07:48:05` | **FRESH** |
| **FreeBSD Package** | `build/bsd/wayplank-0.7.5.pkg` | `2026-12-06 07:48:06` | **FRESH** |

---

## 4. ISA-88 FAT Double-Check (`FAT/2026-12-05 FAT 0.7.5.txt`)

### 4.1 Transition Legality & Formatting (`dcaef56:2026-12-04` → `2026-12-05`)
- **Test Count Integrity:** `1,000` numbered tests (`1.1`..`16.x`, including `6.10b` ×7) + `7` global `0. Crashes` gates (`[  ]` ×7), matching `FAT/Template/FAT Template.txt`.
- **Line Width Gate:** `MAXLEN = 88` columns, **`0` lines > 88**.
- **Phase A Gate-1 Transitions:**
  - `[ok] → [  ]`: `163`
  - `[ko->imp] → [ko->test]`: `2`
  - `[ko->ok] → [ko->test]`: `3`
  - **`ILLEGAL_TRANSITIONS = 0`** (no `[ko->*]` prefix stripped; zero unauthorized certifications).

### 4.2 Verified 7-Session Scoreboard (Exact Header ↔ Body Match)

| Session | Platform | Defined | Applicable | Passed | Rate | `[ok]` | `[ko->ok]` | `[ko->imp]` | `[ko->test]` | `[  ]` | `[NA]` | `[ko]` |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **S1** | FreeBSD GNOME (Mutter) | 145 | 144 | 121 | 84.0% | 120 | 0 | 1 | 1 | 22 | 1 | 0 |
| **S2** | FreeBSD KDE Plasma 6 (KWin) | 145 | 144 | 113 | 78.5% | 112 | 0 | 1 | 1 | 30 | 1 | 0 |
| **S3** | FreeBSD Labwc (wlroots) | 145 | 139 | 109 | 78.4% | 108 | 0 | 1 | 1 | 29 | 6 | 0 |
| **S4** | Windows (`Win 7 ↔ 11+`) | 146 | 143 | 89 | 62.2% | 88 | 1 | 0 | 6 | 48 | 3 | 0 |
| **S5** | Linux GNOME (Mutter) | 140 | 140 | 119 | 85.0% | 118 | 0 | 1 | 1 | 20 | 0 | 0 |
| **S6** | Linux KDE Plasma 6 (KWin) | 140 | 140 | 114 | 81.4% | 110 | 3 | 1 | 1 | 25 | 0 | 0 |
| **S7** | Linux Labwc (wlroots) | 139 | 134 | 106 | 79.1% | 105 | 0 | 1 | 1 | 27 | 5 | 0 |
| **TOTAL** | **7 Platforms** | **1,000** | **984** | **771** | **78.4%** | **761** | **4** | **6** | **12** | **201** | **16** | **0** |

### 4.3 FAT & Checklist Alignment Items to Resolve
1. **Checklist Test-ID Mismatch `7.12` vs `7.6` (`P1-03` / `P3-09` Primary Monitor):**
   - `Documentation/Architecture/HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt` (`L77, L145, L328, L444`) cites `7.12` (*"Shortcuts & Gestures Centering"*) instead of **`7.6`** (*"Multi-Monitor: Output monitor selector & On Primary Display work"*).
   - Effect in `FAT/2026-12-05 FAT 0.7.5.txt`: Windows `S4` **`7.6` (`L3101`) remained `[ok]`** instead of being invalidated to `[  ]`, while `7.12` (`L1367, L3138, L4870`) was reset unnecessarily.
   - **Action (upon Maintainer OK):** Reset Windows `S4 7.6` (`[ok]` → `[  ]`) and recalculate S4 (`88/143 = 61.5%`, `49 [  ]`) and global totals (`770/984 = 78.3%`, `760 [ok]`, `202 [  ]`); fix checklist references `7.12` → `7.6`.
2. **Checklist Test-ID Mismatch `2.5` vs `2.7` (`P2-01` `DemandsAttention`):**
   - `HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt` (`L100, L370`) cites `2.5` (*"Middle Click"*) instead of **`2.7`** (*"Attention / Urgent State"*). Windows `S4 2.7` (`L2744`) is already `[  ]`.
3. **Stale Header / Legend Text in `FAT/2026-12-05 FAT 0.7.5.txt`:**
   - `L5-6` still reads `100% Zone 1 Core`; `L32-33` still lists only the pre-HAL-PARITY pending subset (`0., 1.4, 1.9, 1.14, 7.17, 11.8, 13.8; 6.11 & 6.22 [ok]`), conflicting with `201 [  ]` and Windows `6.11 [ko->test]`.
4. **Minor Template Text:** Test `7.8` in `FAT/Template/FAT Template.txt` and `FAT/2026-12-05 FAT 0.7.5.txt` still states `7×2 Symmetric Grid` instead of `8×2`.

---

## 5. Full Documentation Audit & Cat E Pre-Push Queue

### 5.1 Cat E Automated Hygiene Scan — **CLEAN**
- Private host paths: **`0`**
- Raw LaTeX (`$...$`) in `.md` files: **`0`**
- Raw HTML tags (`<tag>`) inside Mermaid blocks: **`0`**

### 5.2 Blocking Pre-Commit / Pre-Push Items
1. **Remove 2 untracked scratch files in `Documentation/Architecture/`:**
   - `Documentation/Architecture/HAL_PARITY_STUB_REMEDIATION_CHECKLIST-Conformance Pass 1.txt`
   - `Documentation/Architecture/HAL_PARITY_STUB_REMEDIATION_CHECKLIST-Conformance Pass 2.txt`
2. **Fix 2 broken relative links to renamed `2026-12-04 FAT 0.7.5.txt` → `2026-12-05 FAT 0.7.5.txt`:**
   - `build/README.md:4`
   - `Next Steps.md:13`

### 5.3 4-Way FAT Scoreboard Sync (Stale `938/984 = 95.3%` → Updated `V0.7.5` Counts)
- `README.md` (`L5, L11, L19, L23`): Still shows `938/984 (95.3%)`, `3 [ko->ok]`, `6.11 [ok] 7/7`.
- `FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md` (`L5, L20-26, L161, L438`): Still shows `938/984 (95.3%)`, `3 [ko->ok]`, `7 [ko->test]`, `39 [  ]`, `0 [ko->imp]`.
- `Changelogs/CHANGELOG_v0.7.5.md` (`L4-14`): Still shows `938/984 (95.3%)` and `"zero compositor/windowing/DnD/Tray HAL edits"`; requires `MOC-0.7.5-HAL-PARITY-001` (36/36 Zero-Stub) summary section.
- `CONTRIBUTING.md` (`L33, L65, L300`): Still shows `938/984 (95.3%, 7 [ko->test], 39 [  ])`.
- `build/README.md` (`L4`): Still shows `938/984 (95.3%, 7 [ko->test])`.

### 5.4 Pre-Push MOC Doc-Sync Proposal (Requires Maintainer MOC Authorization)

| Document | Severity | Drift Summary (Exact Lines) |
| :--- | :---: | :--- |
| `Documentation/Architecture/README.md` | `DRIFT` | Header `L5, L7` still at `Rev 2.14` (`945/984`, `659/659`, `"0 edits to Zone 2/3"`) vs Rev History `L64` (`Rev 2.20`, `MOC-0.7.5-HAL-PARITY-001`); `L107/156/182` state `16`/`17` docklets (actual `18`); `L229` states `5 .md specs` (actual `8` + checklist). |
| `Documentation/Architecture/WEATHER_ATLAS_ENGINE.md` | `DRIFT` | `L51-53` still lists `Rev 2.0` / `Pending Maintainer validation` (header is `Rev 2.4` As-Built); `L67-68` contains duplicate `2.0` and `2.1` rows appended after `2.4`. |
| `Documentation/Architecture/HAL_COMPOSITORS.md` | `DRIFT` | Header `L6, L13` at `Rev 2.4` (`2026-12-03`), Rev History ends at `2.2` (missing `MOC-0.7.5-HAL-PARITY-001`); `L65, L67` state `7` contracts (actual `8` with `ITrayBus`); `L94` states `16-Docklet`. |
| `Documentation/Architecture/HAL_BUSES.md` | `DRIFT` | Header `L6, L13, L53` at `Rev 2.6` (`2026-12-03`), missing `MOC-0.7.5-HAL-PARITY-001` (Named Pipe DACL + `req_gen`, HKCU DND, `NetworkMonitor`, event-driven `Win32TrayBus` w/ zero periodic polling, `StatusNotifierHost`, ConsoleKit2, `BrightnessControl` FreeBSD/GNOME/`NO_AUTO_START`, `http_get_file_sync`). |
| `Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md` | `DRIFT` | Header `L5` still at `Rev 2.6` (`2026-12-03`) while Rev History `L48` already records `Rev 2.7` (`2026-12-05`). |
| `Documentation/Architecture/HAL_WINDOWS_BACKEND.md` | `DRIFT` | Header `L8, L10, L15-16` still at `Rev 2.7` (`22 MB`/`7.2 MB`, `107 SVGs`, `604/604`) vs Rev History `L31` (`Rev 2.8`, actual `24 MB`/`8.0 MB`, `108 SVGs`, `671/671`); `L30` still references obsolete `3 s` poll on `Win32TrayBus`; `L38` states `16 docklets`; `L47` states `26` effects (actual `35`). |
| `Documentation/Architecture/HAL_LINUX_BACKEND.md` | `DRIFT` | Header `L6, L39, L156, L162` at `Rev 1.3` (`2026-12-03`, Rev History `1.1`, missing `P3-07`/`P3-08`, LOC `2,042` → `2,113`, `~13 MB`/`107 SVGs`/`604/604` → `16 MB`/`108 SVGs`/`671/671`). |
| `Documentation/Architecture/HAL_BSD_BACKEND.md` | `DRIFT` | Header `L8, L50` at `Rev 1.4` (`2026-12-03`, Rev History `1.1`, missing `P3-05`/`P3-06`); `L76/84/91/109` state `14+1` seams (actual `16`); `L64, L183` state `16 Docklets` (actual `18`). |
| `hal/README.md` | `MINOR` | `L13` states `17 docklets` (actual `18` built-in + Tray). |
| `po/README.md` | `MINOR` | `671/671` strings accurate; `L12` binary sizes slightly stale (`13/11/22 MB` → `16/15/24 MB`). |
| `builders/README.md` | `MINOR` | `L28` states `16-library` Windows sysroot (actual `20` per `deps/README.md`). |
| `deps/README.md` | `CLEAN` | Accurate 4-tier `20`-library static sysroot inventory. |
| `Documentation/USER_GUIDE.md` | `CLEAN` | Accurate `V0.7.5`, `8×2` grid (`18` built-in), `48` GSettings keys, `35` visual effects, `0` LaTeX, `0` broken links. |

---

## 6. Sign-Off Gate

- **Code & 4-OS Deliverables:** Ready for commit and live multi-platform Gate 2 FAT execution (no further code changes or rebuilds required).
- **Documentation & Repository Hygiene:** Complete Section `5.2` (blocking), Section `4.3` (FAT/checklist alignment), and Sections `5.3`–`5.4` (4-way FAT sync + MOC Architecture Spec sync upon Maintainer approval) before pushing to remote.
