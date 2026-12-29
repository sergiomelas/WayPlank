# 🪟 WAYPLANK WINDOWS COMPOSITOR & BUS BACKEND ARCHITECTURE (`HAL_WINDOWS_BACKEND`)

> **Architectural Specification & Linux Cross-Compilation Blueprint for Native Windows (`Win 7 ⟷ 11+ & Future Windows`) Behind the Agnostic Boundary Translator (`hal/Interfaces/`)**  
> **Pedigree:** Plank (X11) ➔ WayPlank (Wayland: KWin / Mutter / Labwc) ➔ WayPlank on Windows (`Win 7 ⟷ 11+` Unified Multi-Compositor Engine)  
> **Mandate:** Compiled 100% on Linux — Zero Compilers or Runtimes Needed on Windows  
> **Target Asset:** Single Monolithic Standalone Executable (`build/windows/wayplank.exe`) with **ZERO External DLLs**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-WIN-005` • **Revision `2.10`** (`2026-12-31` • **`MOC-0.8.0-RC1-SYNC-001` — `V0.8.0` RC1 CONCLUDED & FROZEN `100.0%` (`143/143` Windows, `984/984` 7-Platform):** Added `Win32Shell` pre-realize `wp-win32-pending-excl` deferred `SHAppBarMessage` strut replay (`FAT 3.10`), `Win32Backend` `get_process_aumid(pid)` UWP/MSIX focus fallback (`FAT 2.3`), `Win32AppSystem` Squirrel `Update.exe --processStart` shortcut unwrapping (`FAT 15.6`), `win32-app-bridge.c` `trim_and_center_icon_rgba()` eliminating `SHIL_JUMBO` top-left postage stamps and over-padded UWP tile icons (`FAT 6.21`/`15.6`), `win32-sys-bridge.c` + `WindowsHalBootstrap` + `BuildNsis.sh` `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` self-healing & startup/toggle/installer Autostart GC/deduplication + `ExecWait` / dual `WM_SETTINGCHANGE` NSIS `PATH` registration (`FAT 15.4`/`15.6`), `Win32Telemetry` clean empty-detail ejector failure fallback (`FAT 6.9`), `http_get_file_sync` `read_err` guard, `108` Embedded SVGs, `684/684` 10-Language Strings, Zero-DLL Gate `GREEN` at 25 Stock OS DLLs & `builders/windows/{BuildWin,BuildNsis}.sh` ➔ `build/windows/`)  
> **Companion Master Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [Repository `README.md`](../../README.md) • [CONTRIBUTING.md](../../CONTRIBUTING.md) • [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) • [HAL_BUSES.md](HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [USER_GUIDE.md](../USER_GUIDE.md)  
> **Status:** **CONCLUDED & FROZEN — `V0.8.0` RC1 `100.0%` 7-PLATFORM FAT QUALIFIED (`984/984`, Windows `143/143` = `100.0%`, `0 [ko]`, `0 [  ]`, `0 [ko->test]`, `0 [ko->imp]`)** (`build/windows/wayplank.exe` `24 MB` + `build/windows/WayPlank-0.8.0-Setup.exe` `8.2 MB`)

---

> [!NOTE]
> # 🪟 `V0.8.0` RELEASE CANDIDATE 1 — `CONCLUDED & FROZEN` `100.0%` (`143/143` WINDOWS, `984/984` 7-PLATFORM)
> **Builds on the `100.0%` 7-platform frozen `V0.7.5` baseline (`984/984`, `25/25` Windows HAL Parity, `0` compiler warnings, `0` periodic polling timers, `0` `Sleep()` calls).** `build/windows/wayplank.exe` (`24 MB`, **25 evergreen Windows OS DLLs only**) and `build/windows/WayPlank-0.8.0-Setup.exe` (`8.2 MB` LZMA) cross-compile 100% on Linux via `builders/windows/{BuildWin,BuildNsis}.sh`.

---

## 📌 Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes (`MOC-0.7.2-HAL-001`) |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial Windows compositor/bus backend & Zero-DLL `./BuildWin.sh` blueprint (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Synchronized all contracts and Mermaid schemes with the **Agnostic Boundary Translator Layer (`hal/Interfaces/`)** and `WindowsHalBootstrap.vala`; renamed `IPortalThemeBus` → **`IDesktopThemeBus`**; documented full Win32 `ITrashProvider` (`SHQueryRecycleBinW` + `FO_DELETE\|FOF_ALLOWUNDO` replacing non-existent static Win32 GVFS `trash:///`) and `IEjectorProvider` (`GetLogicalDrives` + `CM_Request_Device_EjectW` replacing `VolumeMonitor`); documented `Recent\*.lnk` Jump-List parsing, `aumid://` URI validation, `DesktopUtilityKind` → `ms-settings:*`, `CommandLineToArgvW` backslash preservation, and `vapi/core/compat.vapi` + `#ifndef _WIN32` C/VAPI purifications. |
| **`2.1`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Milestone W1 Closure:** Implemented `./BuildWin.sh` 4-Tier 20-archive static MinGW-w64 sysroot (`deps/win32/sysroot`, documented in `deps/README.md`), built-in static `lunasvg 2.4.1` SVG loader (`hal/Windows/win32-svg-loader.cpp` compiled into `libgdk_pixbuf-2.0.a` via `-DINCLUDE_svg` with external `loaders.cache` probe disabled), verified Zero-DLL PE32+ `objdump -p` gate (`24` evergreen Windows OS DLLs only, `23 MB` stripped `build/wayplank.exe`), added Linux-hosted 64-bit NSIS packager `./BuildNsis.sh` (`build/WayPlank-0.7.3-Setup.exe`, `8.8 MB` LZMA, `MULTIUSER_USE_PROGRAMFILES64` + `SetRegView 64`), and verified first live Windows 10 x64 boot. |
| **`2.2`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Milestones W2–W6 Closure & 100.0% Qualification (`525/525`):** Implemented and live-certified on real Windows 11 hardware: `Win32Backend` + off-thread 60 FPS `Win32ThumbnailProvider` (`PrintWindow` + `GdiFlush`, UWP `CoreWindow` unwrapping, `AUMID` + `++`→`plusplus` normalization, generic `Chrome_WidgetWin_*` filtering), `Win32Shell` (`WS_EX_TOOLWINDOW\|WS_EX_TOPMOST`, one-shot HWND styling, `WM_NCHITTEST` click-through, `SHAppBarMessage` Panel Mode struts, in-RAM SVG menu checkmarks/radios/arrows, embedded 7-res `wayplank.ico`), `Win32AppSystem` (`OleInitialize`, `IShellLinkW` + `PKEY_AppUserModel_ID`, direct `winico:` PNG-in-ICO decoder, 4-tier icon cascade, `GFileMonitor` on Chrome/Edge `Local State`, `.url`/`Recent\*.lnk`), `Win32Telemetry` + `Win32BusBroker` (Recycle Bin, Ejector, Battery, CPU/RAM, CoreAudio, dynamic `dxva2.dll` DDC/CI, Network, Power/Session, `AppsUseLightTheme`, `WinHTTP` Weather, Registry Autostart, `BitBlt` Screenshot, `Win32AppMenuBus`), GTK3 GSchemas compiled into embedded `gschemas.compiled`, and NSIS auto-close upgrade (`taskkill /F /IM wayplank.exe`). Zero-DLL gate remains `GREEN` at 24 evergreen OS DLLs. |
| **`2.3`** | `2026-11-22` | Sergio Melas | **`v0.7.3.2` Public Beta 4 Hotfix Closure (`529/529` `100.0%` Qualified):** Added Linux-style 5-root flat directory watching + persistent versioned `.lnk` index cache (`%LOCALAPPDATA%\WayPlank\lnk-index-cache.ini`, non-blocking `SLGP_RAWPATH` + in-memory `SHGetPathFromIDListW`, `GetDriveTypeW` fixed-drive guard, low-priority background delta sync, immediate eviction of deleted local `.lnk` records, and `O(1)` `apps_by_id` lookup); early `Win32Backend.start()` + `O(N)` `win32_app_enum_processes()`; official COM **`IApplicationDocumentLists`** (`ADLT_RECENT`/`ADLT_FREQUENT`) per-app Taskbar Jump List enumerator (`win32_app_enum_jump_list_recent()` with strict default-handler fallback `match_level >= 2`, `FAT 12.2`); async WMI+DXVA2 brightness (`hw-caps-cache.ini`), Trash & Ejector startup probes; `ITaskbarList::DeleteTab` + pre-`show_all()` `WS_EX_TOOLWINDOW` + `Win32ShellState.taskbar_hidden` guard eliminating per-show COM instantiation; `g_last_foreign_fg_hwnd` 1st-click minimize; `on_app_deactivated()` `Gtk.Menu` auto-dismiss; WinRT `GSMTC` media bridge (`win32-media-bridge.c`) with balanced per-thread COM/RoUninit; direct `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas` byte-exact extraction; and cached read-only Explorer icon stores (`imageres.dll`, `ddores.dll`, `shell32.dll`). Zero-DLL gate `GREEN` at 25 evergreen OS DLLs. |
| **`2.5`** | `2026-11-25` | Sergio Melas | **`v0.7.4` Final Public Beta 5 Pre-Freeze Closure (`942/942` `100.0%` 7-Platform Qualified — Issue `#38`):** Hardened `hal/Windows/Telemetry/{win32-sys-bridge.c,Win32Telemetry.vala}` with `G_LOCK` hardware serialization and a 4-tier brightness cascade: (1) WMI `ROOT\WMI` (`CoSetProxyBlanket`, `Active == TRUE` preference + first-instance fallback, non-latching on transient COM errors), (2) kernel `\\.\LCD` (`IOCTL_VIDEO_QUERY/SET_DISPLAY_BRIGHTNESS` with `IOCTL_VIDEO_QUERY_SUPPORTED_BRIGHTNESS` discrete level snapping), (3) dynamic `dxva2.dll` High-Level `Get/SetMonitorBrightness`, and (4) Low-Level `VCP 0x10` Luminance fallback with `max_v > 0` clamp; added `ProbeVersion=2` cache invalidation in `%LOCALAPPDATA%\WayPlank\hw-caps-cache.ini` and single-worker coalesced async scroll writing + `1.5 s` cache window (`FAT 6.10a`/`6.10b`). Zero-DLL gate remains `GREEN` at 25 evergreen OS DLLs. |
| **`2.7`** | `2026-12-03` | Sergio Melas | **`MOC-0.7.4-TRAY-002` (`V0.7.4.2+` Lightweight Windows System Tray Bridge `Win32TrayBus`):** Added `hal/Windows/Bus/Win32TrayBus.vala` implementing Zone 2 `ITrayBus` (`caps.supports_system_tray = true` in `WindowsHalBootstrap.vala`). Because Windows keeps `explorer.exe`'s `Shell_NotifyIcon` notification area private (no open SNI/DBusMenu equivalent), `Win32TrayBus` provides a clean, zero-hack background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows.get_windows()` (upgraded in `Rev 2.8` to **100% event-driven with zero periodic polling** via `RegisterWaitForSingleObject` kernel PID exit watchers + `400 ms` burst coalesce, `0%` CPU when `ShowTray` is `false`), surfacing installed third-party user apps running with `0` visible windows with left-click and right-click `_Open`/`_Quit` activation. Zero-DLL gate remains `GREEN` at 25 evergreen OS DLLs. |
| **`2.8`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-HAL-PARITY-001` (Full-HAL Zero-Stub Convergence & Windows Zone 3D Parity):** Formalized non-destructive `WM_DROPFILES` peek (`win32_bridge_take_last_drop_uris`) + UIPI `ChangeWindowMessageFilterEx`, companion own-PID `EVENT_OBJECT_SHOW` `ITaskbarList::DeleteTab` sweep, target-less AUMID-only `.lnk` support, and `sanitize_filename_stem` (`3485314`); added `.bat`/`.cmd`/`.ps1`/`.vbs`/`.wsf`/`.js` nested wrapper unwrapping (`read_wrapper_script()`, depth ≤ 4, UTF-16/UTF-8) + 3-tier icon priority (`1) .lnk → 2) inner .exe → 3) fallback`), live `FileMonitor` directory watching (`set_extra_watched_directories`), `primary_monitor_changed`, `SetConsoleCtrlHandler` + `WM_ENDSESSION`, `invalidate_process_cache`, `.wayplank-folder` metadata + Zone 1 folder localization, persistent `custom-icons.ini`, multi-family browser watch (`Chrome`/`Edge`/`Brave`/`Chromium`/`Opera`/`Firefox`) + `AssocQueryStringW` + 4 seeds + `priority_ids`, `GetFullPathNameW`/`RtlGetVersion`/overlay clamping/AppBar self-strut compensation, `RegisterShellHookWindow` (`HSHELL_FLASH` `DemandsAttention`), `GLib.NetworkMonitor`, real `HKCU` Notifications DND write + sync, `GetFirmwareType`/`GetUserNameExW`, hotplug brightness + 5% snapping, `DRIVE_FIXED` USB (`BusTypeUsb`) + `CM_Request_Device_EjectW`, Trash `DateDeleted` + Screenshot toast/Win7-8 fallback, `Win32TrayBus` `_Quit`/UWP/restore, and `pdh.dll` teardown close (tracked in [`HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt`](Remediations/v0.7.5-HAL-Parity/HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt)). |
| **`2.9`** | `2026-12-06` | Sergio Melas | **`V0.7.5` Windows `100.0%` Gate 2 Closure (`143/143` & `25/25` Windows HAL Parity — `CONCLUDED & FROZEN`):** Added native COM `IDropTarget` (`RegisterDragDrop`/`CoLockObjectExternal`/`RevokeDragDrop`) delivering live pre-drop gap + Pinned Accordion auto-unfold while keeping `GDK_DRAG_PROTO_LOCAL` internal drag (`FAT 1.4/1.14/13.8`), OS-dispatched Windows 7–11+ bidirectional DND via `IQuietHoursSettings` COM live toggle + `WNF_SHEL_QUIETHOURS_ACTIVE_PROFILE_CHANGED` push/unsub (`FAT 6.18`), kernel `<Drive>:\$Recycle.Bin\<SID>` `FileMonitor` + `SHCNE_UPDATEIMAGE` live Trash sync (`FAT 6.3`), host-only virtual adapter (`VMnet` no-gateway) filter (`FAT 6.13`), and de-elevated NSIS Finish launch (`explorer.exe`). Zero-DLL Gate remains `GREEN` at 25 evergreen Windows OS DLLs. |
| **`2.10`** | `2026-12-31` | Sergio Melas | **`MOC-0.8.0-RC1-SYNC-001` (`V0.8.0` RC1 Windows `100.0%` Closure — `143/143` Windows, `984/984` 7-Platform `CONCLUDED & FROZEN`):** Added `Win32Shell` pre-realize `wp-win32-pending-excl` deferred `SHAppBarMessage` strut replay inside `commit_dock_geometry()` (`FAT 3.10`), `Win32Backend` `get_process_aumid(pid)` UWP/MSIX focus fallback (`FAT 2.3`), `Win32AppSystem` Squirrel `Update.exe --processStart` shortcut unwrapping (`FAT 15.6`), `win32-app-bridge.c` `trim_and_center_icon_rgba()` eliminating `SHIL_JUMBO` top-left postage stamps and over-padded UWP tile icons (`FAT 6.21`/`15.6`), `win32-sys-bridge.c` + `WindowsHalBootstrap` + `BuildNsis.sh` `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` self-healing & startup/toggle/installer Autostart GC/deduplication + `ExecWait` / dual `WM_SETTINGCHANGE` `PATH` registration (`FAT 15.4`/`15.6`), `Win32Telemetry` clean empty-detail ejector failure fallback (`FAT 6.9`), `http_get_file_sync` `read_err` guard, and `684/684` 10-language localization. Zero-DLL Gate remains `GREEN` at **25 evergreen Windows OS DLLs** (`wayplank.exe` `24 MB` + `WayPlank-0.8.0-Setup.exe` `8.2 MB`). |

---

## 🎯 Executive Summary & Architectural Objective

WayPlank is engineered around a strict **3-Zone Dichotomic Architecture** specified across [Architecture/README.md](README.md), [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md), [HAL_BUSES.md](HAL_BUSES.md), and [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md):
* **Zone 1 — 100% OS-Agnostic Core (`src/` + `lib/` + `vapi/core/`):** Cairo rendering engine, icon layout, item models, 18 built-in docklets UI, animations, drag-and-drop, theme manager, folder menus, and 6-Layer Identity math are **100% blind** to Linux, BSD, Wayland, D-Bus, XDG, POSIX, GVFS, and Windows.
* **Zone 2 — Agnostic Boundary Translator Layer (`hal/Interfaces/` — Frozen in `v0.7.2`):** Pure Vala domain interfaces, DTO structs, and enums compiled identically into both `wayplank` and `wayplank.exe`.
* **Zone 3 — Native Windows Southbound Drivers (`hal/Windows/` — Plugged in `v0.7.3`):** `WindowsHalBootstrap` + `hal/Windows/{Compositor,Bus,AppSystem,Telemetry}/` translating Win32, DWM, AppBar, Named Pipes, COM `IShellLinkW`, UWP `AUMID`, CoreAudio, `DXVA2`, and `WinHTTP` into Zone 2 contracts.

### The Objective — Unified `WayPlank` on Windows (`Windows 7 ⟷ 11+ & Future Windows`):
1. **Compile Exclusively on Linux (`./builders/windows/BuildWin.sh`):** Everything is cross-compiled directly on Linux using `x86_64-w64-mingw32-gcc`, producing `build/windows/wayplank.exe` with zero compilers or MSYS2 runtimes needed on Windows.
2. **Official Unified Repository Asset:** `build/windows/wayplank.exe` is generated alongside Linux (`build/linux/wayplank`, `.deb`, `.rpm`) and FreeBSD (`build/bsd/wayplank`, `.pkg`) from the **exact same Zone 1 + Zone 2 Vala files**.
3. **Zero External DLL Dependencies (`Win 7 ⟷ 11+` Universal Binary):** Runs immediately on any stock **Windows 7, 8, 8.1, 10, 11, or 12+** machine upon double-click.
4. **Pure Baseline Win32 HAL + Dynamic `GetProcAddress`:** Uses `user32.dll`, `gdi32.dll`, `kernel32.dll`, `shell32.dll` + dynamic `GetProcAddress` for `dwmapi.dll`/HiDPI enhancements. *(Note: only Windows XP `NT 5.1` fails at OS load time without recompiling libraries because modern 64-bit `libglib-2.0` imports `NT 6.1+` `AcquireSRWLockExclusive` / `GetTickCount64` from `KERNEL32.dll`.)*
5. **100% Internal Cairo Rendering & Animations:** All 35 visual effects (`Launch Effect`, `Focused App`, `Add Effect`, `Remove Effect`), parabolic zoom, badges, tooltips, folder drawers, and preview cards render internally via **Cairo** onto a 32-bit ARGB layered surface (`WS_EX_LAYERED`).

---

## 🏗️ 1. Linux Cross-Compilation Pipeline & Zero-DLL Strategy

### 1.1 The Cross-Compilation Pipeline (`./builders/windows/BuildWin.sh`)

```mermaid
flowchart TD
    subgraph HOST ["Linux Host Build Environment (Ubuntu / Debian)"]
        direction TB
        VALA["Vala Compiler (valac -C): src/ + lib/ + vapi/core/ + hal/Interfaces/ + hal/Windows/"] -->|"Transpiles to Portable ANSI C"| C_SRC["C Sources (*.c)"];
        RES["glib-compile-resources + glib-compile-schemas"] -->|"Compiles Vectors, Themes, Schemas, 9 .mo Locales (10 Languages)"| RES_OBJ["plank-resources.o"];

        C_SRC --> CROSS["Linux Cross-Compiler (x86_64-w64-mingw32-gcc -D_WIN32)"];
        RES_OBJ --> CROSS;
        BRIDGE["win32-bridge.c + win32-compat.c"] --> CROSS;

        STATIC_LIBS["16 Static MinGW Archives (*.a) — libgtk-3.a, libcairo.a, libglib-2.0.a"] --> LINK["Static Group Linker (-static -mwindows)"];
        CROSS --> LINK;

        LINK --> STRIP["x86_64-w64-mingw32-strip --strip-all"];
        STRIP --> OUT["build/windows/wayplank.exe (Monolithic Zero-DLL PE32+)"];
    end

    subgraph TARGET ["Windows 7 ⟷ 11+ Clean Host (Zero Developer Tools Installed)"]
        OUT ==>|"Direct Download / Copy"| EXE["wayplank.exe (Double-Click & Run)"];
    end
