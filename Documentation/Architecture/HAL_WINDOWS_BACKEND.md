# 🪟 WAYPLANK WINDOWS COMPOSITOR & BUS BACKEND ARCHITECTURE (`HAL_WINDOWS_BACKEND`)

> **Architectural Specification & Linux Cross-Compilation Blueprint for Native Windows (`Win 7 ⟷ 11+ & Future Windows`) Behind the Agnostic Boundary Translator (`hal/Interfaces/`)**  
> **Pedigree:** Plank (X11) ➔ WayPlank (Wayland: KWin / Mutter / Labwc) ➔ WayPlank on Windows (`Win 7 ⟷ 11+` Unified Multi-Compositor Engine)  
> **Mandate:** Compiled 100% on Linux — Zero Compilers or Runtimes Needed on Windows  
> **Target Asset:** Single Monolithic Standalone Executable (`build/windows/wayplank.exe`) with **ZERO External DLLs**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-WIN-005` • **Revision `2.7`** (`2026-12-03` • **`V0.7.4.2+` Final Public Beta 5 — `MOC-0.7.4-TRAY-002`**: Added lightweight Windows background-app System Tray bridge **`Win32TrayBus`** [`hal/Windows/Bus/Win32TrayBus.vala`, reusing `Win32AppSystem` + `Hal.Windows`, zero extra DLLs, zero `explorer.exe` hooks], 4-Tier Brightness Hardening [`#38`], `IVirtualDesktopManager` Workspace Only, `GA_ROOTOWNER` Intellihide/Dodge Active Popup Parent-Focus Retention, UWP/Metro `aumid://` Launch & Synthetic Icon Fallback, `GSETTINGS_SCHEMA_DIR` Fix, Priority Network + Live 1s RX/TX, `107` Embedded SVGs, `604/604` 9-Language Strings, Zero-DLL Gate `GREEN` at 25 Stock OS DLLs & `builders/windows/{BuildWin,BuildNsis}.sh` ➔ `build/windows/`)  
> **Companion Master Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [Repository `README.md`](../../README.md) • [CONTRIBUTING.md](../../CONTRIBUTING.md) • [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) • [HAL_BUSES.md](HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [USER_GUIDE.md](../USER_GUIDE.md)  
> **Status:** **CONCLUDED & FROZEN — `100.0%` 7-Platform FAT Qualified (`970/970`, `0 [ko]`, `0 [  ]` — Windows 11 `141/141`)** (`build/windows/wayplank.exe` `22 MB` + `build/windows/WayPlank-0.7.4.2-Setup.exe` `7.2 MB`)

---

> [!NOTE]
> # 🪟 `V0.7.4.2` FINAL PUBLIC BETA 5 HOTFIX 1 — `100.0%` 7-PLATFORM QUALIFIED (`970/970`)
> **All Windows Milestones (`W1`–`W6`), `v0.7.3.2` Hotfix & `v0.7.4` / `V0.7.4.2+` Multi-OS Parity, `Win32TrayBus` (`FAT 6.21`) & `WindowEvalCache`/Deadlock Hardening (`FAT 11.9`) passed `100.0%` on real hardware (`141/141` Windows 11 + `421/421` FreeBSD + `408/408` Linux = `970/970`, `0 [ko]`).** `build/windows/wayplank.exe` (`22 MB`, **25 evergreen Windows OS DLLs only**) and `build/windows/WayPlank-0.7.4.2-Setup.exe` (`7.2 MB` LZMA) cross-compile 100% on Linux via `builders/windows/{BuildWin,BuildNsis}.sh`.

---

## 📌 Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes (`MOC-0.7.2-HAL-001`) |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial Windows compositor/bus backend & Zero-DLL `./BuildWin.sh` blueprint (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Synchronized all contracts and Mermaid schemes with the **Agnostic Boundary Translator Layer (`hal/Interfaces/`)** and `WindowsHalBootstrap.vala`; renamed `IPortalThemeBus` $\rightarrow$ **`IDesktopThemeBus`**; documented full Win32 `ITrashProvider` (`SHQueryRecycleBinW` + `FO_DELETE\|FOF_ALLOWUNDO` replacing non-existent static Win32 GVFS `trash:///`) and `IEjectorProvider` (`GetLogicalDrives` + `CM_Request_Device_EjectW` replacing `VolumeMonitor`); documented `Recent\*.lnk` Jump-List parsing, `aumid://` URI validation, `DesktopUtilityKind` $\rightarrow$ `ms-settings:*`, `CommandLineToArgvW` backslash preservation, and `vapi/core/compat.vapi` + `#ifndef _WIN32` C/VAPI purifications. |
| **`2.1`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Milestone W1 Closure:** Implemented `./BuildWin.sh` 4-Tier 20-archive static MinGW-w64 sysroot (`deps/win32/sysroot`, documented in `deps/README.md`), built-in static `lunasvg 2.4.1` SVG loader (`hal/Windows/win32-svg-loader.cpp` compiled into `libgdk_pixbuf-2.0.a` via `-DINCLUDE_svg` with external `loaders.cache` probe disabled), verified Zero-DLL PE32+ `objdump -p` gate (`24` evergreen Windows OS DLLs only, `23 MB` stripped `build/wayplank.exe`), added Linux-hosted 64-bit NSIS packager `./BuildNsis.sh` (`build/WayPlank-0.7.3-Setup.exe`, `8.8 MB` LZMA, `MULTIUSER_USE_PROGRAMFILES64` + `SetRegView 64`), and verified first live Windows 10 x64 boot. |
| **`2.2`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Milestones W2–W6 Closure & 100.0% Qualification (`525/525`):** Implemented and live-certified on real Windows 11 hardware: `Win32Backend` + off-thread 60 FPS `Win32ThumbnailProvider` (`PrintWindow` + `GdiFlush`, UWP `CoreWindow` unwrapping, `AUMID` + `++`→`plusplus` normalization, generic `Chrome_WidgetWin_*` filtering), `Win32Shell` (`WS_EX_TOOLWINDOW\|WS_EX_TOPMOST`, one-shot HWND styling, `WM_NCHITTEST` click-through, `SHAppBarMessage` Panel Mode struts, in-RAM SVG menu checkmarks/radios/arrows, embedded 7-res `wayplank.ico`), `Win32AppSystem` (`OleInitialize`, `IShellLinkW` + `PKEY_AppUserModel_ID`, direct `winico:` PNG-in-ICO decoder, 4-tier icon cascade, `GFileMonitor` on Chrome/Edge `Local State`, `.url`/`Recent\*.lnk`), `Win32Telemetry` + `Win32BusBroker` (Recycle Bin, Ejector, Battery, CPU/RAM, CoreAudio, dynamic `dxva2.dll` DDC/CI, Network, Power/Session, `AppsUseLightTheme`, `WinHTTP` Weather, Registry Autostart, `BitBlt` Screenshot, `Win32AppMenuBus`), GTK3 GSchemas compiled into embedded `gschemas.compiled`, and NSIS auto-close upgrade (`taskkill /F /IM wayplank.exe`). Zero-DLL gate remains `GREEN` at 24 evergreen OS DLLs. |
| **`2.3`** | `2026-11-22` | Sergio Melas | **`v0.7.3.2` Public Beta 4 Hotfix Closure (`529/529` `100.0%` Qualified):** Added Linux-style 5-root flat directory watching + persistent versioned `.lnk` index cache (`%LOCALAPPDATA%\WayPlank\lnk-index-cache.ini`, non-blocking `SLGP_RAWPATH` + in-memory `SHGetPathFromIDListW`, `GetDriveTypeW` fixed-drive guard, low-priority background delta sync, immediate eviction of deleted local `.lnk` records, and $O(1)$ `apps_by_id` lookup); early `Win32Backend.start()` + $O(N)$ `win32_app_enum_processes()`; official COM **`IApplicationDocumentLists`** (`ADLT_RECENT`/`ADLT_FREQUENT`) per-app Taskbar Jump List enumerator (`win32_app_enum_jump_list_recent()` with strict default-handler fallback `match_level >= 2`, `FAT 12.2`); async WMI+DXVA2 brightness (`hw-caps-cache.ini`), Trash & Ejector startup probes; `ITaskbarList::DeleteTab` + pre-`show_all()` `WS_EX_TOOLWINDOW` + `Win32ShellState.taskbar_hidden` guard eliminating per-show COM instantiation; `g_last_foreign_fg_hwnd` 1st-click minimize; `on_app_deactivated()` `Gtk.Menu` auto-dismiss; WinRT `GSMTC` media bridge (`win32-media-bridge.c`) with balanced per-thread COM/RoUninit; direct `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas` byte-exact extraction; and cached read-only Explorer icon stores (`imageres.dll`, `ddores.dll`, `shell32.dll`). Zero-DLL gate `GREEN` at 25 evergreen OS DLLs. |
| **`2.5`** | `2026-11-25` | Sergio Melas | **`v0.7.4` Final Public Beta 5 Pre-Freeze Closure (`942/942` `100.0%` 7-Platform Qualified — Issue `#38`):** Hardened `hal/Windows/Telemetry/{win32-sys-bridge.c,Win32Telemetry.vala}` with `G_LOCK` hardware serialization and a 4-tier brightness cascade: (1) WMI `ROOT\WMI` (`CoSetProxyBlanket`, `Active == TRUE` preference + first-instance fallback, non-latching on transient COM errors), (2) kernel `\\.\LCD` (`IOCTL_VIDEO_QUERY/SET_DISPLAY_BRIGHTNESS` with `IOCTL_VIDEO_QUERY_SUPPORTED_BRIGHTNESS` discrete level snapping), (3) dynamic `dxva2.dll` High-Level `Get/SetMonitorBrightness`, and (4) Low-Level `VCP 0x10` Luminance fallback with `max_v > 0` clamp; added `ProbeVersion=2` cache invalidation in `%LOCALAPPDATA%\WayPlank\hw-caps-cache.ini` and single-worker coalesced async scroll writing + `1.5 s` cache window (`FAT 6.10a`/`6.10b`). Zero-DLL gate remains `GREEN` at 25 evergreen OS DLLs. |
| **`2.7`** | `2026-12-03` | Sergio Melas | **`MOC-0.7.4-TRAY-002` (`V0.7.4.2+` Lightweight Windows System Tray Bridge `Win32TrayBus`):** Added `hal/Windows/Bus/Win32TrayBus.vala` implementing Zone 2 `ITrayBus` (`caps.supports_system_tray = true` in `WindowsHalBootstrap.vala`). Because Windows keeps `explorer.exe`'s `Shell_NotifyIcon` notification area private (no open SNI/DBusMenu equivalent), `Win32TrayBus` provides a clean, zero-hack background-app tray bridge reusing 100% of `Win32AppSystem` (`discover_installed_apps(false)`, `scan_user_processes()`, `launch_app()`, `load_native_icon()`) and `Hal.Windows.get_windows()` (`state_changed` `400 ms` debounce + `3 s` poll, `0%` CPU when `ShowTray` is `false`), surfacing installed third-party user apps running with `0` visible windows (filtering `C:\Windows\*`, `wayplank.exe`, browsers, and OS wrappers) with left-click and right-click `_Open` activation. Zero-DLL gate remains `GREEN` at 25 evergreen OS DLLs. |

---

## 🎯 Executive Summary & Architectural Objective

WayPlank is engineered around a strict **3-Zone Dichotomic Architecture** specified across [Architecture/README.md](README.md), [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md), [HAL_BUSES.md](HAL_BUSES.md), and [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md):
* **Zone 1 — 100% OS-Agnostic Core (`src/` + `lib/` + `vapi/core/`):** Cairo rendering engine, icon layout, item models, 16 docklets UI, animations, drag-and-drop, theme manager, folder menus, and 6-Layer Identity math are **100% blind** to Linux, BSD, Wayland, D-Bus, XDG, POSIX, GVFS, and Windows.
* **Zone 2 — Agnostic Boundary Translator Layer (`hal/Interfaces/` — Frozen in `v0.7.2`):** Pure Vala domain interfaces, DTO structs, and enums compiled identically into both `wayplank` and `wayplank.exe`.
* **Zone 3 — Native Windows Southbound Drivers (`hal/Windows/` — Plugged in `v0.7.3`):** `WindowsHalBootstrap` + `hal/Windows/{Compositor,Bus,AppSystem,Telemetry}/` translating Win32, DWM, AppBar, Named Pipes, COM `IShellLinkW`, UWP `AUMID`, CoreAudio, `DXVA2`, and `WinHTTP` into Zone 2 contracts.

### The Objective — Unified `WayPlank` on Windows (`Windows 7 ⟷ 11+ & Future Windows`):
1. **Compile Exclusively on Linux (`./builders/windows/BuildWin.sh`):** Everything is cross-compiled directly on Linux using `x86_64-w64-mingw32-gcc`, producing `build/windows/wayplank.exe` with zero compilers or MSYS2 runtimes needed on Windows.
2. **Official Unified Repository Asset:** `build/windows/wayplank.exe` is generated alongside Linux (`build/linux/wayplank`, `.deb`, `.rpm`) and FreeBSD (`build/bsd/wayplank`, `.pkg`) from the **exact same Zone 1 + Zone 2 Vala files**.
3. **Zero External DLL Dependencies (`Win 7 ⟷ 11+` Universal Binary):** Runs immediately on any stock **Windows 7, 8, 8.1, 10, 11, or 12+** machine upon double-click.
4. **Pure Baseline Win32 HAL + Dynamic `GetProcAddress`:** Uses `user32.dll`, `gdi32.dll`, `kernel32.dll`, `shell32.dll` + dynamic `GetProcAddress` for `dwmapi.dll`/HiDPI enhancements. *(Note: only Windows XP `NT 5.1` fails at OS load time without recompiling libraries because modern 64-bit `libglib-2.0` imports `NT 6.1+` `AcquireSRWLockExclusive` / `GetTickCount64` from `KERNEL32.dll`.)*
5. **100% Internal Cairo Rendering & Animations:** All 26 icon animations, parabolic zoom, badges, tooltips, folder drawers, and preview cards render internally via **Cairo** onto a 32-bit ARGB layered surface (`WS_EX_LAYERED`).

---

## 🏗️ 1. Linux Cross-Compilation Pipeline & Zero-DLL Strategy

### 1.1 The Cross-Compilation Pipeline (`./builders/windows/BuildWin.sh`)

```mermaid
flowchart TD
    subgraph HOST ["Linux Host Build Environment (Ubuntu / Debian)"]
        direction TB
        VALA["Vala Compiler (valac -C): src/ + lib/ + vapi/core/ + hal/Interfaces/ + hal/Windows/"] -->|"Transpiles to Portable ANSI C"| C_SRC["C Sources (*.c)"];
        RES["glib-compile-resources + glib-compile-schemas"] -->|"Compiles Vectors, Themes, Schemas, 8 .mo Locales (9 Languages)"| RES_OBJ["plank-resources.o"];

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
            R["Embedded GResource (Vectors, Themes, UI, gschemas.compiled, 8 .mo Locales / 9 Languages)"];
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
| **`DockWindow`, `HideManager`, `PositionManager`, `PoofWindow`** | `IDockShell` & `PlatformCapabilities` | `Compositor/Win32Shell.vala` | Maps `update_exclusive_zone` to `SHAppBarMessage(ABM_SETPOS)` (3-way idempotent), `apply_input_region` (`#34`) to `SetWindowRgn` + `WM_NCHITTEST -> HTTRANSPARENT` on `WS_EX_LAYERED \| WS_EX_TOOLWINDOW`, and `place_transient_overlay` to `SetWindowPos`. |
| **`WindowManager`** | `IWindowBackend` (`WindowInfo` — zero `DBusConnection`) | `Compositor/Win32Backend.vala` + `win32-bridge.c` | Formats 64-bit `HWND` as opaque string `Id = "hwnd:0x%016llx"`. Marshals out-of-context `SetWinEventHook` via `g_idle_add` and filters cloaked UWP background windows (`DWMWA_CLOAKED != 0`). |
| **`WindowCardsWindow`** | `IThumbnailProvider` | `Compositor/Win32ThumbnailProvider.vala` | GDI `PrintWindow(PW_RENDERFULLCONTENT)` leaves `alpha = 0` on GDI controls; enforces `buffer[i + 3] = 255` before returning `Gdk.Pixbuf`. |
| **`ApplicationIdentity`, `ApplicationDiscovery`, `DockItem`, `RecentFilesService`** | `IAppSystem` + `Hal.Runtime.parse_command_argv` | `AppSystem/Win32AppSystem.vala` + `Win32PlatformRuntime.vala` | **1) UWP Host:** Unwraps `ApplicationFrameHost.exe` child `CoreWindow` `PID` and `PKEY_AppUserModel_ID` (`aumid://` supported by `launcher_exists`).<br>**2) Elevated Admin Processes:** `PROCESS_QUERY_LIMITED_INFORMATION` (`QueryFullProcessImageNameW`) always succeeds when `PROCESS_VM_READ` is denied (`full_cmdline = ""`).<br>**3) Backslash Safety:** `parse_command_argv` uses `CommandLineToArgvW` grammar so Windows `\` path separators are never stripped!<br>**4) Recent Jump-Lists:** `get_recent_documents()` parses `%APPDATA%\Microsoft\Windows\Recent\*.lnk`. |
| **`SystemTheme`, `ApplicationDockItemProvider`, `MprisDockItem`, `DoNotDisturbDockItem`** | `IDesktopThemeBus`, `ILauncherBadgeBus`, `IMediaController`, `INotificationBus` | `Bus/Win32BusBroker.vala` | Translates `AppsUseLightTheme` + `WM_SETTINGCHANGE` $\rightarrow$ `IDesktopThemeBus`, `ITaskbarList3` $\rightarrow$ `LauncherBadgeState`, `VK_MEDIA_*`/GSMTC $\rightarrow$ `MediaPlayerSnapshot`, Focus Assist $\rightarrow$ `INotificationBus`. |
| **`TrayManager` & `TrayDockItem`** | `ITrayBus` (`TrayItemInfo`, `TrayMenuNode`) | `Bus/Win32TrayBus.vala` | **Windows `Shell_NotifyIcon` is private to `explorer.exe` (no open SNI/DBusMenu bus).** `Win32TrayBus` provides an honest, zero-hack background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows` (`400 ms` debounce + `3 s` poll, `0%` CPU when `ShowTray` is OFF), displaying installed third-party background apps with `0` visible windows (excluding `C:\Windows\*`, `wayplank.exe`, browsers, and OS wrappers) with left-click and right-click `_Open` launch/raise and zero extra DLLs. |
| **`TrashDockItem` & `EjectorDockItem`** | `ITrashProvider` & `IEjectorProvider` | `Telemetry/Win32Telemetry.vala` | **Static GIO on Windows has NO `trash:///` VFS and NO `UDisks2` `VolumeMonitor`!** `ITrashProvider` translates Recycle Bin count/items/restore/empty/trash via `SHQueryRecycleBinW`, `SHEmptyRecycleBinW`, and `SHFileOperationW(FO_DELETE \| FOF_ALLOWUNDO)`. `IEjectorProvider` enumerates removable drives via `GetLogicalDrives` + `GetDriveTypeW` and ejects via `CM_Request_Device_EjectW`. |
| **8 Docklets, `Weather*`, `ThemeManager`, `PreferencesWindow`** | `IPlatformRuntime` (`DesktopUtilityKind`) | `Telemetry/Win32PlatformRuntime.vala` | Maps `DesktopUtilityKind` to `ms-settings:sound`, `ms-settings:network`, `ms-settings:powersleep`, `ms-settings:display`, `ms-settings:dateandtime`, `taskmgr.exe`, and `outlookcal:`; implements `http_get_sync` & `http_get_file_sync` via `WinHTTP.dll` (zero extra DLLs), `open_uri` via `ShellExecuteW`, autostart via `HKCU\...\Run`, and isolated KeyFile validation via `CreateProcessW(..., "--validate-latch")`. |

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
* `EVENT_OBJECT_LOCATIONCHANGE`: Coalesced with a $\ge 50\text{ ms}$ debounce to evaluate Intellihide/Dodge overlaps.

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

