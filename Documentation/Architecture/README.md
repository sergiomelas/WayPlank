# 🏛️ WAYPLANK MASTER SYSTEM ARCHITECTURE OVERVIEW

> **Canonical Top-Level Engineering Blueprint for the Unified Multi-Compositor & Multi-OS WayPlank Codebase**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-MASTER-001` • **Revision `2.21`** (`2026-12-06` • **`V0.7.5` Public Beta 6 — CONCLUDED & FROZEN `100.0%` 7-Platform FAT Qualified [`984/984` = `100.0%`, `1,000` defined, `877 [ok]`, `99 [ko->ok]` (`+6` on `0. Crashes`), `8 [ko->imp]`, `16 [NA]`, `0 [ko]`, `0 [  ]`]**: Zone 1 Core features + **`MOC-0.7.5-HAL-PARITY-001` (`36/36` `100.0%` Full-HAL Zero-Stub Convergence across Windows `P1`/`P2` & Freedesktop/Linux/FreeBSD `P3`)** + mirrored **`Add Effect`** [`pin-animation` `0..8`] 60 FPS live zoomed arrival renderer, homogeneous 4-card **35-style** Icons Visual Effects bar, pre-drop Smart Pinned Accordion auto-unfold, silent `PinAnimation = UnpinAnimation` migration, Conformal Web Mercator unified **`2×` overzone physical-political & Triple-Agency Off-Thread Band-Parallel Satellite Weather Atlas** [`WeatherMapWindow.vala`, `MOC-0.7.5-SATIR-005`] + **Solar World Clock** [`docklet://worldclock`], symmetrical `8×2` = 16 Docklets grid / `18` built-in docklets + opt-in System Tray, `108` SVGs, `48` GSettings keys, and **`671/671`** 9-language localization; 8-Gate HAL Purity Firewall `GREEN`, Zero-DLL `wayplank.exe` at 25 Stock OS DLLs)  
> **Unified Brand & Executables:** **WayPlank** (`build/linux/wayplank` on Linux • `build/bsd/wayplank` on FreeBSD • `build/windows/wayplank.exe` on Windows `7 ⟷ 11+`)  
> **Active Public Baseline (`main`):** **`V0.7.5` (Public Beta 6 — CONCLUDED & FROZEN `984/984` `100.0%`, `1,000` defined, `0 [ko]`, `0 [  ]`, `36/36` HAL Parity across all 7 Platforms; Prior Frozen Baseline `V0.7.4.2+` `970/970` `100.0%`)**  
> **Completed Consolidation Gate:** **`v0.7.2`** (Linux HAL Freeze) → **`v0.7.3.2`** (Windows `hal/Windows/` Plug-In) → **`v0.7.4`** (FreeBSD `hal/BSD/` Plug-In — `100.0%` 7-Platform Qualified)  
> **Quick Links:** [Repository Root `README.md`](../../README.md) • [User Guide (`USER_GUIDE.md`)](../USER_GUIDE.md) • [Historic Archive (`Historic/`)](../Historic/README.md) • [Contributing (`CONTRIBUTING.md`)](../../CONTRIBUTING.md) • [Lifetime Bug Register](../../FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md)

---

## 📌 Table of Contents