```

### 1.2 Binary Architecture of `wayplank.exe`

```mermaid
flowchart TD
    subgraph PE ["WAYPLANK MONOLITHIC STANDALONE EXECUTABLE (wayplank.exe)"]
        direction TB
        subgraph CORE ["Zone 1 Core + Zone 2 Translators + Zone 3D hal/Windows/"]
            V["Vala Core, hal/Interfaces & hal/Windows (Transpiled to Native C)"];
            R["Embedded GResource (Vectors, Themes, UI, gschemas.compiled, 9 .mo Locales / 10 Languages)"];
        end
        subgraph USERLAND ["Static Userland Libraries (.a Archives — Zero GVFS/D-Bus Needed)"]
            direction LR
            GTK["libgtk-3.a (Win32 GDK Backend)"];
            CAIRO["libcairo.a + libpixman-1.a (Win32 GDI / ARGB32)"];
            PANGO["libpango-1.0.a + libharfbuzz.a (Font Shaping)"];
            PIXBUF["libgdk_pixbuf-2.0.a (Built-in Static SVG/PNG/ICO Loaders)"];
            GLIB["libglib-2.0.a + libgio-2.0.a (GRegistrySettingsBackend)"];
        end
        subgraph RUNTIME ["Static C/C++ Runtime Glue"]
            CRT["-static -static-libgcc -static-libstdc++"];
        end
        CORE --> USERLAND;
        USERLAND --> RUNTIME;
    end

    subgraph OS_SYS ["Stock Windows 7 ⟷ 11+ OS Subsystems (Evergreen System DLLs)"]
        direction LR
        K["KERNEL32.DLL + ADVAPI32.DLL + CFGMGR32.DLL"];
        U["USER32.DLL + WINHTTP.DLL + POWRPROF.DLL"];
        G["GDI32.DLL + MSIMG32.DLL + DXVA2.DLL"];
        S["SHELL32.DLL + SHLWAPI.DLL + OLE32.DLL"];
        D["DWMAPI.DLL + UXTHEME.DLL + IPHLPAPI.DLL"];
    end

    PE ==>|"Dynamic System Link — Built-in Windows OS APIs Only"| OS_SYS;