- **Southbound `Win32AppSystem` Parity with [`APPLICATION_IDENTITY_ENGINE.md`](APPLICATION_IDENTITY_ENGINE.md) `Revision 2.1`:**
  1. **`is_launcher_uri(uri)` (`§1.2`):** Returns `true` strictly for executable shortcuts (`.lnk` whose target is not a directory/URL, and `aumid://`), and **`false`** for `[InternetShortcut]` `.url` files (`extract_link_shortcut_url(uri)` extracts `[InternetShortcut] URL=`).
  2. **`launch_app(launcher_uri, uris)` (`§2.2 Step 2.5`):** Appends `CommandLineToArgvW`-quoted `uris` when `.lnk` `IShellLinkW::GetArguments()` lacks positional placeholders or invokes a user `.bat`/`.cmd` wrapper lacking `%*` / `%1`.
  3. **Zero Core Divergence (`§2.5.2` & `§3.5.2`):** Zone 1 bidirectional Class B2 (`--app-id=`) $\leftrightarrow$ Class B3 (`--app=URL`) identity and **Deduplicate-to-Last-Pinned** dock pinning execute identically on Windows with zero driver-side special cases.
  4. **Native Explorer Icon Stores (`IAppSystem.list_native_icon_tokens()` — MOC `v0.7.3.2`):** Resolves `GetSystemDirectoryW()` dynamically and enumerates canonical Windows `7 ⟷ 11+` Explorer icon libraries (`imageres.dll`, `ddores.dll`, `shell32.dll`) via `LoadLibraryExW(LOAD_LIBRARY_AS_DATAFILE | LOAD_LIBRARY_AS_IMAGE_RESOURCE)` + `EnumResourceNamesW(RT_GROUP_ICON)` into `<SystemDir>\<dll>,-<id>` tokens, extracting icons from cached read-only `HMODULE` handles via `CreateIconFromResourceEx` with transparent-bitmap rejection.
  5. **Linux-Style Instant Startup & Persistent `.lnk` Index Cache (`v0.7.3.2`):** `discover_launcher_dirs()` exposes the 5 flat root directories (matching Linux's 5 XDG roots), while full recursive Start Menu subtrees (depth $\le 4$) are served in `< 15 ms` from `%LOCALAPPDATA%\WayPlank\lnk-index-cache.ini` (`CacheVersion=1`) and reconciled post-boot on a `THREAD_PRIORITY_BELOW_NORMAL` worker thread using `GetFileAttributesExW` `(mtime, size)` stamps + strictly non-blocking `IShellLinkW::GetPath(SLGP_RAWPATH)` / in-memory `SHGetPathFromIDListW` (zero MSI/SMB timeouts) and `GetDriveTypeW == DRIVE_FIXED` guards.

---

## 🧩 6. Monolithic 16-Docklet Portability Matrix (Via `ISystemTelemetry` & `IBusBackend`)

| Docklet (`lib/Items/` — Zero OS Code) | Zone 2 Translator (`hal/Interfaces/`) | `v0.7.2` Linux Driver (`hal/Freedesktop/` & `hal/Linux/`) | `v0.7.3` Windows `7 ⟷ 11+` Driver (`hal/Windows/`) |
| :--- | :--- | :--- | :--- |
| **Trash** (`docklet://trash`) | `ITrashProvider` (`TrashItemInfo`) | `FreedesktopTrashProvider` (GVFS `trash:///`, `.trashinfo`, `file.trash()`) | `SHQueryRecycleBinW` + `SHEmptyRecycleBinW` + `SHFileOperationW(FO_DELETE \| FOF_ALLOWUNDO)` |
| **Removable Drive Ejector** (`docklet://ejector`) | `IEjectorProvider` (`RemovableDriveInfo`) | `FreedesktopEjectorProvider` (`VolumeMonitor` + `/media` filter) | `GetLogicalDrives` (`DRIVE_REMOVABLE`) + `CM_Request_Device_EjectW` + `DeviceIoControl` |
| **Analog & Digital Clocks (2)** | `IPlatformRuntime` (`DesktopUtilityKind`) | Pure GLib `DateTime` + Cairo (`CALENDAR`) | Pure GLib `DateTime` + Cairo (`ms-settings:dateandtime` / `outlookcal:`) |
| **Battery Monitor** | `IBatteryProvider` | `LinuxBatteryProvider` (UPower + `/sys/class/power_supply`) | `GetSystemPowerStatus` + `WM_POWERBROADCAST` |
| **System Pressure (CPU/RAM)** | `ICpuMemoryProvider` | `LinuxCpuMemDiskTelemetry` (`/proc/{stat,meminfo,diskstats}`) | `GetSystemTimes` + `GlobalMemoryStatusEx` + `IOCTL_DISK_PERFORMANCE` |
| **Network Monitor** (`docklet://network`) | `INetworkProvider` | `NetworkManagerDbusService` (`/sys/class/net`, `/proc/net/wireless`, `nmcli`) | `GetAdaptersAddresses` / `NotifyIpInterfaceChange` (`iphlpapi.dll`) + `wlanapi.dll` |
| **Volume Control** | `IAudioProvider` | `LinuxAudioTelemetry` (`wpctl` / `pactl` / `amixer`) | CoreAudio (`IAudioEndpointVolume` + `IAudioEndpointVolumeCallback`) |
| **Brightness Control** | `IBrightnessProvider` | `BrightnessControl` (KWin DRM, GNOME D-Bus, `/sys/class/backlight`, `ddcutil`) | `dxva2.dll` (`GetMonitorBrightness` / `SetMonitorBrightness`) + WMI |
| **Do Not Disturb (DND)** | `INotificationBus` | `NotificationDbusService` (`plasmashell` / `Notifications` / `dunstctl`) | Windows Focus Assist / Quiet Hours (`WpnNotifications`) |
| **Screenshot Tool** | `IScreenshotProvider` | `FreedesktopScreenshotProvider` (`grim` / `spectacle` / `ScreenShot2`) | Win32 GDI `BitBlt` screen/region capture or `ms-screenclip:` |
| **Show Desktop** | `IWindowBackend.toggle_show_desktop()` | KWin / Mutter / Labwc `toggle_show_desktop()` | Shell COM `IShellDispatch4::ToggleDesktop()` |
| **Session & Power** (`3×3`) | `ISessionPowerProvider` | `FreedesktopSessionPower` (`systemd-logind` / `ConsoleKit2` / KDE / GNOME) | `ExitWindowsEx`, `LockWorkStation`, `WTSDisconnectSession`, `SetSuspendState` |
| **Media Player (MPRIS)** | `IMediaController` (`MediaPlayerSnapshot`) | `MprisDbusService` (`org.mpris.MediaPlayer2`) | `SendInput(VK_MEDIA_*)` + optional WinRT `GSMTC` via `GetProcAddress` |
| **Weather Forecast & Atlas** | `IPlatformRuntime.http_get_sync` & `http_get_file_sync` | `LinuxPlatformRuntime` (`curl`) / `BsdPlatformRuntime` (`/usr/bin/fetch`) | Stock Windows **`WinHTTP.dll`** (HTTPS REST & binary PNG) |
| **Preferences** | `IPlatformRuntime` | `GSettings` + isolated `fork()` KeyFile validator + `~/.config/autostart` | `GRegistrySettingsBackend` + `CreateProcessW("--validate-latch")` + `HKCU\...\Run` |

---

## 🛠️ 7. Linux Cross-Build & NSIS Packaging Pipeline (`builders/windows/{BuildWin,BuildNsis}.sh`)

### 7.1 4-Tier Source-Code Static Cross-Compilation DAG (`./deps/win32/sysroot` — See [`deps/README.md`](../../deps/README.md))
Cross-compiles all **20 static upstream C/C++/Vala libraries** from source tarballs on the Linux host using `x86_64-w64-mingw32-gcc-posix` / `g++-posix` (`-std=gnu17`, `-DATK_STATIC_COMPILATION`, cached via `.built` stamps):
1. **Tier 1 — Foundational Primitives:** `zlib 1.3.1`, `libffi 3.4.6`, `libiconv 1.17`, `gettext-runtime 0.22.5`, `pcre2 10.44` (`--enable-unicode`).
2. **Tier 2 — GLib Ecosystem & Vala Models:** `glib-2.0 2.80.5` (`giowin32` + `GRegistrySettingsBackend`, `--default-library=static`), `libgee-0.8 0.20.6`, `json-glib-1.0 1.8.0`.
3. **Tier 3 — 2D Vector Graphics, Shaping & Built-In Static SVG Loader:** `libpng 1.6.44`, `pixman 0.43.4`, `freetype2 2.13.3`, `fribidi 1.0.16`, `harfbuzz 10.0.1`, `cairo 1.18.2` (`-Ddwrite=disabled`), `pango 1.54.0` (`pangowin32`), `lunasvg 2.4.1`, and `gdk-pixbuf-2.0 2.42.12` (`-Dbuiltin_loaders=png,bmp,ico,gif -Dgio_sniffing=false` + [`hal/Windows/win32-svg-loader.cpp`](../../hal/Windows/win32-svg-loader.cpp) compiled directly into `libgdk_pixbuf-2.0.a` via `-DINCLUDE_svg` with external `loaders.cache` probing disabled so all **107 embedded WayPlank SVGs** render at native HiDPI with 0 DLLs).
4. **Tier 4 — Widget Toolkit:** `libepoxy 1.5.10`, `atk 2.38.0`, `gtk+-3.0 3.24.43` (`-Dwin32_backend=true -Dx11_backend=false -Dwayland_backend=false -Dbuiltin_immodules=all --default-library=static`).

### 7.2 Cross-Build C/VAPI Hygiene & 64-Bit NSIS Installer (`./builders/windows/BuildNsis.sh`):
1. **Pure `vapi/core/compat.vapi`:** Unix `<sys/prctl.h>` (`prctl`) and `<unistd.h>` (`getpid`, `setproctitle`) are isolated in `vapi/freedesktop/unix-compat.vapi`, so `valac -C` generates C code with zero Unix `#include` directives when compiling `src/` + `lib/` + `hal/Interfaces/` + `hal/Windows/`.
2. **`#ifndef _WIN32` C Guards & Zero-DLL Allowlist Gate:** `lib/gtk-compat.c` and `include/config.h` guard Unix paths/ELF probes under `#ifndef _WIN32`; `./builders/windows/BuildWin.sh` verifies via `x86_64-w64-mingw32-objdump -p` that `build/windows/wayplank.exe` (`22 MB` stripped) imports **only 25 evergreen Windows OS DLLs** (`0` third-party/GTK/MinGW DLLs).
3. **Zero-DLL `GSettings` Bootstrap:** `WindowsHalBootstrap` extracts embedded `gschemas.compiled` from `GResource` directly to `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas\` (with byte-exact `Memory.cmp` skip) and sets `GSETTINGS_SCHEMA_DIR` before `DockPreferences` initializes.
4. **64-Bit Windows Installer (`./builders/windows/BuildNsis.sh`):** Invokes `./builders/windows/BuildWin.sh` then packages `build/windows/wayplank.exe` via Linux-native `makensis` into **`build/windows/WayPlank-<ver>-Setup.exe` (`7.2 MB` LZMA)** supporting both System-Wide Admin (`C:\Program Files\WayPlank`) and Per-User (`%LOCALAPPDATA%\Programs\WayPlank`) installs (`MULTIUSER_USE_PROGRAMFILES64` + `SetRegView 64`), Start Menu / Desktop shortcuts, optional Autostart, Windows Installed Apps registration, and clean `Uninstall.exe`.

---

## 🗺️ 8. Step-by-Step Implementation Roadmap (`v0.7.2` Translator Freeze ➔ `v0.7.3` Windows Plug-In)

```mermaid
flowchart TD
    M0["Prerequisite Gate (v0.7.2 Public Beta 3 — MOC-0.7.2-HAL-001): Freeze Agnostic Translators + Dual-Zone Firewall + 100% FAT 0.7.2"] ==> M1;
    M1["Milestone W1: Linux Cross-Toolchain & 20-Library Static MinGW Sysroot + lunasvg"] ==> M2;

    subgraph WIN_HAL_PLUG ["🪟 v0.7.3 WindowsHalBootstrap & Southbound Driver Plug-In"]
        M2["Milestone W2: Win32Backend + Win32ThumbnailProvider + win32-bridge.c -> IWindowBackend & IThumbnailProvider"];
        M3["Milestone W3: Win32Shell (SHAppBarMessage + WS_EX_LAYERED + HTTRANSPARENT) -> IDockShell & PlatformCapabilities"];
        M4["Milestone W4: Win32AppSystem (.lnk IShellLinkW, aumid://, SHIL_JUMBO, Recent .lnk) -> IAppSystem & CommandLineToArgvW"];
        M5["Milestone W5: Win32BusBroker & Win32Telemetry (Named Pipes, VK_MEDIA_*, AppsUseLightTheme, SHQueryRecycleBinW, CM_Request_Device_EjectW, CoreAudio, DXVA2, WinHTTP) -> IBusBackend, ISystemTelemetry & IPlatformRuntime"];
        M2 --> M3;
        M3 --> M4;
        M4 --> M5;
    end

    M5 ==> M6["Milestone W6: Release Automation (builders/windows/BuildWin.sh -> Zero-DLL build/windows/wayplank.exe)"];
```

---

## 🏆 Conclusion & Expected Outcome

By enforcing the **Agnostic Boundary Translator Layer (`hal/Interfaces/`)** in `v0.7.2` (`MOC-0.7.2-HAL-001`) and building `hal/Windows/` entirely from Linux in `v0.7.3`:
* **The Windows user experience is zero-friction:** Download `wayplank.exe` and double-click — zero installers, zero runtimes, zero external DLLs across `Windows 7 ⟷ 11+`.
* **The WayPlank engineering architecture is uncompromising:** One 100% OS-agnostic Core (`src/` + `lib/`), one frozen Translator layer (`hal/Interfaces/`), and clean native drivers producing `.deb`, `.rpm`, and `.exe` from a single Linux terminal.