1. [ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate](#1-isa-88-management-of-change-moc-governance--design-before-build-gate)
2. [Executive Architectural Vision & The Agnostic Boundary Translator Layer](#2-executive-architectural-vision--the-agnostic-boundary-translator-layer)
   - [2.1 Formal Definition of the Agnostic Boundary Translator Layer (`hal/Interfaces/`)](#21-formal-definition-of-the-agnostic-boundary-translator-layer-halinterfaces)
   - [2.2 Master 3-Zone Dichotomic Architecture Scheme](#22-master-3-zone-dichotomic-architecture-scheme)
3. [Navigation Map of the Architecture Specification Suite](#3-navigation-map-of-the-architecture-specification-suite)
4. [Target Repository Layout & Physical Isolation (`v0.7.2` Linux ➔ `v0.7.3` Windows ➔ `v0.7.4` FreeBSD)](#4-target-repository-layout--physical-isolation-v072-linux--v073-windows--v074-freebsd)
   - [4.1 Why `Freedesktop` + `Linux` + `BSD` + `Windows` (Instead of `POSIX`)](#41-why-freedesktop--linux--bsd--windows-instead-of-posix)
   - [4.2 Canonical Repository Directory Tree](#42-canonical-repository-directory-tree)
   - [4.3 Dichotomic Separation: Portable `src/` + `lib/` vs Translator `hal/Interfaces/` vs Drivers `hal/*/`](#43-dichotomic-separation-portable-src--lib-vs-translator-halinterfaces-vs-drivers-hal)
5. [Complete 112-File Diffused-to-Translated Migration Map (`v0.7.1.2` ➔ `v0.7.2` Freeze)](#5-complete-112-file-diffused-to-translated-migration-map-v0712--v072-freeze)
6. [Incremental Execution Plan & Automated Dual-Zone HAL Purity Firewall (Local to Sergio PC)](#6-incremental-execution-plan--automated-dual-zone-hal-purity-firewall-local-to-sergio-pc)

---

## 1. ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate

Every structural modification between the qualified **`v0.7.1.2`** baseline and the **`v0.7.2`** HAL freeze is governed under **ISA-88 Management of Change (`MOC-0.7.2-HAL-001`)**:

| MOC Control Attribute | Normative Engineering Specification |
| :--- | :--- |
| **MOC Identifier & Revision** | **`MOC-0.7.2-HAL-001` (`Rev 2.0` — 2026-11-14)** • Approval Authority: **Sergio Melas** (Maintainer) |
| **Change Rationale** | Establish a strict **dichotomic separation** between **100% OS-Agnostic Core (`src/` + `lib/`)** and **OS/Compositor/Bus Drivers (`hal/*`)** via an explicit **Agnostic Boundary Translator Layer (`hal/Interfaces/`)**, eliminating all Linux, BSD, Wayland, D-Bus, XDG, POSIX, and Windows assumptions above the translator prior to `v0.7.3` Windows integration. |
| **Mandatory Execution Sequence** | **1. Design & Document (`Documentation/Architecture/*.md`)** → **2. Human MOC Validation** → **3. Northbound Agnostic Translator (`hal/Interfaces/`)** → **4. Southbound Driver (`hal/{Freedesktop,Linux}/`)** → **5. Core Caller Purification (`src/` + `lib/`)** → **6. `WAYPLANK_NO_PROMPT=1 ./BuildDeb.sh` (`0` warnings)** → **7. Live 3-Compositor ISA-88 `FAT 0.7.2` Sign-Off (`100.0%`)**. |
| **Rule of Iron (*Translator Before Move*)** | **NEVER** raw-move an OS- or D-Bus-coupled class (`DBusManager`, `Unity`, `SystemTheme`, `Environment`, `Trash`, `Ejector`, etc.) into `hal/` while leaving D-Bus/Wayland/XDG/POSIX names, `GLib.Variant` wire tuples, Unix `has_prefix("/")` path checks, or POSIX `Shell.parse_argv` backslash stripping inside `src/`, `lib/`, `hal/Interfaces/`, or `vapi/core/`. Always create the **Agnostic Boundary Translator** first. |
| **Full 112-File Scope Accounting** | **`112 / 112` repository code/protocol/VAPI files audited** across 6 top-down + bottom-up passes: **`21`** driver/protocol/VAPI files relocated in Slice 1 (`Move 1`, with `4` boundary files scheduled for translator purification), **`28`** files verified 100.0% OS-agnostic Pure Core today (zero edits), and **`63`** files in `src/`+`lib/`+`include/` purified across **`74` discrete translator chunks**. |
| **ISA-88 Phase B FAT Reset Policy** | Any test point whose underlying window matching, surface geometry, input region, D-Bus broker, docklet telemetry, or autostart code path is touched by `MOC-0.7.2-HAL-001` is actively reset to **`[  ]`** for mandatory live re-qualification across **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **Labwc** before `v0.7.2` merges to `main`. |

### Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial multi-compositor & multi-OS architecture specification suite (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Formalized the **Agnostic Boundary Translator Layer (`hal/Interfaces/`)**; purged Freedesktop/D-Bus naming bias (`IPortalThemeBus` → `IDesktopThemeBus`, `UnityClient` → `ILauncherBadgeClient`, moved Wayland auto-router to `hal/Freedesktop/FreedesktopHalBootstrap.vala` and Unix `unistd.h`/`sys/prctl.h` out of `vapi/core/`); expanded migration scope to full **112-file / 74-chunk** rescan (`ITrashProvider` for `trash:///`, `IEjectorProvider` for `VolumeMonitor`, `IDockShell.apply_input_region`, cross-OS `Path.is_absolute()` & `parse_command_argv` preserving Windows `\`). |
| **`2.2`** | `2026-11-15` | Sergio Melas | **`MOC-0.7.2-HAL-001` Moves 1–3 Remediation Closure (`backup/0.7.2-move-3b`):** Completed 4-pass convergence audit across `140/140` files (`Delta = 0`) and closed all `33/33` Moves 1–3 remediation items across Sub-Gates A, B & C (`FAT 0.1`, `FAT 6.9`, portable Cairo `ImageSurface`, `g_ascii_formatd`, Win32/DOS path & theme guards, and `13` new WayPlank GResource fallback SVGs bringing embedded vector icons to `63`). |
| **`2.3`** | `2026-11-15` | Sergio Melas | **`MOC-0.7.2-HAL-001` Move 4 Sub-Gate M4-A (`backup/0.7.2-move-4a`):** Froze `IAppSystem`, `IAppMenuBus`, and `IPlatformRuntime` path/schema hooks (`0` leaks in `hal/Interfaces/` + `vapi/core/`), implemented `XdgAppSystem`, `AppMenuDbusService`, and expanded `LinuxProcessInspector`, and live-verified `3/3` compositors. |
| **`2.4`** | `2026-11-16` | Sergio Melas | **`MOC-0.7.2-HAL-001` Move 4 Sub-Gate M4-B (`backup/0.7.2-move-4b`):** Purified all `24` non-solver Core files in `src/` and `lib/` onto `Hal.Apps` and `Hal.Runtime`, remediated Mutter `v072_bridge_1` `move_frame` popup positioning, direct `org.gnome.Shell.Extensions` D-Bus activation (eliminating 25s portal timeout), and uniform `44px` tooltip clearance across KWin/Mutter/Labwc (`3/3` live smoke-verified). |
| **`2.5`** | `2026-11-16` | Sergio Melas | **`MOC-0.7.2-HAL-001` Move 4 Sub-Gate M4-C & `40/40` Closure (`backup/0.7.2-move-4`):** Purified `ApplicationIdentity`, `ApplicationDiscovery`, and `Matcher` (`0` Zone 1/Zone 2 leaks across `143/143` files), activated the pre-compile **Dual-Zone HAL Purity Firewall** in `BuildBin.sh` (`GREEN`), certified `100.0%` SHA-256 parity on the `65,025`-case Identity Engine Matrix, replaced browser session polling timers with zero-timer `inotify` (`IAppSystem.browser_sessions_changed`), hardened Mutter `v072_bridge_2` `BEFORE_REDRAW` hotplug safety, retained `PreferencesWindow` focus across edge/monitor switches, added multi-choice batched *Docklets* submenu selection, and reconciled `37 [ko->test]` remediations across `399` tests in `FAT/2026-11-17 FAT 0.7.2.txt`. |
| **`2.6`** | `2026-11-19` | Sergio Melas | **`v0.7.3` Public Beta 4 Closure (Milestones `W1` ➔ `W6`):** Completed native Windows `7 ⟷ 11+` southbound driver plug-in (`hal/Windows/{Compositor,Bus,AppSystem,Telemetry}/`, `BuildWin.sh` 20-lib static MinGW sysroot + built-in `lunasvg`, `BuildNsis.sh` 64-bit installer) with `0` edits to frozen Zone 2 `hal/Interfaces/` or Linux HAL (`8/8` HAL Purity Firewall `GREEN`, Zero-DLL Gate `GREEN` at 24 stock Windows OS DLLs), achieving **`100.0%` 4-Platform FAT Qualification (`525/525` Applicable Passed, `0 [ko]`)** in `FAT/2026-11-22 FAT 0.7.3.txt`. |
| **`2.7`** | `2026-11-22` | Sergio Melas | **`v0.7.3.2` Public Beta 4 Hotfix Closure (`529/529` `100.0%` 4-Platform Qualified):** Added Zone 1 `ReleaseMetadata.vala` (root `VERSION` INI compiled into `GResource` `meta/VERSION`), Zone 1 `CustomNameService.vala` (non-destructive `Rename Shortcut...` in `launcher-names.ini`), cross-dock folder-pinned app suppression, per-family Chromium `Local State` profile formatting, live Light/Dark sync on `HoverWindow`/`FolderMenuWindow`/`WindowCardsWindow`, Zone 3 `Hal.Apps.is_folder_metadata_file()` + debounced `FileDockItem`/`ApplicationDiscovery` refresh & non-destructive `XdgAppSystem` cache pruning (instant Linux `1.10` `Change Icon...`), Windows COM `IApplicationDocumentLists` per-app Recent Files (`12.2`), Windows `< 0.5 s` persistent `.lnk` index cache + deleted local `.lnk` eviction, `ITaskbarList::DeleteTab` with `taskbar_hidden` guard, WinRT `GSMTC` (`win32-media-bridge.c`), WMI+DXVA2 brightness, `572/572` 8-language localization, and removal of all remaining non-`_full` `Gdk.threads_add_*` calls (`8/8` HAL Firewall `GREEN`, `0` Pitfall #14 UAFs, Zero-DLL Gate `GREEN` at 25 stock Windows OS DLLs). |
| **`2.8`** | `2026-11-22` | Sergio Melas | **`MOC-0.7.4-BSD-001` Spec-First Architecture Expansion:** Added **`HAL_LINUX_BACKEND.md`** (`DOC-ARCH-LIN-007` Rev 1.0 — As-Built Zone 3B Linux kernel backend specification & 14 `wayplank_hal_kernel_*` link-seams) and **`HAL_BSD_BACKEND.md`** (`DOC-ARCH-BSD-006` Rev 1.0 — Design-Before-Build FreeBSD Zone 3C kernel backend blueprint using `libprocstat`, `sysctl`, `libdevstat`, OSS `<sys/soundcard.h>`, `<sys/backlight.h>`, `getifaddrs`/`PF_ROUTE`, `BuildBsd.sh` & `BuildPkg.sh`), establishing full 1:1 backend specification symmetry across Linux, FreeBSD, and Windows. |
| **`2.9`** | `2026-11-25` | Sergio Melas | **`v0.7.4` Final Public Beta 5 & `MOC-0.7.4-BSD-001` As-Built Closure (`942/942` `100.0%` 7-Platform Qualified):** Promoted `hal/BSD/` to Live As-Built across all 3 FreeBSD compositors (GNOME/Mutter, KDE Plasma 6/KWin, Labwc), unified `builders/{linux,bsd,windows}/` ➔ `build/{linux,bsd,windows}/` (`builders/README.md` & `build/README.md`), added Zone 1 Free Mode Smart Accordion with damped-L² folder scoring and per-dock Mode/Count (`#31`, `FAT 6.19`), 4-tier Windows hardware brightness hardening (`#38`, `FAT 6.10a/b`), capability-driven multi-OS `Workspace Only`, priority Network Docklet + 4-arc Wi-Fi SVGs (`107` SVGs, `588/588` strings), `CustomIconService`, Mutter `v074_bridge_8` (`xdg_popup` `MetaStack` guard + atomic `move_resize_frame` + transient parent focus), cross-OS Intellihide/Dodge Active popup parent-focus retention (`HideManager.active_family_intersects()`), and one-click `OK` stale `.dockitem` cleanup. |
| **`2.12`** | `2026-12-03` | Sergio Melas | **`MOC-0.7.4-TRAY-002` (`V0.7.4.2+` System Tray `ITrayBus` + Performance & Deadlock Hardening — CONCLUDED & FROZEN `970/970` `100.0%`):** Added the 8th pure Vala Zone 2 contract **`ITrayBus`** (`hal/Interfaces/ITrayBus.vala`, `Hal.Tray`, `PlatformCapabilities.supports_system_tray`) backed by Freedesktop `StatusNotifierHost` (`hal/Freedesktop/Dbus/StatusNotifierHost.vala` — SNI + `DBusMenu` with bounded `350 ms` timeout & `Cancellable` teardown) on Linux/FreeBSD and lightweight background-app bridge `Win32TrayBus` (`hal/Windows/Bus/Win32TrayBus.vala` — reusing `Win32AppSystem` + `Hal.Windows`, `0` extra DLLs) on Windows; implemented Option A UX (dedicated rightmost `[Tray]` zone before Trash, per-dock `Dock1..4ShowTray`, compact scaled slots `50–100%`, independent `›\|`/`«\|` expander, grab-to-reorder inside `[Tray]`, Tray-only dock persistence, `0 [CRITICAL]` startup/shutdown lifecycle); added `ApplicationDiscovery` `WindowEvalCache` eliminating high-density Desktop DnD/focus freezes, cross-OS deadlock/pipe-EOF hardening, and `604/604` 9-language localization (`FAT 6.21 [ko->ok]` & `11.9 [ok]` qualified across all 7 platforms). |
| **`2.13`** | `2026-12-04` | Sergio Melas | **`V0.7.5` Public Beta 6 Baseline Sync (Pure Zone 1 Core — Zero Zone 2/3 HAL Edits):** Added mirrored **`Add Effect`** (`pin-animation` `0..8`) + **`Remove Effect`** (`unpin-animation` `0..8`) in a homogeneous 4-card Icons Visual Effects bar (**35 visual effects**), live 60 FPS in-dock zoom-synchronized arrival rendering (`DockRenderer.pin_anims` sharing `PoofWindow.render_effect_frame()`), pre-drop Smart Pinned Accordion auto-unfold (`DragManager`), silent `PinAnimation = UnpinAnimation` upgrade migration (`DockPreferences`), interactive Cairo solar **World Clock Docklet** (`docklet://worldclock` — 491 offline cities + live online geocoding, real-time solar Day/Night terminator, zero-`#ifdef` cross-OS DST, completing the `8×2` = 16 Docklets Preferences grid / `18` built-in docklets, `108` SVGs), `48` GSettings keys, and `637/637` 9-language localization (`FAT/2026-12-05 FAT 0.7.5.txt` Open Gate 2: `938/984`, `1,000` defined, `0 [ko]`). |
| **`2.14`** | `2026-12-04` | Sergio Melas | **`V0.7.5` Unified Physical-Political Atlas, Synoptic Weather Map & Multi-Dock Screenshot Auto-Conceal (`100%` Zone 1 Core — `0` HAL Edits):** Added dedicated **`WeatherMapWindow.vala`** + shared `2×` overzone offscreen Cairo atlas engine across `WeatherMapWindow` & `WorldClockWindow` with 5 embedded offline `GResource` datasets (`world-map-110m.dat`, `world-cities.tsv`, `world-dem.bin` `1080×540` NASA SRTM, `world-hydro-110m.dat`, `world-roads.bin` `10,229` motorways/highways + `4,097` shields), permanent disk-cached `12×8` `90m` DEM (`LocalDemGrid`), zero-ban `SynopticQuotaGuard` (`45-min` disk-cached global `9×5` + unified `36×15` `10°` phase-locked world cloud lattice with `60°×40°` `7×5` regional tiles & `512 px` C² cubic B-spline rendering, `Open-Meteo → MET Norway` / `OpenTopoData` / `Photon` / `Nominatim` multi-server failover, `60 s`-debounced manual `↻` Refresh), multi-dock screenshot auto-conceal (`alpha = 0 → capture → alpha = 1` across `dock1`–`dock4` + hover tooltips), `659/659` 9-language localization, and 7-platform Gate 2 sign-off on `FAT 6.11 [ok]` & `6.22 [ok]` (`945/984` = `96.0%`, `39 [  ]` pending, `0 [ko]`). |
| **`2.15`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-001` As-Built Closure (`WEATHER_ATLAS_ENGINE.md` `DOC-ARCH-ATLAS-008` Rev 1.1):** Implemented Multi-Agency Global Satellite IR Fusion (`SSEC globalir` ➔ `EUMETSAT mumi:worldcloudmap_ir108` ➔ Validated Stale Cache ➔ `100%` `36×15` Numerical Model), Per-Opening 5-Gate Integrity + 3-Fold Planetary Round-Robin Cross-Validation (`lat ∈ [-50°, +60°]`), Option A Hybrid Fusion math, Last-Known-Good `sat_calibration.ini` persistence, and additive `IPlatformRuntime.http_get_file_sync` across Linux (`curl`), FreeBSD (`/usr/bin/fetch`), and Windows (`WinHTTP.dll`, `0` new DLLs). |
| **`2.16`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-002` Spec-First Upgrade (`WEATHER_ATLAS_ENGINE.md` `DOC-ARCH-ATLAS-008` Rev 2.0 — Design-Before-Build):** Upgraded from Dual-Agency Switch to **Triple-Agency Reinforcing Fuzzy Ensemble** (`NOAA/NWS nowCOAST 2048×1024` + `SSEC globalir 1024×512` + `EUMETSAT worldcloudmap_ir108 1024×512`), adding Gate 6 Byzantine Cross-Agency Consensus, Pooled `240°` 3-Fold Round-Robin CV, Pre-Fused `2048×1024` Optimized Aggregated Cloud Map, *Noisy-OR* Global Quality Index (`Q_global`) with amortized degradation, and per-agency LKG `sat_calibration.ini`. |
| **`2.17`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-003` (`WEATHER_ATLAS_ENGINE.md` Rev 2.1):** Promoted Triple-Agency Fuzzy Ensemble + `V5` Fluid Volumetric Storm Optics (3-level mipmap pyramid, C² cubic B-spline, `23°`-rotated wind-warped fluid fBm, Beer-Lambert/penumbra LUTs, isotropic `3×3` Scharr 3D normals) + **Conformal Web Mercator (`EPSG:3857`)** to As-Built (`6/6` TMR PASS, live desktop `Q_global = 0.9907`), and added §10 **12-Hour Animated Weather Timeline (`-6h → Live → +6h`, 30-min steps)** powered by a **Multi-Step Semi-Lagrangian Euler/RK2 Back-Trajectory Pixmap Deformation Engine**. |
| **`2.18`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-004` (`WEATHER_ATLAS_ENGINE.md` Rev 2.3 — Weather Engine Frozen for `V0.7.5` Beta 6):** Promoted **78-Hour (`-6h → Live → +72h`) Adaptive 3-Day Forecast Timeline** (`221 KB` 1-shot `79h` Open-Meteo fetch cached `45 min`, `47` keyframes, 2-Stage On-Demand Cache-Ahead Baker, immutable `SatelliteEnsemble` + `BakeCancelToken` zero-UAF teardown, `20 FPS` `1×/2×/4×` circular playback + auto-pause, Hybrid Ekman + Real `10m` surface wind, `±2` ring prominence `H/L`, 2× multilingual bottom HUD legend, `669/669` 9-language localization, chained single-instance `WeatherWindow ↔ WeatherMapWindow` & maximized Intellihide/Dodge across multi-dock). |
| **`2.19`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-005` (`WEATHER_ATLAS_ENGINE.md` Rev 2.4 — Off-Thread Band-Parallel Weather Engine, `📍 Pick on Map` & `671/671` Sync):** Promoted `LiveRadarJob` disjoint row-band worker pool (`N = clamp(cores, 1, 4)` on raw `uint8[]`, `0` GTK/Cairo off-thread, cooperative `< 2 ms` cancel) + Bowtie Concurrency Risk Analysis (§11), separated `terrain_overzone_cache`, `60 ms` startup arrival coalescing, one-shot `📍 Pick on Map` toggle (`671/671` 9-language localization), `WeatherMapWindow` exclusion from `is_interaction_active()` (accordion auto-collapse `FAT 6.14 [ko->test]`), and offline embedded 10-screenshot `USER_GUIDE.md` (`q45` + `q20` banner). |
| **`2.20`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-HAL-PARITY-001` (Full-HAL Zero-Stub Convergence & Cross-OS Spec Alignment — `HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt`):** Audited `71/71` files across `hal/{Windows,BSD,Linux,Freedesktop}/` against all `8` frozen Zone 2 contracts (`hal/Interfaces/`), established the Iron Law of Cross-OS Translation (`Vala-Linux → Vala-Windows/BSD`, zero silent stubs), and synchronized all 7 Architecture Specs across Sub-Gates `P1`–`P3` (36 actionable items + 22 verified `[NA]` ceilings) plus commit `3485314` Windows Zone 3D fixes (`WM_DROPFILES` peek + UIPI, own-PID `DeleteTab`, AUMID-only `.lnk`, `sanitize_filename_stem`). |
| **`2.21`** | `2026-12-06` | Sergio Melas | **`V0.7.5` Public Beta 6 Final Closure (`CONCLUDED & FROZEN` — `984/984` `100.0%` across all 7 Platforms & `36/36` `100.0%` `MOC-0.7.5-HAL-PARITY-001`):** Closed final Windows Zone 3D Gate 2 remediations (native COM `IDropTarget` with `CoLockObjectExternal` for live pre-drop gap & Pinned Accordion unfold, bidirectional Windows 11 DND via `IQuietHoursSettings` COM + WNF real-time push, kernel `$Recycle.Bin\<SID>` `FileMonitor` live Trash sync, host-only VMware `VMnet` no-gateway NIC filter, and de-elevated NSIS Finish launch via `explorer.exe`), verified Zero-DLL Gate `GREEN` (`25` stock OS DLLs), 8/8 HAL Purity Firewall `GREEN`, and froze `FAT/2026-12-05 FAT 0.7.5.txt` at `984/984` (`100.0%`, `0 [ko]`, `0 [  ]`). |

### 1.1 Zero-Hack Engineering Mandate (Official APIs & Typed Properties Only)

> [!CAUTION]
> **NO BYTE-PATTERN, FILE-HEADER, OR INTERNAL-PATH HACKS:**  
> All code across Zone 1 (`src/`, `lib/`), Zone 2 (`hal/Interfaces/`), and Zone 3 (`hal/*/`) MUST resolve formats, capabilities, icons, windows, and OS objects **strictly through official, documented APIs and typed properties** — **never** through ad-hoc file-header sniffing, magic-byte scanning, or hardcoded toolkit-internal path prefixes:
> 1. **Explicit API Format Selection:** Never rely on raw magic-byte patterns (e.g., matching leading `<svg`, `<?xml`, `<!--`, or raw header offsets) when the format or loader is known; invoke the explicit typed API (`Gdk.PixbufLoader.with_type("svg")`, Win32 Shell/GDI/COM APIs, GIO `FileInfo` attributes).
> 2. **No Hardcoded Toolkit-Internal Path Hacks:** Never match internal library resource prefixes (such as `/org/gtk/...`) or guess toolkit internals via substring checks; query official object properties and filesystem contracts (`Gtk.IconInfo.get_filename()` + `GLib.File.query_exists()`, `PlatformCapabilities`, `Hal.*` interfaces).
> 3. **No Fragile Manual Binary/Text Scrapers:** Never hand-parse OS binary structures or raw file headers when a documented OS/toolkit API (`IShellLinkW`, `IPropertyStore`, `SHGetStockIconInfo`, `SHGetImageList`, `PrivateExtractIconsW`, `IWbemServices`, `GKeyFile`, `Json.Parser`) provides the exact typed property.
> 4. **Audit Before Commit:** Any PR or change proposal introducing raw byte-pattern matching, substring path heuristics, or undocumented format scraping is **automatically non-compliant** and must be rejected in design review.
> 5. **Narrow Exception — Documented Binary Container Specifications:** Reading fixed fields defined by a **published binary container or wire specification** (e.g., Microsoft ICO `ICONDIR`/`ICONDIRENTRY` payload discrimination between embedded PNG and 32-bit DIB, PE/ELF headers, or Wayland wire structures) is permitted **only** inside Zone 3 (`hal/*/`) when: (a) no available OS or static toolkit API decodes the container faithfully, (b) parsing strictly follows the published specification with full bounds checks (never ad-hoc heuristics), (c) the extracted payload is immediately handed off to an official typed decoder (e.g., `Gdk.PixbufLoader.with_type("png")`), and (d) the architectural reason is documented inline.

---

## 2. Executive Architectural Vision & The Agnostic Boundary Translator Layer

WayPlank is engineered as a **single, monolithic, zero-host-pollution dock engine** partitioned into **three strictly isolated architectural zones**:

1. **Zone 1 — Northbound 100% Agnostic Portable Core (`src/` + `lib/` + `vapi/core/`):** Renders 100% of dock backgrounds, parabolic icon zoom, **35 visual effects**, badges, tooltips (`HoverWindow`), smart folder drawers (`FolderMenuWindow`), window preview cards (`WindowCardsWindow`), **18 built-in docklets** (`8×2` Preferences grid + Trash + Preferences, including interactive Cairo solar **World Clock** & **Synoptic Weather Map**), the opt-in **System Tray** (`TrayManager` / `TrayDockItem`), and the **6-Layer Mathematical Application Identity Solver** in software via **Cairo + Pango + GTK3**, with all 6 stock themes, **108 embedded vector SVGs**, **5 embedded offline physical-political atlas datasets**, and 9 language catalogs (`671/671` strings) compiled into RAM (`GResource`). **Zero Linux, BSD, Wayland, D-Bus, XDG, POSIX, or Windows calls, types, paths, or names exist in Zone 1.**
2. **Zone 2 — The Agnostic Boundary Translator Layer (`hal/Interfaces/` — Frozen in `v0.7.2`, Extended via `MOC-0.7.4-TRAY-002`):** The **universal semantic & data translator** between Portable Core and native OS drivers. Core interacts **exclusively** with `Hal` (`Hal.Capabilities`, `Hal.Shell`, `Hal.Windows`, `Hal.Thumbnails`, `Hal.Bus`, `Hal.Tray`, `Hal.Apps`, `Hal.Telemetry`, `Hal.Runtime`) using **8** pure Vala domain interfaces, normalized DTO structs, and OS-blind enums.
3. **Zone 3 — Southbound Native Platform Drivers (`hal/{Freedesktop,Linux,BSD,Windows}/`):** Interchangeable protocol/kernel translators and drivers implementing Zone 2 contracts on **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, **Labwc / `wlroots`**, **FreeBSD (`libprocstat`/`sysctl`/`OpenZFS ARC`/OSS/ACPI)**, and **Windows (`Win 7 ⟷ 11+` Win32/DWM/AppBar/Named Pipes)** — producing `build/linux/wayplank` (`.deb`, `.rpm`), `build/bsd/wayplank` (`.pkg`), and `build/windows/wayplank.exe` (Zero-DLL PE32+ / NSIS) from the **exact same Zone 1 + Zone 2 sources**.

### 2.1 Formal Definition of the Agnostic Boundary Translator Layer (`hal/Interfaces/`)

> [!IMPORTANT]
> **DEFINITION — THE AGNOSTIC BOUNDARY TRANSLATOR LAYER (`hal/Interfaces/`):**  
> Moving an OS-specific file into `hal/` without translating its interface leaves Core coupled to that OS's concepts (for example, D-Bus does not exist on Windows, GVFS `trash:///` and `VolumeMonitor` do not exist in static Win32 builds, XDG `Portal` does not exist on Windows, and POSIX `GLib.Shell.parse_argv` corrupts Windows `C:\...` backslashes).  
> Therefore, **`hal/Interfaces/` is NOT a pass-through header folder — it is a strict Semantic & Payload Boundary Translator** governed by four non-negotiable invariants:
> 1. **Zero OS / Transport Vocabulary Above or Inside `hal/Interfaces/`:** No identifier, parameter, signal, or struct in `src/`, `lib/`, `vapi/core/`, or `hal/Interfaces/` may reference `DBus*`, `GLib.Variant` wire tuples (`'(sa{sv})'`), `GtkLayerShell`, `Wayland`, `KWin`, `Mutter`, `Labwc`, `Portal`, `Unity`, `Xdg*`, `Posix`, `Unix*`, `/proc`, `/sys`, `trash://`, or `Win32`/`HWND`.
> 2. **Normalized Domain DTOs & Enums Only:** All boundary crossings use pure domain types:
>    - *Commands Core → Driver:* Domain intents such as `Hal.Runtime.open_system_utility (DesktopUtilityKind.SOUND_SETTINGS)`, `Hal.Shell.apply_input_region (window, region)`, `Hal.Shell.position_popup_surface (window, PopupSurfaceKind.TOOLTIP, ...)`, `Hal.Windows.perform_window_action (id, WindowAction.ACTIVATE)`.
>    - *Events Driver → Core:* Pre-unpacked, normalized Vala structs & typed signals such as `LauncherBadgeState`, `MediaPlayerInfo`, `AppDescriptor`, `ProcessSnapshot`, `WindowInfo`, `TrashItemInfo`, `RemovableDriveInfo`, `color_scheme_changed (bool prefer_dark)`.
> 3. **Compile-Time & Runtime Bootstrap Isolation:** `hal/Interfaces/Hal.vala` holds only abstract interface slots; southbound bootstrap classes (`hal/Freedesktop/FreedesktopHalBootstrap.vala` vs `hal/Windows/WindowsHalBootstrap.vala`) probe the host OS/compositor and populate `Hal.*` at startup.
> 4. **Cross-OS Path & Command Grammar Safety:** Path checks use `GLib.Path.is_absolute()` (never Unix-only `has_prefix("/")`), and command-line tokenization routes through `Hal.Runtime.parse_command_argv()` (preserving Windows `\` separators while supporting POSIX quoting on Freedesktop).

### 2.2 Master 3-Zone Dichotomic Architecture Scheme

```mermaid
flowchart TD
    subgraph ZONE1 ["🎨 ZONE 1: 100% OS-Agnostic Portable Core (src/ + lib/ + vapi/core/)"]
        direction LR
        UI_CORE["Cairo Vector Dock & Windows: DockWindow • Hover • FolderMenu • WindowCards • Poof • Preferences"];
        DOCKLETS_CORE["18 Pure Cairo/GTK Docklets: Applications • Clock • WorldClock • Mpris • DND • Session • Battery • Volume • Brightness • Network • CPU • Trash • Ejector • Screenshot • Weather"];
        ID_SOLVER["6-Layer Identity Solver: ApplicationIdentity • Discovery • WindowManager • Pure Math S(I,W)"];
    end

    subgraph ZONE2 ["🔀 ZONE 2: Agnostic Boundary Translator Layer (hal/Interfaces/ — Frozen in v0.7.2)"]
        direction TB
        HAL_REG["Hal Registry & Normalized Domain DTOs — Zero D-Bus / Wayland / XDG / POSIX / Win32 Types"];
        T_COMP["Surface & Window Translators: PlatformCapabilities • IDockShell • IWindowBackend • IThumbnailProvider"];
        T_BUS["IPC & Telemetry Translators: IBusBackend • ITrayBus (TrayItemInfo • TrayMenuNode) • ISystemTelemetry • IPlatformRuntime"];
        T_APP["Launcher & Process Translator: IAppSystem (AppDescriptor • ProcessSnapshot • RecentDocInfo)"];
        HAL_REG --- T_COMP;
        HAL_REG --- T_BUS;
        HAL_REG --- T_APP;
    end

    subgraph ZONE3 ["⚙️ ZONE 3: Southbound Protocol Translators & Native OS Drivers (hal/)"]
        direction LR
        FDO_DRV["🐧😈 hal/Freedesktop/ (Shared Linux & BSD Userland): FreedesktopHalBootstrap • KWin • Mutter v074_bridge_8 • Wlroots • LayerShell • DbusBroker • SessionPower • XdgAppSystem • Trash"];
        LIN_DRV["🐧 hal/Linux/ (Linux Kernel): /proc Inspector & Telemetry • /sys Power, Network & Backlight • DDC/CI • PipeWire/ALSA"];
        BSD_DRV["😈 hal/BSD/ (FreeBSD Kernel — v0.7.4 Live): libprocstat • OpenZFS ARC • libdevstat • hw.acpi • OSS /dev/mixer* • sys/backlight.h • getifaddrs/PF_ROUTE"];
        WIN_DRV["🪟 hal/Windows/ (v0.7.3+): WindowsHalBootstrap • Win32Shell AppBar/Layered • DWM • Named Pipes • CoreAudio • DXVA2 • IShellLinkW • AUMID • WinHTTP"];
    end

    UI_CORE ==>|"Domain Intents & Cairo Regions"| T_COMP;
    DOCKLETS_CORE ==>|"Typed DTOs & DesktopUtilityKind"| T_BUS;
    ID_SOLVER ==>|"Normalized AppDescriptor & ProcessSnapshot"| T_APP;
    ID_SOLVER ==>|"WindowInfo & Profile Lock"| T_COMP;
    T_COMP ==>|"Linux / BSD Build"| FDO_DRV;
    T_BUS ==>|"Linux / BSD Build"| FDO_DRV;
    T_BUS ==>|"Linux Kernel Telemetry"| LIN_DRV;
    T_APP ==>|"Linux / BSD Launchers"| FDO_DRV;
    T_APP ==>|"Linux /proc Inspector"| LIN_DRV;
    T_BUS ==>|"FreeBSD Kernel (v0.7.4)"| BSD_DRV;
    T_APP ==>|"FreeBSD libprocstat (v0.7.4)"| BSD_DRV;
    T_COMP ==>|"Windows Build — builders/windows/BuildWin.sh"| WIN_DRV;
    T_BUS ==>|"Windows Build — builders/windows/BuildWin.sh"| WIN_DRV;
    T_APP ==>|"Windows Build — builders/windows/BuildWin.sh"| WIN_DRV;
```

---

## 3. Navigation Map of the Architecture Specification Suite

All living architectural specifications reside in `Documentation/Architecture/`. Each document governs its northbound **Boundary Translator** contracts and southbound **Platform Drivers**:

| Specification Document | Architectural Scope | `hal/Interfaces/` Boundary Translators Governed | Physical Directories Owned |
| :--- | :--- | :--- | :--- |
| **[`README.md`](README.md)** *(This Document)* | ISA-88 MOC governance (`MOC-0.7.2-HAL-001`, `MOC-0.7.4-BSD-001`, `MOC-0.7.4-TRAY-002`), formal definition of the Agnostic Boundary Translator Layer, repository layout, full 112-file migration map, and Dual-Zone HAL Purity Firewall. | `Hal` Registry + All 8 Translator Families | `src/`, `lib/`, `hal/`, `vapi/`, `include/`, `builders/{linux,bsd,windows}/`, `build/{linux,bsd,windows}/` |
| **[`HAL_COMPOSITORS.md`](HAL_COMPOSITORS.md)** | Surface anchoring, exclusive zones / struts, cross-OS input-region masking (`#34`), popup/poof placement, foreign window state/actions, live thumbnails, and 4-compositor safety invariants. | `PlatformCapabilities`<br>`IDockShell`<br>`IWindowBackend`<br>`IThumbnailProvider` | `hal/Freedesktop/{FreedesktopHalBootstrap,KWin,Mutter,Wlroots,Shell}/`<br>`hal/Windows/Compositor/` |
| **[`HAL_BUSES.md`](HAL_BUSES.md)** | Payload/wire translation from D-Bus `Variant` & Win32 IPC into typed Vala signals: dock RPC, `dbusmenu` (`id=61`) browser profiles, MPRIS/WinRT media, DND, desktop dark/light theme, launcher badges, **System Tray (`ITrayBus`: Freedesktop SNI+DBusMenu & Windows zero-polling `Win32TrayBus`)**, 18-docklet hardware telemetry (`ITrashProvider`, `IEjectorProvider`, `IScreenshotProvider`), and `IPlatformRuntime`. | `IBusBackend` (`IDockIpcServer`, `IAppMenuBus`, `IMediaController`, `INotificationBus`, `IDesktopThemeBus`, `ILauncherBadgeBus`)<br>`ITrayBus`<br>`ISystemTelemetry`<br>`IPlatformRuntime` | `hal/Freedesktop/Dbus/`<br>`hal/Freedesktop/Xdg/`<br>`hal/Linux/` (`*.vala` + `{ProcFs,SysFs}/`)<br>`hal/Windows/{Bus,Telemetry}/` |
| **[`APPLICATION_IDENTITY_ENGINE.md`](APPLICATION_IDENTITY_ENGINE.md)** | Multi-OS launcher, process & recent-files translation (`AppDescriptor`, `ProcessSnapshot`, `RecentDocInfo`), cross-OS command-line tokenization (`\`-safe), 6-Layer deterministic scoring matrix S(I,W) ∈ [0..124], and CLI fallback launcher synthesis. | `IAppSystem` (`AppDescriptor`, `ProcessSnapshot`, `RecentDocInfo`) | `lib/Services/ApplicationIdentity.vala` *(Pure Solver)*<br>`hal/Freedesktop/Xdg/`<br>`hal/Linux/ProcFs/`<br>`hal/Windows/AppSystem/` |
| **[`HAL_WINDOWS_BACKEND.md`](HAL_WINDOWS_BACKEND.md)** | Native `Win 7 ⟷ 11+` southbound translator/driver implementation (`WindowsHalBootstrap`, `SetWinEventHook`, dynamic `GetProcAddress("DwmGetWindowAttribute")`, `SHAppBarMessage`, `WS_EX_LAYERED`, `IShellLinkW`, `AUMID`, `IApplicationDocumentLists`, `SHQueryRecycleBinW`, CoreAudio, WinRT `GSMTC`, `DXVA2`, `WinHTTP`) and Linux cross-build (`builders/windows/BuildWin.sh` → `build/windows/wayplank.exe`, `builders/windows/BuildNsis.sh`). | Implements all `hal/Interfaces/` translators on Windows | `hal/Windows/{WindowsHalBootstrap,Compositor,Bus,AppSystem,Telemetry}/`<br>`vapi/windows/`<br>`builders/windows/{BuildWin,BuildNsis}.sh` |
| **[`HAL_LINUX_BACKEND.md`](HAL_LINUX_BACKEND.md)** | **As-Built** specification of Zone 3B Linux kernel plumbing (`LinuxKernelBootstrap`, `14+1` `wayplank_hal_kernel_*` C link-seams, `/proc/<pid>` `LinuxProcessInspector`, `/proc/{stat,meminfo,diskstats}`, `/sys/class/{power_supply,backlight,drm}`, `LinuxNetworkTelemetry`, `wpctl`/`pactl`/`amixer`, `prctl`/`SIGWINCH`), `builders/linux/BuildBin.sh` 8-Gate Firewall, and `.deb`/`.rpm` packaging. | Implements all `14+1` `wayplank_hal_kernel_*` seams below `hal/Freedesktop/` | `hal/Linux/{LinuxKernelBootstrap,LinuxPlatformRuntime,LinuxAudioTelemetry}.vala`<br>`hal/Linux/{ProcFs,SysFs}/`<br>`builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh` |
| **[`HAL_BSD_BACKEND.md`](HAL_BSD_BACKEND.md)** | **As-Built (`MOC-0.7.4-BSD-001` — Qualified in `v0.7.4`)** specification for Zone 3C native **FreeBSD** kernel drivers (`BsdKernelBootstrap`, `bsd-kernel-bridge.{c,h}` using `libprocstat(3)`, `sysctl(3)`, OpenZFS ARC, `libdevstat(3)`, OSS `/dev/mixer*`, `<sys/backlight.h>`, `getifaddrs`/`PF_ROUTE`, `setproctitle`, `KERN_PROC_PATHNAME`), `ConsoleKit2` coordination, `builders/bsd/BuildBsd.sh` 8-Gate Firewall & `builders/bsd/BuildPkg.sh` (`.pkg`), sharing 100% of `hal/Freedesktop/`. | Implements all `14+1` `wayplank_hal_kernel_*` seams below `hal/Freedesktop/` | `hal/BSD/`<br>`vapi/bsd/`<br>`builders/bsd/{BuildBsd,BuildPkg}.sh` |
| **[`WEATHER_ATLAS_ENGINE.md`](WEATHER_ATLAS_ENGINE.md)** | **As-Built (`MOC-0.7.5-SATIR-005` — `DOC-ARCH-ATLAS-008` Rev 2.4)** specification for the Conformal Web Mercator (`EPSG:3857`) Unified Physical-Political Atlas, `36×15` C² B-Spline lattice, **Triple-Agency Fuzzy Satellite IR Ensemble** (`NOAA nowCOAST 2K` + `SSEC` + `EUMETSAT`), Gate 6 Byzantine Consensus, `V5` Fluid Volumetric Storm Optics, **Off-Thread Band-Parallel `LiveRadarJob` Worker Pool + Bowtie Risk Analysis**, **78-Hour (`-6h → Live → +72h`) Adaptive 3-Day Forecast Timeline** with 2-Stage Cache-Ahead Baker & immutable zero-UAF teardown, Hybrid Ekman/`10m` Wind, 2× Multilingual HUD Legend, one-shot `📍 Pick on Map`, multi-dock single-instance window chaining, and `IPlatformRuntime.http_get_file_sync`. | Consumes `IPlatformRuntime` (`http_get_sync`, `http_get_file_sync`) | `lib/Widgets/WeatherMapWindow.vala`<br>`lib/Widgets/WorldClockWindow.vala`<br>`lib/Widgets/WeatherWindow.vala`<br>`lib/Items/WeatherDockItem.vala` |

---

## 4. Target Repository Layout & Physical Isolation (`v0.7.2` Linux ➔ `v0.7.3` Windows ➔ `v0.7.4` FreeBSD)

### 4.1 Why `Freedesktop` + `Linux` + `BSD` + `Windows` (Instead of `POSIX`)

A naive `POSIX` vs `Windows` split fails in systems engineering for two concrete reasons:
1. **Linux Kernel Interfaces Are Not POSIX:** `/proc/<pid>/cmdline`, `/proc/stat`, `/proc/meminfo`, `/proc/diskstats`, `/proc/self/exe`, `/sys/class/backlight`, `/sys/class/power_supply`, `/dev/i2c-*`, `<sys/prctl.h>`, and `systemd-logind` are **Linux-kernel-specific** (FreeBSD and OpenBSD expose process arguments, CPU ticks, RAM pages, and battery state via `sysctl` and `acpi`).
2. **Zero Code Duplication Between Linux and BSD:** FreeBSD and OpenBSD run the exact same Wayland compositors (**KWin**, **Mutter**, **Labwc / wlroots**), Freedesktop D-Bus services (`MPRIS2`, `Notifications`, `UPower`, `dbusmenu`), GVFS/XDG Trash, and `.desktop` launchers. Placing Wayland compositors, the D-Bus broker, and XDG protocols inside `hal/Freedesktop/` lets Linux and BSD share 100% of that code while swapping only `hal/Linux/` vs `hal/BSD/` for kernel telemetry.

### 4.2 Canonical Repository Directory Tree

```text
WayPlank/
├── src/                            # 100% Agnostic entry point (delegates OS init/IPC to Hal.Runtime)
├── include/                        # Portable build/version macros (#ifndef _WIN32 guarded defaults)
├── lib/                            # 🎨 ZONE 1: 100% OS-Agnostic Core Engine (ZERO OS/Bus/Compositor calls!)
│   ├── Drawing/                    # Cairo surfaces, easing math, themes, HiDPI SurfaceCache
│   ├── Factories/                  # Portable dock/item factories (queries Hal.Apps for default roles)
│   ├── Items/                      # Pure UI/state models, ›| / «| expanders & 18 pure Cairo/GTK docklets
│   ├── Widgets/                    # Pure GTK3/Cairo windows (Dock, Cards, FolderMenu, Hover, Poof, Prefs)
│   └── Services/                   # ONLY 100% OS-neutral services (Logger, Worker, Settings, 6-Layer Identity math)
├── hal/                            # 🏛️ Physically Isolated Boundary Translator & Platform Drivers
│   ├── Interfaces/                 # 🔀 ZONE 2: Agnostic Boundary Translator Layer (100% OS-blind, Frozen v0.7.2)
│   │   ├── Hal.vala                # Pure static boundary accessor populated by OS bootstrap
│   │   ├── PlatformCapabilities.vala
│   │   ├── IDockShell.vala
│   │   ├── IWindowBackend.vala
│   │   ├── IThumbnailProvider.vala
│   │   ├── WindowInfo.vala         # Pure normalized window DTO
│   │   ├── IBusBackend.vala        # IDockIpcServer, IAppMenuBus, IMediaController, INotificationBus, IDesktopThemeBus, ILauncherBadgeBus
│   │   ├── ITrayBus.vala           # TrayItemInfo, TrayMenuNode, ITrayBus & NullTrayBus (MOC-0.7.4-TRAY-002)
│   │   ├── IAppSystem.vala         # AppDescriptor, ProcessSnapshot, RecentDocInfo & launcher/process contract
│   │   ├── ISystemTelemetry.vala   # 9 hardware/storage/screenshot/session docklet contracts
│   │   └── IPlatformRuntime.vala   # DesktopUtilityKind, URI/HTTP/Archive, Autostart, KeyFile isolation, argv parser, signals
│   ├── Freedesktop/                # 🐧 ZONE 3A: Shared Wayland, D-Bus & XDG Translators (Frozen in v0.7.2)
│   │   ├── FreedesktopHalBootstrap.vala # Runtime Wayland compositor router & Hal.* binder
│   │   ├── Window{Backend,Capabilities,Control}.vala # Internal Freedesktop compositor facade & router
│   │   ├── KWin/                   # KWinBackend, KWinBridge, KWinDbus, KWinThumbnailService, KWinTrashBridge
│   │   ├── Mutter/                 # MutterBackend & embedded wayplank-bridge@wayplank.org JS extension (v074_bridge_8)
│   │   ├── Wlroots/                # LabwcBackend, wlr-toplevel-bridge.c, WlrootsThumbnailService & ext-capture-bridge.c (ext-image-copy-capture-v1)
│   │   ├── Dbus/                   # DbusBroker, DockIpc{Server,Client}, AppMenu, Mpris, Notification, DesktopTheme, LauncherEntry, NetworkManager, FreedesktopSessionPower, StatusNotifierHost
│   │   ├── Shell/                  # LayerShellDockShell & SurfaceCoordinateService
│   │   └── Xdg/                    # XdgEnvironment, XdgAppSystem (.desktop/Recent), XdgAutostart, Freedesktop{Trash,Ejector,Screenshot}Provider
│   ├── Linux/                      # 🐧 ZONE 3B: Linux Kernel & Userland Drivers
│   │   ├── LinuxKernelBootstrap.vala # Registers Linux kernel providers into FreedesktopHalBootstrap
│   │   ├── LinuxPlatformRuntime.vala # DesktopUtilityKind, HTTP/Archive, Unix signals, fork KeyFile validator, /proc/self/exe restart
│   │   ├── LinuxAudioTelemetry.vala # wpctl / pactl / amixer audio volume & mute telemetry
│   │   ├── ProcFs/                 # LinuxProcessInspector (/proc/<pid>/* -> ProcessSnapshot), LinuxCpuMemDiskTelemetry (/proc/{stat,meminfo,diskstats})
│   │   └── SysFs/                  # LinuxSysfsBacklight (/sys/class/backlight + DDC/CI), LinuxBatteryProvider, LinuxNetworkTelemetry
│   ├── BSD/                        # 😈 ZONE 3C: Native FreeBSD 14.x/15.x & GhostBSD Kernel Drivers (Live in v0.7.4 -> build/bsd/wayplank)
│   │   ├── BsdKernelBootstrap.vala # Registers FreeBSD kernel providers into FreedesktopHalBootstrap
│   │   ├── bsd-kernel-bridge.{c,h} # libprocstat, sysctl, OpenZFS ARC, libdevstat, OSS /dev/mixer*, <sys/backlight.h>, getifaddrs/IEEE80211/PF_ROUTE
│   │   └── Bsd{ProcessInspector,CpuMemDiskTelemetry,BatteryProvider,Backlight,AudioTelemetry,PlatformRuntime}.vala
│   └── Windows/                    # 🪟 ZONE 3D: Native Win32 Drivers (Live in v0.7.3+ -> build/windows/wayplank.exe)
│       ├── WindowsHalBootstrap.vala
│       ├── Compositor/             # Win32Backend, Win32Shell (AppBar/WS_EX_LAYERED), Win32ThumbnailProvider, win32-bridge.c
│       ├── Bus/                    # Win32BusBroker (Named Pipes DockIpc, UIAutomation AppMenu, Media, FocusAssist, Theme, Taskbar Badges), Win32TrayBus (lightweight background-app tray bridge)
│       ├── AppSystem/              # Win32AppSystem (.lnk IShellLinkW, UWP AUMID, SHIL_JUMBO, Process PEB, Recent .lnk)
│       └── Telemetry/              # Win32Telemetry (CoreAudio, DXVA2, PowrProf, GetSystemTimes, SHQueryRecycleBinW, CM_Request_Device_EjectW, WinHTTP)
├── vapi/
│   ├── core/                       # 100% OS-Neutral VAPIs ONLY (config.vapi, pure GLib/GTK compat.vapi — ZERO unistd.h/prctl.h!)
│   ├── freedesktop/                # wlr-bridge.vapi, unix-compat.vapi (unistd.h/sys/prctl.h)
│   └── windows/                    # win32-bridge.vapi (v0.7.3)
└── Documentation/
    ├── USER_GUIDE.md               # End-user manual (embedded in data/plank.gresource.xml)
    ├── Architecture/               # Living ISA-88 architecture suite (8 `.md` specs + `HAL_PARITY_STUB_REMEDIATION_CHECKLIST.txt`)
    └── Historic/                   # Completed foundational migration & fork-integration reports
```

### 4.3 Dichotomic Separation: Portable `src/` + `lib/` vs Translator `hal/Interfaces/` vs Drivers `hal/*/`

| Stays in Zone 1 (`src/` + `lib/` — 100% OS-Agnostic) | Zone 2 Boundary Translator (`hal/Interfaces/`) | Zone 3 Southbound Drivers (`hal/Freedesktop/`, `hal/Linux/`, `hal/Windows/`) |
| :--- | :--- | :--- |
| `Logger`, `Worker`, `Settings`, `Preferences`, `AppUsageService` (using `Path.is_absolute`), `Paths` & `Utils` (querying `Hal` for extra OS dirs) | `IPlatformRuntime` & `IAppSystem` | `LinuxPlatformRuntime` + `XdgAppSystem` vs `Win32PlatformRuntime` + `Win32AppSystem` |
| `DockWindow`, `HoverWindow`, `FolderMenuWindow`, `WindowCardsWindow`, `PoofWindow`, `PositionManager`, `HideManager`, `DragManager` | `PlatformCapabilities`, `IDockShell`, `IWindowBackend`, `IThumbnailProvider` | `FreedesktopHalBootstrap` (`KWin`, `Mutter`, `Labwc`, `LayerShellDockShell`) vs `WindowsHalBootstrap` (`Win32Shell`, `Win32Backend`, `Win32ThumbnailProvider`) |
| `DockController`, `DockRenderer`, `Theme`, `SystemTheme` (pure luminance + `Hal.Bus.Theme`), `ApplicationDockItemProvider` (`ILauncherBadgeClient`) | `IBusBackend` (`IDockIpcServer`, `IDesktopThemeBus`, `ILauncherBadgeBus`, `INotificationBus`) | `DbusBroker`, `DockIpcServer`, `DesktopThemeDbusService`, `LauncherEntryDbusService`, `NotificationDbusService` vs `Win32BusBroker` |
| `ApplicationIdentity` (pure 6-Layer math solver S(I,W)), `ApplicationDiscovery`, `Matcher`, `WindowManager`, `RecentFilesService`, `System` facade | `IAppSystem` (`AppDescriptor`, `ProcessSnapshot`, `RecentDocInfo`), `IAppMenuBus`, `parse_command_argv` | `XdgAppSystem` (`.desktop`, `RecentManager`) + `LinuxProcessInspector` (`/proc`) + `AppMenuDbusService` (`id=61`) vs `Win32AppSystem` (`.lnk`, `AUMID`, PEB, `Recent\*.lnk`) |
| All **16 Docklets** (`lib/Items/*DockItem.vala`), `SessionWindow`, `CalendarWindow`, `WeatherWindow`, `WeatherCityDialog`, `ThemeManager` | `ISystemTelemetry` (`9` typed providers incl. `ITrashProvider`, `IEjectorProvider`, `IScreenshotProvider`), `IMediaController`, `DesktopUtilityKind` | `MprisDbusService`, `NetworkManagerDbusService`, `Freedesktop{Trash,Ejector,Screenshot}Provider`, `Linux{SessionPower,AudioTelemetry,PlatformRuntime}`, `LinuxCpuMemDiskTelemetry`, `LinuxBatteryProvider` vs `Win32Telemetry` |

---

## 5. Complete 112-File Diffused-to-Translated Migration Map (`v0.7.1.2` ➔ `v0.7.2` Freeze)

Across all **112 code/protocol/VAPI files** in the repository (`28` already 100% Pure Core + `21` relocated in Slice 1 + `63` `src/lib/include` files containing diffused OS couplings), every single platform touchpoint is routed through an **Agnostic Boundary Translator** in **`v0.7.2`**:

| Diffused Source(s) Audited (`MOC-0.7.2-HAL-001`) | OS / Bus / Path Coupling Today | Zone 2 Northbound Boundary Translator (`hal/Interfaces/`) | `v0.7.2` Freedesktop / Linux Driver (`hal/`) | `v0.7.3` Windows Driver (`hal/Windows/`) |
| :--- | :--- | :--- | :--- | :--- |
| `hal/Interfaces/{WindowControl,WindowCapabilities,WindowBackend}.vala` *(Move-1 cleanup)* | Leaks `DBusConnection`, `GtkLayerShell`, `XdgSession*`, and `KWin`/`Mutter`/`Labwc` types inside `hal/Interfaces/` | `Hal`, `PlatformCapabilities`, `IDockShell`, `IWindowBackend` *(100% OS-blind)* | `Freedesktop/FreedesktopHalBootstrap.vala` | `Windows/WindowsHalBootstrap.vala` |
| `lib/Widgets/{Dock,Hover,FolderMenu,WindowCards,Poof}Window.vala`, `PositionManager`, `HideManager`, `DragManager`, `DockController`, `PreferencesWindow`, `{Plank,Preferences,ShowDesktop}DockItem`, `WindowManager` | `GtkLayerShell.*`, `input_shape_combine_region`, `SurfaceCoordinateService`, `KWinThumbnailService`, `WindowControl.is_*()`, `XdgSessionDesktop.PANTHEON` | `IDockShell` (`PopupSurfaceKind`, `apply_input_region`), `PlatformCapabilities`, `IWindowBackend`, `IThumbnailProvider` | `Freedesktop/Shell/LayerShellDockShell.vala` + `{KWin,Mutter,Wlroots}/` | `Compositor/{Win32Shell,Win32Backend,Win32ThumbnailProvider}.vala` |
| `lib/DBus/{Client,Interfaces}.vala`, `lib/DBusManager.vala`, `lib/DockController.vala` | Exported `net.launchpad.plank.Items` D-Bus RPC & `DBusManager` class coupling | `IDockIpcServer` & `IDockIpcTarget` (`IBusBackend`) | `Freedesktop/Dbus/{DockIpcServer,DockIpcClient}.vala` | `Bus/Win32NamedPipeIpc.vala` (`\\.\pipe\WayPlank_<SID>`) |
| `lib/Services/{SystemTheme,Unity,Environment,EnvironmentSettings}.vala`, `DockRenderer.vala`, `Theme.vala`, `ApplicationDockItemProvider.vala` | Portal `color-scheme` D-Bus, `Unity.LauncherEntry` `Variant` `'(sa{sv})'`, GNOME/Pantheon GSettings schemas, `XDG_*` env vars | `IDesktopThemeBus` *(replaces `IPortalThemeBus`)*, `ILauncherBadgeBus` (`LauncherBadgeState`), `INotificationBus` | `Freedesktop/Dbus/{DesktopTheme,LauncherEntry,Notification}DbusService.vala` + `Xdg/XdgEnvironment.vala` | `Bus/Win32BusBroker.vala` (`AppsUseLightTheme`, `ITaskbarList3`, Taskbar badge prefs) |
| `lib/Items/{Mpris,DoNotDisturb,Session,Battery,Brightness,Cpu,Network,Volume,Screenshot}DockItem.vala`, `SessionWindow`, `CalendarWindow` | Raw D-Bus proxies, `/proc/{stat,meminfo,diskstats}`, `/sys/class/*`, `wpctl`/`pactl`, `grim`/`spectacle`, `kcmshell6`/`gnome-control-center` CLI strings | `IMediaController`, `INotificationBus`, `ISystemTelemetry` (`ISessionPower`, `IBattery`, `IBrightness`, `ICpuMemory`, `INetwork`, `IAudio`, `IScreenshot`), `DesktopUtilityKind` | `Freedesktop/Dbus/{Mpris,Notification,NetworkManager}DbusService.vala`, `Freedesktop/Xdg/FreedesktopScreenshotProvider.vala`, `Linux/{LinuxSessionPower,LinuxAudioTelemetry}.vala`, `Linux/{ProcFs,SysFs}/*` | `Bus/*` + `Telemetry/Win32Telemetry.vala` (`VK_MEDIA_*`/GSMTC, CoreAudio, `DXVA2`, `PowrProf`, `BitBlt`, `ms-settings:*`) |
| `lib/Items/{Trash,Ejector}DockItem.vala` | GVFS `trash:///`, `~/.local/share/Trash`, `file.trash()`, `KWinTrashBridge`, `kioclient`, `VolumeMonitor`, `/media`/`/run/media`/`/mnt`, `notify-send` | `ITrashProvider` (`TrashItemInfo`), `IEjectorProvider` (`RemovableDriveInfo`), `INotificationBus` | `Freedesktop/Xdg/{FreedesktopTrash,FreedesktopEjector}Provider.vala` | `Telemetry/Win32Telemetry.vala` (`SHQueryRecycleBinW`, `SHEmptyRecycleBinW`, `CM_Request_Device_EjectW`) |
| `lib/Items/WeatherDockItem.vala`, `WeatherWindow`, `WeatherMapWindow`, `WorldClockWindow`, `ThemeManager` | `curl` HTTP spawns, `Gtk.show_uri_on_window`, `unzip` / `tar` spawns | `IPlatformRuntime` (`http_get_sync`, `open_uri`, `extract_archive`) | `Linux/LinuxPlatformRuntime.vala` | `Telemetry/Win32HttpAndArchive.vala` (`WinHTTP` + native ZIP/TAR) |
| `vapi/core/compat.vapi`, `lib/Drawing/Surface.vala`, `lib/gtk-compat.c`, `include/config.h`, `DockPreferences`, `src/Main.vala`, `AbstractMain`, `PreferencesWindow` | `<sys/prctl.h>`, `<unistd.h>` (`getpid`, `setproctitle`), `Posix.{memset,fork,waitpid,kill,stat}`, `GLib.Unix.signal_add`, `/proc/self/exe`, `login1` sleep/unlock, `~/.config/autostart`, `killall` | `IPlatformRuntime` (`validate_keyfile_isolated`, `set_autostart_enabled`, `replace_running_instances`, `get_current_pid`, `set_process_title`, `system_resumed`), `GLib.Memory.set`, `#ifndef _WIN32` | `vapi/freedesktop/unix-compat.vapi`, `Linux/LinuxPlatformRuntime.vala`, `Freedesktop/Xdg/XdgAutostart.vala` | `Telemetry/Win32PlatformRuntime.vala` (`CreateProcessW`, Named Mutex/Pipe, `HKCU\...\Run`, `WM_POWERBROADCAST`) |
| `lib/Services/{ApplicationIdentity,ApplicationDiscovery,Matcher,System,RecentFilesService,Paths,Utils}.vala`, `ItemFactory`, `ApplicationDockItem*`, `DockItem*`, `FileDockItem`, `DragManager`, `FolderMenuWindow`, `IconChooserDialog`, `DrawingService`, `AppUsageService` | `DesktopAppInfo`, `/proc/<pid>/*`, `dbusmenu` `id=61`, `Gtk.RecentManager`, `/opt/google/chrome`, `/var/lib/{flatpak,snapd}`, `Posix.realpath`, POSIX `Shell.parse_argv` (`\` trap!), Unix `has_prefix("/")` | `IAppSystem` (`AppDescriptor`, `ProcessSnapshot`, `RecentDocInfo`), `IAppMenuBus`, `IPlatformRuntime.parse_command_argv()`, `GLib.Path.is_absolute()` | `Freedesktop/Xdg/XdgAppSystem.vala`, `Linux/ProcFs/LinuxProcessInspector.vala`, `Freedesktop/Dbus/AppMenuDbusService.vala` | `AppSystem/Win32AppSystem.vala` (`.lnk`, `AUMID`, PEB, `Recent\*.lnk`, `CommandLineToArgvW` grammar) + `Bus/Win32AppMenuBus.vala` |

---

## 6. Incremental Execution Plan & Automated Dual-Zone HAL Purity Firewall (Local to Sergio PC)

To prevent "Big-Bang" regressions across KDE Plasma 6, GNOME Shell, and Labwc during **`v0.7.2`**, implementation on `hal-v0.7.2` proceeds in **vertical, always-compilable moves** (each gated on `WAYPLANK_NO_PROMPT=1 ./BuildDeb.sh` with `0` warnings):

- [x] **Move 1 — Physical Directory Skeleton & Zero-Logic Driver Relocation *(Implemented & Smoke-Checked at `938d3be`, `backup/0.7.2-move-1`)*:** Create `hal/{Interfaces,Freedesktop,Linux}/` and `vapi/{core,freedesktop}/`, relocate `21` existing backend/protocol/VAPI files with zero logic modification, wire `BuildBin.sh` & `po/generate_translations.py`, and verify `.deb` build (`0` warnings).
- [x] **Move 2 — Compositor Shell, Input Region, Thumbnails & Capabilities Translator (`[M2-01]`–`[M2-25]`, *Implemented, Remediated & 3-Compositor Smoke-Checked at `73da67d` / `backup/0.7.2-move-3b`)*:** Define pure `Hal`, `PlatformCapabilities`, `IDockShell` (incl. `apply_input_region` & `PopupSurfaceKind`), `IWindowBackend`, and `IThumbnailProvider`; move the Wayland router into `FreedesktopHalBootstrap.vala`; purify all `13` Core window/layout/controller callers; verify developer smoke check across KWin, Mutter, and Labwc *(formal ISA-88 `FAT 0.7.2` qualification pending in Move 4)*.
- [x] **Move 3 — Bus, Telemetry, Docklets, C/VAPI, Runtime Translator & 33-Item ISA-88 Remediation (`[M3-01]`–`[M3-52]`, *Implemented, Remediated across Sub-Gates A/B/C & Live Smoke-Checked, `backup/0.7.2-move-3b`)*:** Define pure `IBusBackend` (`IDockIpcServer`, `IMediaController`, `INotificationBus`, `IDesktopThemeBus`, `ILauncherBadgeBus`), `ISystemTelemetry` (`9` providers incl. `ITrashProvider` & `IEjectorProvider`), and `IPlatformRuntime` (`DesktopUtilityKind`, `http_get_sync`, `extract_archive`, `validate_keyfile_isolated`, autostart, signals); purge `<sys/prctl.h>`/`<unistd.h>` from `vapi/core/compat.vapi`; retire `Unity.vala`/`DBusManager.vala`/`lib/DBus/`; close all `33/33` post-audit remediation items (`FAT 0.1`, `FAT 6.9`, portable Cairo `ImageSurface`, `g_ascii_formatd`, Win32/DOS path & theme guards, `13` new GResource vector fallback SVGs); verify live smoke check across KWin, Mutter, and Labwc *(formal ISA-88 `FAT 0.7.2` qualification pending in Move 4)*.
- [x] **Move 4 — `IAppSystem` Data Translator, Cross-OS Path/Argv Purity & Firewall (`[M4-01]`–`[M4-40]`, *All `40/40` Items Implemented across Sub-Gates M4-A, M4-B & M4-C, Dual-Zone Firewall `GREEN` [`0` leaks], 65,025-Case Identity Matrix `100.0% PASS` at `backup/0.7.2-move-4`; Ready for Formal `FAT 0.7.2` Qualification*):** Define `IAppSystem` (`AppDescriptor`, `ProcessSnapshot`, `RecentDocInfo`, zero-timer `browser_sessions_changed`) and `IAppMenuBus`; extract `.desktop`, `RecentManager`, `/proc/<pid>/*`, and `dbusmenu` (`id=61`); replace POSIX `Shell.parse_argv` (`\` trap) and Unix `has_prefix("/")` (`Path.is_absolute()`); activate the **Dual-Zone HAL Purity Firewall** in `BuildBin.sh` and submit for formal human **`FAT 0.7.2`** qualification (`399` tests defined) at **`100.0%` (`0 [ko]`)** across KWin, Mutter, and Labwc.

### Automated Pre-Compile Dual-Zone HAL Purity Firewall (`BuildBin.sh` — Enforced at Move 4 Completion)
Enforced on **both Zone 1 (`src/`, `lib/`, `vapi/core/`) and Zone 2 (`hal/Interfaces/`)** before `valac` executes:

```bash
# Enforced automatically in BuildBin.sh before valac runs (v0.7.2+):
FORBIDDEN_ABOVE_DRIVERS='GtkLayerShell|GdkWayland|GdkX11|GdkWin32|Posix\.|GLib\.Unix|UnixFDList|UnixInputStream|sys/prctl\.h|unistd\.h|DesktopAppInfo|GDesktopAppInfo|\bAppInfo\b|KeyFileDesktop|VolumeMonitor|RecentManager|show_uri|\[DBus|DBusConnection|DBusProxy|DBusManager|DBusClient|BusType\.|Bus\.(get|own_name|watch_name)|Dbusmenu|HAVE_DBUSMENU|UnityClient|IPortalThemeBus|/proc/|/sys/|/dev/i2c|/var/lib/|/usr/share|/usr/local/share|trash://|\.desktop\b|x-(desktop|gnome-app-info|kde-appmenu)|WindowControl|WindowCapabilities|\bWindowBackend\b|KWin|MutterBackend|LabwcBackend|WlrBridge|SurfaceCoordinateService|BrightnessControl|XdgSession|environment_is_session_|Shell\.(parse_argv|quote)|find_program_in_path|spawn_command_line|spawn_async|spawn_sync|has_prefix\s*\(\s*"/|has_prefix\s*\(\s*"~/|Win32|HWND'

if grep -rnE "$FORBIDDEN_ABOVE_DRIVERS" src/ lib/ hal/Interfaces/ vapi/core/; then
    echo "❌ HAL FIREWALL VIOLATION: OS/Compositor/Bus/Path leak detected in Core or Agnostic Translator Layer!"
    exit 1
fi
```