```

---

## 🏛️ 2. Hooking Up `hal/Windows/` to the Frozen `v0.7.2` Agnostic Boundary Translators

In `v0.7.3`, `WindowsHalBootstrap.vala` binds the four Windows driver sub-packages (`hal/Windows/{Compositor,Bus,AppSystem,Telemetry}/`) directly into the **frozen `v0.7.2` `hal/Interfaces/` translators** with zero modifications to `src/` or `lib/`:

```mermaid
flowchart TD
    subgraph ZONE1 ["🎨 ZONE 1: Frozen 100% Agnostic Core (src/ + lib/ + vapi/core/)"]
        direction LR
        UI_WIN["DockWindow • WindowCardsWindow • FolderMenuWindow • HoverWindow • PoofWindow • HideManager • PositionManager"];
        ID_CORE["ApplicationIdentity • ApplicationDiscovery • WindowManager • RecentFilesService"];
        DOCKLETS["18 Pure Cairo/GTK Docklets • WeatherMapWindow • WorldClockWindow • SystemTheme • ApplicationDockItemProvider • AbstractMain"];
    end

    subgraph ZONE2 ["🔀 ZONE 2: Frozen v0.7.2 Agnostic Boundary Translators (hal/Interfaces/)"]
        direction LR
        C_COMP["PlatformCapabilities • IDockShell • IWindowBackend • IThumbnailProvider"];
        C_APP["IAppSystem (AppDescriptor • ProcessSnapshot • RecentDocInfo)"];
        C_BUS["IBusBackend • ISystemTelemetry (ITrash • IEjector • 7 HW) • IPlatformRuntime"];
    end

    subgraph ZONE3D ["🪟 ZONE 3D: Native Windows Drivers (hal/Windows/ — Plugged in v0.7.3)"]
        direction TB
        W_BOOT["WindowsHalBootstrap.vala — Binds Hal.* Slots at Startup"];
        W_COMP["Compositor/: Win32Shell (SHAppBarMessage / WS_EX_LAYERED / HTTRANSPARENT) + Win32Backend + Win32ThumbnailProvider"];
        W_APP["AppSystem/: Win32AppSystem (.lnk IShellLinkW, aumid://, SHIL_JUMBO, Recent .lnk) + Win32ProcessInspector"];
        W_BUS["Bus/ & Telemetry/: Win32BusBroker + Win32Telemetry (CoreAudio, DXVA2, PowrProf, SHQueryRecycleBinW, CM_Request_Device_EjectW, WinHTTP)"];
        W_BOOT --> W_COMP;
        W_BOOT --> W_APP;
        W_BOOT --> W_BUS;
    end

    UI_WIN ==> C_COMP;
    ID_CORE ==> C_COMP;
    ID_CORE ==> C_APP;
    ID_CORE ==> C_BUS;
    DOCKLETS ==> C_BUS;
    C_COMP ==>|"BuildWin.sh"| W_COMP;
    C_APP ==>|"BuildWin.sh"| W_APP;
    C_BUS ==>|"BuildWin.sh"| W_BUS;
