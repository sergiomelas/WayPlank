# 🚌 WAYPLANK MASTER IPC & SYSTEM BUS ABSTRACTION LAYER (`HAL_BUSES`)

> **Canonical Specification for the Agnostic IPC, Event Bus & Telemetry Boundary Translator (`hal/Interfaces/`) — `D-Bus` ➔ Translator ➔ `Windows Bus`**  
> **Pedigree:** Scattered Per-Widget `GLib.Bus.get_sync` & `/proc` Calls (`v0.7.0`–`v0.7.1.2`) ➔ Frozen Agnostic Bus/Telemetry Translators + `hal/{Freedesktop,Linux}/` (`v0.7.2` Public Beta 3) ➔ Native `hal/Windows/{Bus,Telemetry}/` Plug-In (`v0.7.3` Public Beta 4)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-BUS-003` • **Revision `2.9`** (`2026-12-31` • **`MOC-0.8.0-RC1-SYNC-001` — `V0.8.0` RC1 CONCLUDED & FROZEN `984/984` `100.0%` (`0` Zone 2 Edits) + Planned `V0.8.1` RC2 `org.wayplank.CinnamonBridge` Wire Contract (`§3.4b`, Issue `#50`):** Added Zone 1 System Tray Option B (`TrayMosaicDockItem` + `TrayPopupWindow`), `EjectorDockItem.notify_eject_failed()` error toast (`FAT 6.9`), atomic `http_get_file_sync`, Windows `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` Autostart GC (`FAT 15.4`/`15.6`), and added the `V0.8.1` RC2 Cinnamon/Muffin D-Bus bridge contract (`§3.4b` & `§3.6`, `0` RC1 code edits))  
> **Companion Architecture Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) • [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)  
> **Single Source of Truth:** Master System & IPC Bus HAL reference linked by [README.md](../../README.md), [CONTRIBUTING.md](../../CONTRIBUTING.md), [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md), [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md), and [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)  
> **Staged Execution & Qualification Record (`v0.7.1.2` ➔ `v0.7.2` ➔ `v0.7.3.2` ➔ `V0.7.4.2`):**
> - **Prior Baseline `v0.7.1.2` (Public Beta 2 Hotfix — Concluded 2026-11-14, `100.0%` FAT Qualified `375/375`):** Core window identity resolved and locked once per window lifecycle inside `ApplicationIdentity` (including event-driven `com.canonical.dbusmenu` submenu `id=61` + `Local State` Chrome multi-profile isolation).
> - **Translator Freeze `v0.7.2` (Public Beta 3 — Concluded 2026-11-18, `100.0%` FAT Qualified `397/397`):** Unpacked and translated 100% of D-Bus `GLib.Variant` payloads, GVFS/XDG protocols, and Linux `/proc`/`/sys` telemetry behind frozen OS-blind domain contracts (`IBusBackend`, `ISystemTelemetry`, `IPlatformRuntime`) in `hal/Interfaces/`.
> - **Windows Plug-In `v0.7.3` / `v0.7.3.2` (Public Beta 4 + Hotfix — Concluded 2026-11-22, `100.0%` 4-Platform FAT Qualified `529/529`):** Implemented and live-certified `hal/Windows/{Bus,Telemetry}/` using **Pure Baseline Win32 C APIs + Dynamic `GetProcAddress`** (`Win32AppMenuBus` + `Local State`, WinRT `GSMTC`, Registry `AppsUseLightTheme`, CoreAudio, WMI+`DXVA2`, `PowrProf`, `SHQueryRecycleBinW`, `DeviceIoControl` Ejector, `WinHTTP`, `BitBlt`/`PrintWindow` Screenshot, `CreateMutexW`, `WM_POWERBROADCAST`).
> - **Concluded Release `V0.7.5` (Public Beta 6 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-06` — `MOC-0.7.5-HAL-PARITY-001` `36/36` `100.0%`):** Hardened Windows Named Pipe IPC (owner-only SID DACL, `CancelIoEx`+`GetOverlappedResult` teardown, monotonic `req_gen`, 500 ms cancellable overlapped drain, clean exit on consecutive `ConnectNamedPipe` errors), OS-dispatched Windows 7–11+ bidirectional DND (`IQuietHoursSettings` COM + WNF push / Registry fallback), `GLib.NetworkMonitor` + host-only `VMnet` filter, zero-polling event-driven `Win32TrayBus` (`RegisterWaitForSingleObject`), `CM_DEVCAP_SURPRISEREMOVALOK` (`0x80U`) ejector guard, Recycle Bin `DateDeleted` + kernel `$Recycle.Bin\<SID>` `FileMonitor` + `SHChangeNotifyRegister`, `StatusNotifierHost` Menu/SecondaryActivate/Scroll fallback, `DesktopThemeDbusService.get_font_scale_factor()`, KDE Plasma 6 DND, `BrightnessControl` `NO_AUTO_START` + FreeBSD backlight fallback, ConsoleKit2 signals/logout & ordered DE/WM logout cascade, `VariantType("(b)")` signal checks, and `IPlatformRuntime.http_get_file_sync`.
> - **Concluded Release `V0.8.0` (Release Candidate 1 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-31` — `MOC-0.8.0-RC1-SYNC-001`):** Added Zone 1 `TrayPopupWindow` + `TrayMosaicDockItem` Option B (`Popup 2×2`) consuming frozen `ITrayBus`, `EjectorDockItem.notify_eject_failed()` busy/failure desktop error toast (`FAT 6.9`, `Win32Telemetry` clean empty-detail fallback), cross-OS `http_get_file_sync` atomic download hardening, and Windows `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` self-healing & deduplicating Autostart GC (`FAT/2026-12-31 FAT 0.8.0.txt`).

---

## 📌 Table of Contents

