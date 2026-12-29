# 🏛️ WAYPLANK MASTER HARDWARE & COMPOSITOR ABSTRACTION LAYER (`HAL_COMPOSITORS`)

> **Canonical Specification for the Agnostic Compositor/Surface Boundary Translator (`hal/Interfaces/`) & Multi-OS Compositor Isolation**  
> **Pedigree:** Plank (Legacy X11) ➔ WayPlank (Wayland: KWin / Mutter / Labwc / Cinnamon-Muffin) ➔ Unified Multi-Compositor & Multi-OS Engine (Linux / BSD / Windows)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-COMP-002` • **Revision `2.7`** (`2026-12-31` • **`MOC-0.8.0-RC1-SYNC-001` — `V0.8.0` RC1 CONCLUDED & FROZEN `984/984` `100.0%` (`0` Zone 2 Edits) + Planned `V0.8.1` RC2 Cinnamon/Muffin Blueprint (`§3.2`, Issue `#50`):** Added Zone 1 `DockWindow` Issue `#48` GNOME/Mutter post-login input-mask resync, `LayerShellDockShell` `active_dock_caches` (`GLib.WeakRef`) own-exclusive-zone subtraction (`FAT 3.10`/`14.2`), `Win32Shell` pre-realize `wp-win32-pending-excl` deferred `SHAppBarMessage` replay (`FAT 3.10`), `Win32Backend` `get_process_aumid(pid)` UWP/MSIX fallback (`FAT 2.3`), `TrayPopupWindow` reusing frozen `PopupSurfaceKind.FOLDER_MENU`, and added the upstream-audited Cinnamon / Muffin Wayland compositor driver design in `§3.2` (`0` RC1 code changes))  
> **Companion Architecture Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [HAL_BUSES.md](HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)  
> **Single Source of Truth:** Master Compositor & Shell HAL reference linked by [README.md](../../README.md), [CONTRIBUTING.md](../../CONTRIBUTING.md), [USER_GUIDE.md](../USER_GUIDE.md), [WAYPLANK_FORK_INTEGRATION_ROADMAP.md](../Historic/WAYPLANK_FORK_INTEGRATION_ROADMAP.md), [WAYPLANK_COMPOSITORS_CHEATSHEET.md](../../FAT/Test%20Files/WAYPLANK_COMPOSITORS_CHEATSHEET.md), and [WAYPLANK_LIFETIME_BUG_REGISTER.md](../../FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md)  
> **Staged Execution & Qualification Record (`v0.7.1.2` ➔ `v0.7.2` ➔ `v0.7.3.2` ➔ `V0.7.4.2`):**
> - **Prior Baseline `v0.7.1.2` (Public Beta 2 Hotfix — Concluded 2026-11-14, `100.0%` FAT Qualified `375/375`):** Wayland 3-compositor HAL (`KWin`, `Mutter`, `Labwc`).
> - **Translator Freeze `v0.7.2` (Public Beta 3 — Concluded 2026-11-18, `100.0%` FAT Qualified `397/397`):** Introduced the 100% OS-blind **Agnostic Boundary Translator Layer (`hal/Interfaces/`)** and concentrated all Wayland, D-Bus, XDG, and Linux drivers into `hal/{Freedesktop,Linux}/` behind the 8-Gate Dual-Zone HAL Purity Firewall.
> - **Windows Plug-In `v0.7.3` / `v0.7.3.2` (Public Beta 4 + Hotfix — Concluded 2026-11-22, `100.0%` 4-Platform FAT Qualified `529/529`):** Plugged complete native **Windows `7 ⟷ 11+`** drivers (`hal/Windows/{WindowsHalBootstrap,Compositor,Bus,AppSystem,Telemetry}/` + `builders/windows/{BuildWin,BuildNsis}.sh` → Zero-DLL `build/windows/wayplank.exe` & `build/windows/WayPlank-<ver>-Setup.exe`) directly into the frozen `v0.7.2` `hal/Interfaces/` translators.
> - **Concluded Release `V0.7.5` (Public Beta 6 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-06` — `MOC-0.7.5-HAL-PARITY-001` `36/36` `100.0%`):** Added KWin per-dock/per-monitor reserve (`set_reserve_space_for_monitor`, 4-way idempotent `DockAnchorCache`, `sync_dock_monitor()` live monitor-switch reserve re-send, crash-free `replay_active_reserves()`), Labwc `ext-image-copy-capture-v1` all 8 Wayland buffer transforms + `wlr-toplevel-bridge.c` `dock_output` matching & `showing_desktop` teardown, and Windows `Win32Shell` `primary_monitor_changed` / AppBar workarea compensation / `is_appbar_registered()` / native COM `IDropTarget` (`RegisterDragDrop`/`CoLockObjectExternal`/`RevokeDragDrop`) / `HSHELL_FLASH` `DemandsAttention` with zero Mutter touches.
> - **Concluded Release `V0.8.0` (Release Candidate 1 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-31` — `MOC-0.8.0-RC1-SYNC-001`):** Closed Issue `#48` GNOME/Mutter post-login `Reserve Screen Space` deadzone (`DockWindow.vala`), eliminated KWin/Labwc Layer-Shell reserve-space popup double-offset (`LayerShellDockShell.vala` `get_own_exclusive_zone_for()`), fixed Windows startup/`wayplank -r` pre-realize AppBar drop (`Win32Shell.vala` `wp-win32-pending-excl`), and added `Win32Backend.vala` `get_process_aumid(pid)` UWP/MSIX fallback (`FAT/2026-12-31 FAT 0.8.0.txt`).

---

## 📌 Table of Contents