```

### 2.0 Translator Hook-Up & Windows OS / Static-GIO Limitation Guards

| Zone 1 Consumer (`src/` + `lib/`) | Zone 2 Translator (`hal/Interfaces/`) | Windows Driver (`hal/Windows/`) | Win32 / Static-GIO Limitation & Translator Guard |
| :--- | :--- | :--- | :--- |
| **`DockWindow`, `HideManager`, `PositionManager`, `PoofWindow`** | `IDockShell` & `PlatformCapabilities` | `Compositor/Win32Shell.vala` | Maps `update_exclusive_zone` to `SHAppBarMessage(ABM_SETPOS)` (3-way idempotent + self-strut workarea feedback compensation in `get_effective_monitor_geometry`), `apply_input_region` (`#34`) to `SetWindowRgn` + `WM_NCHITTEST -> HTTRANSPARENT` on `WS_EX_LAYERED \| WS_EX_TOOLWINDOW`, `place_transient_overlay` to `SetWindowPos` (with monitor-edge clamping + `canvas_cx`/`canvas_cy` compensation), non-destructive `WM_DROPFILES` peek (`win32_bridge_take_last_drop_uris`) + UIPI `ChangeWindowMessageFilterEx(WM_DROPFILES \| WM_COPYGLOBALDATA, MSGFLT_ALLOW)`, and `WM_DISPLAYCHANGE`/`SPI_SETWORKAREA` + `Gdk.Display` monitor hooks → `primary_monitor_changed()`. |
| **`WindowManager`** | `IWindowBackend` (`WindowInfo` — zero `DBusConnection`) | `Compositor/Win32Backend.vala` + `win32-bridge.c` | Formats 64-bit `HWND` as opaque string `Id = "hwnd:0x%016llx"`. Marshals out-of-context `SetWinEventHook` via `g_idle_add`, filters cloaked UWP background windows (`DWMWA_CLOAKED != 0`), and tracks `DemandsAttention` via `RegisterShellHookWindow` (`HSHELL_FLASH`). |
| **`WindowCardsWindow`** | `IThumbnailProvider` | `Compositor/Win32ThumbnailProvider.vala` | GDI `PrintWindow(PW_RENDERFULLCONTENT)` leaves `alpha = 0` on GDI controls; enforces `buffer[i + 3] = 255` before returning `Gdk.Pixbuf`, backed by fresh cache short-circuit, FIFO overflow queue (`> 4` windows), and `GLib.WeakRef` async lifetime guards. |
| **`ApplicationIdentity`, `ApplicationDiscovery`, `DockItem`, `RecentFilesService`** | `IAppSystem` + `Hal.Runtime.parse_command_argv` | `AppSystem/Win32AppSystem.vala` + `Win32PlatformRuntime.vala` | **1) UWP Host:** Unwraps `ApplicationFrameHost.exe` child `CoreWindow` `PID` and `PKEY_AppUserModel_ID` (`aumid://` & target-less AUMID-only `.lnk` supported).<br>**2) Elevated Admin Processes:** `PROCESS_QUERY_LIMITED_INFORMATION` (`QueryFullProcessImageNameW`) always succeeds when `PROCESS_VM_READ` is denied (`full_cmdline = ""`); per-PID cache evicted via `invalidate_process_cache(pid)`.<br>**3) Backslash Safety:** `parse_command_argv` uses `CommandLineToArgvW` grammar so Windows `\` path separators are never stripped!<br>**4) Recent Jump-Lists & Wrappers:** `get_recent_documents()` parses COM `IApplicationDocumentLists` + `%APPDATA%\Microsoft\Windows\Recent\*.lnk`; `read_wrapper_script()` unwraps `.bat`/`.cmd`/`.ps1`/`.vbs`/`.wsf`/`.js` scripts (depth ≤ 4). |
| **`SystemTheme`, `ApplicationDockItemProvider`, `MprisDockItem`, `DoNotDisturbDockItem`** | `IDesktopThemeBus`, `ILauncherBadgeBus`, `IMediaController`, `INotificationBus` | `Bus/Win32BusBroker.vala` | Translates `AppsUseLightTheme` + `WM_SETTINGCHANGE` → `IDesktopThemeBus`, `ITaskbarList3` → `LauncherBadgeState`, `VK_MEDIA_*`/GSMTC → `MediaPlayerSnapshot`, `HKCU` Notifications registry write + Focus Assist bidirectional sync + toast icons → `INotificationBus`. |
| **`TrayManager` & `TrayDockItem`** | `ITrayBus` (`TrayItemInfo`, `TrayMenuNode`) | `Bus/Win32TrayBus.vala` | **Windows `Shell_NotifyIcon` is private to `explorer.exe` (no open SNI/DBusMenu bus).** `Win32TrayBus` provides an honest, zero-hack background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows` (`400 ms` debounce + `3 s` poll, `0%` CPU when `ShowTray` is OFF), displaying installed third-party Win32 and UWP/MSIX background apps with `0` visible windows (excluding `C:\Windows\*`, `wayplank.exe`, browsers, and OS wrappers) with left-click / `_Open` (restoring hidden/iconic HWNDs first), right-click `_Quit` (`WM_CLOSE`), `item_updated` notifications, and zero extra DLLs. |
| **`TrashDockItem` & `EjectorDockItem`** | `ITrashProvider` & `IEjectorProvider` | `Telemetry/Win32Telemetry.vala` | **Static GIO on Windows has NO `trash:///` VFS and NO `UDisks2` `VolumeMonitor`!** `ITrashProvider` translates Recycle Bin count/items (`PKEY_Recycle_DateDeleted`, 500-item cap)/restore/empty/trash via `SHQueryRecycleBinW`, `SHEmptyRecycleBinW`, and `SHFileOperationW(FO_DELETE \| FOF_ALLOWUNDO)`. `IEjectorProvider` enumerates removable drives (`DRIVE_REMOVABLE` + `DRIVE_FIXED` with `BusTypeUsb`) via `GetLogicalDrives` + `IOCTL_STORAGE_QUERY_PROPERTY` and ejects via `CM_Request_Device_EjectW` with `"LABEL (E:)"` notifications. |
| **8 Docklets, `Weather*`, `ThemeManager`, `PreferencesWindow`** | `IPlatformRuntime` (`DesktopUtilityKind`) | `Telemetry/Win32PlatformRuntime.vala` | Maps `DesktopUtilityKind` to `ms-settings:*`, `taskmgr.exe`, and `outlookcal:`; implements `http_get_sync` & `http_get_file_sync` via `WinHTTP.dll`, `open_uri` via `ShellExecuteW`, autostart via `HKCU\...\Run`, isolated KeyFile validation via `CreateProcessW(..., "--validate-latch")` (`CREATE_NO_WINDOW`), lifecycle teardown via `SetConsoleCtrlHandler` + `WM_ENDSESSION`, `canonicalize_path` (`GetFullPathNameW`+`GetLongPathNameW`), `expand_path_variables` (`~`/`${VAR}`/`%ENV%`), `os_release_summary` (`RtlGetVersion`), and `invalidate_process_cache(pid)`. |