- [1. ISA-88 MOC Governance & Prime Directive for System/IPC Bus Translation](#1-isa-88-moc-governance--prime-directive-for-systemipc-bus-translation)
  - [1.1 Document Revision History (`MOC-0.7.2-HAL-001`)](#11-document-revision-history-moc-072-hal-001)
  - [1.2 Single-Pass Window Identification & Immutable Lock in `ApplicationIdentity`](#12-single-pass-window-identification--immutable-lock-in-applicationidentity)
  - [1.3 Strict Wire-Free Translator Boundary (`Zero D-Bus / Variant / GVFS / POSIX Above hal/Interfaces/`)](#13-strict-wire-free-translator-boundary-zero-d-bus--variant--gvfs--posix-above-halinterfaces)
- [2. The Agnostic Bus, Telemetry & Runtime Translators (`hal/Interfaces/`)](#2-the-agnostic-bus-telemetry--runtime-translators-halinterfaces)
  - [2.1 Normative Wire-to-Domain Payload Translation Matrix](#21-normative-wire-to-domain-payload-translation-matrix)
- [3. Compositor Scene-Graph, Geometry & Positioning Data-Path Buses (KWin JS, GNOME Shell Extension, Labwc Wire & Windows DWM/WinEventHook)](#3-compositor-scene-graph-geometry--positioning-data-path-buses-kwin-js-gnome-shell-extension-labwc-wire--windows-dwmwineventhook)
  - [3.1 Why WayPlank Needs a Compositor Geometry Bus (Wayland Coordinate Blindness vs Windows)](#31-why-wayplank-needs-a-compositor-geometry-bus-wayland-coordinate-blindness-vs-windows)
  - [3.2 KDE Plasma 6 Data-Path: In-Compositor KWin ECMAScript (`KWinBridge.vala` ⟷ `org.wayplank.KWinBridge`)](#32-kde-plasma-6-data-path-in-compositor-kwin-ecmascript-kwinbridgevala--orgwayplankkwinbridge)
  - [3.3 GNOME Shell Data-Path: Companion JS Extension (`wayplank-bridge@wayplank.org` ⟷ `org.wayplank.GnomeBridge`)](#33-gnome-shell-data-path-companion-js-extension-wayplank-bridgewayplankorg--orgwayplankgnomebridge)
  - [3.4 Labwc / wlroots Data-Path: Direct Wayland Wire Protocol (`zwlr_foreign_toplevel_management_v1` & `gtk-layer-shell`)](#34-labwc--wlroots-data-path-direct-wayland-wire-protocol-zwlr_foreign_toplevel_management_v1--gtk-layer-shell)
  - [3.4b Cinnamon / Muffin Wayland Data-Path (Planned `V0.8.1` RC2): Companion GJS Extension (`wayplank-bridge@wayplank.org` ⟷ `org.wayplank.CinnamonBridge`)](#34b-cinnamon--muffin-wayland-data-path-planned-v081-rc2-companion-gjs-extension-wayplank-bridgewayplankorg--orgwayplankcinnamonbridge)
  - [3.5 Windows 7 ⟷ 11+ Data-Path (`v0.7.3`): Pure Baseline `Win32` + Dynamic `GetProcAddress(DWM)` Scene-Graph Bus (`hal/Windows/`)](#35-windows-7--11-data-path-v073-pure-baseline-win32--dynamic-getprocaddressdwm-scene-graph-bus-halwindows)
  - [3.6 5-Way Compositor Geometry & Positioning Data-Path Matrix](#36-5-way-compositor-geometry--positioning-data-path-matrix)
- [4. Driver 1: Freedesktop `D-Bus` & Linux Telemetry Backend (`hal/Freedesktop/` + `hal/Linux/` — Frozen in `v0.7.2`)](#4-driver-1-freedesktop-d-bus--linux-telemetry-backend-halfreedesktop--hallinux--frozen-in-v072)
  - [4.1 Shared Connection Pool & `NameOwnerChanged` / PID Cache (`DbusBroker`)](#41-shared-connection-pool--nameownerchanged--pid-cache-dbusbroker)
  - [4.2 Event-Driven Chrome/Chromium Multi-Profile Introspection (`com.canonical.dbusmenu` `id=61` + `Local State`)](#42-event-driven-chromechromium-multi-profile-introspection-comcanonicaldbusmenu-id61--local-state)
  - [4.3 Complete Audit of Freedesktop D-Bus, XDG & Linux Telemetry Endpoints](#43-complete-audit-of-freedesktop-d-bus-xdg--linux-telemetry-endpoints)
- [5. Driver 2: Native `Windows Bus` & Telemetry Backend (`hal/Windows/{Bus,Telemetry}/` — Plugged in `v0.7.3`)](#5-driver-2-native-windows-bus--telemetry-backend-halwindowsbustelemetry--plugged-in-v073)
- [6. 1:1 Cross-OS Equivalence & Translator Hook-Up Matrix (`D-Bus/Linux` ⟷ `hal/Interfaces/` ⟷ `Windows Bus`)](#6-11-cross-os-equivalence--translator-hook-up-matrix-d-buslinux--halinterfaces--windows-bus)
- [7. Multi-OS Bus Consolidation & Release Candidate Roadmap (`v0.7.2` ➔ `V0.8.0` RC1 ➔ `V0.8.1` RC2)](#7-multi-os-bus-consolidation--release-candidate-roadmap-v072--v080-rc1--v081-rc2)

---

## 1. ISA-88 MOC Governance & Prime Directive for System/IPC Bus Translation

### 1.1 Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes (`MOC-0.7.2-HAL-001`) |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial IPC & system bus abstraction specification (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Added formal **Wire-to-Domain Payload Translation Matrix (`§2.1`)**; purged Freedesktop naming bias (`IPortalThemeBus` → **`IDesktopThemeBus`**, `PortalDbusService` → `DesktopThemeDbusService`, `UnityClient` → `ILauncherBadgeClient` with `LauncherBadgeState` replacing raw `Variant` `'(sa{sv})'`); detailed full `ITrashProvider` (`trash:///` & `file.trash()` replacement), `IEjectorProvider` (`VolumeMonitor` & `/media` replacement), and `IPlatformRuntime` (`DesktopUtilityKind`, `parse_command_argv`, Unix `<unistd.h>`/`<sys/prctl.h>` removal from `vapi/core/`). |
| **`2.1`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Public Beta 4 Closure:** Completed and live-qualified `hal/Windows/{Bus,Telemetry}/` (`Win32BusBroker`, `Win32AppMenuBus`, CoreAudio, `DXVA2`, Recycle Bin, Ejector, `WinHTTP`, `AppsUseLightTheme`, `BitBlt` Screenshot, `PowrProf`) against frozen `v0.7.2` translators (`525/525` qualified). |
| **`2.2`** | `2026-11-22` | Sergio Melas | **`v0.7.3.2` Public Beta 4 Hotfix Closure (`529/529` `100.0%` Qualified):** Added native WinRT `GSMTC` + CoreAudio/HWND Media Player bridge (`hal/Windows/Bus/win32-media-bridge.{c,h}`), WMI `ROOT\WMI` laptop backlight + async `hw-caps-cache.ini` brightness probe, USB Ejector empty-slot guard & 3 s polling, balanced per-thread `CoInitializeEx`/`RoInitialize` teardown, and bounded session caches across `AppMenuDbusService` and Win32 providers. |
| **`2.4`** | `2026-11-25` | Sergio Melas | **`v0.7.4` Final Public Beta 5 Closure (`942/942` `100.0%` 7-Platform Qualified):** Unified `FreedesktopSessionPower.vala` (`systemd-logind` + `ConsoleKit2`/`acpiconf`/`shutdown`), plugged native FreeBSD `hal/BSD/` kernel telemetry (`libprocstat`, OpenZFS ARC, `libdevstat`, ACPI, OSS `/dev/mixer*`, `<sys/backlight.h>`, `getifaddrs`/`PF_ROUTE`), added multi-OS priority Network + live 1s RX/TX (`LinuxNetworkTelemetry.vala`, `NetworkManagerDbusService.vala`, `bsd-kernel-bridge.c`, `Win32Telemetry.vala`), and hardened Windows 4-tier brightness (`WMI Active==TRUE` ➔ `\\.\LCD` IOCTL ➔ `DXVA2` High-Level ➔ `VCP 0x10`, `G_LOCK`, async coalesced scroll writer, `ProbeVersion=2` — Issue `#38`). |
| **`2.6`** | `2026-12-03` | Sergio Melas | **`MOC-0.7.4-TRAY-002` (`V0.7.4.2+` System Tray `ITrayBus` — `PR #47` & `Win32TrayBus`):** Added Zone 2 **`ITrayBus`** (`TrayItemInfo`, `TrayMenuNode`, `NullTrayBus`, `Hal.Tray`, `PlatformCapabilities.supports_system_tray`); implemented Zone 3A **`StatusNotifierHost`** (`org.kde.StatusNotifierWatcher` / `StatusNotifierItem` / `com.canonical.dbusmenu` with bounded `350 ms` timeout & `Cancellable` teardown for Linux & FreeBSD) and Zone 3D **`Win32TrayBus`** (lightweight Windows background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows` with zero extra DLLs and zero `explorer.exe` hooks). |
| **`2.7`** | `2026-12-06` | Sergio Melas | **`MOC-0.7.5-HAL-PARITY-001` & `MOC-0.7.5-SATIR-001..005` (`V0.7.5` Full-HAL Zero-Stub Bus & Telemetry Parity):** Upgraded Windows Named Pipe IPC (`FILE_FLAG_FIRST_PIPE_INSTANCE`, `PIPE_REJECT_REMOTE_CLIENTS`, owner-only SID DACL, refcounted teardown with `CancelIoEx`+`GetOverlappedResult`, monotonic `req_gen`, 500 ms cancellable overlapped drain, clean exit on fatal connect errors with zero `Sleep()`), real HKCU DND write/watch & `GLib.NetworkMonitor`, **zero-polling event-driven `Win32TrayBus`** (`RegisterWaitForSingleObject` PID exit watcher + `Win32AppBridge.enum_processes()` + `GLib.Mutex`), `CM_DEVCAP_SURPRISEREMOVALOK` (`0x80U`) fail-closed ejector guard, Recycle Bin `DateDeleted` + `SHChangeNotifyRegister`, `StatusNotifierHost` Menu/SecondaryActivate/Scroll fallback, `DesktopThemeDbusService.get_font_scale_factor()`, KDE Plasma 6 DND, `BrightnessControl` `DBusCallFlags.NO_AUTO_START` + FreeBSD hardware backlight fallback, ConsoleKit2 `PrepareForSleep`/`Unlock`/`CloseSession` + ordered DE/WM logout cascade, `VariantType("(b)")` validation, and `IPlatformRuntime.http_get_file_sync`. |
| **`2.9`** | `2026-12-31` | Sergio Melas | **`MOC-0.8.0-RC1-SYNC-001` (`V0.8.0` RC1 As-Built Closure — `984/984` `100.0%` Frozen + Planned `V0.8.1` RC2 Cinnamon/Muffin Wire Contract):** Added Zone 1 `TrayMosaicDockItem` + `TrayPopupWindow`, `EjectorDockItem.notify_eject_failed()` error toast (`FAT 6.9`), cross-OS atomic `http_get_file_sync`, Windows `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` Autostart GC (`FAT 15.4`/`15.6`), and added `§3.4b` + `§3.6` column specifying the `org.wayplank.CinnamonBridge` D-Bus protocol and `org.Cinnamon.ReloadXlet` lifecycle symmetrically alongside KWin (`§3.2`), Mutter (`§3.3`), Labwc (`§3.4`), and Windows (`§3.5`) for `V0.8.1` RC2 (Issue `#50`, zero RC1 code edits). |

> [!IMPORTANT]
> **THE SYSTEM BUS & AGNOSTIC TRANSLATOR PRIME DIRECTIVE:**  
> 1. **Identify Once in `ApplicationIdentity`, Broadcast Everywhere:** Every window is identified **exactly once** upon creation (`on_window_opened` / `scan_initial_windows`) inside `ApplicationIdentity`, locked immutably for the lifetime of `window.Id`, and removed strictly upon destruction (`on_window_closed`). No consumer (`WindowManager`, `ApplicationDiscovery`, `ApplicationDockItem`, `MprisDockItem`) may ever re-search or overwrite an already-identified window.
> 2. **Translate Every Wire Payload South of `hal/Interfaces/` (`MOC-0.7.2-HAL-001` Rule of Iron):** UI widgets, core services, and docklets in `src/` and `lib/` must **never** open `GLib.DBusConnection` handles, unpack raw D-Bus `GLib.Variant` wire tuples (`'(sa{sv})'`), mount GVFS `trash:///` URIs, instantiate `GLib.VolumeMonitor`, spawn hardcoded `kcmshell6`/`gnome-control-center` CLI commands, or invoke Win32 COM/WinRT APIs. Every wire message and kernel file is unpacked inside `hal/{Freedesktop,Linux,Windows}/` and translated into pure Vala domain structs and enums before crossing `hal/Interfaces/`.

```mermaid
flowchart TD
    subgraph ZONE1 ["🎨 ZONE 1: 100% Bus- & OS-Agnostic Portable Core (src/ + lib/ + vapi/core/)"]
        direction LR
        ID_CORE["ApplicationIdentity & WindowManager — Single-Pass Identity Lock & Chrome:Profile Tooltips"];
        UI_CORE["DockController • SystemTheme • ApplicationDockItemProvider • DockRenderer • PreferencesWindow"];
        DOCKLETS_UI["18 Pure Cairo/GTK Docklets — Applications • WorldClock • Mpris • Battery • Session • DND • Volume • Brightness • Network • CPU • Trash • Ejector • Screenshot • Weather"];
    end

    subgraph ZONE2 ["🔀 ZONE 2: Agnostic Bus, Telemetry & Runtime Translators (hal/Interfaces/ — Frozen v0.7.2)"]
        direction LR
        IBUS["IBusBackend • ITrayBus (TrayItemInfo • TrayMenuNode)"];
        ITELEM["ISystemTelemetry & IPlatformRuntime: IBattery • ISessionPower • IAudio • IBrightness • INetwork • ICpuMemory • ITrash • IEjector • IScreenshot • DesktopUtilityKind"];
    end

    subgraph ZONE3_FDO ["🐧😈 ZONE 3A: Shared Linux & BSD Freedesktop Userland (hal/Freedesktop/ — v0.7.2)"]
        direction TB
        DBROKER["DbusBroker — Single Shared Session & System DBusConnection + NameOwnerChanged / PID Cache"];
        DSERV["DockIpcServer • AppMenu id=61 • Mpris • Notification • DesktopTheme • LauncherEntry • StatusNotifierHost • FreedesktopTrash • FreedesktopEjector"];
        DBROKER --> DSERV;
    end

    subgraph ZONE3_KERN ["🐧 / 😈 ZONE 3B & 3C: Unix Kernel Telemetry Plugins"]
        direction TB
        LIN_KERN["🐧 hal/Linux/ (Live): /proc & /sys • LinuxNetworkTelemetry • DDC/CI • PipeWire/ALSA"];
        BSD_KERN["😈 hal/BSD/ (v0.7.4 Live): libprocstat • OpenZFS ARC • libdevstat • hw.acpi • OSS /dev/mixer* • sys/backlight.h • getifaddrs/PF_ROUTE"];
    end

    subgraph ZONE3_WIN ["🪟 ZONE 3D: Native Windows Bus & Telemetry Drivers (hal/Windows/ — v0.7.3+)"]
        direction TB
        WBROKER["Win32BusBroker — Named Pipes • COM Apartment • Win32/GetProcAddress Event Dispatcher"];
        WSERV["NamedPipe DockIpc • UIAutomation Profile • VK_MEDIA_*/GSMTC • FocusAssist • AppsUseLightTheme • ITaskbarList3 • Win32TrayBus • CoreAudio • DXVA2 • SHQueryRecycleBinW • CM_Request_Device_EjectW"];
        WBROKER --> WSERV;
    end

    ID_CORE ==>|"Typed Domain Signals"| IBUS;
    UI_CORE ==>|"Typed Domain Structs"| IBUS;
    DOCKLETS_UI ==>|"Media & DND Intents"| IBUS;
    DOCKLETS_UI ==>|"Typed DTOs & DesktopUtilityKind"| ITELEM;
    IBUS ==>|"Linux / BSD D-Bus"| ZONE3_FDO;
    ITELEM ==>|"Linux / BSD XDG / GVFS"| ZONE3_FDO;
    ITELEM ==>|"Linux /proc & /sys"| LIN_KERN;
    ITELEM ==>|"BSD sysctl (v0.7.4 Live)"| BSD_KERN;
    IBUS ==>|"Win32 / Pipe / GSMTC"| ZONE3_WIN;
    ITELEM ==>|"Win32 / COM / DXVA2"| ZONE3_WIN;
```

### 1.2 Single-Pass Window Identification & Immutable Lock in `ApplicationIdentity`

In `ApplicationIdentity`, window identity resolution is strictly event-driven on window creation and destruction:
- **Window Creation (`on_window_opened` / `scan_initial_windows`):** Resolves `window_browser_profiles[window.Id]`, `window_locked_launcher_uris[window.Id]`, and `window_locked_display_names[window.Id]` **once**, locking them for the entire lifetime of `window.Id`.
- **Window Destruction (`on_window_closed`):** Purges `window.Id` from all identity maps.
- **Downstream Consumers (`WindowManager`, `ApplicationDiscovery`, `ApplicationDockItem`, `MprisDockItem`):** Read the locked identity in `O(1)` via `ApplicationIdentity.get_locked_window_launcher_uri()`, `ApplicationIdentity.get_locked_window_display_name()`, and `ApplicationIdentity.get_identity_for_pid_or_bus()`.

### 1.3 Strict Wire-Free Translator Boundary (`Zero D-Bus / Variant / GVFS / POSIX Above hal/Interfaces/`)

In **Public Beta 3 (`v0.7.2`)**, all Session/System bus, storage-monitor, and runtime communication is consolidated behind `IBusBackend`, `ISystemTelemetry`, and `IPlatformRuntime` so that:
- On Linux/BSD, only **one shared Session `DBusConnection`** and **one shared System `DBusConnection`** exist per process (`DbusBroker`).
- On Windows (`v0.7.3`), only **one shared `Win32BusBroker`** (managing the STA/MTA COM apartment, event hooks, and Named Pipe RPC listener) exists per process.
- **Zero wire types (`GLib.Variant` tuples, `DBusConnection`, `UnixFDList`, `VolumeMonitor`, `trash:///`)** cross into `hal/Interfaces/`, `src/`, or `lib/`.

---

## 2. The Agnostic Bus, Telemetry & Runtime Translators (`hal/Interfaces/`)

The Zone 1 Core hooks into Zone 2 exclusively through pure, OS-blind Vala translator interfaces and normalized structs:

1. **`IDockIpcServer` & `IDockIpcTarget` (External Dock Automation RPC Translator):**
   - Replaces `lib/DBusManager.vala` and `lib/DBus/{Client,Interfaces}.vala`. `DockController` implements `IDockIpcTarget` (`add_item`, `remove_item`, `get_item_count`, `get_persistent_uris`, `get_transient_uris`, `get_item_hover_coords`).
   - Translated to `/net/launchpad/plank/dock1` (`net.launchpad.plank.Items`) D-Bus RPC on Freedesktop and `\\.\pipe\WayPlank_<SID>` Named Pipe RPC on Windows.
2. **`IAppMenuBus` (Browser Profile & Application Menu Translator):**
   - Signal: `menu_profile_discovered (int pid, string window_or_menu_token, string profile_display_name)`
   - Method: `resolve_window_browser_profile (WindowInfo w) -> string?`
   - Translates `com.canonical.dbusmenu` (`id=61`) + `/proc/<pid>/fd` + `Local State` on Linux and `UIAutomation` / `HWND` + `%LOCALAPPDATA%\...\Local State` on Windows into a clean profile display string (`Chrome:<ProfileName>`).
3. **`IMediaController` (Event-Driven Media Transport & Player Translator):**
   - Struct: `MediaPlayerSnapshot` (`player_id`, `bus_or_app_id`, `pid`, `identity_name`, `track_title`, `artist`, `art_pixbuf_or_uri`, `is_playing`, `can_next`, `can_prev`).
   - Signals: `players_changed (Gee.List<MediaPlayerSnapshot>)`, `active_player_updated (MediaPlayerSnapshot)`.
   - Methods: `play_pause (player_id)`, `next_track (player_id)`, `previous_track (player_id)`, `raise_player (player_id)`.
4. **`INotificationBus` (Do Not Disturb & Desktop Toast Translator):**
   - Signal: `dnd_state_changed (bool inhibited)`
   - Methods: `set_dnd_inhibited (bool inhibit) -> bool`, `get_dnd_inhibited () -> bool`, `send_toast (string title, string body, string icon_name)` *(replaces `notify-send` spawns in `EjectorDockItem` / `ScreenshotDockItem`)*.
5. **`IDesktopThemeBus` *(Replaces Freedesktop-Biased `IPortalThemeBus`)*:**
   - Signal: `color_scheme_changed (bool prefer_dark)`
   - Method: `prefers_dark_scheme () -> bool`, `get_desktop_font_scale () -> double`
   - Consumed by `SystemTheme` and `DockRenderer` (translating XDG Portal `color-scheme` + GNOME/Pantheon GSettings + `kdeglobals` + KDE `kcmfonts` `forceFontDPI` (`dpi/96.0`) on Freedesktop vs Registry `AppsUseLightTheme` + `WM_SETTINGCHANGE` on Windows).
6. **`ILauncherBadgeBus` & `ILauncherBadgeClient` *(Replaces `UnityClient` `GLib.Variant` Leak)*:**
   - Struct: `LauncherBadgeState` (`launcher_uri`, `count`, `count_visible`, `progress`, `progress_visible`, `urgent`).
   - Signal: `badge_state_changed (string sender_id, LauncherBadgeState state)`, `sender_vanished (string sender_id)`.
   - `ApplicationDockItemProvider` implements `ILauncherBadgeClient` receiving pre-unpacked `LauncherBadgeState` — **zero `'(sa{sv})'` `GLib.Variant` unpacking in `lib/`** (with KDE DND `Inhibited` state suppressing launcher badges on Plasma).
7. **`ISystemTelemetry` (9 Pure Hardware, Storage & Session Providers for the 18 Built-in Docklets):**
   - `ISessionPowerProvider` (`SessionDockItem` + `SessionWindow` 3×3 power actions & `can_hibernate` / `can_hybrid_sleep` / `can_reboot_to_firmware` flags).
   - `IBatteryProvider`, `IAudioProvider`, `IBrightnessProvider` *(Zone 1 `PreferencesWindow` & `PreferencesDockItem` honor `IBrightnessProvider.is_available()` symmetrically with `PlatformCapabilities.supports_system_tray` — disabling the Brightness toggle when no backlight/DDC-CI hardware exists while keeping `BrightnessDockItem.is_valid() == true` so an active docklet's right-click menu never bricks on monitor hot-unplug)*, `INetworkProvider` (including `NetworkInterfaceInfo` / `list_interfaces_sync()` for multi-interface priority & 64-bit RX/TX byte counters), `ICpuMemoryProvider`, `IScreenshotProvider`.
   - **`ITrashProvider`** (`TrashItemInfo` struct: `id`, `display_name`, `original_path`, `deletion_date`, `is_directory`; `trash_changed ()`, `get_item_count ()`, `list_items ()`, `move_uri_to_trash (uri)`, `restore_item (id)`, `empty_trash ()`, `open_trash_ui ()` — eliminates GVFS `trash:///`, `~/.local/share/Trash`, and `file.trash()` from `TrashDockItem.vala`).
   - **`IEjectorProvider`** (`RemovableDriveInfo` struct: `id`, `display_name`, `icon_name`, `mount_label`, `can_eject`; `drives_changed ()`, `get_removable_drives ()`, `eject_drive (id)`, `eject_all ()` — eliminates `GLib.VolumeMonitor` and `/media`/`/run/media`/`/mnt` from `EjectorDockItem.vala`).
8. **`IPlatformRuntime` (OS Lifecycle, Desktop Utilities, Safe Argv, HTTP & Archive Translator):**
   - `open_system_utility (DesktopUtilityKind)` where `DesktopUtilityKind = { DATE_TIME_SETTINGS, CALENDAR, SYSTEM_MONITOR, NOTIFICATION_SETTINGS, POWER_SETTINGS, DISPLAY_SETTINGS, NETWORK_SETTINGS, SOUND_SETTINGS }` *(eliminates hardcoded `kcmshell6` / `gnome-control-center` / `xfce4-*` strings across 8 docklets/windows; on Freedesktop uses a 3-phase standalone-first cascade — Phase 1 active-DE & cross-DE standalone applets with cached `QT_QPA_PLATFORM=offscreen kcmshell6 --list` probing and GNOME-only `gnome-control-center` guarding → Phase 2 `kernel_runtime.open_system_utility()` for OS-native applets like FreeBSD `dsbmixer`/Wi-Fi-guarded `wifimgr` → Phase 3 standalone fallback KCMs such as `kcmshell6 kcm_netpref` and last-resort `systemsettings`/`xfce4-settings-manager`)*.
   - `parse_command_argv (string cmdline) -> string[]` *(preserves Windows `\` path separators unlike POSIX `GLib.Shell.parse_argv`)*.
   - `http_get_sync (url, timeout_sec)`, `http_get_file_sync (url, timeout_sec, dest_path)` *(binary satellite PNG download with atomic rename & HTTP 200 verification — see [`WEATHER_ATLAS_ENGINE.md`](WEATHER_ATLAS_ENGINE.md))*, `open_uri (uri)`, `extract_archive (archive_path, dest_dir)` *(used by `Weather*`, `WeatherMapWindow`, `WorldClockWindow` multi-server failover & `ThemeManager`)*.
   - `validate_keyfile_isolated (path)` *(isolates `fork()`/`waitpid()` on Linux vs `CreateProcessW("--validate-latch")` on Windows)*.
   - `get/set_autostart_enabled (bool)`, `replace_running_instances ()`, `get_current_pid ()`, `set_process_title (title)`, `termination_requested ()`, `system_resumed ()`.
9. **`ITrayBus` (System Tray Translator — `hal/Interfaces/ITrayBus.vala`, `MOC-0.7.4-TRAY-002`):**
   - Pure DTOs: `TrayItemInfo` (`id`, `title`, `tooltip`, `status`, `icon_name`, `icon_theme_path`, `icon_pixbuf`, `has_menu`, `item_is_menu`, `attention_icon_name`, `attention_pixbuf`, `overlay_icon_name`, `overlay_pixbuf`) and `TrayMenuNode` (hierarchical menu items, separators, checkboxes, radios, icons, disabled/hidden state).
   - Signals & Lifecycle: `start ()` / `stop ()` (lazy activation — `0%` CPU when `ShowTray == false`), `item_added`, `item_updated`, `item_removed`, `activate`, `secondary_activate`, `scroll`, `fetch_menu_async`, `activate_menu_item`, `menu_about_to_show`.
   - Backed by **`StatusNotifierHost`** (`hal/Freedesktop/Dbus/StatusNotifierHost.vala` — `org.kde.StatusNotifierWatcher` / `StatusNotifierItem` / `com.canonical.dbusmenu`, bounded `350 ms` timeout & `Cancellable` teardown) on Linux & FreeBSD, and **`Win32TrayBus`** (`hal/Windows/Bus/Win32TrayBus.vala` — lightweight background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows`) on Windows.

### 2.1 Normative Wire-to-Domain Payload Translation Matrix

| Southbound Wire / OS Format (Forbidden in `src/`, `lib/`, `hal/Interfaces/`) | Southbound Driver Unpacker (`hal/*`) | Translated Northbound Domain Payload (`hal/Interfaces/`) |
| :--- | :--- | :--- |
| D-Bus `com.canonical.Unity.LauncherEntry.Update` `Variant` tuple `'(sa{sv})'` | `LauncherEntryDbusService` / `Win32TaskbarBadgeHook` | `struct LauncherBadgeState { launcher_uri, count, count_visible, progress, progress_visible, urgent }` |
| D-Bus `org.freedesktop.portal.Settings.SettingChanged` `('org.freedesktop.appearance', 'color-scheme', <uint32>)` | `DesktopThemeDbusService` / `Win32ThemeWatcher` | `IDesktopThemeBus.color_scheme_changed (bool prefer_dark)` |
| D-Bus `org.mpris.MediaPlayer2.Player` `Metadata` `a{sv}` (`xesam:title`, `xesam:artist`, `mpris:artUrl`) | `MprisDbusService` / `Win32MediaController` | `struct MediaPlayerSnapshot` |
| D-Bus `com.canonical.dbusmenu.GetLayout(61)` `(u(ia{sv}av))` + `Local State` JSON | `AppMenuDbusService` / `Win32AppMenuBus` | `IAppMenuBus.menu_profile_discovered (int pid, string token, string profile_name)` |
| GVFS `File.new_for_uri("trash:///")`, `~/.local/share/Trash/info/*.trashinfo`, `file.trash()` | `FreedesktopTrashProvider` / `Win32RecycleBinProvider` | `ITrashProvider` + `struct TrashItemInfo` |
| GIO `VolumeMonitor.get()`, `GMount`, `/media` / `/run/media` / `/mnt` filter | `FreedesktopEjectorProvider` / `Win32RemovableDriveProvider` | `IEjectorProvider` + `struct RemovableDriveInfo` |
| D-Bus `org.kde.StatusNotifierWatcher` / `StatusNotifierItem` / `com.canonical.dbusmenu` | `StatusNotifierHost` / `Win32TrayBus` | `ITrayBus` (`TrayItemInfo`, `TrayMenuNode`) |
| CLI spawns `kcmshell6 kcm_pulseaudio`, `gnome-control-center sound`, `pavucontrol-qt`, `dsbmixer`, etc. | `FreedesktopPlatformRuntime` + `Linux`/`BsdPlatformRuntime` / `Win32PlatformRuntime` | `IPlatformRuntime.open_system_utility (DesktopUtilityKind)` |

---

## 3. Compositor Scene-Graph, Geometry & Positioning Data-Path Buses (KWin JS, GNOME Shell Extension, Labwc Wire & Windows DWM/WinEventHook)

### 3.1 Why WayPlank Needs a Compositor Geometry Bus (Wayland Coordinate Blindness vs Windows)

Under X11, any client could query global screen coordinates `(x, y, width, height)` of foreign windows or move its own popup windows via `XMoveResizeWindow`. Under the **Wayland security model**, a standard GTK3 client (`wayplank`) is **completely isolated from global scene-graph coordinates**:
1. **No Foreign Window Coordinates for Intellihide / Dodge (`HideManager`):** Wayland clients cannot read the `(x, y, width, height)` rectangles of other desktop windows to test whether an active, maximized, or fullscreen window overlaps `PositionManager.get_dock_window_region()`.
2. **No Global Surface Positioning on Mutter (`PositionManager` & Floating Popups):** On compositors that do not implement `zwlr_layer_shell_v1` (**GNOME Shell / Mutter**), calling `Gtk.Window.move(x, y)` from the client is ignored by the compositor—meaning `DockWindow` and all floating popups (`HoverWindow`, `FolderMenuWindow`, `WindowCardsWindow`, `PoofWindow`) cannot position themselves without an in-compositor agent.
3. **No Direct Foreign Framebuffer Access (`WindowCardsWindow`):** Capturing live window thumbnails requires negotiating authenticated compositor pipes or shared-memory buffers.

Therefore, the southbound **Compositor Geometry Bus** bridges the compositor's internal window tree into the **Agnostic Boundary Translator (`IDockShell`, `IWindowBackend`, `IThumbnailProvider`)**:

```mermaid
flowchart TD
    subgraph ZONE1_GEO ["🎯 ZONE 1: Agnostic Geometry & State Consumers (lib/)"]
        direction LR
        PM["PositionManager & DockWindow — Dock Anchoring, Struts, Input Region & Popups"];
        HM["HideManager — Intellihide, Dodge, FullscreenInhibit & Show Desktop"];
        WM["WindowManager & PoofWindow — WindowInfo, Stacking & VSync 3-Beat Unpin"];
        WC["WindowCardsWindow — Live Multi-Window Preview Cards"];
    end

    subgraph ZONE2_GEO ["🔀 ZONE 2: Agnostic Geometry & Window Translators (hal/Interfaces/ — Frozen v0.7.2)"]
        IFACE_GEO["IDockShell (PopupSurfaceKind • apply_input_region • place_transient_overlay) • IWindowBackend (WindowInfo) • IThumbnailProvider (Gdk.Pixbuf)"];
    end

    subgraph KWIN_PATH ["🟢 KDE Plasma 6 Data-Path (DbusBroker + In-KWin JS)"]
        KWIN_JS["Injected KWin ECMAScript — workspace.windowList, client.frameGeometry, captionChanged"];
        KWIN_DBUS["Session D-Bus: org.wayplank.KWinBridge (>=50ms Debounce) + ScreenShot2 Pipe + PlasmaShell.editMode"];
        KWIN_JS <--> KWIN_DBUS;
    end

    subgraph MUTTER_PATH ["🔵 GNOME Shell Data-Path (DbusBroker + Companion Extension v5)"]
        GNOME_EXT["wayplank-bridge@wayplank.org — get_window_actors, move_resize_frame, affectsStruts, Clutter Capture"];
        GNOME_DBUS["Session D-Bus: org.wayplank.GnomeBridge — PositionDock, PositionHover, GetWindows, WindowsChanged"];
        GNOME_EXT <--> GNOME_DBUS;
    end

    subgraph LABWC_PATH ["🟣 Labwc / wlroots Data-Path (Wayland Wire Socket)"]
        WLR_WIRE["zwlr_foreign_toplevel_management_v1 + zwlr_layer_shell_v1 — Margins, Exclusive Zone & /proc PID Resolver"];
    end

    subgraph MUFFIN_PATH ["🌿 Cinnamon / Muffin Data-Path (Planned V0.8.1 RC2 — #50)"]
        MUFFIN_EXT["wayplank-bridge@wayplank.org GJS — Meta.get_window_actors, Meta.later_add(BEFORE_REDRAW), addChrome, Meta.ShapedTexture"];
        MUFFIN_DBUS["Session D-Bus: org.wayplank.CinnamonBridge + org.Cinnamon.ReloadXlet"];
        MUFFIN_EXT <--> MUFFIN_DBUS;
    end

    subgraph WIN32_PATH ["🪟 Windows 7 ⟷ 11+ Data-Path (v0.7.3 Pure Win32 + Dynamic DWM)"]
        WIN_HOOK["SetWinEventHook OUTOFCONTEXT — CREATE / DESTROY / FOREGROUND / NAMECHANGE / LOCATIONCHANGE >=50ms"];
        WIN_DWM["GetWindowRect + GetProcAddress(DwmGetWindowAttribute) + SetWindowPos + SHAppBarMessage + PrintWindow"];
        WIN_HOOK <--> WIN_DWM;
    end

    PM ==> IFACE_GEO;
    HM ==> IFACE_GEO;
    WM ==> IFACE_GEO;
    WC ==> IFACE_GEO;
    IFACE_GEO ==>|"KDE Plasma 6"| KWIN_DBUS;
    IFACE_GEO ==>|"GNOME Shell"| GNOME_DBUS;
    IFACE_GEO ==>|"Labwc / wlroots"| WLR_WIRE;
    IFACE_GEO -.->|"Cinnamon Wayland (Planned V0.8.1 RC2)"| MUFFIN_DBUS;
    IFACE_GEO ==>|"Windows 7 ⟷ 11+ — v0.7.3"| WIN_HOOK;
```

---

### 3.2 KDE Plasma 6 Data-Path: In-Compositor KWin ECMAScript (`KWinBridge.vala` ⟷ `org.wayplank.KWinBridge`)

On KDE Plasma 6 (Wayland), KWin supports `zwlr_layer_shell_v1` for anchoring `DockWindow`, `HoverWindow`, `FolderMenuWindow`, and `WindowCardsWindow`, **but restricts global window coordinates `(x, y, width, height)` and foreign window actions to KWin's internal scene graph**:

1. **Dynamic Script Injection (`org.kde.kwin.Scripting`):**
   - At startup, `KWinBridge.vala` writes a compact ECMAScript file and registers it with KWin via `org.kde.kwin.Scripting.loadScript` and `Script.run`, while exporting `org.wayplank.KWinBridge` (`/org/wayplank/KWinBridge`) on `DbusBroker.session`.
2. **Real-Time Scene-Graph & Coordinate Extraction inside KWin JS:**
   - Inside KWin, the JS script iterates `workspace.windowList()` and reads `client.frameGeometry` (`x, y, width, height`), `client.internalId` (UUID), `client.pid`, `client.resourceClass`, `client.desktopFileName`, `client.caption`, `client.minimized`, `client.fullScreen`, `client.active`, `client.demandsAttention`, and `client.desktops`.
   - Every window geometry/focus/state signal (`frameGeometryChanged`, `activeChanged`, `minimizedChanged`, `fullScreenChanged`, `demandsAttentionChanged`, `window.captionChanged`) triggers a **≥ 50 ms debounced** intersection check (`rectsIntersect(client.frameGeometry, dockRect)`) and pushes normalized `WindowInfo` records + intersection booleans (`0.0%` idle CPU polling).
3. **Transient Overlay Positioning (`IDockShell.place_transient_overlay`):**
   - When an icon is unpinned, `LayerShellDockShell` arms a one-shot listener inside KWin JS (`PositionHover("WayPlank Poof", x, y)`) via `SurfaceCoordinateService` so KWin places `PoofWindow` at `(x, y)` before revealing `Opacity = 1.0`.
4. **KDE Plasma Edit Mode Coexistence (`org.kde.PlasmaShell.editMode` — Issue #27):**
   - Subscribes to `PropertiesChanged` on `org.kde.plasmashell`: on `Super + D` (`editMode == false`), keeps the dock visible; in Desktop/Panel **Edit Mode** (`editMode == true`), sets `fullscreen_window_intersects = true` so `HideManager` hides the dock cleanly.
5. **Authenticated Raw Pipe Thumbnail Capture (`org.kde.KWin.ScreenShot2`):**
   - `KWinThumbnailService.vala` passes a pipe write FD (`GLib.UnixFDList`) to `ScreenShot2.CaptureWindow` and converts BGRA → RGBA on a worker thread with mandatory `buffer[i + 3] = 255`.

---

### 3.3 GNOME Shell Data-Path: Companion JS Extension (`wayplank-bridge@wayplank.org` ⟷ `org.wayplank.GnomeBridge`)

On GNOME Shell (Mutter 45–48+), the companion extension **`wayplank-bridge@wayplank.org` (`v5`)** provides both scene-graph events and global surface placement behind `IDockShell` and `IWindowBackend`:

1. **Dock Surface Placement & Synthetic Strut Negotiation (`PositionDock`):**
   - Anchors strictly to physical **`monitor_geometry`** (`monGeo`, applying `Main.panel.height` on `TOP` — **never** `work_area`), calls `meta_window.move_resize_frame(true, x, y, width, height)`, and manages the `affectsStruts: true` chrome actor behind a **3-way idempotence guard** (`_lastReserve`, `_lastThickness`, `_lastPos`).
2. **Global Popup & Overlay Placement (`PositionHover`):**
   - Matches `HoverWindow`, `FolderMenuWindow`, `WindowCardsWindow`, and `PoofWindow` by **exact window title equality (`win.get_title() === title`)**, elevates above normal windows, hides from the window list, and calls `win.move_frame(true, x, y)`.
3. **Scene-Graph Extraction (`GetWindows` & `WindowsChanged`):**
   - Pushes `WindowsChanged` signals on window/workspace/title/urgent changes, populating `WindowInfo` (including monotonic `minimizedSequence`).
4. **Live Actor Texture Thumbnail Capture (`CaptureWindowPreview`):**
   - Writes `/dev/shm/wayplank_thumb_<id>.png` (`RAM tmpfs`), loaded into `Gdk.Pixbuf` and immediately `unlink()`ed.

---

### 3.4 Labwc / wlroots Data-Path: Direct Wayland Wire Protocol (`zwlr_foreign_toplevel_management_v1` & `gtk-layer-shell`)

- **Dock & Popup Positioning (`LayerShellDockShell`):** Uses `gtk-layer-shell` anchors, margins, and `set_exclusive_zone(thickness)`.
- **Window State Stream (`wlr-toplevel-bridge.c`):** Streams `title`, `app_id`, `activated`, `minimized`, `maximized`, and `fullscreen`, filtering multi-monitor `any_window_intersects` checks strictly to the dock's `wl_output` (`dock_output`); `LabwcBackend.handle_system_resume()` immediately refreshes window state on `system_resumed`.
- **Capabilities & Compensation:** Resolves `PID` via `LinuxProcessInspector`/`BsdProcessInspector`, gates overlap checks on `t->active` / `dock_output`, enables `supports_live_thumbnails = true` on Labwc/wlroots `0.20+` (`WlrootsThumbnailService` + `ext-capture-bridge.c` via `ext-image-copy-capture-v1` with `frame_transform` upright pixel rotation, `#43`; `false` fallback on `< 0.20`), and sets `supports_poof_overlay = false` in `PlatformCapabilities`.

---

### 3.4b Cinnamon / Muffin Wayland Data-Path (Planned `V0.8.1` RC2): Companion GJS Extension (`wayplank-bridge@wayplank.org` ⟷ `org.wayplank.CinnamonBridge`)

Specified for **`V0.8.1` / RC2** (Issue `#50`; compositor architecture & safety invariants in [`HAL_COMPOSITORS.md §3.2`](HAL_COMPOSITORS.md#32-cinnamon--muffin-wayland-design-before-build-blueprint-v081--rc2-target--issue-50)), the Cinnamon Wayland companion GJS extension deploys to `~/.local/share/cinnamon/extensions/wayplank-bridge@wayplank.org/`, activates via GSettings `org.cinnamon` `enabled-extensions` + `org.Cinnamon.ReloadXlet("wayplank-bridge@wayplank.org", "EXTENSION")`, and exports `/org/wayplank/CinnamonBridge` on session D-Bus name `org.wayplank.CinnamonBridge` strictly via `DbusBroker` (Firewall Gate 7 compliant):

| D-Bus Member (`org.wayplank.CinnamonBridge`) | Signature | Behavior on Cinnamon / Muffin Wayland (`cinnamon-6.6+` / `muffin-6.6+`) |
| :--- | :--- | :--- |
| **`GetWindows()`** | `→ (s json)` | Enumerates `Meta.get_window_actors(global.display)` excluding exact-classified internal WayPlank surfaces, returning normalized JSON (`id`, `pid`, `wm_class`, `wm_class_instance`, `gtk_app_id`, `title`, `x`, `y`, `w`, `h`, `minimized`, `active`, `maximized`, `fullscreen`, `urgent`, `monitor`, `workspace`, `current_workspace`, `is_dialog`, `skip_taskbar`). |
| **`PerformAction(id, action)`** | `(s, i) → (b)` | Dispatches `ACTIVATE` (`activate_with_workspace`), `TOGGLE`, `MINIMIZE`, `MAXIMIZE`, `RESTORE`, `CLOSE` (`win.delete(global.get_current_time())`). |
| **`ToggleShowDesktop()`** | `→ (b)` | Invokes `global.workspace_manager.toggle_desktop(global.get_current_time())`. |
| **`PositionDockFor(dock_key, x, y, w, h)`** | `(s, i, i, i, i) → (b)` | Moves/resizes mapped `wayplank` (`dock1`–`dock4`) via `win.move_resize_frame(false, x, y, w, h)` inside `Meta.later_add(Meta.LaterType.BEFORE_REDRAW, ...)`, enforcing `make_above()` and `stick()`. |
| **`PositionHoverFor(pid, kind, x, y, w, h)`** | `(i, s, i, i, i, i) → (b)` | Positions `wayplank-hover`, `wayplank-folder-menu`, `wayplank-hover-cards`, and `wayplank-poof` strictly when mapped and exact-classified. |
| **`SetReserveSpaceFor(dock_key, enabled, thickness, pos, mon_x, mon_y, mon_w, mon_h)`** | `(s, b, i, i, i, i, i, i) → (b)` | 3-way idempotent synthetic `Clutter.Actor` strut via `Main.layoutManager.addChrome(actor, { affectsStruts: true, affectsInputRegion: false })` anchored strictly to physical `Main.layoutManager.monitors[idx]` (accounting for 4-edge Cinnamon panels via `Main.panelManager.panels`). |
| **`ReleaseDock(dock_key)`** | `(s) → (b)` | Destroys the synthetic strut actor for `dock_key` (`Close This Dock` / `Delete This Dock` / clean shutdown). |
| **`CaptureWindow(id, dest_path)`** | `(s, s) → (b)` | Non-focus-stealing live RGBA capture via `meta_window_actor_get_texture(actor)` → `Meta.ShapedTexture.get_image(clip)` to `$XDG_RUNTIME_DIR` PNG (decoded in RAM by `DrawingService.load_png_pixbuf_fast()`). |
| **`WindowsChanged`** *(signal)* | `()` | Coalesced `50 ms` debounced signal on window open/close/focus/minimize/title/workspace/geometry changes. |

---

### 3.5 Windows 7 ⟷ 11+ Data-Path (`v0.7.3`): Pure Baseline `Win32` + Dynamic `GetProcAddress(DWM)` Scene-Graph Bus (`hal/Windows/`)

Because WayPlank renders **100% of its dock graphics, parabolic zoom, 35 visual effects, badges, tooltips, folder drawers, and preview cards in software via Cairo**, `hal/Windows/` requires **zero version-locked UI frameworks** (no WPF, no UWP XAML, no WinUI 3), running a single `wayplank.exe` binary unmodified across **`Windows 7 ⟷ 11+ & Future Windows`** via baseline Win32 APIs + dynamic `GetProcAddress`:

1. **Event-Driven Scene-Graph Push Bus (`SetWinEventHook` with `WINEVENT_OUTOFCONTEXT | WINEVENT_SKIPOWNPROCESS`):**
   - Subscribes to `EVENT_OBJECT_CREATE`/`DESTROY`/`SHOW`/`HIDE`, `EVENT_SYSTEM_FOREGROUND`, `EVENT_OBJECT_NAMECHANGE`, `EVENT_SYSTEM_MINIMIZESTART`/`END`, and `EVENT_OBJECT_LOCATIONCHANGE` (≥ 50 ms debounce).
2. **Exact Visible Window Bounds (`GetWindowRect` + Dynamic `GetProcAddress("DwmGetWindowAttribute")`):**
   - Queries `DWMWA_EXTENDED_FRAME_BOUNDS` (`9`) to strip the invisible 7 px DWM shadow border on Windows 8/10/11+, falling back to `GetWindowRect` on classic themes.
3. **Dock, Input Region & Struts (`Win32Shell` → `IDockShell`):**
   - Maps `apply_input_region` to `SetWindowRgn` / `WM_NCHITTEST -> HTTRANSPARENT` on `WS_EX_LAYERED | WS_EX_TOOLWINDOW | WS_EX_TOPMOST`, `update_exclusive_zone` to `SHAppBarMessage(ABM_NEW / ABM_SETPOS)` (3-way idempotent), and `position_popup_surface` / `place_transient_overlay` to `SetWindowPos(HWND_TOPMOST, x, y, ..., SWP_NOACTIVATE)`.
4. **Live Window Thumbnails (`Win32ThumbnailProvider` → `IThumbnailProvider`):**
   - `PrintWindow(hwnd, hdcMem, PW_RENDERFULLCONTENT)` with fallback to `PrintWindow(..., 0)` / `BitBlt` and `alpha = 255` enforcement.

---

### 3.6 5-Way Compositor Geometry & Positioning Data-Path Matrix

| Translator Operation (`hal/Interfaces/`) | KDE Plasma 6 (`KWinBridge` JS + D-Bus) | GNOME Shell (`wayplank-bridge` JS + D-Bus) | Labwc / wlroots (Wayland Wire Socket) | Cinnamon / Muffin *(Planned `V0.8.1` RC2 — `#50`)* | Windows `7 ⟷ 11+` (`v0.7.3` Pure Win32 + Dynamic `DWM`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`IDockShell.configure_dock_geometry`** | `gtk-layer-shell` (`TOP` layer + edge anchors) | Extension `PositionDock()` (`move_resize_frame` on `monitor_geometry`) | `gtk-layer-shell` (`TOP` layer + edge anchors) | Extension `PositionDockFor()` (`move_resize_frame` via `Meta.later_add(BEFORE_REDRAW)`) | `SetWindowPos(HWND_TOPMOST, x, y, w, h, SWP_NOACTIVATE)` |
| **`IDockShell.update_exclusive_zone`** | `gtk_layer_shell_set_exclusive_zone(thickness)` | Extension `Main.layoutManager.addChrome({ affectsStruts: true })` | `gtk_layer_shell_set_exclusive_zone(thickness)` | Extension `Main.layoutManager.addChrome({ affectsStruts: true })` + 4-edge `Main.panelManager.panels` offset | `SHAppBarMessage(ABM_NEW / ABM_SETPOS)` |
| **`IDockShell.apply_input_region` (`#34`)** | `window.input_shape_combine_region(region)` | `window.input_shape_combine_region(region)` | `window.input_shape_combine_region(region)` | `window.input_shape_combine_region(region)` | `SetWindowRgn` + `WM_NCHITTEST` (`HTTRANSPARENT`) |
| **`IDockShell.position_popup_surface` & `place_transient_overlay`** | `gtk-layer-shell` margins + `PositionHover` (`PoofWindow` VSync 3-Beat) | Extension `PositionHover(exact_title, x, y)` (`move_frame`) | `gtk-layer-shell` edge anchors + margins (`supports_poof_overlay = false`) | Extension `PositionHoverFor(pid, kind, x, y, w, h)` (`move_frame` on mapped exact-classified surface) | `SetWindowPos(popup_hwnd, HWND_TOPMOST, x, y, ...)` |
| **`IWindowBackend` Foreign Window Rect** | KWin JS `client.frameGeometry` | Extension JS `win.get_frame_rect()` | Output-scoped (`dock_output`) approximation (`t->active`) | Extension GJS `Meta.get_window_actors` → `win.get_frame_rect()` | `DwmGetWindowAttribute(DWMWA_EXTENDED_FRAME_BOUNDS)` / `GetWindowRect` |
| **`IThumbnailProvider` Live Capture** | `org.kde.KWin.ScreenShot2` UNIX pipe (`alpha = 255`) | Extension `CaptureWindowPreview` via `/dev/shm/*.png` | On-demand `wl_shm` via `ext-image-copy-capture-v1` (+ `frame_transform` upright rotation) on Labwc/wlroots `0.20+` (`#43`; icon cards on `< 0.20`) | Extension `CaptureWindow()` via `Meta.ShapedTexture.get_image()` → `$XDG_RUNTIME_DIR` PNG (`load_png_pixbuf_fast()`) | `PrintWindow(PW_RENDERFULLCONTENT)` / `BitBlt` (`alpha = 255`) |

---

## 4. Driver 1: Freedesktop `D-Bus` & Linux Telemetry Backend (`hal/Freedesktop/` + `hal/Linux/` — Frozen in `v0.7.2`)

```mermaid
flowchart TD
    subgraph ZONE1_CORE ["🎨 ZONE 1: 100% D-Bus/GVFS/POSIX-Free Core (src/ + lib/)"]
        IDENTITY["ApplicationIdentity — Single-Pass Lock"];
        CORE_SVC["DockController • SystemTheme • ApplicationDockItemProvider"];
        DOCKLETS["18 Pure Cairo/GTK Docklets — Applications, WorldClock, Trash, Ejector, Mpris, Battery, Session, DND, Weather"];
    end

    subgraph ZONE2_TRANS ["🔀 ZONE 2: Agnostic Translator Layer (hal/Interfaces/)"]
        TRANS["IDockIpcServer • IAppMenuBus • IMediaController • INotificationBus • IDesktopThemeBus • ILauncherBadgeBus • ISystemTelemetry (ITrash • IEjector) • IPlatformRuntime"];
    end

    subgraph ZONE3_FDO ["🐧😈 ZONE 3A: Shared Linux & BSD Userland (hal/Freedesktop/ — Frozen v0.7.2)"]
        BROKER["DbusBroker — Shared Session & System DBusConnection + NameOwnerChanged / PID Cache"];
        DBUS_SVC["DockIpcServer • AppMenuDbusService (id=61) • MprisDbusService • NotificationDbusService • DesktopThemeDbusService • LauncherEntryDbusService • NetworkManagerDbusService"];
        XDG_SVC["Freedesktop{Trash,Ejector,Screenshot}Provider — Shared across Linux & BSD"];
        DBUS_SVC --> BROKER;
    end

    subgraph ZONE3_KERN_D ["🐧 / 😈 ZONE 3B & 3C: Kernel Telemetry Plugins (hal/Linux/ vs hal/BSD/)"]
        LIN_TEL["🐧 hal/Linux/: Linux{AudioTelemetry,PlatformRuntime} • LinuxCpuMemDiskTelemetry • LinuxBatteryProvider • LinuxNetworkTelemetry"];
        BSD_TEL["😈 hal/BSD/ (v0.7.4 Live): libprocstat • OpenZFS ARC • libdevstat • hw.acpi • OSS /dev/mixer* • sys/backlight.h • getifaddrs/PF_ROUTE"];
    end

    IDENTITY <==>|"Pure Domain Signals"| TRANS;
    CORE_SVC <==>|"Pure Domain Structs"| TRANS;
    DOCKLETS <==>|"Pure Domain DTOs"| TRANS;
    TRANS <==>|"Linux / BSD D-Bus"| DBUS_SVC;
    TRANS <==>|"Linux / BSD XDG"| XDG_SVC;
    TRANS <==>|"Linux Kernel"| LIN_TEL;
    TRANS <==>|"FreeBSD Kernel (v0.7.4)"| BSD_TEL;
```

### 4.1 Shared Connection Pool & `NameOwnerChanged` / PID Cache (`DbusBroker`)
- Opens a single `BusType.SESSION` connection and a single `BusType.SYSTEM` connection for the entire `wayplank` process.
- Subscribes once to `org.freedesktop.DBus.NameOwnerChanged` and caches `unique_bus_name (:1.xxx) <-> unix_pid` via `org.freedesktop.DBus.GetConnectionUnixProcessID`.

### 4.2 Event-Driven Chrome/Chromium Multi-Profile Introspection (`com.canonical.dbusmenu` `id=61` + `Local State`)
Extracted from `ApplicationIdentity.vala` into `hal/Freedesktop/Dbus/AppMenuDbusService.vala` in `v0.7.2`:
1. Listens to `com.canonical.AppMenu.Registrar` and enumerates `/com/canonical/menu/<HEX>` object paths on the browser's unique D-Bus connection (`list_all_chrome_menu_paths()`, sorting menu paths directly in `Gee.ArrayList<string>` without nullable `uint64?` boxed-key maps).
2. Invokes `com.canonical.dbusmenu.GetLayout(61, ...)` and correlates open profile lock/DB descriptors in `/proc/<pid>/fd` with `~/.config/google-chrome/Local State` (`profile.info_cache`), emitting clean profile strings over `IAppMenuBus`.

### 4.3 Complete Audit of Freedesktop D-Bus, XDG & Linux Telemetry Endpoints

| Diffused `v0.7.1.2` Source | Coupling Extracted (`MOC-0.7.2-HAL-001`) | `v0.7.2` Southbound Driver (`hal/`) | Zone 2 Translator (`hal/Interfaces/`) |
| :--- | :--- | :--- | :--- |
| `lib/Services/ApplicationIdentity.vala` | `com.canonical.AppMenu.Registrar`, `dbusmenu` `id=61`, `GetConnectionUnixProcessID` | `Freedesktop/Dbus/AppMenuDbusService.vala` | `IAppMenuBus` |
| `lib/Items/MprisDockItem.vala` | `org.mpris.MediaPlayer2.Player` (`Metadata` `a{sv}`, `PropertiesChanged`) | `Freedesktop/Dbus/MprisDbusService.vala` | `IMediaController` |
| `lib/Items/DoNotDisturbDockItem.vala` | `org.kde.plasmashell`, `org.freedesktop.Notifications`, `dunstctl`/`swaync-client` | `Freedesktop/Dbus/NotificationDbusService.vala` | `INotificationBus` |
| `lib/Services/SystemTheme.vala`, `EnvironmentSettings.vala`, `DockRenderer.vala`, `Theme.vala` | `org.freedesktop.portal.Desktop` (`color-scheme`), GNOME/Pantheon GSettings, `kdeglobals` | `Freedesktop/Dbus/DesktopThemeDbusService.vala` | **`IDesktopThemeBus`** |
| `lib/Services/Unity.vala`, `ApplicationDockItemProvider.vala` | `com.canonical.Unity.LauncherEntry` (`Variant` `'(sa{sv})'`) | `Freedesktop/Dbus/LauncherEntryDbusService.vala` | `ILauncherBadgeBus` (`LauncherBadgeState`) |
| `lib/DBusManager.vala`, `lib/DBus/{Client,Interfaces}.vala`, `DockController.vala` | `net.launchpad.plank` (`/net/launchpad/plank/dock1` `Items` RPC) | `Freedesktop/Dbus/{DockIpcServer,DockIpcClient}.vala` | `IDockIpcServer` & `IDockIpcTarget` |
| `lib/Items/TrashDockItem.vala` | GVFS `trash:///`, `~/.local/share/Trash/{files,info}`, `file.trash()`, `KWinTrashBridge`, `kioclient` | `Freedesktop/Xdg/FreedesktopTrashProvider.vala` | **`ITrashProvider`** (`TrashItemInfo`) |
| `lib/Items/EjectorDockItem.vala` | GIO `VolumeMonitor`, `/media`/`/run/media`/`/mnt`, `notify-send` | `Freedesktop/Xdg/FreedesktopEjectorProvider.vala` | **`IEjectorProvider`** (`RemovableDriveInfo`) |
| `lib/Items/{Session,Battery,Brightness,Cpu,Network,Volume,Screenshot}DockItem.vala`, `SessionWindow` | `login1`, `UPower`, `/proc/{stat,meminfo,diskstats}`, `/sys/class/*`, `wpctl`/`pactl`, `grim`/`spectacle` | `Freedesktop/Dbus/NetworkManagerDbusService.vala`, `Linux/{LinuxSessionPower,LinuxAudioTelemetry}.vala`, `Linux/{ProcFs,SysFs}/*`, `Xdg/FreedesktopScreenshotProvider.vala` | `ISystemTelemetry` (`7` hardware providers) |
| `Weather*`, `ThemeManager`, `Main`, `AbstractMain`, `PreferencesWindow`, `8` Docklets | `curl`, `show_uri`, `unzip`/`tar`, `Posix.fork`/`kill`, `Unix.signal_add`, `~/.config/autostart`, `kcmshell6`/`gnome-control-center` | `Linux/LinuxPlatformRuntime.vala` + `Xdg/XdgAutostart.vala` | **`IPlatformRuntime`** (`DesktopUtilityKind`) |

---

## 5. Driver 2: Native `Windows Bus` & Telemetry Backend (`hal/Windows/{Bus,Telemetry}/` — Plugged in `v0.7.3`)

```mermaid
flowchart TD
    subgraph ZONE2_CONTRACTS ["🔀 ZONE 2: Frozen v0.7.2 Agnostic Translators (hal/Interfaces/)"]
        IFACE["IBusBackend • ISystemTelemetry (ITrashProvider • IEjectorProvider • 7 HW Providers) • IPlatformRuntime"];
    end

    subgraph ZONE3_WINBUS ["🪟 ZONE 3D: Windows 7 ⟷ 11+ Bus & Telemetry Drivers (hal/Windows/ — Plugged v0.7.3)"]
        WBROKER["Win32BusBroker — Pure Win32 + Dynamic GetProcAddress + g_idle_add Main-Loop Dispatcher"];
        PIPE["Named Pipe IPC (WayPlank_SID for Single-Instance, DockIpcServer & --reload / --preferences)"];
        WINRT_MEDIA["SendInput(VK_MEDIA_*) Universal Media Control + Optional GSMTC Metadata -> IMediaController"];
        WIN_NOTIF["Focus Assist / Quiet Hours & ITaskbarList3 Hook -> INotificationBus & ILauncherBadgeBus"];
        WIN_THEME["HKCU Personalize AppsUseLightTheme + WM_SETTINGCHANGE -> IDesktopThemeBus"];
        WIN_HW["CoreAudio • DXVA2 • PowrProf • SHQueryRecycleBinW • CM_Request_Device_EjectW • WinHTTP • ms-settings:*"];
    end

    IFACE ==>|"BuildWin.sh Compile-Time Binding"| WBROKER;
    WBROKER --> PIPE;
    WBROKER --> WINRT_MEDIA;
    WBROKER --> WIN_NOTIF;
    WBROKER --> WIN_THEME;
    WBROKER --> WIN_HW;
```

---

## 6. 1:1 Cross-OS Equivalence & Translator Hook-Up Matrix (`D-Bus/Linux` ⟷ `hal/Interfaces/` ⟷ `Windows Bus`)

| Zone 1 Core Consumer (`src/` + `lib/`) | Zone 2 Translator Contract (`hal/Interfaces/`) | `v0.7.2` Linux / BSD Driver (`hal/Freedesktop/` & `hal/Linux/`) | `v0.7.3` Windows `7 ⟷ 11+` Driver (`hal/Windows/{Bus,Telemetry}/`) |
| :--- | :--- | :--- | :--- |
| **`Main`, `AbstractMain` & `DockController`** | `IPlatformRuntime` & `IDockIpcServer` | `DockIpcServer` (`/net/launchpad/plank/dock1`) + `Unix.signal_add` + `/proc/self/exe` | Win32 Named Mutex + Named Pipe `\\.\pipe\WayPlank_<SID>` + `SetConsoleCtrlHandler`/`WM_ENDSESSION` + `GetModuleFileNameW` |
| **`ApplicationIdentity` (Browser Profile)** | `IAppMenuBus` | `com.canonical.dbusmenu` (`id=61`) + `/proc/<pid>/fd` + `~/.config/google-chrome/Local State` | `UIAutomation` / `HWND` property + `%LOCALAPPDATA%\Google\Chrome\User Data\Local State` |
| **`MprisDockItem` (`docklet://mpris`)** | `IMediaController` (`MediaPlayerSnapshot`) | `org.mpris.MediaPlayer2.Player` (`NameOwnerChanged` + `PropertiesChanged`) | `SendInput(VK_MEDIA_*)` + optional WinRT `GSMTC` metadata via `GetProcAddress` |
| **`DoNotDisturbDockItem` (`docklet://dnd`)** | `INotificationBus` | `org.freedesktop.Notifications` / KDE `plasmashell` / `dunstctl` | Real `HKCU` Notifications registry write (`NOC_GLOBAL_SETTING_TOASTS_ENABLED`) + bidirectional Focus Assist sync + toast icons |
| **`SystemTheme` & `DockRenderer`** | **`IDesktopThemeBus`** | XDG Portal `color-scheme` + GNOME/Pantheon GSettings + `kdeglobals` + KDE `kcmfonts` `forceFontDPI` | `WM_SETTINGCHANGE` (`ImmersiveColorSet`) + Registry `AppsUseLightTheme` |
| **`DockController` & `ApplicationDockItemProvider`** | `ILauncherBadgeBus` (`LauncherBadgeState`) | `com.canonical.Unity.LauncherEntry` (`'(sa{sv})'` unpacked in `LauncherEntryDbusService` + KDE DND badge suppression) | `ITaskbarList3::SetOverlayIcon` / `SetProgressValue` + UWP Badge notifications |
| **`TrashDockItem` (`docklet://trash`)** | **`ITrashProvider`** (`TrashItemInfo`) | GVFS `trash:///`, `~/.local/share/Trash/{files,info}`, `file.trash()`, `KWinTrashBridge` | `SHQueryRecycleBinW`, `SHEmptyRecycleBinW`, `SHFileOperationW(FO_DELETE \| FOF_ALLOWUNDO)` |
| **`EjectorDockItem` (`docklet://ejector`)** | **`IEjectorProvider`** (`RemovableDriveInfo`) | GIO `VolumeMonitor` + `/media` / `/run/media` / `/mnt` filter | `GetLogicalDrives` (`DRIVE_REMOVABLE` + `DRIVE_FIXED` `BusTypeUsb`) + `CM_Request_Device_EjectW` + `"LABEL (E:)"` + `WM_DEVICECHANGE` |
| **`Session`, `Battery`, `Volume`, `Brightness`, `Network`, `Cpu`, `Screenshot` Docklets** | `ISystemTelemetry` + `DesktopUtilityKind` | `FreedesktopSessionPower`, `LinuxBatteryProvider`/`BsdBatteryProvider`, `LinuxAudioTelemetry`/`BsdAudioTelemetry`, `BrightnessControl`, `NetworkManagerDbusService`, `LinuxCpuMemDiskTelemetry`/`BsdCpuMemDiskTelemetry`, `FreedesktopScreenshotProvider`, `LinuxPlatformRuntime`/`BsdPlatformRuntime` | `ExitWindowsEx`/`PowrProf`, `GetSystemPowerStatus`, CoreAudio, `dxva2.dll`, `iphlpapi`, `GetSystemTimes`, `BitBlt`, `ms-settings:*` |
| **`TrayManager` & `TrayDockItem`** | **`ITrayBus`** (`TrayItemInfo`, `TrayMenuNode`) | `StatusNotifierHost` (`org.kde.StatusNotifierWatcher` / `StatusNotifierItem` / `com.canonical.dbusmenu`) | `Win32TrayBus` (lightweight background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows`, zero `explorer.exe` hooks) |
| **`Weather*`, `WeatherMapWindow`, `WorldClockWindow` & `ThemeManager`** | `IPlatformRuntime` (`http_get_sync`, `http_get_file_sync`, `open_uri`, `extract_archive`) | `curl` / `/usr/bin/fetch` / `Gtk.show_uri_on_window` / `unzip` & `tar` | Stock `WinHTTP.dll` / `ShellExecuteW` / native static `libz` ZIP & TAR |

---

## 7. Multi-OS Bus Consolidation & Release Candidate Roadmap (`v0.7.2` ➔ `V0.8.0` RC1 ➔ `V0.8.1` RC2)

### Phase 1 — `v0.7.2` (Public Beta 3): Agnostic Bus/Telemetry Translators & Linux Freeze (`MOC-0.7.2-HAL-001`)
1. **[x] Step B1 (`hal/Interfaces/{IBusBackend,ISystemTelemetry,IPlatformRuntime}.vala` — Move 3):** Froze all pure Vala bus, telemetry, and runtime translator contracts.
2. **[x] Step B2 (`hal/Freedesktop/Dbus/DbusBroker.vala` & Bus/Telemetry Drivers — Move 3):** Implemented `DbusBroker`, all Freedesktop D-Bus/XDG services, and Linux kernel telemetry drivers.
3. **[x] Step B3 (`hal/Freedesktop/Dbus/AppMenuDbusService.vala` & `ApplicationIdentity.vala` — Move 4):** Extracted `com.canonical.AppMenu.Registrar` / `dbusmenu` (`id=61`) and zero-timer `inotify` `browser_sessions_changed`.
4. **[x] Step B4 (Dual-Zone Firewall Active & `FAT 0.7.2` Qualified `397/397`):** `builders/linux/BuildBin.sh` 8-Gate HAL Purity Firewall `GREEN` (`0` leaks) and `100.0%` qualified across KWin, Mutter, and Labwc.

### Phase 2 — `v0.7.3` / `v0.7.3.2` (Public Beta 4): Native `Windows Bus` Plug-In (`hal/Windows/{Bus,Telemetry}/`)
5. **[x] Step B5 (`Win32BusBroker.vala`, `win32-media-bridge.{c,h}` & `Win32Telemetry.vala` — Complete & Qualified `529/529`):** Plugged Named Pipe RPC, `AUMID`/`Local State`, `VK_MEDIA_*` + WinRT `GSMTC`, Focus Assist, `AppsUseLightTheme`, `ITaskbarList3`, CoreAudio, WMI+`DXVA2`, `PowrProf`, `SHQueryRecycleBinW`, `DeviceIoControl` Ejector, and `WinHTTP` ([HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)).

### Phase 3 — `v0.7.4` (Final Public Beta 5): Native FreeBSD Kernel Telemetry & Priority Network (`hal/BSD/`)
6. **[x] Step B6 (`BsdKernelBootstrap.vala`, `bsd-kernel-bridge.{c,h}`, `FreedesktopSessionPower.vala`, Priority Network & Windows 4-Tier Brightness `#38` — Qualified `942/942` across 7 Platforms):** Plugged native FreeBSD `libprocstat`/OpenZFS ARC/`libdevstat`/ACPI/OSS/`<sys/backlight.h>`/`getifaddrs`+`PF_ROUTE`/`ConsoleKit2` drivers with zero `/proc` and zero `/sys` ([HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md)) and hardened Windows 4-tier brightness ([HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)).

### Phase 4 — `V0.7.4.2+` & `V0.7.5` (Public Beta 5 Hotfix & Beta 6 — CONCLUDED & FROZEN `984/984`): `ITrayBus` & Full-HAL Zero-Stub Parity (`36/36`)
7. **[x] Step B7 (`ITrayBus`, `StatusNotifierHost`, `Win32TrayBus` & `MOC-0.7.5-HAL-PARITY-001` — Qualified `984/984`):** Added the 8th Zone 2 contract `ITrayBus` (`PR #47` / zero-polling `RegisterWaitForSingleObject` `Win32TrayBus`), hardened Windows Named Pipe DACL/overlapped teardown, added OS-dispatched Win7–11+ `IQuietHoursSettings` + WNF DND, kernel `$Recycle.Bin\<SID>` `FileMonitor`, `CM_DEVCAP_SURPRISEREMOVALOK` ejector guard, ConsoleKit2 resume/logout signals, and `IPlatformRuntime.http_get_file_sync`.

### Phase 5 — `V0.8.0` (Release Candidate 1 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-31`): RC1 Bus & Runtime Hardening (`MOC-0.8.0-RC1-SYNC-001`)
8. **[x] Step B8 (`TrayPopupWindow` Option B, `Ejector` Toast, Atomic `http_get_file_sync` & Windows Autostart GC):** Shipped Zone 1 `TrayMosaicDockItem` + `TrayPopupWindow` consuming frozen `ITrayBus` (`0` Zone 2/3 edits), `EjectorDockItem.notify_eject_failed()` busy/failure desktop error toast via `INotificationBus` (`FAT 6.9`), cross-OS atomic `http_get_file_sync` hardening (`.tmp.<pid>.<time>` + `curl -L` + `st_size > 0` / Windows `read_err`), and Windows `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved\Run` self-healing & deduplicating Autostart GC (`FAT 15.4`/`15.6`).

### Phase 6 — `V0.8.1` (Release Candidate 2 — Planned): Cinnamon / Muffin Wayland Bridge on `DbusBroker` (Issue `#50`)
9. **[ ] Step B9 (`org.wayplank.CinnamonBridge` & `org.Cinnamon.ReloadXlet` — Design-Before-Build [`§3.4b`](#34b-cinnamon--muffin-wayland-data-path-planned-v081-rc2-companion-gjs-extension-wayplank-bridgewayplankorg--orgwayplankcinnamonbridge) & [`HAL_COMPOSITORS.md §3.2`](HAL_COMPOSITORS.md#32-cinnamon--muffin-wayland-design-before-build-blueprint-v081--rc2-target--issue-50)):** Route Cinnamon Wayland extension lifecycle (`org.Cinnamon.ReloadXlet`) and bridge IPC (`org.wayplank.CinnamonBridge`) exclusively through the existing shared `DbusBroker` session bus with `0` edits to Zone 1 Core or Zone 2 `hal/Interfaces/`.