- [1. ISA-88 MOC Governance, Prime Directive & 3-Zone Compositor Boundary](#1-isa-88-moc-governance-prime-directive--3-zone-compositor-boundary)
  - [1.1 Document Revision History (`MOC-0.7.2-HAL-001`)](#11-document-revision-history-moc-072-hal-001)
  - [1.2 The Compositor & Surface Boundary Translator Principle (`hal/Interfaces/`)](#12-the-compositor--surface-boundary-translator-principle-halinterfaces)
- [2. The 8 Canonical Agnostic Translator Contracts (`hal/Interfaces/`)](#2-the-8-canonical-agnostic-translator-contracts-halinterfaces)
  - [2.1 Exact Surface, Window & Capability Translation Matrix](#21-exact-surface-window--capability-translation-matrix)
- [3. The 5 Compositor Drivers (4 Active + Planned Cinnamon/Muffin) & OS Bootstraps Below the Translator Layer](#3-the-5-compositor-drivers-4-active--planned-cinnamonmuffin--os-bootstraps-below-the-translator-layer)
  - [3.1 5-Compositor Contract Matrix & Non-Negotiable Safety Invariants](#31-5-compositor-contract-matrix--non-negotiable-safety-invariants)
  - [3.2 Cinnamon / Muffin Wayland Design-Before-Build Blueprint (`V0.8.1` / RC2 Target — Issue `#50`)](#32-cinnamon--muffin-wayland-design-before-build-blueprint-v081--rc2-target--issue-50)
- [4. Compile-Time Target Matrix & Automated Dual-Zone HAL Purity Firewall](#4-compile-time-target-matrix--automated-dual-zone-hal-purity-firewall)
- [5. Multi-OS Consolidation & Release Candidate Roadmap (`v0.7.2` ➔ `V0.8.0` RC1 ➔ `V0.8.1` RC2 Cinnamon/Muffin)](#5-multi-os-consolidation--release-candidate-roadmap-v072--v080-rc1--v081-rc2-cinnamonmuffin)

---

## 1. ISA-88 MOC Governance, Prime Directive & 3-Zone Compositor Boundary

### 1.1 Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes (`MOC-0.7.2-HAL-001`) |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial multi-compositor & multi-OS HAL specification (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Formalized the **Compositor & Surface Boundary Translator (`hal/Interfaces/`)**; purged `DBusConnection` from `IWindowBackend`; moved runtime Wayland compositor probe out of `hal/Interfaces/` into `hal/Freedesktop/FreedesktopHalBootstrap.vala` (paired with `WindowsHalBootstrap.vala`); added `PopupSurfaceKind.POOF_ANIMATION`, `IDockShell.place_transient_overlay`, `IDockShell.apply_input_region` (`#34`), and `PlatformCapabilities.{supports_quit_action,supports_poof_overlay}`; renamed `IPortalThemeBus` → `IDesktopThemeBus`; expanded `BuildBin.sh` firewall to guard both `src/ lib/` and `hal/Interfaces/ vapi/core/`. |
| **`2.1`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Public Beta 4 Closure (`525/525` 4-Platform Qualified):** Plugged `hal/Windows/Compositor/` (`Win32Backend`, `Win32Shell`, `Win32ThumbnailProvider`, `win32-bridge.c`) into frozen Zone 2 contracts. |
| **`2.2`** | `2026-11-25` | Sergio Melas | **`v0.7.4` Final Public Beta 5 Closure (`942/942` 7-Platform Qualified):** Shared 100% of `hal/Freedesktop/` with native FreeBSD `hal/BSD/` across GNOME/Mutter, KDE/KWin & Labwc; hardened Mutter `v074_bridge_6` ➔ `v074_bridge_8` (atomic `move_resize_frame`, native `xdg_popup` `MetaStack` SIGSEGV guard, transient parent focus), KWin `transientFor` walk, and Win32 `GA_ROOTOWNER` + `IVirtualDesktopManager` (`Workspace Only`); migrated builders to `builders/{linux,bsd,windows}/` ➔ `build/{linux,bsd,windows}/`. |
| **`2.4`** | `2026-12-03` | Sergio Melas | **`V0.7.4.2+` Closure (`970/970` `100.0%` Frozen):** Added Labwc `0.20+` `ext-image-copy-capture-v1` live previews (`#43`), Mutter `if (code_changed)` guard (`#39`), `50 ms` caption-storm hardening, Zone 1 `HideManager` flip-flop fix (`3.11`), `GRAB`/`UNGRAB` & `xdg_popup.grab` deadlock hardening (`6.20`, `11.9`), and 8th Zone 2 contract `ITrayBus` (`MOC-0.7.4-TRAY-002`). |
| **`2.5`** | `2026-12-06` | Sergio Melas | **`MOC-0.7.5-HAL-PARITY-001` (`V0.7.5` Full-HAL Zero-Stub Parity):** Added KWin per-dock/per-monitor reserve (`set_reserve_space_for_monitor`, 4-way idempotent `DockAnchorCache`, hotplug re-send, crash-free `replay_active_reserves()`), Labwc `ext-image-copy-capture-v1` all 8 buffer transforms + `wlr-toplevel-bridge.c` `dock_output` matching & `showing_desktop` cleanup, and Windows `Win32Shell` `primary_monitor_changed` / AppBar workarea compensation / `is_appbar_registered()` + `Win32Backend` `HSHELL_FLASH` `DemandsAttention` + off-thread FIFO `Win32ThumbnailProvider`. |
| **`2.7`** | `2026-12-31` | Sergio Melas | **`MOC-0.8.0-RC1-SYNC-001` (`V0.8.0` RC1 As-Built Closure — `984/984` `100.0%` Frozen + Planned `V0.8.1` RC2 Cinnamon/Muffin Blueprint):** Remediated Issue `#48` GNOME/Mutter post-login deadzone in Zone 1 `DockWindow.vala`, fixed KWin/Labwc Layer-Shell reserve-space popup double-offset in `LayerShellDockShell.vala`, fixed Windows pre-realize `SHAppBarMessage` drop in `Win32Shell.vala`, added `Win32Backend.vala` `get_process_aumid(pid)` UWP/MSIX fallback, verified `TrayPopupWindow` (`PopupSurfaceKind.FOLDER_MENU`) across all 4 active compositors (`0` Zone 2 / `0` Mutter edits), and integrated the upstream-audited (`cinnamon-6.6.9` / `muffin-6.6.3`) **Cinnamon / Muffin Wayland** blueprint directly into `§3.1`–`§3.2` (paired with [`HAL_BUSES.md §3.4b`](HAL_BUSES.md#34b-cinnamon--muffin-wayland-data-path-planned-v081-rc2-companion-gjs-extension-wayplank-bridgewayplankorg--orgwayplankcinnamonbridge)) for `V0.8.1` RC2 (Issue `#50`, zero RC1 code edits). |

> [!IMPORTANT]
> **THE HAL PRIME DIRECTIVE & BOUNDARY TRANSLATOR LAW:**  
> `HAL = Any part of the repository that depends on, communicates with, or negotiates with the OS kernel, desktop session, IPC bus, window manager, or display compositor.`  
> *(For the complete 3-Zone architecture, canonical directory tree, and 112-file / 74-chunk migration map, see [**Master Architecture Overview (`README.md` §1–§6)**](README.md).)*

### 1.2 The Compositor & Surface Boundary Translator Principle (`hal/Interfaces/`)

Because **`hal/Interfaces/` is compiled unmodified into `build/linux/wayplank` (Linux), `build/bsd/wayplank` (FreeBSD), and `build/windows/wayplank.exe` (Windows)**, `hal/Interfaces/` cannot reference `GtkLayerShell`, `DBusConnection`, `XdgSessionDesktop`, `KWinBackend`, `MutterBackend`, `LabwcBackend`, or `HWND`. Instead, WayPlank enforces a strict **3-Zone Dichotomic Architecture**:

1. **Zone 1 — 100% OS-Agnostic Portable Core (`src/` + `lib/` + `vapi/core/`):**
   - Written purely against cross-platform **Vala + GLib/GObject/GIO + Gee + Json-GLib + Cairo + Pango + GdkPixbuf + GTK3**.
   - Zero `#ifdef` platform conditionals in Vala, zero compositor checks (`is_kwin()`, `is_mutter()`, `is_labwc()`), zero `GtkLayerShell.*` calls, zero `window.input_shape_combine_region()` calls, zero `/proc` or `/sys` reads, zero D-Bus types, and zeroUnix `<unistd.h>` / `<sys/prctl.h>` headers in `vapi/core/`.
2. **Zone 2 — The Agnostic Boundary Translator Layer (`hal/Interfaces/` — Frozen in `v0.7.2`):**
   - Exposes `Hal` (`Hal.Capabilities`, `Hal.Shell`, `Hal.Windows`, `Hal.Thumbnails`, `Hal.Bus`, `Hal.Apps`, `Hal.Telemetry`, `Hal.Runtime`) as a pure semantic translator accepting **domain intents** (`PopupSurfaceKind`, `WindowAction`, `Cairo.Region`, `DesktopUtilityKind`) and emitting **normalized domain DTOs** (`WindowInfo`, `AppDescriptor`, `ProcessSnapshot`, `Gdk.Pixbuf`).
3. **Zone 3 — Physically Isolated Southbound Bootstraps & Compositor Drivers (`hal/*/`):**
   - **`FreedesktopHalBootstrap`** (`hal/Freedesktop/FreedesktopHalBootstrap.vala`) — probes `WAYLAND_DISPLAY`, `XDG_CURRENT_DESKTOP`, and D-Bus names at startup to bind `Hal.*` to:
     - **`KWin`** (`hal/Freedesktop/KWin/` — KDE Plasma 6 + `LayerShellDockShell`)
     - **`Mutter`** (`hal/Freedesktop/Mutter/` — GNOME Shell + Embedded JS Bridge `v5` + `LayerShellDockShell` IPC path)
     - **`Labwc / wlroots`** (`hal/Freedesktop/Wlroots/` — `zwlr_foreign_toplevel_management_v1` C Bridge + `LayerShellDockShell`)
   - **`WindowsHalBootstrap`** (`hal/Windows/WindowsHalBootstrap.vala` — `v0.7.3`) — binds `Hal.*` at startup on Windows to **`Windows Compositor`** (`hal/Windows/Compositor/` — `Win32Shell` `SHAppBarMessage`/`WS_EX_LAYERED` + `Win32Backend` `SetWinEventHook` + `Win32ThumbnailProvider`).

---

## 2. The 8 Canonical Agnostic Translator Contracts (`hal/Interfaces/`)

All communication from Zone 1 (`src/` + `lib/`) into Zone 3 (`hal/*/`) flows exclusively through **`Hal`** (`hal/Interfaces/Hal.vala`) and **8 pure Vala translator contracts** (`IDockShell`, `IWindowBackend`, `IThumbnailProvider`, `IBusBackend`, `ITrayBus`, `IAppSystem`, `ISystemTelemetry`, `IPlatformRuntime`) plus **`PlatformCapabilities`**:

1. **`PlatformCapabilities` (Capability-Driven Honest UI Translator):**
   - Immutable struct queried by `PreferencesWindow`, `HideManager`, `WindowCardsWindow`, `PoofWindow`, `PlankDockItem`, and `PreferencesDockItem`:
     - `supports_live_thumbnails`, `supports_panel_struts`, `supports_primary_display`, `supports_dodge_active`, `supports_dodge_all`, `supports_pressure_reveal`, `supports_poof_overlay`, `supports_quit_action`, `supports_hardware_brightness`, `supports_workspace_filtering`, `workspace_filtering_unavailable_reason`, `fallback_hide_mode`.
   - Eliminates `WindowControl.is_labwc()`, `WindowControl.is_mutter()`, `GtkLayerShell.is_supported()`, and `environment_is_session_desktop(PANTHEON)` from all Core/UI widgets.
2. **`IDockShell` (Surface, Strut, Popup & Input-Region Translator):**
   - `init_dock_surface (Gtk.Window)`
   - `init_popup_surface (Gtk.Window, PopupSurfaceKind)` where `PopupSurfaceKind = { TOOLTIP, FOLDER_MENU, PREVIEW_CARDS, POOF_ANIMATION }`
   - `configure_dock_geometry (Gtk.Window, Gtk.PositionType, Gdk.Rectangle dock_rect, int monitor_num, bool auto_pinned)`
   - `update_exclusive_zone (Gtk.Window, bool enabled, int thickness, Gtk.PositionType pos, int monitor_num)`
   - `apply_input_region (Gtk.Window, Cairo.Region? region)` *(abstracts Wayland/GTK `input_shape_combine_region` `#34` vs Windows `SetWindowRgn` / `WM_NCHITTEST -> HTTRANSPARENT`)*
   - `position_popup_surface (Gtk.Window, PopupSurfaceKind, Gdk.Rectangle anchor_or_dock, Gtk.PositionType pos, int x, int y)`
   - `place_transient_overlay (Gtk.Window, string role_title, int global_x, int global_y, owned OverlayPlacedFunc on_placed)` *(abstracts VSync 3-beat `PoofWindow` placement across KWin, Mutter, and Win32 `SetWindowPos`)*
3. **`IWindowBackend` (100% Bus-Free Foreign Window Translator):**
   - **Zero `DBusConnection` parameters** in `hal/Interfaces/` (southbound bus handles are injected inside `FreedesktopHalBootstrap`).
   - Signals: `state_changed ()`, `bridge_reconnected ()`.
   - Intersection state queries: `active_window_intersects ()`, `maximized_window_intersects ()`, `fullscreen_window_intersects ()`, `is_showing_desktop ()`.
   - Methods: `get_windows () -> Gee.ArrayList<WindowInfo>`, `get_active_window () -> WindowInfo?`, `update_dock_rect (int x, int y, int w, int h)`, `perform_window_action (string window_id, WindowAction)`, `activate_uri_windows (Gee.ArrayList<string> window_ids)`, `minimize_windows (Gee.ArrayList<string> window_ids)`, `toggle_show_desktop ()`.
4. **`IThumbnailProvider` (Live Window Frame Capture Translator):**
   - Signal: `thumbnail_ready (string window_id)`.
   - Methods: `get_cached_thumbnail (string window_id, int target_w, int target_h) -> Gdk.Pixbuf?`, `request_thumbnail (WindowInfo w, int target_w, int target_h)`, `evict_window (string window_id)`, `prune_stale (Gee.Collection<string> live_ids)`.
   - Enforces mandatory opaque alpha normalization (`buffer[i + 3] = 255`) across `KWin` `ScreenShot2` pipes, `Mutter` `/dev/shm` actor textures, and `Windows` `PrintWindow(PW_RENDERFULLCONTENT)` DIBs.
5. **`IBusBackend` (Unified IPC & Session/Desktop Event Translator — [HAL_BUSES.md](HAL_BUSES.md)):**
   - Sub-translators: `IDockIpcServer`, `IAppMenuBus`, `IMediaController`, `INotificationBus`, **`IDesktopThemeBus`** *(OS-agnostic replacement for `IPortalThemeBus`)*, and `ILauncherBadgeBus` (`LauncherBadgeState` typed struct — zero `GLib.Variant` in Core).
6. **`IAppSystem` (Launcher, Process & Recent-Document Data Translator — [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md)):**
   - Translates `.desktop` + `/proc/<pid>` + `RecentManager` on Linux/BSD and `.lnk` (`IShellLinkW`) + UWP `AUMID` + Process PEB + `Recent\*.lnk` on Windows into `AppDescriptor`, `ProcessSnapshot`, and `RecentDocInfo`.
7. **`ITrayBus`, `ISystemTelemetry` & `IPlatformRuntime` (18-Docklet Hardware Telemetry, System Tray & OS Runtime Translators — [HAL_BUSES.md](HAL_BUSES.md)):**
   - 9 hardware/storage/session providers (`ICpuMemoryProvider`, `IBatteryProvider`, `INetworkProvider`, `IAudioProvider`, `IBrightnessProvider`, `ITrashProvider`, `IEjectorProvider`, `IScreenshotProvider`, `ISessionPowerProvider`) plus `IPlatformRuntime` (`DesktopUtilityKind`, `parse_command_argv`, `http_get_sync`, `open_uri`, `extract_archive`, `validate_keyfile_isolated`, `set_autostart_enabled`, `replace_running_instances`, `get_current_pid`, `set_process_title`, `system_resumed`).

### 2.1 Exact Surface, Window & Capability Translation Matrix

| Core Intent (`src/` + `lib/`) | Zone 2 Translator Call (`hal/Interfaces/`) | Wayland Layer-Shell (`KWin` / `Labwc`) | GNOME Shell (`Mutter` JS Extension `v5`) | Windows `7 ⟷ 11+` (`Win32Shell` / `Win32Backend`) |
| :--- | :--- | :--- | :--- | :--- |
| **Dock Surface Realize** | `Hal.Shell.init_dock_surface (win)` | `GtkLayerShell.init_for_window`, `LAYER_TOP`, `KEYBOARD_MODE_NONE` | Marks `DOCK` typehint + awaits `PositionDock` IPC | `WS_EX_LAYERED \| WS_EX_TOOLWINDOW \| WS_EX_TOPMOST` |
| **Panel Strut (`ReserveSpace`)** | `Hal.Shell.update_exclusive_zone (...)` | `GtkLayerShell.set_exclusive_zone (thickness)` | `PositionDock(..., reserve=true)` → `affectsStruts` actor | `SHAppBarMessage (ABM_NEW / ABM_QUERYPOS / ABM_SETPOS)` |
| **Click-Through Padding (`#34`)** | `Hal.Shell.apply_input_region (win, region)` | `win.input_shape_combine_region (region)` (`wl_surface.set_input_region`) | `win.input_shape_combine_region (region)` | `SetWindowRgn` + `WM_NCHITTEST` → `HTTRANSPARENT` |
| **Tooltip / Drawer / Cards** | `Hal.Shell.position_popup_surface (...)` | `GtkLayerShell` edge anchors + margins (`OVERLAY` for drawer) | `PositionHover (exact_title, x, y)` (`move_frame`) | `SetWindowPos (hwnd, HWND_TOPMOST, x, y, 0, 0, SWP_NOACTIVATE)` |
| **Unpin Smoke (`PoofWindow`)** | `Hal.Shell.place_transient_overlay (...)` | `KWinBridge.PositionHover("WayPlank Poof", x, y)` (`disabled` on Labwc) | `GnomeBridge.PositionHover("WayPlank Poof", x, y)` | `SetWindowPos` before `Opacity = 1.0` reveal |
| **Preference Capability Gating** | `Hal.Capabilities.supports_*` | All `true` on KWin; on Labwc `live_thumbnails = true` on `0.20+` (`WlrootsThumbnailService` `ext-image-copy-capture-v1`) else `false`, `dodge_active`/`poof` `false` | `pressure_reveal = false`, `live_thumbnails = true` | All `true` (`AppBar` struts + `PrintWindow` + `SetWinEventHook`) |

---

## 3. The 5 Compositor Drivers (4 Active + Planned Cinnamon/Muffin) & OS Bootstraps Below the Translator Layer

```mermaid
flowchart TD
    subgraph ZONE1 ["🎨 ZONE 1: 100% Agnostic Core & UI (src/ + lib/ + vapi/core/)"]
        WM["WindowManager • ApplicationIdentity • HideManager • PositionManager"];
        UI["DockWindow • WindowCardsWindow • FolderMenuWindow • HoverWindow • PoofWindow • PreferencesWindow"];
    end

    subgraph ZONE2 ["🔀 ZONE 2: Agnostic Compositor & Surface Translator Layer (hal/Interfaces/ — Frozen v0.7.2)"]
        HAL_API["Hal.Capabilities • Hal.Shell (IDockShell) • Hal.Windows (IWindowBackend) • Hal.Thumbnails (IThumbnailProvider)"];
    end

    subgraph ZONE3_FDO ["🐧😈 ZONE 3A: hal/Freedesktop/ — Shared Linux & BSD Wayland Bootstrap & Drivers (Frozen v0.7.2)"]
        FDO_BOOT["FreedesktopHalBootstrap.vala — Probes WAYLAND_DISPLAY + XDG_CURRENT_DESKTOP + DbusBroker"];
        SHELL_DRV["Shell/LayerShellDockShell.vala + SurfaceCoordinateService.vala"];
        KWIN["KWin/ — KWinBackend + KWinBridge JS + ScreenShot2 Pipe + Plasma editMode"];
        MUTTER["Mutter/ — MutterBackend + Self-Deploying GnomeBridge JS v5 (v074_bridge_9) + Clutter Capture"];
        LABWC["Wlroots/ — LabwcBackend + wlr-toplevel-bridge.c + WlrootsThumbnailService / ext-capture-bridge.c"];
        MUFFIN["Muffin/ (Planned V0.8.1 RC2 — Issue #50) — MuffinBackend + Cinnamon Extension + Cinnamon.Screenshot"];
        FDO_BOOT --> SHELL_DRV;
        FDO_BOOT ==>|"KDE Plasma 6"| KWIN;
        FDO_BOOT ==>|"GNOME Shell"| MUTTER;
        FDO_BOOT ==>|"Labwc / Wayfire / wlroots"| LABWC;
        FDO_BOOT -.->|"Cinnamon Wayland (Planned V0.8.1 RC2)"| MUFFIN;
    end

    subgraph ZONE3_WIN ["🪟 ZONE 3D: hal/Windows/ — Compile-Time Windows Bootstrap & Drivers (Plugged v0.7.3)"]
        WIN_BOOT["WindowsHalBootstrap.vala"];
        WINCOMP["Compositor/ — Win32Shell AppBar/Layered + Win32Backend SetWinEventHook + Win32ThumbnailProvider"];
        WIN_BOOT --> WINCOMP;
    end

    WM ==>|"Window Actions & Overlap Queries"| HAL_API;
    UI ==>|"Domain Intents & Cairo.Region"| HAL_API;
    HAL_API ==>|"Linux / BSD Build"| FDO_BOOT;
    HAL_API ==>|"Windows Build — BuildWin.sh"| WIN_BOOT;
```

### 3.1 5-Compositor Contract Matrix & Non-Negotiable Safety Invariants

| Subsystem | KDE Plasma 6 (`KWin`) | GNOME Shell (`Mutter`) | Labwc / `wlroots` | Cinnamon / `Muffin` *(Planned `V0.8.1` RC2 — `#50`)* | `Windows Compositor` (`Win 7 ⟷ 11+` Pure Win32 + Dynamic DWM) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Physical HAL Path** | `hal/Freedesktop/KWin/` *(`v0.7.2`)* | `hal/Freedesktop/Mutter/` *(`v0.7.2`)* | `hal/Freedesktop/Wlroots/` *(`v0.7.2`)* | `hal/Freedesktop/Muffin/` *(`Planned V0.8.1` RC2)* | `hal/Windows/Compositor/` *(`v0.7.3`)* |
| **Window Tracking & Actions (`IWindowBackend`)** | Dynamic ECMAScript bridge over `org.kde.KWin /Scripting` (`0%` polling, auto-heals on `kwin_wayland --replace`) | Embedded `wayplank-bridge@wayplank.org` (`v5`, `v074_bridge_9`) over `org.wayplank.GnomeBridge` (auto-resets `ExtensionState.ERROR`) | Native `libwayland-client` C bridge (`wlr-toplevel-bridge.c`) implementing `zwlr_foreign_toplevel_manager_v1` + `LabwcBackend.handle_system_resume()` on `system_resumed` | Embedded GJS extension `wayplank-bridge@wayplank.org` over `org.wayplank.CinnamonBridge` (`Meta.get_window_actors` + `org.Cinnamon.ReloadXlet`) | Out-of-context `SetWinEventHook` (`EVENT_SYSTEM_FOREGROUND` .. `EVENT_OBJECT_NAMECHANGE` + `LOCATIONCHANGE` ≥ 50 ms) + `AttachThreadInput` |
| **Dock, Input Mask & Popup Anchoring (`IDockShell`)** | `gtk-layer-shell` (`TOP`/`BOTTOM` + margins + exclusive zone) + `input_shape_combine_region` (`#34`) | Physical `monitor_geometry` (`monGeo`) + `PositionDock` / `PositionHover` + synthetic `affectsStruts` actor + `input_shape_combine_region` | `gtk-layer-shell` (`TOP`/`BOTTOM`/`OVERLAY` + native exclusive zone) + `input_shape_combine_region` | Physical `Main.layoutManager.monitors[idx]` (4-edge `Main.panelManager.panels` offset) + `PositionDockFor` / `PositionHoverFor` (`Meta.later_add(BEFORE_REDRAW)`) + `addChrome({ affectsStruts: true })` + `input_shape_combine_region` | `SHAppBarMessage` (`ABM_NEW`/`ABM_SETPOS`) + `WS_EX_LAYERED \| WS_EX_TOOLWINDOW` + `SetWindowRgn` / `WM_NCHITTEST` (`HTTRANSPARENT`) |
| **PID, CLI & Launcher Identity (`IAppSystem`)** | Exact per-window `pid` + `desktopFileName` → `/proc/<pid>` (`LinuxProcessInspector`) | Exact `win.get_pid()` + `Shell.WindowTracker` → `/proc/<pid>` (`LinuxProcessInspector`) | Heuristic `O(1)` cached `/proc` matcher (`resolve_toplevel_process`) disambiguated by `app_id` & title | Exact `win.get_pid()` + `wm_class` / `gtk_app_id` → `/proc/<pid>` / `libprocstat` (`XdgAppSystem`) | `GetWindowThreadProcessId` → `QueryFullProcessImageNameW`, PEB `CommandLine` & COM `PKEY_AppUserModel_ID` (`AUMID`) |
| **Live Window Previews (`IThumbnailProvider`)** | `org.kde.KWin.ScreenShot2` raw pipe capture (BGRA → RGBA with forced `alpha = 255`, `2.5s` TTL) | Extension Clutter actor texture capture (`/dev/shm/wayplank_thumb_*.png`) over IPC | On-demand `wl_shm` capture via `WlrootsThumbnailService` + `ext-capture-bridge.c` (`ext-image-copy-capture-v1` + `frame_transform` upright rotation on Labwc/wlroots `0.20+`, `#43`); automatic Cairo icon-card fallback on `< 0.20` | Non-focus-stealing `meta_window_actor_get_texture(actor)` → `Meta.ShapedTexture.get_image(clip)` to `$XDG_RUNTIME_DIR` PNG (decoded in RAM via `load_png_pixbuf_fast()`) | `PrintWindow(PW_RENDERFULLCONTENT)` with automatic fallback to `PrintWindow(..., 0)` / `BitBlt` → `GdkPixbuf` (`alpha = 255`) |
| **Show Desktop & Edit Mode Coexistence** | Tracks `org.kde.PlasmaShell.editMode`: allows `showingDesktop` + `FullscreenInhibit` in Edit Mode; keeps dock visible on `Super+D` (`#27`) | Intercepts `showing-desktop-changed` outside `Main.overview.visible` to keep dock visible on `Super+D` | Gates intersection checks on `t->active` + dock's `wl_output` (`dock_output`) so `Show Desktop` and other-monitor windows never hide the dock | Native `global.workspace_manager.toggle_desktop(global.get_current_time())` | Shell COM `IShellDispatch4::ToggleDesktop()` + `ABN_FULLSCREENAPP` game/fullscreen auto-hide |
| **Critical Safety Invariants** | Autostart `.desktop` must whitelist `ScreenShot2`; ≥ 50 ms debounce on `captionChanged` | **Zero async presentation timers** (`Pitfall #1`); **exact `===` title matching** on internal surfaces; `!win.mapped` guard before `move_frame` | Never invoke KWin/Mutter D-Bus methods; normalize `"Unknown"` output labels to `"Monitor"` | **Zero presentation timers** (`Meta.later_add(BEFORE_REDRAW)` + `get_compositor_private()` guard); **exact `===` classification** (`notify::wm-class`); never `make_above()`/`raise()` `xdg_popup` menus; ≥ 50 ms debounce | Resolve optional Vista/8/10/11+ APIs (`DwmGetWindowAttribute`, `SetProcessDpiAwarenessContext`) via `GetProcAddress` so one binary runs across **`Windows 7 ⟷ 11+ & Future Windows`** |

> [!WARNING]
> **Universal Anti-Message-Rush & Idempotence Law (All Active & Planned Compositors):**  
> Never invoke IPC/D-Bus calls, strut updates, or exclusive-zone mutations inside `draw()`, pointer-motion handlers, or geometry ticks (`update_size_and_position()`). All shell/chrome mutations must be strictly event-driven (on preference change or initial map) and guarded by a 3-way idempotence check (`enabled == last_enabled && thickness == last_thickness && position == last_position`).

---

### 3.2 Cinnamon / Muffin Wayland Design-Before-Build Blueprint (`V0.8.1` / RC2 Target — Issue `#50`)

> [!IMPORTANT]
> **LIFECYCLE STATUS — DESIGN-BEFORE-BUILD (`V0.8.1` / RC2 TARGET):**  
> Published alongside frozen **`V0.8.0` RC1** (`984/984` `100.0%` across 7 platforms) strictly as the approved Spec-First engineering blueprint for **GitHub Issue `#50`** (`@Phigen`, Linux Mint 27+ & Debian/FreeBSD Cinnamon Wayland). **Zero `hal/Freedesktop/Muffin/` code is shipped in `V0.8.0` RC1.** Implementation, 8-Gate HAL Firewall verification, and Session 8 live FAT qualification execute in **`V0.8.1` (RC2)** with **zero edits** to Zone 1 (`src/`, `lib/`, `vapi/core/`), Zone 2 (`hal/Interfaces/`), `hal/Linux/`, `hal/BSD/`, `hal/Windows/`, or existing `KWin`/`Mutter`/`Wlroots` drivers.

#### 3.2.1 Why Cinnamon Wayland Needs a Dedicated Zone 3A Driver
Direct inspection of upstream `muffin-6.6.3/src/wayland/` confirms that Muffin implements **`xdg-shell`** and **`gtk-shell`**, and does **NOT** implement `zwlr-layer-shell-v1` or `zwlr-foreign-toplevel-management-v1`. Like GNOME Shell (`Mutter`), Cinnamon exposes its full `Meta.Display` / `Meta.Window` / `Clutter` scene graph to user-installed GJS extensions — enabling a dedicated, zero-hack, self-deploying Zone 3A driver (`hal/Freedesktop/Muffin/`) that leaves the qualified `MutterBackend.vala` completely untouched.

#### 3.2.2 Verified Upstream Source Audit: GNOME Shell (`Mutter 45–51`) vs. Cinnamon (`Muffin 6.6–6.8`)
*(Audited directly against `cinnamon-6.6.9` and `muffin-6.6.3` upstream sources)*:

| Subsystem | GNOME Shell (`Mutter 45–51` — `MutterBackend.vala`) | Cinnamon (`Muffin 6.6–6.8` — `MuffinBackend.vala`) | Verified Upstream Source |
| :--- | :--- | :--- | :--- |
| **Extension Format** | ES Modules (`import Meta from 'gi://Meta'`, `export default class extends Extension`) | GJS Legacy Modules (`const Meta = imports.gi.Meta; const Main = imports.ui.main; function init()/enable()/disable()`) | `cinnamon-6.6.9/js/ui/extension.js:100-104` |
| **Install Directory** | `~/.local/share/gnome-shell/extensions/wayplank-bridge@wayplank.org/` | `~/.local/share/cinnamon/extensions/wayplank-bridge@wayplank.org/` | `cinnamon-6.6.9/js/ui/extension.js:100` |
| **`metadata.json` Version Key** | `"shell-version": ["45".."51"]` | `"cinnamon-version": ["6.0", "6.2", "6.4", "6.6", "6.8"]` *(checked via `>=` major/minor `versionCheck()`)* | `cinnamon-6.6.9/js/ui/extension.js:102, 335, 477-490` |
| **Enable & Hot-Reload** | D-Bus `org.gnome.Shell.Extensions.EnableExtension` + content-hashed ESM loader (`impl-<hash>.js`) | GSettings `org.cinnamon` `enabled-extensions` array + D-Bus `org.Cinnamon.ReloadXlet(uuid, "EXTENSION")` & `GetRunningXletUUIDs()` | `cinnamon-6.6.9/js/ui/extensionSystem.js:18, 29-31` & `cinnamonDBus.js:92-99, 352` |
| **Compositor Session Probe** | `XDG_CURRENT_DESKTOP` contains `GNOME` / D-Bus `org.gnome.Shell` | `XDG_CURRENT_DESKTOP` contains `X-Cinnamon` or `Cinnamon` / D-Bus `org.Cinnamon` | `cinnamon-6.6.9/js/ui/cinnamonDBus.js` |
| **Window Actor Enumeration** | `global.get_window_actors()` | `Meta.get_window_actors(global.display)` | `cinnamon-6.6.9/js/ui/windowManager.js:436` |
| **VSync First-Frame Deferral** | `global.compositor.get_laters().add(Meta.LaterType.BEFORE_REDRAW, cb)` | `Meta.later_add(Meta.LaterType.BEFORE_REDRAW, cb)` + `Meta.later_remove(id)` | `muffin-6.6.3/src/meta/util.h:206-211` |
| **Window Geometry & Actions** | `win.get_frame_rect()`, `move_resize_frame`, `make_above`, `stick`, `activate`, `minimize`, `unminimize`, `delete` | Identical `Meta.Window` C methods exposed to GJS (`meta_window_move_resize_frame`, `meta_window_make_above`, `meta_window_stick`, etc.) | `muffin-6.6.3/src/meta/window.h:125-388` |
| **Desktop Panels & Struts** | Single top panel (`Main.panel.height`) + `Main.layoutManager.addChrome(actor, { affectsStruts: true })` | Multi-edge `Main.panelManager.panels` (`monitorIndex`, `panelPosition`, `height`/`width` on Top/Bottom/Left/Right) + `Main.layoutManager.addChrome(actor, { affectsStruts: true, affectsInputRegion: false })` | `cinnamon-6.6.9/js/ui/layout.js:547-572` & `panel.js:193-209` |
| **Show Desktop Toggle** | Custom minimize/restore tracking | Built-in `global.workspace_manager.toggle_desktop(global.get_current_time())` | `cinnamon-6.6.9/js/ui/gestures/actions.js:277` |
| **Arbitrary Window Thumbnails** | `Shell.Screenshot` / `Meta.WindowActor.paint_to_content()` | `Meta.ShapedTexture` (`meta_window_actor_get_texture(actor)` → `stex.get_image(clip)`) written to `$XDG_RUNTIME_DIR` PNG/SHM | `cinnamon-6.6.9/src/cinnamon-screenshot.c:344-345` |
| **Nested Dev Resolution Var** | `MUTTER_DEBUG_DUMMY_MODE_SPECS` + `--devkit` + `--wayland-display=` | `MUFFIN_DEBUG_DUMMY_MODE_SPECS` + `--nested` *(auto-socket via `wl_display_add_socket_auto()`)* | `muffin-6.6.3/src/backends/meta-monitor-manager-dummy.c:148` & `meta-wayland.c:479` |

#### 3.2.3 Self-Deploying Bridge, 4-Edge Struts, Live Previews & Safety Invariants
*(Full `org.wayplank.CinnamonBridge` D-Bus wire contract documented in [`HAL_BUSES.md §3.4b`](HAL_BUSES.md#34b-cinnamon--muffin-wayland-data-path-planned-v081-rc2-companion-gjs-extension-wayplank-bridgewayplankorg--orgwayplankcinnamonbridge))*:
1. **Monolithic Self-Deployment (`#39` Write-Only-On-Change Guard):** `MuffinBackend.vala` embeds `metadata.json` (`"cinnamon-version": ["6.0", "6.2", "6.4", "6.6", "6.8"]`) and `extension.js` verbatim, rewrites `~/.local/share/cinnamon/extensions/wayplank-bridge@wayplank.org/` only when content changed, appends the UUID to GSettings `org.cinnamon` `enabled-extensions`, and hot-reloads via `org.Cinnamon.ReloadXlet("wayplank-bridge@wayplank.org", "EXTENSION")`. `disable()` disconnects every signal, cancels pending `Meta.later_add()` via `Meta.later_remove()`, removes all `addChrome` strut actors, and unexports D-Bus cleanly.
2. **4-Edge Panel-Aware Strut Purity (Pitfall #9 & #10):** Because Cinnamon allows panels on any of the 4 edges (`Main.panelManager.panels`), every synthetic `Main.layoutManager.addChrome(actor, { affectsStruts: true, affectsInputRegion: false })` strut anchors strictly to physical `Main.layoutManager.monitors[idx]`, offsetting inward **only** by the fixed thickness of non-autohide Cinnamon panels on that `(monitorIndex, edge)` — never by shrinking `work_area` — guarded by 3-way `(enabled, thickness, position, monitor_rect)` idempotence.
3. **Non-Focus-Stealing Live Thumbnails (`Meta.ShapedTexture`):** Because `Cinnamon.Screenshot.screenshot_window()` only captures the focused window (`cinnamon-screenshot.c:520`), `CaptureWindow(id, dest_path)` reads `meta_window_actor_get_texture(actor)` → `Meta.ShapedTexture.get_image(clip)` (forcing full opacity where required, Pitfall #3) to `$XDG_RUNTIME_DIR` PNG so Zone 1 `DrawingService.load_png_pixbuf_fast()` decodes it in RAM with zero GVFS IPC, degrading cleanly to cached preview/icon when minimized.
4. **Mandatory Compositor Safety Invariants:** Exact `===` surface classification (`wmClass === ''` + exact match on `'wayplank'`, `'wayplank-hover'`, `'wayplank-folder-menu'`, `'wayplank-hover-cards'`, `'wayplank-poof'` + `notify::wm-class` listener, Pitfall #11); zero `GLib.Timeout.add`/`GLib.idle_add` presentation timers (`Meta.later_add(BEFORE_REDRAW)` + `get_compositor_private()` guard, Pitfall #1); never `make_above()`/`raise()` native `xdg_popup` `Gtk.Menu` surfaces (`MetaStack` safety); and `50 ms` caption-storm debouncing.

#### 3.2.4 Zone 3A Integration Seams, Nested Dev Workflow & Staged `V0.8.1` Milestones (`M1` ➔ `M4`)
- **Planned Zone 3A Seams (`0` Zone 1/2 edits, `0` Linux/BSD/Windows kernel edits, `0` KWin/Mutter/Labwc edits):**
  1. `hal/Freedesktop/Muffin/MuffinBackend.vala` *(New — `Copyright (C) 2026-2027 Sergio Melas`)*: `WindowBackend`, `IThumbnailProvider`, `org.wayplank.CinnamonBridge` proxy & monolithic GJS deployer.
  2. `hal/Freedesktop/FreedesktopHalBootstrap.vala`: Detects `X-Cinnamon`/`Cinnamon` (`XDG_CURRENT_DESKTOP`) or D-Bus `org.Cinnamon` on Wayland and binds `MuffinBackend` + `PlatformCapabilities`.
  3. `hal/Freedesktop/{WindowControl,Shell/LayerShellDockShell}.vala`: Routes `is_muffin()` IPC positioning (`dock1`–`dock4`, popups, struts) cleanly alongside `MutterBackend`.
  4. `builders/linux/BuildBin.sh` & `builders/bsd/BuildBsd.sh`: Adds `hal/Freedesktop/Muffin/*.vala` into Zone 3A compilation & Firewall Gate 4.
- **Fast Nested Verification (full commands in [`WAYPLANK_COMPOSITORS_CHEATSHEET.md §5`](../../FAT/Test%20Files/WAYPLANK_COMPOSITORS_CHEATSHEET.md)):**
  ```bash
  MUFFIN_DEBUG_DUMMY_MODE_SPECS=1600x900 dbus-run-session sh -c '
    cinnamon --wayland --nested --no-x11 &
    sleep 2
    WD="$(ls -t "$XDG_RUNTIME_DIR"/wayland-[0-9]* 2>/dev/null | grep -v "\.lock$" | head -n1 | xargs basename)"
    WAYLAND_DISPLAY="${WD:-wayland-1}" XDG_CURRENT_DESKTOP=X-Cinnamon env -u DISPLAY ./build/linux/wayplank -d
  '
  ```
- **Staged `V0.8.1` (RC2) Execution Plan:**
  - [ ] **`M1` — Extension Skeleton, D-Bus Handshake & Window Enumeration:** Deploy `wayplank-bridge@wayplank.org`, enable via `org.cinnamon enabled-extensions` + `ReloadXlet`, export `org.wayplank.CinnamonBridge`, and verify `GetWindows()` / `PerformAction()` / `ToggleShowDesktop()` / `WindowsChanged` (`50 ms` debounce).
  - [ ] **`M2` — Dock Anchoring (`dock1`–`dock4`), 4-Edge Panel-Aware Struts & Popups:** `Meta.later_add(BEFORE_REDRAW)` positioning for docks + all popups + 3-way idempotent `addChrome` struts respecting `Main.panelManager.panels` + `#48` input-region pass-through.
  - [ ] **`M3` — Live Thumbnails (`Meta.ShapedTexture`), Multi-Monitor & Teardown Hardening:** Non-focus-stealing `CaptureWindow()`, hotplug safety, `disable()` leak audit, and 8-Gate HAL Firewall + Pitfall #14 `objdump` verification across `.deb`, `.rpm`, and `.pkg`.
  - [ ] **`M4` — ISA-88 Gate 2 Qualification (`FAT 0.8.1` — 8 Platforms):** Add **Session 8: LINUX — CINNAMON (Muffin Wayland Backend)** (~140 tests → **`~1,140` tests / 8 platforms**) and re-qualify touched Zone 3A points (`3.10`, `14.2`, `0. Crashes`) across KWin, Mutter, and Labwc before closing Issue `#50`.

---

## 4. Compile-Time Target Matrix & Automated Dual-Zone HAL Purity Firewall

Each platform builder compiles the **exact same Zone 1 (`src/`, `lib/`, `vapi/core/`) and Zone 2 (`hal/Interfaces/`) sources**, pairing them solely with that platform's southbound Zone 3 `hal/` driver directories:

| Build Script | Target Milestone | Output Artifact | Compiled Source Directories | Linked Platform Libraries |
| :--- | :---: | :--- | :--- | :--- |
| **`./builders/linux/BuildDeb.sh` / `BuildRpm.sh`** | **`v0.7.2+` (Live)** | `build/linux/wayplank` (`.deb` / `.rpm`) | `src/` + `lib/` + `vapi/core/` + `hal/Interfaces/` + `hal/Freedesktop/` + `hal/Linux/` + `vapi/freedesktop/` | `gtk+-3.0`, `gtk-layer-shell-0`, `gio-unix-2.0`, `wayland-client` |
| **`./builders/windows/BuildWin.sh` / `BuildNsis.sh`** *(See [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md))* | **`v0.7.3+` (Live)** | `build/windows/wayplank.exe` (Zero-DLL PE32+) & NSIS `.exe` | `src/` + `lib/` + `vapi/core/` + `hal/Interfaces/` + `hal/Windows/` + `vapi/windows/` | Static GTK3/Cairo/GLib `.a` group + 25 stock Win32 OS DLLs |
| **`./builders/bsd/BuildBsd.sh` / `BuildPkg.sh`** *(See [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md))* | **`v0.7.4` (Live)** | `build/bsd/wayplank` & `.pkg` | `src/` + `lib/` + `vapi/core/` + `hal/Interfaces/` + `hal/Freedesktop/` + `hal/BSD/` + `vapi/freedesktop/` + `vapi/bsd/` | `gtk+-3.0`, `gtk-layer-shell-0`, `gio-unix-2.0`, `wayland-client`, `procstat`, `devstat`, `kvm` |

### Automated Dual-Zone HAL Purity Firewall (`BuildBin.sh` — Enforced in `v0.7.2+`)
With Move 4 implemented on `hal-v0.7.2`, `BuildBin.sh` enforces a strict pre-compile firewall over **both Zone 1 (`src/`, `lib/`, `vapi/core/`) and Zone 2 (`hal/Interfaces/`)** — alongside `#ifndef _WIN32` guarding weak ELF symbol probes in `lib/gtk-compat.c` and Unix install prefixes in `include/config.h`, `vapi/freedesktop/unix-compat.vapi` isolating `<unistd.h>`/`<sys/prctl.h>`, and `GLib.Memory.set()` replacing `Posix.memset` in `lib/Drawing/Surface.vala`:

```bash
# Enforced automatically in BuildBin.sh before valac runs (starting in v0.7.2):
FORBIDDEN_ABOVE_DRIVERS='GtkLayerShell|GdkWayland|GdkX11|GdkWin32|Posix\.|GLib\.Unix|UnixFDList|UnixInputStream|sys/prctl\.h|unistd\.h|DesktopAppInfo|GDesktopAppInfo|\bAppInfo\b|KeyFileDesktop|VolumeMonitor|RecentManager|show_uri|\[DBus|DBusConnection|DBusProxy|DBusManager|DBusClient|BusType\.|Bus\.(get|own_name|watch_name)|Dbusmenu|HAVE_DBUSMENU|UnityClient|IPortalThemeBus|/proc/|/sys/|/dev/i2c|/var/lib/|/usr/share|/usr/local/share|trash://|\.desktop\b|x-(desktop|gnome-app-info|kde-appmenu)|WindowControl|WindowCapabilities|\bWindowBackend\b|KWin|MutterBackend|LabwcBackend|WlrBridge|SurfaceCoordinateService|BrightnessControl|XdgSession|environment_is_session_|Shell\.(parse_argv|quote)|find_program_in_path|spawn_command_line|spawn_async|spawn_sync|has_prefix\s*\(\s*"/|has_prefix\s*\(\s*"~/|Win32|HWND'

if grep -rnE "$FORBIDDEN_ABOVE_DRIVERS" src/ lib/ hal/Interfaces/ vapi/core/; then
    echo "❌ HAL FIREWALL VIOLATION: OS/Compositor/Bus/Path leak detected in Core or Agnostic Translator Layer!"
    exit 1
fi
```

---

## 5. Multi-OS Consolidation & Release Candidate Roadmap (`v0.7.2` ➔ `V0.8.0` RC1 ➔ `V0.8.1` RC2 Cinnamon/Muffin)

```mermaid
flowchart LR
    B1["❄️ v0.7.1.2 Beta 2: 375/375"] ==> B2["🔀 v0.7.2 Beta 3: HAL Freeze (397/397)"];
    B2 ==> B3["🪟 v0.7.3.2 Beta 4: hal/Windows/ (529/529)"];
    B3 ==> B4["😈 v0.7.4 / V0.7.4.2+ Beta 5: hal/BSD/ + ITrayBus (970/970)"];
    B4 ==> B5["🌍 V0.7.5 Beta 6: Zero-Stub 36/36 + Atlas (984/984)"];
    B5 ==> RC1["🚀 V0.8.0 RC1 (FROZEN): 7-Platform 984/984 (100.0%)"];
    RC1 -.-> RC2["🌿 V0.8.1 RC2 (PLANNED): Cinnamon / Muffin Wayland (#50)"];
```

### Phase 1 — `v0.7.2` (Public Beta 3 — Qualified `397/397`): Agnostic Boundary Translator & Linux Freeze (`MOC-0.7.2-HAL-001`)
- [x] **Move 1 — Physical Directory Skeleton & Zero-Logic Driver Relocation:** Created `hal/{Interfaces,Freedesktop,Linux}/` & `vapi/{core,freedesktop}/`, relocated `21` backend/protocol/VAPI files, and wired `BuildBin.sh` & `po/generate_translations.py`.
- [x] **Move 2 — Compositor Shell, Input-Region, Thumbnail & Capability Translators (`[M2-01]`–`[M2-25]`):** Froze `Hal`, `PlatformCapabilities`, `IDockShell`, `IWindowBackend`, and `IThumbnailProvider`; extracted `FreedesktopHalBootstrap.vala` & `LayerShellDockShell.vala`; purified all `13` Core widget/layout/controller callers.
- [x] **Move 3 — Bus, Telemetry, Docklets, C/VAPI, Runtime Translators & 33-Item Remediation (`[M3-01]`–`[M3-52]`):** Froze `IBusBackend`, `ISystemTelemetry`, and `IPlatformRuntime`; relocated `<unistd.h>`/`<sys/prctl.h>` to `vapi/freedesktop/unix-compat.vapi`; retired `Unity.vala`/`DBusManager.vala`/`lib/DBus/`.
- [x] **Move 4 — `IAppSystem` Data Translator, Cross-OS Path/Argv Purity & Firewall (`[M4-01]`–`[M4-40]`):** Froze `IAppSystem` & `IAppMenuBus`, activated the 8-Gate Dual-Zone HAL Purity Firewall (`GREEN`), certified `65,025/65,025` Identity Matrix parity, and concluded **`FAT 0.7.2` (`397/397`, `100.0%`)**.

### Phase 2 — `v0.7.3` / `v0.7.3.2` (Public Beta 4 — Qualified `529/529`): Native Windows Southbound Plug-In (`hal/Windows/`)
- [x] **Moves W1–W6 — `WindowsHalBootstrap` & `hal/Windows/` Plug-In:** Implemented `hal/Windows/{WindowsHalBootstrap,Compositor,Bus,AppSystem,Telemetry}/` and `builders/windows/{BuildWin,BuildNsis}.sh` ([HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)) producing Zero-DLL `build/windows/wayplank.exe` & `WayPlank-<ver>-Setup.exe` (`529/529`, `100.0%`).

### Phase 3 — `v0.7.4` / `V0.7.4.2+` (Public Beta 5 — Qualified `970/970`): Native FreeBSD Plug-In (`hal/BSD/`), `ITrayBus` & Labwc Previews
- [x] **Milestones B1–B5 — `BsdKernelBootstrap` & Shared `hal/Freedesktop/`:** Plugged native `hal/BSD/` ([HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md)) under shared `hal/Freedesktop/` (`KWin`, `Mutter` `v074_bridge_8` ➔ `v074_bridge_9`, `Labwc`), unified `builders/{linux,bsd,windows}/` → `build/{linux,bsd,windows}/`, added Labwc `0.20+` `ext-image-copy-capture-v1` live previews (`#43`) and `ITrayBus` (`PR #47` / `Win32TrayBus`), and closed `FAT 0.7.4` at `970/970` (`100.0%`).

### Phase 4 — `V0.7.5` (Public Beta 6 — CONCLUDED & FROZEN `984/984`): Full-HAL Zero-Stub Parity (`36/36`) & Unified Atlas
- [x] **`MOC-0.7.5-HAL-PARITY-001` (`36/36` `100.0%`):** Added KWin per-dock/per-monitor reserve (`set_reserve_space_for_monitor`, 4-way idempotent `DockAnchorCache`, hotplug re-send, crash-free `replay_active_reserves()`), Labwc `ext-image-copy-capture-v1` all 8 Wayland buffer transforms + `wlr-toplevel-bridge.c` `dock_output` matching & `showing_desktop` cleanup, and Windows `Win32Shell` `primary_monitor_changed` / AppBar workarea compensation / native COM `IDropTarget` + `HSHELL_FLASH` `DemandsAttention` (`FAT/2026-12-05 FAT 0.7.5.txt`, `984/984` `100.0%`).

### Phase 5 — `V0.8.0` (Release Candidate 1 — CONCLUDED & FROZEN `984/984` `100.0%`, `2026-12-31`): RC1 Compositor & Shell Stabilization (`MOC-0.8.0-RC1-SYNC-001`)
- [x] **Issue `#48` GNOME/Mutter Post-Login Deadzone, Layer-Shell Popup Offset & Win32 Deferred AppBar:** Fixed GNOME/Mutter startup `Reserve Screen Space` click-swallowing deadzone in Zone 1 `DockWindow.vala` (`!get_mapped()` guard + `unmap`/`map_event`/`configure_event`/`scale-factor` input-mask resync, `0` Mutter edits), eliminated KWin/Labwc reserve-space popup double-offset in `LayerShellDockShell.vala` (`active_dock_caches` `GLib.WeakRef`), fixed Windows pre-realize `SHAppBarMessage` drop in `Win32Shell.vala` (`wp-win32-pending-excl`), added `Win32Backend.vala` `get_process_aumid(pid)` UWP/MSIX fallback, and verified `TrayPopupWindow` (`PopupSurfaceKind.FOLDER_MENU`) across all 4 compositors (`FAT/2026-12-31 FAT 0.8.0.txt`, `984/984` `100.0%` CONCLUDED & FROZEN).

### Phase 6 — `V0.8.1` (Release Candidate 2 — Planned): Native Cinnamon / Muffin Wayland Backend (Issue `#50`)
- [ ] **Design-Before-Build Blueprint Approved ([`§3.2`](#32-cinnamon--muffin-wayland-design-before-build-blueprint-v081--rc2-target--issue-50) & [`HAL_BUSES.md §3.4b`](HAL_BUSES.md#34b-cinnamon--muffin-wayland-data-path-planned-v081-rc2-companion-gjs-extension-wayplank-bridgewayplankorg--orgwayplankcinnamonbridge)):** Implement Zone 3A **`hal/Freedesktop/Muffin/`** (`MuffinBackend.vala`, self-deploying Cinnamon extension `wayplank-bridge@wayplank.org`, `org.wayplank.CinnamonBridge` D-Bus protocol, `org.Cinnamon.ReloadXlet` live hot-reload, `Meta.ShapedTexture.get_image()` preview capture, `Main.layoutManager.addChrome({ affectsStruts: true })` 4-edge Panel Mode struts, and `FreedesktopHalBootstrap` `X-Cinnamon`/`Cinnamon` routing) across Milestones `M1`–`M4` with **zero edits to Zone 1 Core or Zone 2 `hal/Interfaces/`**, expanding live Wayland qualification to **Linux Mint 27+ / Debian / FreeBSD Cinnamon Wayland** (nested qualification via `MUFFIN_DEBUG_DUMMY_MODE_SPECS=1600x900`).