### 2.1 Real-Time Window Event Tracking (Zero Polling)
`win32-bridge.c` installs an out-of-context Win32 Event Hook via `SetWinEventHook`:

```c
HWINEVENTHOOK hook = SetWinEventHook(
    EVENT_SYSTEM_FOREGROUND,      // Range start
    EVENT_OBJECT_NAMECHANGE,      // Range end
    NULL,
    WinEventProcCallback,
    0, 0,
    WINEVENT_OUTOFCONTEXT | WINEVENT_SKIPOWNPROCESS
);
```

* `EVENT_SYSTEM_FOREGROUND`: Updates active window focus.
* `EVENT_OBJECT_CREATE` / `EVENT_OBJECT_DESTROY`: Adds or removes running dock items.
* `EVENT_SYSTEM_MINIMIZESTART` / `EVENT_SYSTEM_MINIMIZEEND`: Tracks monotonic `MinimizedSequence`.
* `EVENT_OBJECT_NAMECHANGE`: Updates window titles and tooltips immediately.
* `EVENT_OBJECT_LOCATIONCHANGE`: Coalesced with a ≥ 50 ms debounce to evaluate Intellihide/Dodge overlaps.
* **Attention / Urgent Flash (`RegisterShellHookWindow` + `HSHELL_FLASH`):** Registers a shell hook via `user32.dll` (`HSHELL_FLASH = 0x8006`) to track flashing background HWNDs in `WindowInfo.DemandsAttention` (cleared on focus/destroy).
* **Own-Process Taskbar Suppression (`MOC-0.7.5-HAL-PARITY-001`):** Because GTK+ 3.24.43 `gdk_win32_window_set_skip_taskbar_hint()` is an unimplemented stub, `win32-bridge.c` installs a companion own-PID `SetWinEventHook(EVENT_OBJECT_SHOW, EVENT_OBJECT_SHOW, NULL, own_win_event_proc, GetCurrentProcessId(), 0, WINEVENT_OUTOFCONTEXT)` + `TaskbarCreated` `EnumWindows` sweep that strips `WS_EX_APPWINDOW` (preserving titlebars, min/max, and Alt+Tab) and invokes `ITaskbarList::DeleteTab` (`g_idle_add` + `150 ms` retry) so all spawned WayPlank dialogs/atlases stay hidden from the Windows Taskbar.

### 2.2 Window Control Actions (`IWindowBackend`)
* **Activate / Focus:** Uses `AttachThreadInput` + `SetForegroundWindow(hwnd)` + `BringWindowToTop(hwnd)`.
* **Toggle Minimize / Restore:** `ShowWindowAsync(hwnd, IsIconic(hwnd) ? SW_RESTORE : SW_MINIMIZE)`.
* **Close Window:** `PostMessage(hwnd, WM_CLOSE, 0, 0)`.

---

## 🪟 3. Desktop Dock Shell & Window Integration on Windows (`IDockShell`)

```mermaid
flowchart TD
    DOCK["Zone 1 DockWindow (Gtk.Window)"] --> TRANS["Zone 2 IDockShell Translator (update_exclusive_zone • apply_input_region)"];
    TRANS --> HAL_SHELL;

    subgraph HAL_SHELL ["🏛️ Zone 3D Win32Shell (hal/Windows/Compositor/Win32Shell.vala)"]
        MODE{"ReserveSpace Mode"};
    end

    subgraph APPBAR_PIPELINE ["Approach A: Windows AppBar Engine (Panel Mode)"]
        AB1["SHAppBarMessage(ABM_NEW, &abd)"] --> AB2["SHAppBarMessage(ABM_QUERYPOS & ABM_SETPOS)"];
        AB2 --> AB3["Exclusive Desktop Edge Reservation (3-Way Idempotent)"];
        AB2 --> AB4["ABN_FULLSCREENAPP (Auto-Hide for Fullscreen Games)"];
    end

    subgraph LAYERED_PIPELINE ["Approach B: Per-Pixel Alpha Layered Window (Floating / Dodge)"]
        LW1["WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_TOPMOST"] --> LW2["Hidden from Taskbar & Alt+Tab"];
        LW1 --> LW3["SetWindowRgn + WM_NCHITTEST"];
        LW3 --> LW4["HTTRANSPARENT Click-Through Outside Cairo.Region (#34)"];
    end

    MODE -->|"ReserveSpace == true"| APPBAR_PIPELINE;
    MODE -->|"Floating / Dodge / Autohide"| LAYERED_PIPELINE;
```

- **Display Topology, Overlay Clamping & AppBar Self-Strut Guard (`MOC-0.7.5-HAL-PARITY-001`):**
  - `Win32Shell` hooks `WM_DISPLAYCHANGE`/`SPI_SETWORKAREA` (via `win32_bridge_set_display_callback`) plus `Gdk.Display.monitor_added`/`removed` and emits `IDockShell.primary_monitor_changed()` whenever `get_primary_monitor_rect` shifts.
  - `place_transient_overlay()` clamps poof/arrival overlays inside the active monitor bounds with `canvas_cx`/`canvas_cy` edge compensation (matching `SurfaceCoordinateService`).
  - `get_effective_monitor_geometry()` re-expands WayPlank's own active AppBar edge (clamped to physical monitor geometry) to eliminate self-strut workarea feedback loops.

---

## 🖼️ 4. Universal Live Window Previews on Windows (`IThumbnailProvider`)

```mermaid
flowchart LR
    WC["Zone 1 WindowCardsWindow"] --> TRANS["Zone 2 IThumbnailProvider (request_thumbnail_async)"];
    TRANS --> HAL_THUMB;

    subgraph HAL_THUMB ["🏛️ Zone 3D Win32ThumbnailProvider (hal/Windows/Compositor/)"]
        CHOOSE{"Capture Mode"};
    end

    subgraph DWM_STREAM ["Pipeline 1: DWM Hardware Composition (Optional Overlay)"]
        D1["DwmRegisterThumbnail(hDock, hwndTarget, &hThumb)"] --> D2["DwmUpdateThumbnailProperties()"];
    end

    subgraph CAIRO_STREAM ["Pipeline 2: PrintWindow DIB Capture (Primary Cairo Card Styling)"]
        C1["PrintWindow(hwndTarget, hdcMem, PW_RENDERFULLCONTENT) — Fallback: BitBlt on Win 7"] --> C2["32-bit DIB (alpha = 255) -> GdkPixbuf"];
    end

    CHOOSE -->|"Direct Hardware Overlay"| DWM_STREAM;
    CHOOSE -->|"Stylized Cairo Preview Cards"| CAIRO_STREAM;
```

---

## 🔍 5. Windows Shortcut, UWP `aumid://` & Recent-File Discovery (`IAppSystem`)

```mermaid
flowchart TD
    DISC["Zone 1 ApplicationDiscovery & RecentFilesService"] --> TRANS["Zone 2 IAppSystem Translator (AppDescriptor • ProcessSnapshot • RecentDocInfo)"];
    TRANS --> HAL_APP;

    subgraph HAL_APP ["🏛️ Zone 3D Win32AppSystem (hal/Windows/AppSystem/Win32AppSystem.vala)"]
        SCAN["Scan Start Menu, Desktop & Recent .lnk (ProgramData & AppData)"];
        SCAN --> PARSE[".lnk Shell Link Parsing (COM IShellLinkW) + .url Shortcuts"];
        PARSE --> T1["Resolve Target Path, Args & WorkingDir (CommandLineToArgvW \\-safe)"];
        PARSE --> T2["Resolve AUMID via IPropertyStore (PKEY_AppUserModel_ID -> aumid://)"];
        T1 --> JUMBO["Extract 256x256 Jumbo Icon (SHGetImageList SHIL_JUMBO -> GdkPixbuf)"];
        T2 --> JUMBO;
    end

    JUMBO --> MATCH["Zone 1 ApplicationIdentity Solver S(I, W) in [0..124]"];
```

- **Southbound `Win32AppSystem` Parity with [`APPLICATION_IDENTITY_ENGINE.md`](APPLICATION_IDENTITY_ENGINE.md) `Revision 2.7` (`MOC-0.7.5-HAL-PARITY-001`):**
  1. **`is_launcher_uri(uri)` & Target-Less AUMID `.lnk` (`§1.2`):** Returns `true` strictly for executable shortcuts (`.lnk` whose target is executable or carries a valid `PKEY_AppUserModel_ID` with empty target, `.exe`, `.bat`, `.cmd`, `.ps1`, `.vbs`, `.wsf`, `.js`, `.wayplank-app`, and `aumid://`), and **`false`** for `[InternetShortcut]` `.url` files (`extract_link_shortcut_url(uri)` extracts `URL=` and `load_launcher` reads `IconFile=`/`IconIndex=`).
  2. **Nested Wrapper Unwrapping (`read_wrapper_script()`), Script Launch & 3-Tier Icon Priority (`§2.2 Step 2.5`):**
     - `Win32AppSystem.read_wrapper_script()` resolves direct or `PATH`/`PATHEXT` script paths (`.bat`, `.cmd`, `.ps1`, `.vbs`, `.wsf`, `.js`; ≤ 16 KB, UTF-16LE/BE BOM or UTF-8/ANSI, binary NUL guard), follows nested calls (`call`, `start`, `cmd /c`, `powershell -File`, `Start-Process`, `& "..."`, depth ≤ 4 with cycle guard), and normalizes syntax for Zone 1 `ApplicationIdentity.inspect_script_content()`.
     - On `.lnk` shortcuts targeting scripts or OS wrappers (`cmd.exe`, `powershell.exe`, `pwsh.exe`, `wscript.exe`, `cscript.exe`, `wt.exe`, `rundll32.exe`, `mshta.exe`, `conhost.exe`, `java(w).exe`, `python(w).exe`, `py.exe`, `node.exe`), `use_lnk_stem = true` locks identity (`base_id`/`display_name`) to the `.lnk` name while keeping the full script/command path as `exec_command`.
     - **3-Tier Icon Priority (Linux Parity):** (1) Explicit `.lnk` custom icon (`rec.icon_exists && icon_path`), (2) first real local `.exe` invoked inside the script (or nested script up to depth 4), (3) target `.exe` / `aumidico:` / `.lnk` / shell fallback.
     - `launch_app(launcher_uri, uris)` invokes `powershell.exe -NoProfile -ExecutionPolicy Bypass -File` for `.ps1` and appends `CommandLineToArgvW`-quoted `uris` on `.lnk`/`.bat`/`.cmd`.
  3. **Non-Destructive `WM_DROPFILES` Peek & URI/Stem/Relocate Hygiene (`§1.2`, `3485314`):** `wayplank_wnd_proc` peeks `WM_DROPFILES` via `DragQueryFileW` (`win32_bridge_take_last_drop_uris`) before GTK+ 3.24.43 `gdk_dropfiles_filter` calls `resolve_link()`, paired with UIPI `ChangeWindowMessageFilterEx`; `decode_native_drop_selection()` checks `take_last_drop_uris` first then falls back to `selection_data.get_uris()`/`get_text()`. `launcher_uris_match()` normalizes local paths via `paths_equal()`; `launcher_id_stem()` sanitizes NTFS-illegal chars (`\ / : * ? " < > |`) and guards DOS reserved device names (`CON`, `PRN`, `AUX`, `NUL`, `COM1..9`, `LPT1..9`, `"item"` fallback); `relocate_launcher_for_dock_pin()` deduplicates launchers already in `synthetic-launchers` or Start Menu.
  4. **Folder Metadata, Persistent Custom Icons & Multi-Browser Parity:** `ensure_launcher_folder()` persists `display_name`/`icon_token` into hidden `.wayplank-folder` INI (ignored by `is_folder_metadata_file()`), `get_folder_display_name()` returns `""` when no override exists (enabling Zone 1 category localization), and `get_file_icon_token()` reads custom folder icons first. `apply_custom_launcher_icon()` / `reset_custom_launcher_icon()` persist `%LOCALAPPDATA%\WayPlank\custom-icons.ini` (+ `.wayplank-app` `Icon`/`OriginalIcon`) and refresh `lnk_cache`, `uwp_apps_by_aumid`, and `cached_apps`. Browser profiles cover `Chrome`/`Edge`/`Brave`/`Chromium`/`Opera`/`Firefox` with 3-level `User Data`/`Default`/`Profile *`/`Sessions` directory watches; `get_default_app_for_role()` queries `AssocQueryStringW` (`shlwapi.dll`) before hardcoded fallbacks; `discover_default_seed_apps()` seeds all 4 roles; `populate_category_folder()` honors `priority_ids`; terminal stems set `is_terminal_emulator = true`; `discover_installed_apps(false)` filters `is_self_launcher` & `is_hidden`.
  5. **Native Explorer Icon Stores (`IAppSystem.list_native_icon_tokens()` — MOC `v0.7.3.2`):** Resolves `GetSystemDirectoryW()` dynamically and enumerates canonical Windows `7 ⟷ 11+` Explorer icon libraries (`imageres.dll`, `ddores.dll`, `shell32.dll`) via `LoadLibraryExW(LOAD_LIBRARY_AS_DATAFILE | LOAD_LIBRARY_AS_IMAGE_RESOURCE)` + `EnumResourceNamesW(RT_GROUP_ICON)` into `<SystemDir>\<dll>,-<id>` tokens, extracting icons from cached read-only `HMODULE` handles via `CreateIconFromResourceEx` with transparent-bitmap rejection.
  6. **Linux-Style Instant Startup, Live Directory Watches & Persistent `.lnk` Index Cache (`v0.7.3.2` + `MOC-0.7.5-HAL-PARITY-001`):** `discover_launcher_dirs()` exposes the 5 flat root directories while full recursive Start Menu subtrees (depth ≤ 4) load in `< 15 ms` from `%LOCALAPPDATA%\WayPlank\lnk-index-cache.ini` (`CacheVersion=1`), reconciled on a low-priority worker via `GetFileAttributesExW` `(mtime, size)` stamps + non-blocking `IShellLinkW::GetPath(SLGP_RAWPATH)` / `SHGetPathFromIDListW` and `DRIVE_FIXED` guards; `set_extra_watched_directories()` attaches live `GLib.File.monitor_directory` watchers across Start Menu roots, Desktop, `synthetic-launchers`, and caller folder URIs (250 ms debounce → `schedule_bg_delta_sync` + `apps_changed()`, cancelled in `cleanup()`).

---

## 🧩 6. Monolithic 18-Docklet Portability Matrix (Via `ISystemTelemetry` & `IBusBackend`)

| Docklet (`lib/Items/` — Zero OS Code) | Zone 2 Translator (`hal/Interfaces/`) | `v0.7.2` Linux Driver (`hal/Freedesktop/` & `hal/Linux/`) | `v0.7.3` Windows `7 ⟷ 11+` Driver (`hal/Windows/`) |
| :--- | :--- | :--- | :--- |
| **Trash** (`docklet://trash`) | `ITrashProvider` (`TrashItemInfo`) | `FreedesktopTrashProvider` (GVFS `trash:///`, `.trashinfo`, `file.trash()`) | `SHQueryRecycleBinW` + `PKEY_Recycle_DateDeleted` (500-item cap) + `SHEmptyRecycleBinW` + `SHFileOperationW(FO_DELETE \| FOF_ALLOWUNDO)` |
| **Removable Drive Ejector** (`docklet://ejector`) | `IEjectorProvider` (`RemovableDriveInfo`) | `FreedesktopEjectorProvider` (`VolumeMonitor` + `/media` filter) | `GetLogicalDrives` (`DRIVE_REMOVABLE` + `DRIVE_FIXED` `BusTypeUsb`) + `CM_Request_Device_EjectW` + `"LABEL (E:)"` display |
| **Analog & Digital Clocks (2)** | `IPlatformRuntime` (`DesktopUtilityKind`) | Pure GLib `DateTime` + Cairo (`CALENDAR`) | Pure GLib `DateTime` + Cairo (`ms-settings:dateandtime` / `outlookcal:`) |
| **Battery Monitor** | `IBatteryProvider` | `LinuxBatteryProvider` (UPower + `/sys/class/power_supply`) | `GetSystemPowerStatus` (`BATTERY_FLAG_CHARGING`) + `WM_POWERBROADCAST` |
| **System Pressure (CPU/RAM)** | `ICpuMemoryProvider` | `LinuxCpuMemDiskTelemetry` (`/proc/{stat,meminfo,diskstats}`) | `GetSystemTimes` + `GlobalMemoryStatusEx` + dynamic `pdh.dll` (`PdhOpenQueryW` / `PdhCloseQuery` on teardown) + 60/40 pressure |
| **Network Monitor** (`docklet://network`) | `INetworkProvider` | `NetworkManagerDbusService` (`/sys/class/net`, `/proc/net/wireless`, `nmcli`) | `GetAdaptersAddresses` (`iphlpapi.dll`) + `wlanapi.dll` + `GLib.NetworkMonitor` (`network_changed` + `cleanup()`) |
| **Volume Control** | `IAudioProvider` | `LinuxAudioTelemetry` (`wpctl` / `pactl` / `amixer`) | CoreAudio (`IAudioEndpointVolume` + `IAudioEndpointVolumeCallback`) |
| **Brightness Control** | `IBrightnessProvider` | `BrightnessControl` (KWin DRM, GNOME D-Bus, `/sys/class/backlight`, `ddcutil`) | 4-tier WMI / `\\.\LCD` / `dxva2.dll` High+Low VCP `0x10` + monitor hotplug re-probe + 5% snapping + external sync |
| **Do Not Disturb (DND)** | `INotificationBus` | `NotificationDbusService` (`plasmashell` / `Notifications` / `dunstctl`) | Real `HKCU` Notifications registry write (`NOC_GLOBAL_SETTING_TOASTS_ENABLED`) + bidirectional Focus Assist sync + toast icons |
| **Screenshot Tool** | `IScreenshotProvider` | `FreedesktopScreenshotProvider` (`grim` / `spectacle` / `ScreenShot2`) | Win32 GDI `BitBlt` + completion toast (`send_toast`) + `ms-screenclip:` (Win 7/8 `SnippingTool.exe /clip` fallback) |
| **Show Desktop** | `IWindowBackend.toggle_show_desktop()` | KWin / Mutter / Labwc `toggle_show_desktop()` | Shell COM `IShellDispatch4::ToggleDesktop()` (`WM_COMMAND 407` fallback) |
| **Session & Power** (`3×3`) | `ISessionPowerProvider` | `FreedesktopSessionPower` (`systemd-logind` / `ConsoleKit2` / KDE / GNOME) | `ExitWindowsEx`, `LockWorkStation`, `WTSDisconnectSession`, `SetSuspendState`, dynamic `GetFirmwareType` (UEFI), `GetUserNameExW` |
| **Media Player (MPRIS)** | `IMediaController` (`MediaPlayerSnapshot`) | `MprisDbusService` (`org.mpris.MediaPlayer2`) | `SendInput(VK_MEDIA_*)` + optional WinRT `GSMTC` via `GetProcAddress` |
| **Weather Forecast & Atlas** | `IPlatformRuntime.http_get_sync` & `http_get_file_sync` | `LinuxPlatformRuntime` (`curl`) / `BsdPlatformRuntime` (`/usr/bin/fetch`) | Stock Windows **`WinHTTP.dll`** (HTTPS REST & binary PNG) |
| **Applications Menu** (`docklet://applications`) | `IAppSystem` (`discover_installed_apps`) | `XdgAppSystem` (XDG categories & `.desktop`) | `Win32AppSystem` (Start Menu `.lnk` + UWP `aumid://` categorized menu) |
| **World Clock** (`docklet://worldclock`) | `IPlatformRuntime.http_get_sync` + pure Cairo solar atlas | Embedded `491`-city atlas + `curl` / `/usr/bin/fetch` geocoding + cross-OS DST | Embedded `491`-city atlas + `WinHTTP.dll` geocoding + cross-OS DST |
| **Preferences** | `IPlatformRuntime` | `GSettings` + isolated `fork()` KeyFile validator + `~/.config/autostart` | `GRegistrySettingsBackend` + `CreateProcessW("--validate-latch")` + self-healing `HKCU`/`HKLM` `Run` & `StartupApproved` |

---

## 🛠️ 7. Linux Cross-Build & NSIS Packaging Pipeline (`builders/windows/{BuildWin,BuildNsis}.sh`)

### 7.1 4-Tier Source-Code Static Cross-Compilation DAG (`./deps/win32/sysroot` — See [`deps/README.md`](../../deps/README.md))
Cross-compiles all **20 static upstream C/C++/Vala libraries** from source tarballs on the Linux host using `x86_64-w64-mingw32-gcc-posix` / `g++-posix` (`-std=gnu17`, `-DATK_STATIC_COMPILATION`, cached via `.built` stamps):
1. **Tier 1 — Foundational Primitives:** `zlib 1.3.1`, `libffi 3.4.6`, `libiconv 1.17`, `gettext-runtime 0.22.5`, `pcre2 10.44` (`--enable-unicode`).
2. **Tier 2 — GLib Ecosystem & Vala Models:** `glib-2.0 2.80.5` (`giowin32` + `GRegistrySettingsBackend`, `--default-library=static`), `libgee-0.8 0.20.6`, `json-glib-1.0 1.8.0`.
3. **Tier 3 — 2D Vector Graphics, Shaping & Built-In Static SVG Loader:** `libpng 1.6.44`, `pixman 0.43.4`, `freetype2 2.13.3`, `fribidi 1.0.16`, `harfbuzz 10.0.1`, `cairo 1.18.2` (`-Ddwrite=disabled`), `pango 1.54.0` (`pangowin32`), `lunasvg 2.4.1`, and `gdk-pixbuf-2.0 2.42.12` (`-Dbuiltin_loaders=png,bmp,ico,gif -Dgio_sniffing=false` + [`hal/Windows/win32-svg-loader.cpp`](../../hal/Windows/win32-svg-loader.cpp) compiled directly into `libgdk_pixbuf-2.0.a` via `-DINCLUDE_svg` with external `loaders.cache` probing disabled so all **108 embedded WayPlank SVGs** render at native HiDPI with 0 DLLs).
4. **Tier 4 — Widget Toolkit:** `libepoxy 1.5.10`, `atk 2.38.0`, `gtk+-3.0 3.24.43` (`-Dwin32_backend=true -Dx11_backend=false -Dwayland_backend=false -Dbuiltin_immodules=all --default-library=static`).

### 7.2 Cross-Build C/VAPI Hygiene & 64-Bit NSIS Installer (`./builders/windows/BuildNsis.sh`):
1. **Pure `vapi/core/compat.vapi`:** Unix `<sys/prctl.h>` (`prctl`) and `<unistd.h>` (`getpid`, `setproctitle`) are isolated in `vapi/freedesktop/unix-compat.vapi`, so `valac -C` generates C code with zero Unix `#include` directives when compiling `src/` + `lib/` + `hal/Interfaces/` + `hal/Windows/`.
2. **`#ifndef _WIN32` C Guards & Zero-DLL Allowlist Gate:** `lib/gtk-compat.c` and `include/config.h` guard Unix paths/ELF probes under `#ifndef _WIN32`; `./builders/windows/BuildWin.sh` verifies via `x86_64-w64-mingw32-objdump -p` that `build/windows/wayplank.exe` (`24 MB` stripped) imports **only 25 evergreen Windows OS DLLs** (`0` third-party/GTK/MinGW DLLs).
3. **Zero-DLL `GSettings` Bootstrap:** `WindowsHalBootstrap` extracts embedded `gschemas.compiled` from `GResource` directly to `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas\` (with byte-exact `Memory.cmp` skip) and sets `GSETTINGS_SCHEMA_DIR` before `DockPreferences` initializes.
4. **64-Bit Windows Installer (`./builders/windows/BuildNsis.sh`):** Invokes `./builders/windows/BuildWin.sh` then packages `build/windows/wayplank.exe` via Linux-native `makensis` into **`build/windows/WayPlank-<ver>-Setup.exe` (`8.2 MB` LZMA)** supporting both System-Wide Admin (`C:\Program Files\WayPlank`) and Per-User (`%LOCALAPPDATA%\Programs\WayPlank`) installs (`MULTIUSER_USE_PROGRAMFILES64` + `SetRegView 64`), Start Menu / Desktop shortcuts, `PATH` registration (`ExecWait` + dual `WM_SETTINGCHANGE`), deduplicating Autostart GC (`HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run`), Windows Installed Apps registration, and clean `Uninstall.exe`.

---

## 🗺️ 8. Multi-Milestone Windows Evolution Roadmap (`v0.7.2` ➔ `V0.8.0` RC1 — `100.0%` CONCLUDED & FROZEN)

```mermaid
flowchart TD
    M0["Prerequisite Gate (v0.7.2 Beta 3 — MOC-0.7.2-HAL-001): Freeze Agnostic Translators + Dual-Zone Firewall (397/397)"] ==> M1;
    M1["Milestone W1: Linux Cross-Toolchain & 20-Library Static MinGW Sysroot + lunasvg"] ==> M2;

    subgraph WIN_HAL_PLUG ["🪟 v0.7.3 / v0.7.3.2 WindowsHalBootstrap & Southbound Driver Plug-In (529/529)"]
        M2["Milestone W2: Win32Backend + Win32ThumbnailProvider + win32-bridge.c -> IWindowBackend & IThumbnailProvider"];
        M3["Milestone W3: Win32Shell (SHAppBarMessage + WS_EX_LAYERED + HTTRANSPARENT) -> IDockShell & PlatformCapabilities"];
        M4["Milestone W4: Win32AppSystem (.lnk IShellLinkW, aumid://, SHIL_JUMBO, IApplicationDocumentLists) -> IAppSystem"];
        M5["Milestone W5: Win32BusBroker & Win32Telemetry (Named Pipes, GSMTC, AppsUseLightTheme, Recycle Bin, Ejector, CoreAudio, DXVA2, WinHTTP)"];
        M2 --> M3 --> M4 --> M5;
    end

    M5 ==> M6["v0.7.4 / V0.7.4.2+ (970/970): 4-Tier Brightness (#38), Win32TrayBus & unified builders/windows/"];
    M6 ==> M7["V0.7.5 Beta 6 (984/984): 25/25 Windows Zero-Stub Parity (COM IDropTarget, Win11 IQuietHoursSettings+WNF DND, $Recycle.Bin FileMonitor, VMnet Filter)"];
    M7 ==> M8["V0.8.0 RC1 (CONCLUDED & FROZEN — 143/143 Windows, 984/984 7-Platform): Deferred AppBar, Process AUMID, Squirrel Unwrap, Icon Trim/Center, Autostart GC & PATH"];
```

---

## 🏆 Conclusion & Expected Outcome

By enforcing the **Agnostic Boundary Translator Layer (`hal/Interfaces/`)** in `v0.7.2` (`MOC-0.7.2-HAL-001`) and building `hal/Windows/` entirely from Linux through **`V0.8.0` RC1 (`100.0%` CONCLUDED & FROZEN)**:
* **The Windows user experience is zero-friction:** Download `wayplank.exe` (`24 MB`, 25 stock OS DLLs) or `WayPlank-0.8.0-Setup.exe` (`8.2 MB` LZMA) and run — zero runtimes, zero external DLLs across `Windows 7 ⟷ 11+`.
* **The WayPlank engineering architecture is uncompromising:** One 100% OS-agnostic Core (`src/` + `lib/`), one frozen Translator layer (`hal/Interfaces/`), and clean native drivers producing `.deb`, `.rpm`, `.pkg`, and `.exe` across Linux, FreeBSD, and Windows.
