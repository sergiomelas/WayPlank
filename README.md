# WAYPLANK: THE ROAD TO WAYLAND DOCK

> A lightweight, monolithic cross-platform dock — forked and modernized from Plank — engineered from one 100% OS-agnostic Core across **7 native desktop platforms**: **3 Linux Wayland compositors** (`GNOME / Mutter`, `KDE Plasma 6 / KWin`, `Labwc / wlroots`), **3 FreeBSD Wayland compositors** (`GNOME / Mutter`, `KDE Plasma 6 / KWin`, `Labwc / wlroots`), and **Windows `7 ⟷ 11+`** (`Win32 / DWM`, zero-DLL single executable).
>
> Every release is formally qualified live across all **7 platforms** through **ISA-88 Factory Acceptance Testing (FAT)** — **`V0.8.0` RC1** **`CONCLUDED & FROZEN`** at **`100.0%` (`984 / 984`, `1,000` defined, `0 [ko]`, `0 [  ]`)** in [`FAT/2026-12-31 FAT 0.8.0.txt`](FAT/2026-12-31%20FAT%200.8.0.txt) (building on `984 / 984` `V0.7.5` in [`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt) and `970 / 970` on `V0.7.4.2`).
>
> Maintained by Sergio Melas (sergiomelas@gmail.com) © 2026-2027
>
> [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
> [![Current Release: V0.8.0 (Release Candidate 1 — Linux Wayland • FreeBSD • Windows)](https://img.shields.io/badge/Release-V0.8.0_%28Release_Candidate_1_%E2%80%94_Linux_%E2%80%A2_FreeBSD_%E2%80%A2_Windows%29-blue.svg)](Changelogs/CHANGELOG_v0.8.0.md)
> [![FAT V0.8.0 RC1: 100.0% Passed (984/984 — 7 Platforms)](https://img.shields.io/badge/FAT_V0.8.0_RC1-100.0%25_Passed_%28984%2F984_%E2%80%94_7_Platforms%29-brightgreen.svg)](FAT/2026-12-31%20FAT%200.8.0.txt)
> [![Localization: 10 Languages (684/684 In-RAM)](https://img.shields.io/badge/Localization-10_Languages_%28684%2F684_In--RAM%29-blueviolet.svg)](po/README.md)
> [![Architecture: 100% Monolithic Single Binary](https://img.shields.io/badge/Architecture-Single_Binary_%7C_Zero_Host_Pollution-informational.svg)](README.md)

![Wayplank Release Banner](Release%20Candidate%20Pic%20-%20github.png)

<sub>*WayPlank is an independent, non-commercial open-source project licensed under GPLv3 and is not affiliated with, endorsed by, or sponsored by Microsoft Corporation, Apple Inc., Google LLC, The Linux Foundation, or The FreeBSD Foundation. Windows, macOS, Chrome, Linux, FreeBSD, and all related names/logos are trademarks of their respective owners.*</sub>

> *📌 **Release Candidate 1 (`V0.8.0` RC1 — `CONCLUDED & FROZEN` `100.0%` 7-Platform Qualified [`FAT/2026-12-31 FAT 0.8.0.txt`](FAT/2026-12-31%20FAT%200.8.0.txt), `984/984`):** Builds directly on the `100.0%` 7-platform **CONCLUDED & FROZEN `V0.7.5` Public Beta 6** baseline ([`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt), `984/984`, `36/36` HAL Parity) and **incorporates all accepted community feature requests and fixes received through December 31, 2026**: (1) **Per-Dock Edge Alignment (`[Dock2]`–`[Dock4]` Registry), 100% Global Behaviour, Multi-Dock Blue-Dot (`●`) Scope UX & Multi-Dock `Close/Delete` Strong-Ref UAF Fix** (`15` per-dock properties, silent pre-`V0.8.0` upgrade migration, automatic dock selector hide on Behaviour, FreeBSD `jemalloc` `SIGBUS` UAF eliminated), (2) **Issue `#48` GNOME/Mutter Deadzone + Layer-Shell Reserve-Space Popup Offset + Windows Deferred AppBar** (`DockWindow.vala`, `LayerShellDockShell.vala`, `Win32Shell.vala`), (3) **Arabic (`ar`) Localization (`PR #52` by `@ds1s1s1` — `684/684` strings across 10 in-RAM languages)**, (4) **System Tray Mode Selector (`Off` / `Inline` / `Popup 2×2`), Monochrome Folder Icon Auto-Contrast (`FAT 1.8`) & Drive Ejector Busy Error Toast (`FAT 6.9`)**, (5) **Windows Zone 3D Focus, Tiny-Icon, Autostart GC/Deduplication & NSIS `PATH` Hardening** (UWP/MSIX `GetApplicationUserModelId(pid)` fallback, Squirrel `Update.exe --processStart` unwrapping, `trim_and_center_icon_rgba()`, `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved` self-healing & startup/installer deduplication, and `ExecWait` `PATH` CLI registration `FAT 15.4`), and (6) **Slow-PC / VM Stability Hardening** (unidirectional `LiveRadarJob` quality governor + `PinAnimationActive` completion guard + in-RAM PNG decoding eliminating `gdk-pixbuf 2.44`/`gvfsd-metadata` livelock freezes). **All new feature requests are now CLOSED** except for blocking issues (such as critical usability/performance blockers on slow PCs) and real bugs — see [**PROJECT ROADMAP & THE WAYLAND MILESTONES**](#project-roadmap--the-wayland-milestones).*

> [!TIP]
> ## 🐧😈🪟 WAYPLANK `V0.8.0` — RELEASE CANDIDATE 1 (LINUX WAYLAND • NATIVE FREEBSD • NATIVE WINDOWS)
> Powered by **22 engineering milestones** (**112,000+ lines of legacy X11/Autotools code purged**, **106,000+ new lines of modern Wayland/BSD/Windows HAL & Core code added** since `v0.1.0`, **257 unique bugs squashed across 611 multi-OS verifications**, **`100.0%` 7-platform CONCLUDED & FROZEN at `984/984`**), **`V0.8.0` (Release Candidate 1)** delivers a unified, feature-frozen dock across **Linux Wayland**, **FreeBSD Wayland**, and **Windows (`7 ⟷ 11+`)** from one 100% OS-agnostic Core ([`CHANGELOG_v0.8.0.md`](Changelogs/CHANGELOG_v0.8.0.md) • [`HAL_BSD_BACKEND.md`](Documentation/Architecture/HAL_BSD_BACKEND.md) • [`HAL_LINUX_BACKEND.md`](Documentation/Architecture/HAL_LINUX_BACKEND.md) • [`HAL_WINDOWS_BACKEND.md`](Documentation/Architecture/HAL_WINDOWS_BACKEND.md)):
> - 🧭 **Per-Dock Edge Alignment (`[Dock2]`–`[Dock4]`), 100% Global Behaviour & Multi-Dock Blue-Dot (`●`) UX (`V0.8.0` RC1)**: Per-dock `Alignment`, `Offset`, `ItemsAlignment`, and `TrayMode` (`15` per-dock keys total) with silent backward-compatible `latch-state.ini` upgrade migration, 100% global Behaviour tab (dock selector auto-hidden), and clean blue-dot (`●`) scope indicators + live legend on 2+ docks.
> - ✨ **Mirrored `Add Effect` Pin/Drop Arrival Engine & Pre-Drop Accordion (`100%` Zone 1 Core)**: Homogeneous **4-card Icons Visual Effects bar** (**35 independent styles** across `Launch Effect`, `Focused App`, **`Add Effect`**, and **`Remove Effect`**) sharing `EffectDuration` (`300–1500 ms`), rendered live at 60 FPS inside `DockRenderer` at the slot's exact zoomed geometry with **pre-drop Smart Pinned Accordion auto-unfold**, `PinAnimationActive` completion guard, and dynamic monochrome folder icon auto-contrast (`DrawingService.ensure_icon_contrast()`).
> - 🌍 **Unified Physical-Political Atlas, Interactive Synoptic Weather Map (`WeatherMapWindow`, `FAT 6.11`) & Solar World Clock (`docklet://worldclock`, `FAT 6.22`)**: Completes the symmetrical **`8×2` = 16 Docklets** Preferences grid (`18` total built-in docklets + opt-in System Tray) with a shared **`2×` overzone offscreen Cairo atlas** embedding **NASA SRTM `1080×540` 3D NW hillshade**, **`10,229` motorways & highways (`A`/`E`/`I`/`SS`) + `4,097` route shields**, rivers & lakes, permanent disk-cached **adaptive `90m` DEM**, **491 embedded offline cities + multi-server online geocoding (`Open-Meteo → Photon → Nominatim`)**, live **solar Day/Night terminator + NOAA sunrise/sunset**, automatic cross-OS DST, plus the dedicated **Weather Map** (`Radar`/`Temp`/`None`, `Relief`, `A/SS`, `H/L` Catmull-Rom isobars, `Wind`, optional `TZ`), **zero-ban `45-min` disk-cached global synoptic grid** with automatic **`Open-Meteo → MET Norway`** failover, slow-PC/VM anti-oscillation quality governor, and **`60 s`-debounced manual `↻` Refresh**.
> - 🏛️ **3-Zone Dichotomic HAL & Pure Vala Boundary Translators (`MOC-0.7.2-HAL-001`, `MOC-0.7.4-BSD-001` & `MOC-0.7.4-TRAY-002`, [`Architecture/README.md`](Documentation/Architecture/README.md))**: Strict separation of **Zone 1 Agnostic Core** (`src/`, `lib/`), **Zone 2 Pure Vala Contracts** (`hal/Interfaces/`: `IDockShell`, `IWindowBackend`, `IThumbnailProvider`, `IBusBackend`, `ITrayBus`, `ISystemTelemetry`, `IPlatformRuntime`, `IAppSystem`), and **Zone 3 Native OS/Compositor Drivers** (**`hal/Freedesktop/` shared Linux 🐧 & FreeBSD 😈 userland**, `hal/Linux/`, **`hal/BSD/`**, and `hal/Windows/`), enforced at every build by the **8-Gate Dual-Zone HAL Purity Firewall (`0` leaks, `0` Pitfall #14 UAFs)**.
> - 😈 **Native FreeBSD Kernel Backend (`hal/BSD/`, `builders/bsd/{BuildBsd,BuildPkg}.sh`, [`HAL_BSD_BACKEND.md`](Documentation/Architecture/HAL_BSD_BACKEND.md))**: Reuses 100% of Zone 1 Core, Zone 2 Translators, and `hal/Freedesktop/` (`KWin`, `Mutter`, `Labwc / wlroots`, `gtk-layer-shell`, D-Bus, XDG) while plugging native FreeBSD kernel drivers with **zero `/proc` and zero `/sys`**: `libprocstat(3)` + `sysctl(3)` process & child/FD/env inspection, `kern.cp_time` CPU + OpenZFS ARC-aware RAM (`kstat.zfs.misc.arcstats`) + `libdevstat(3)` Disk I/O, ACPI `hw.acpi.battery.*`, PipeWire/PulseAudio + native OSS `/dev/mixer*` `ioctl`, `<sys/backlight.h>` + `hw.acpi.video.*` brightness, `getifaddrs`/`SIOCGIFMEDIA`/`IEEE80211_IOC_SSID`/`PF_ROUTE` network telemetry, `ConsoleKit2` session power, `setproctitle`/`KERN_PROC_PATHNAME`/`SIGWINCH` hot-reload, and native `pkg create` (`build/bsd/wayplank-0.8.0.pkg`).
> - 🐧😈🪟 **Unified 3-OS Delivery (`builders/{linux,bsd,windows}/` ➔ `build/{linux,bsd,windows}/`)**: Produces native Linux `.deb`/`.rpm` packages (`build/linux/`), native FreeBSD ELF & `.pkg` (`build/bsd/`), and the 100% Linux-cross-compiled Zero-DLL `build/windows/wayplank.exe` (`24 MB`, **25 stock Windows OS DLLs only**, `< 0.5 s` persistent `.lnk` index startup, built-in static `lunasvg` SVG loader, off-thread 60 FPS `PrintWindow` preview cards, `SHAppBarMessage` struts, Windows Taskbar suppression via `ITaskbarList::DeleteTab`, `IShellLinkW` + process-level `GetApplicationUserModelId` UWP/MSIX & Squirrel `Update.exe` matching, `SHIL_JUMBO`/UWP icon trim-and-center, `HKCU`/`SHCTX` + `StartupApproved` self-healing Autostart, WinRT GSMTC Media Player, CoreAudio/WMI+DXVA2/WinHTTP/Recycle Bin/Ejector) + 64-bit `build/windows/WayPlank-0.8.0-Setup.exe` (`8.2 MB` LZMA with auto-close upgrade & `PATH` registration).
> - 🌐 **Zero-Timer `inotify` Browser Session & 6-Layer Identity Engine (`#20`, `#30`)**: `0ms` launch-intent attribution + kernel `GFileMonitor` (`inotify` / `ReadDirectoryChangesW`) per-family Chromium profile resolution (`Chrome:`, `Edge:`, `Brave:`, `Vivaldi:`, `Chromium:`, `Opera:`) with **`0` polling timers** and **`65,025/65,025` (`100.0%`) SHA-256 identity-matrix parity** across browser profiles, PWAs, Flatpaks, AppImages, and CLI VMs.
> - 🪟 **Mutter 51 Hot-Unplug VSync Safety, Focus-Preserving Preferences & Live Light/Dark Popups (`#32`, `#34`, `#48`)**: `Meta.LaterType.BEFORE_REDRAW` first-frame deferral eliminating `gnome-shell` `SIGABRT` on monitor cable hot-unplug, atomic `move_resize_frame` + native `xdg_popup` `MetaStack` guard (`v074_bridge_9`), post-map/`configure_event`/`scale-factor` input-mask resynchronization eliminating post-login *Reserve Screen Space* deadzones (`#48`), active focus retention on `PreferencesWindow` across `Position`/`Screen` changes (`focus_on_map=false`), single-monitor Mutter struts, `AnticipateZoom` input-mask clamping, and live Light/Dark `SystemTheme` synchronization across `HoverWindow`, `FolderMenuWindow`, and `WindowCardsWindow`.
> - 📌 **Single-Process Multi-Dock Engine (`dock1`–`dock4`), Folder Drawers, Universal `Rename Shortcut...` & Symmetric Smart Accordions (`›|` / `«|`) (`#26`, `#31`, `#35`)**: Up to **4 concurrent docks** inside one `wayplank` process with Multi-Seat logical `Screen 1..4` assignment, 2D `(Screen, Edge)` collision gray-out, `Open Dock...` ↔ `Close This Dock` / `Delete This Dock...`, interactive **Preferences Dock Selector Dropdown**, `dock1`-exclusive WayPlank anchor icon & unpinned running apps (`TransientDockItem`) with automatic secondary-dock cleanup when emptied, direct **cross-dock & running-app-to-folder drag**, folder-pinned app suppression of duplicate unpinned icons across all docks, universal non-destructive **`Rename Shortcut...`** (`launcher-names.ini`), `Add Folder...` chooser, bidirectional `Pinned <-> Folder` moves, `_Docklets` `Apply` button, **symmetric Smart Accordions (`Accordion (Pinned)` & `Accordion (Docklets)` in Categorized Mode, `Accordion (All)` & `Accordion (N/A)` in Free Mode)** with `Off / Auto-Fit Capacity / Top Most Used`, damped-L² folder scoring, universal `Keep Always Visible` on apps/folders/docklets, independent **per-dock Mode & Count** (`Dock1..4PinnedAccordionMode/Count` & `Dock1..4DockletAccordionMode/Count`), persistent active `›|`/`«|` indicators with group-hover expansion & early `«|` collapse, global `O(log N)` `AppUsageService`, and First-Run Onboarding (`Classic` vs `Explorer`).
> - 🛡️ **Non-Destructive Fault-Tolerant Unified Registry (`~/.config/wayplank/latch-state.ini`, `#33`)**: Stores all 49 GSettings preferences (`[DockPreferences]`, including `PinAnimation` with silent upgrade migration from `UnpinAnimation`), 7 SR Flip-Flop / accordion latches (`[LatchState]`), and per-dock `[MultiDock]` + `[Dock2]`–`[Dock4]` topology in a single `latch-state.ini` with seamless backward-compatible migration, fork-isolated syntax probing, RAM-only fault defaulting (preserving faulty `latch-state.ini` and `.dockitem` files 100% untouched on disk until an explicit user UI edit across all 9 [`Test environments.sh`](FAT/Test%20Files/Freedesktop/Environment/Test%20environments.sh) profiles), `NULL`-terminated `GStrv` safety, and static `WeakRef` `SurfaceCache` maintenance.
> - 🌍 **Monolithic Single-Binary Engine, Unified `VERSION` Metadata & 10-Language In-RAM Localization (`PR #52`)**: **18 docklets (`8×2` Preferences grid + Trash + Preferences) + opt-in System Tray**, **6 themes**, **108 embedded SVGs**, **5 embedded offline physical-political atlas datasets (`GResource`)**, structured root `VERSION` compiled into `GResource` (`meta/VERSION` via `ReleaseMetadata.vala`), self-deploying **GNOME & KWin bridges**, and **`684/684` strings** in `zh_CN`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru`, `ar`, and `en` + browser auto-translated [User Guide](Documentation/USER_GUIDE.md) and 3-Tab Handmade `About WayPlank` / Pango CJK Easter Egg (`Ctrl + Alt + Shift + Click` on the `About WayPlank` emblem).

> [!IMPORTANT]
> ## ❄️ Official Release Candidate Feature Freeze Policy (`V0.8.0` RC1 — Effective January 1, 2027)
> **`V0.8.0` (Release Candidate 1) includes all accepted community feature requests and improvements received through December 31, 2026.**
> - **All Feature Requests Are Officially CLOSED:** From `V0.8.0` RC1 onward, WayPlank enters a strict **Bug-Fix-Only Feature Freeze** across the `v0.8.x` Release Candidate and `v0.9.x` / `v1.0.0` stabilization eras. New feature requests and minor tweaks are closed.
> - **Sole Exception — Blocking Issues & Slow-PC / Hardware Blockers:** Only **real bugs** and **blocking usability/performance issues** (for example, severe stalls, CPU loops, or rendering blockers on slower PCs / low-power hardware / VMs) will be accepted and resolved during the RC cycle.
> - **Outstanding Community PRs & Translations Remain Welcome Forever:** High-impact, architecturally clean Pull Requests that respect the **3-Zone HAL Purity Firewall** and include a verified **FAT report** (per [`CONTRIBUTING.md`](CONTRIBUTING.md)) — as well as new/refined translations in [`po/generate_translations.py`](po/generate_translations.py) — will **always** be reviewed and welcomed.

---

> [!IMPORTANT]
> ### 🏛️ Architecture Review, Translations & Stabilization Tracking (`v0.8.x` RC)
> - 🗺️ **Stabilization & Hardening Backlog ([`Next Steps.md`](Next%20Steps.md)):** Track remaining RC hardening items and future post-`V1.0.0` ideas in [**`Next Steps.md`**](Next%20Steps.md).
> - 🔌 **HAL Architecture Specifications (`v0.7.2`–`V0.8.0` RC1 + `V0.8.1` RC2 Blueprint):** Review the [**Master Architecture Overview (`Architecture/README.md`)**](Documentation/Architecture/README.md) along with [**`HAL_COMPOSITORS.md`**](Documentation/Architecture/HAL_COMPOSITORS.md) *(incl. planned Cinnamon/Muffin `#50`)*, [**`HAL_BUSES.md`**](Documentation/Architecture/HAL_BUSES.md), [**`APPLICATION_IDENTITY_ENGINE.md`**](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md), [**`HAL_LINUX_BACKEND.md`**](Documentation/Architecture/HAL_LINUX_BACKEND.md), [**`HAL_WINDOWS_BACKEND.md`**](Documentation/Architecture/HAL_WINDOWS_BACKEND.md), [**`HAL_BSD_BACKEND.md`**](Documentation/Architecture/HAL_BSD_BACKEND.md), and [**`WEATHER_ATLAS_ENGINE.md`**](Documentation/Architecture/WEATHER_ATLAS_ENGINE.md).
> - 🌍 **Call for Translators (`po/generate_translations.py`):** Add or refine languages directly in the structured Python dictionary in [`po/generate_translations.py`](po/generate_translations.py) (see [`po/README.md`](po/README.md) and [`CONTRIBUTING.md`](CONTRIBUTING.md)).

---

## 📢 Overview & Engineering Philosophy

Plank was unmaintained and broken on Wayland. WayPlank brings it back with a native Wayland architecture (`gtk-layer-shell` on **KDE Plasma 6 / KWin** and **Labwc / wlroots**, plus an auto-deployed companion bridge on **GNOME Shell / Mutter**) while preserving Plank's fast Cairo rendering engine and zero-configuration startup.

Every architectural change and bug fix goes through strict ISA-88 Factory Acceptance Testing across all 7 native platforms (Linux Wayland, FreeBSD Wayland & Windows `7 ⟷ 11+`)—full protocols and defect logs are published in [`FAT/`](FAT/) and [`Changelogs/`](Changelogs/).

## 🤝 Acknowledgments & Contributors

A huge thank you to our 400+ users, issue reporters, and translators!

* **史有虎 (IFtiger-hu)** ([@IFtiger-hu-hub](https://github.com/IFtiger-hu-hub)): Author of the WayPlank community fork, contributor of native openSUSE/Fedora/RHEL RPM packaging (`BuildRpm.sh`), dock overflow smooth scrolling architecture, and launcher deduplication engine.
* **sfs** ([@sfs-pra](https://github.com/sfs-pra)): Contributor of native Labwc/wlroots live window preview thumbnails via `ext-image-copy-capture-v1` ([Issue #43](https://github.com/sergiomelas/WayPlank/issues/43)), non-square themed icon centering ([PR #41](https://github.com/sergiomelas/WayPlank/pull/41)), Russian (`ru`) localization (`588/588` strings, [PR #40](https://github.com/sergiomelas/WayPlank/pull/40)), and build-time guide banner size optimization ([Issue #42](https://github.com/sergiomelas/WayPlank/issues/42)).
* **ds1s1s1** ([@ds1s1s1](https://github.com/ds1s1s1)): Contributor of the Arabic (`ar`) localization catalog ([PR #52](https://github.com/sergiomelas/WayPlank/pull/52)).

👉 For contribution tracks, translation credits, and the live issue tracker, see [**CONTRIBUTING.md**](CONTRIBUTING.md).

## 📖 Documentation

* 📚 [User Guide & Complete Reference Manual](Documentation/USER_GUIDE.md)
* 🏗️ [Master System Architecture Overview (`Architecture/README.md`)](Documentation/Architecture/README.md)
* 🏛️ [Master Compositor & Shell HAL Architecture (`HAL_COMPOSITORS.md`)](Documentation/Architecture/HAL_COMPOSITORS.md)
* 🚌 [Master IPC & System Bus HAL Architecture (`HAL_BUSES.md`)](Documentation/Architecture/HAL_BUSES.md)
* 🎯 [6-Layer Application Identity Engine & `IAppSystem` (`APPLICATION_IDENTITY_ENGINE.md`)](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md)
* 🐧 [Linux Kernel Backend As-Built Specification (`HAL_LINUX_BACKEND.md`)](Documentation/Architecture/HAL_LINUX_BACKEND.md)
* 🪟 [Windows Compositor/Bus Backend & Zero-DLL `wayplank.exe` Blueprint (`HAL_WINDOWS_BACKEND.md`)](Documentation/Architecture/HAL_WINDOWS_BACKEND.md)
* 😈 [FreeBSD Kernel Backend As-Built Specification (`HAL_BSD_BACKEND.md`)](Documentation/Architecture/HAL_BSD_BACKEND.md)
* 🛰️ [Weather Atlas & Triple-Agency Fuzzy Ensemble Satellite IR Engine (`WEATHER_ATLAS_ENGINE.md`)](Documentation/Architecture/WEATHER_ATLAS_ENGINE.md)
* 🤝 [Contributing Guidelines & Live Issue Tracker (`CONTRIBUTING.md`)](CONTRIBUTING.md)
* 🗺️ [Public Next Steps & Upcoming Roadmap (`Next Steps.md`)](Next%20Steps.md)
* 🌍 [Monolithic Localization & i18n Guide (`po/README.md`)](po/README.md)
* 🖥️ [Compositors & Nested Desktops Cheatsheet (Linux/Freedesktop)](FAT/Test%20Files/WAYPLANK_COMPOSITORS_CHEATSHEET.md) • [FreeBSD Build & Test Cheatsheet](FAT/Test%20Files/WAYPLANK_BSD_TEST_CHEATSHEET.md) • [Windows Build & Test Cheatsheet](FAT/Test%20Files/WAYPLANK_WINDOWS_TEST_CHEATSHEET.md)
* 🗺️ [Community Fork Integration Roadmap *(Historic)*](Documentation/Historic/WAYPLANK_FORK_INTEGRATION_ROADMAP.md)
* 📖 [X11-to-Wayland Technical Migration Report *(Historic)*](Documentation/Historic/wayplank_x11_to_wayland_report_en.md)
* 🛡️ [Lifetime Master Bug & Defect Register](FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md)
* 🧪 [Factory Acceptance Testing (`FAT/`) Protocols](FAT/) & [Technical Changelogs (`Changelogs/`)](Changelogs/)

---

## 📸 Screenshots

![Wayplank Dock & Drawers Showcase](Screenshots/1.png)

<details>
<summary><b>🔍 Click to view full desktop integration (1920x1080), detail 1</b></summary>

<br>

![Wayplank Full Desktop](Screenshots/2.png)

</details>

<details>
<summary><b>🔍 Click to view full desktop integration (1920x1080), detail 2</b></summary>

<br>

![Wayplank Full Desktop](Screenshots/3.png)

</details>

<details>
<summary><b>🌍 Click to view native multi-language localization showcase (Simplified Chinese — zh_CN)</b></summary>

<br>

![WayPlank Multi-Language Localization Showcase](Screenshots/4.png)

</details>

<details>
<summary><b>🪟 Click to view Native Windows 11 showcase (Zero-DLL Single-Binary Multi-Dock &amp; Live Docklets)</b></summary>

<br>

*WayPlank running natively on **Windows 11 (`25H2`)** from the standalone Zero-DLL `wayplank.exe` monolith (`25` stock Windows OS DLLs only): **dual concurrent docks** (`Dock1 - Top` with 2×2 Folder Drawers &amp; native Win32/UWP launchers + `Dock2 - Left` with Digital Clock, DND, Ejector, Battery, Brightness, CPU/RAM, Media Player, CoreAudio Volume, Screenshot, Weather, Session/Power, and signal-level Wi-Fi `80%`) alongside the live **Preferences** window (`Arian Theme Light`).*

![WayPlank Native Windows 11 Multi-Dock Showcase](Screenshots/5.png)

</details>

<details>
<summary><b>😈 Click to view Native FreeBSD 15.1 / GhostBSD Wayland showcase (KDE Plasma 6.7.5 / KWin, OpenZFS &amp; Multi-Dock)</b></summary>

<br>

*WayPlank running natively on **FreeBSD 15.1-RELEASE-p6 (GhostBSD)** under **KDE Plasma `6.7.5` / KWin (Wayland)** (`Breeze Light`) with the pure native `hal/BSD/` kernel backend (`libprocstat`, `sysctl`, OpenZFS ARC-aware memory, `libdevstat`, OSS/PipeWire audio, `ConsoleKit2` session, native `/usr/bin/fetch` weather, and `getifaddrs`/`PF_ROUTE` network telemetry — zero `/proc`, zero `/sys`): **dual concurrent docks** (`Dock1 - Bottom` with 2×2 Folder Drawers, live running Konsole indicator, Session/Power, Analog Clock, Show Desktop, `52%` Volume badge &amp; Trash + `Dock2 - Left` with `13°C` Weather &amp; `em0` Ethernet) alongside `fastfetch` on Konsole.*

![WayPlank Native FreeBSD 15.1 KDE Plasma 6 Wayland Multi-Dock Showcase](Screenshots/6.png)

</details>

<details>
<summary><b>🎬 Click to view Easter-Egg Soak Test WayPlank 3 OSes (Linux KDE Plasma • FreeBSD GNOME • Windows 11)</b></summary>

<br>

*Live simultaneous 3-OS burn-in &amp; Easter Egg soak test side-by-side on the same desk: **Linux / KDE Plasma 6 Wayland** (`hal/Linux/`, left), **FreeBSD / GNOME Wayland** (`hal/BSD/`, center), and **Windows 11** (`wayplank.exe` Zero-DLL, right) — all running the exact same Zone 1/2 WayPlank engine concurrently. Each night after every modification, this soak test is performed with automated log analysis for warnings and crash handling (if any 😊).*

<img src="Screenshots/7.webp" alt="Easter-Egg Soak Test WayPlank 3 OSes (Linux KDE Plasma, FreeBSD GNOME, Windows 11)" width="100%">

</details>

<details>
<summary><b>🛰️ Click to view Live Triple-Agency Satellite Weather Atlas &amp; 78-Hour Animated Synoptic Engine</b></summary>

<br>

*Built-in 100% Zone 1 Core **Weather Atlas Engine** (`WeatherMapWindow`) fusing Triple-Agency geostationary Satellite IR (**NOAA nowCOAST 2K + SSEC + EUMETSAT** with Byzantine consensus &amp; `V5` 3D volumetric storm optics) over a conformal Web Mercator SRTM relief &amp; highway atlas, driven by a band-parallel off-thread pixel pool that keeps the dock locked at 60 FPS.*  
*Features a single-fetch (`45-min` cached) **78-hour (`-6h → Live → +72h`)** animated timeline, Catmull-Rom isobars &amp; `H/L` pressure centers, hybrid Ekman + real `10m` Beaufort wind vectors, live hover inspector, multilingual `2×` bottom HUD legend, and one-shot `📍 Pick on Map` city selection across Linux, FreeBSD &amp; Windows.*

![WayPlank Live Triple-Agency Satellite Weather Atlas & 78-Hour Synoptic Engine](Screenshots/8.png)

</details>

---

# Universal Build & Installation Guide (Any Linux Distribution)

## 1. CORE DEPENDENCIES

To compile Wayplank from source and enable all docklets, ensure your distribution provides the required development libraries and runtime tools:

### Build Dependencies (Compiler & Headers):
- Vala compiler (`valac >= 0.40`)
- GTK+ 3.0 development headers (`gtk3` / `libgtk-3-dev`)
- GTK Layer Shell (`gtk-layer-shell` / `libgtk-layer-shell-dev`)
- Wayland Client library (`wayland` / `libwayland-client0` / `libwayland-dev`)
- JSON-GLib 1.0 (`json-glib` / `libjson-glib-dev`)
- LibGee 0.8 (`libgee` / `libgee-0.8-dev`)
- GLib 2.0 (`glib2` / `libglib2.0-dev`, includes `glib-compile-resources`)
- `pkg-config` / `base-devel` / `build-essential`

### Runtime Dependencies & Docklet Tools:
- **Screenshot Docklet (Labwc / wlroots / XFCE on Labwc):** `grim`, `slurp`
- **Screenshot Docklet (KDE Plasma):** `kde-spectacle`
- **Screenshot Docklet (XFCE / Generic X11):** `xfce4-screenshooter` or `flameshot`
- **Screen Brightness Docklet (Hardware control fallback):** `brightnessctl` (optional)

**Quick Install Commands:**
- **Debian / Ubuntu:**
  ```bash
  sudo apt install build-essential valac libgtk-3-dev libgtk-layer-shell-dev libwayland-dev libjson-glib-dev libgee-0.8-dev libglib2.0-dev grim slurp
  ```
- **Arch / Garuda Linux:**
  ```bash
  # Remove legacy upstream plank first if installed (avoids stale GSettings schema conflicts):
  sudo pacman -Rns plank 2>/dev/null || true
  sudo pacman -S --needed base-devel vala gtk3 gtk-layer-shell wayland json-glib libgee glib2 dconf grim slurp
  ```
- **Fedora / RHEL:**
  ```bash
  sudo dnf install gcc vala gtk3-devel gtk-layer-shell-devel wayland-devel json-glib-devel libgee-devel glib2-devel grim slurp rpm-build
  ```
- **openSUSE (Tumbleweed / Leap):**
  ```bash
  sudo zypper install gcc vala gtk3-devel gtk-layer-shell-devel wayland-devel json-glib-devel libgee-devel glib2-devel grim slurp rpm-build
  ```

---

## 2. COMPILATION (LINUX)

> **Unified Multi-OS Build Layout (`v0.7.4+` — see [`builders/README.md`](builders/README.md) & [`build/README.md`](build/README.md)):** All build and packaging scripts live cleanly under **`builders/{linux,bsd,windows}/`**, and every compiled binary or installer is written strictly to its isolated output folder **`build/{linux,bsd,windows}/`** (preventing Linux vs. FreeBSD `wayplank` ELF collisions and mirroring `hal/{Linux,BSD,Windows}/` 1:1):
>
> | Platform | Build Mode | Builders (`builders/`) | Deliverables (`build/`) |
> | :--- | :--- | :--- | :--- |
> | **Linux** | **Native on Linux** | `builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh` | `build/linux/{wayplank, wayplank_<ver>_amd64.deb, wayplank-<ver>-1.x86_64.rpm}` |
> | **FreeBSD** | **Native on FreeBSD** *(not cross-compiled from Linux)* | `builders/bsd/{BuildBsd,BuildPkg}.sh` | `build/bsd/{wayplank, wayplank-<ver>.pkg}` |
> | **Windows** | **Cross-compiled on Linux** *(MinGW-w64 Zero-DLL)* | `builders/windows/{BuildWin,BuildNsis}.sh` | `build/windows/{wayplank.exe, WayPlank-<ver>-Setup.exe}` |

### Option A: Universal Automated Linux Build Script (Recommended for Any Distro)

WayPlank includes an automated standalone build script that enforces all 8 HAL Purity Firewall gates and compiles all Vala sources, C bridges, and GLib resources directly without distribution-specific dependencies:

```bash
chmod +x builders/linux/BuildBin.sh
./builders/linux/BuildBin.sh
```

The resulting standalone Linux binary is generated in **`build/linux/wayplank`**.

---

### Option B: Manual Step-by-Step Linux Compilation

If you prefer building manually in your terminal (mirroring every step of `./builders/linux/BuildBin.sh`, including in-RAM `.mo` localization catalogs, embedded stock themes, and `VERSION` INI metadata):

```bash
# Step 1: Generate and compile embedded localization catalogs (.mo) into GResource XML
python3 po/generate_translations.py
rm -rf data/locale
EMBEDDED_LANGS=""
LOCALE_XML_ENTRIES=""
for po in po/*.po; do
    lang="$(basename "$po" .po)"
    mkdir -p "data/locale/${lang}"
    msgfmt "$po" -o "data/locale/${lang}/wayplank.mo"
    EMBEDDED_LANGS="${EMBEDDED_LANGS:+${EMBEDDED_LANGS}:}${lang}"
    LOCALE_XML_ENTRIES="${LOCALE_XML_ENTRIES}		<file compressed=\"true\">locale/${lang}/wayplank.mo</file>\n"
done
awk -v entries="$LOCALE_XML_ENTRIES" '/<\/gresource>/ { printf "%s", entries } { print }' \
    data/plank.gresource.xml > data/.plank.build.gresource.xml

# Step 2: Compile GLib schemas and embedded GResource C source (themes, icons, UI, and .mo catalogs)
glib-compile-schemas data/glib-2.0/schemas
glib-compile-resources --sourcedir=data --target=lib/resources.c --generate-source data/.plank.build.gresource.xml
rm -rf data/locale

# Step 3: Compile native monolithic WayPlank binary (Vala + C bridges)
read_ver() { awk -F'=' -v k="$1" '/^\[Release\]/{s=1;next}/^\[/{s=0}s&&$1==k{sub(/^[^=]*=/,"");gsub(/^[ \t]+|[ \t]+$/,"");print;exit}' VERSION; }
PKG_VER="$(read_ver Version)"
PKG_DECO="$(read_ver Decoration)"
PKG_YEAR="$(read_ver Year)"
PKG_URL="$(read_ver Homepage)"
PKG_ISSUES="$(read_ver IssuesUrl)"
mkdir -p build/linux
valac -g \
    --gresources=data/.plank.build.gresource.xml \
    --gresourcesdir=data \
    --vapidir=vapi/core \
    --vapidir=vapi/freedesktop \
    --pkg posix --pkg gio-unix-2.0 --pkg gtk+-3.0 --pkg gtk-layer-shell-0 \
    --pkg json-glib-1.0 --pkg gee-0.8 --pkg compat --pkg unix-compat --pkg config --pkg wlr-bridge \
    -D HAVE_SYS_PRCTL_H \
    -X -D_GNU_SOURCE -X "-Dsetproctitle(x)=" \
    -X -DGETTEXT_PACKAGE=\"wayplank\" \
    -X -DPACKAGE_VERSION=\"${PKG_VER}\" \
    -X "-DPACKAGE_VERSION_DECO=\"${PKG_DECO}\"" \
    -X -DPACKAGE_YEAR=\"${PKG_YEAR}\" \
    -X -DPACKAGE_URL=\"${PKG_URL}\" \
    -X -DPACKAGE_BUGREPORT=\"${PKG_ISSUES}\" \
    -X -DWAYPLANK_EMBEDDED_LANGS=\"${EMBEDDED_LANGS}\" \
    -X -include -X include/config.h \
    -X -Ilib -X -Ihal/Freedesktop/Wlroots -X -Iinclude -X -w -X -lm -X -lwayland-client \
    $(find hal/Interfaces hal/Freedesktop hal/Linux lib src -name "*.vala" | sort) \
    lib/resources.c \
    lib/gtk-compat.c \
    hal/Freedesktop/Wlroots/wlr-foreign-toplevel-management-protocol.c \
    hal/Freedesktop/Wlroots/wlr-toplevel-bridge.c \
    -o build/linux/wayplank
rm -f lib/resources.c data/.plank.build.gresource.xml
```

---

### Step 4: Install Binary and Desktop Assets (Linux)

Once built (via Option A or Option B), install the binary, desktop entry, hicolor icons, and GSettings schemas *(all 6 stock themes and 10 language catalogs are already embedded in RAM inside the binary)*:

```bash
# 1. Install the binary into /usr/local/bin and link it as plank
sudo install -Dm755 build/linux/wayplank /usr/local/bin/wayplank
sudo ln -sf /usr/local/bin/wayplank /usr/local/bin/plank

# 2. Create the target directories safely (on distros where /usr/local/share subdirs do not exist yet)
sudo mkdir -p /usr/local/share/applications
sudo mkdir -p /usr/local/share/icons/hicolor
sudo mkdir -p /usr/local/share/glib-2.0/schemas

# 3. Install the desktop launcher and hicolor SVG icons
sudo install -Dm644 data/wayplank.desktop /usr/local/share/applications/wayplank.desktop
for sz in 16x16 22x22 24x24 32x32 48x48 64x64 128x128; do
    sudo install -Dm644 "data/icons/${sz}/plank.svg" "/usr/local/share/icons/hicolor/${sz}/apps/wayplank.svg"
    sudo install -Dm644 "data/icons/${sz}/plank.svg" "/usr/local/share/icons/hicolor/${sz}/apps/plank.svg"
done
sudo install -Dm644 data/wayplank.svg /usr/local/share/icons/hicolor/scalable/apps/wayplank.svg
sudo install -Dm644 data/wayplank.svg /usr/local/share/icons/hicolor/scalable/apps/plank.svg

# 4. Copy and compile the GSettings schemas
sudo install -Dm644 data/glib-2.0/schemas/net.launchpad.plank.gschema.xml \
    /usr/local/share/glib-2.0/schemas/net.launchpad.plank.gschema.xml
sudo glib-compile-schemas /usr/local/share/glib-2.0/schemas/
```

---

## 3. AUTOMATED DEBIAN/UBUNTU PACKAGE CREATION

If running Debian, Ubuntu, or derivative distributions, run the automated packager to create a native `.deb`:

```bash
chmod +x builders/linux/BuildDeb.sh
./builders/linux/BuildDeb.sh
# Install with automatic dependency resolution:
sudo apt install ./build/linux/wayplank_0.8.0_amd64.deb
# Or via dpkg:
# sudo dpkg -i build/linux/wayplank_0.8.0_amd64.deb && sudo apt install -f
```

---

## 4. AUTOMATED OPENSUSE / FEDORA / RHEL RPM PACKAGE CREATION

If running openSUSE (Tumbleweed / Leap), Fedora, or RHEL-based distributions, run the automated RPM packager:

```bash
chmod +x builders/linux/BuildRpm.sh
./builders/linux/BuildRpm.sh

# Install on openSUSE with zypper:
sudo zypper install ./build/linux/wayplank-0.8.0-1.x86_64.rpm

# Or install on Fedora/RHEL with dnf:
sudo dnf install ./build/linux/wayplank-0.8.0-1.x86_64.rpm

# Or install via rpm directly:
sudo rpm -Uvh ./build/linux/wayplank-0.8.0-1.x86_64.rpm
```

> 💡 **Headless / CI Environments:** You can bypass interactive prompts across all build scripts using `WAYPLANK_NO_PROMPT=1` (e.g. `WAYPLANK_NO_PROMPT=1 ./builders/linux/BuildRpm.sh`).

---

## 5. NATIVE FREEBSD COMPILATION & `.pkg` PACKAGING (FreeBSD 14.x / 15.x & GhostBSD)

WayPlank builds **100% natively on FreeBSD** (`hal/BSD/` sharing 100% of Zone 1 Core, Zone 2 Translators, and `hal/Freedesktop/`) using official FreeBSD kernel APIs (`libprocstat(3)`, `sysctl(3)`, `libdevstat(3)`, OpenZFS ARC-aware RAM via `kstat.zfs.misc.arcstats`, OSS `<sys/soundcard.h>` `/dev/mixer*`, `<sys/backlight.h>`, `getifaddrs(3)` + `SIOCGIFMEDIA` + `IEEE80211_IOC_SSID` + `PF_ROUTE`, `setproctitle(3)`, `ConsoleKit2`) with **zero `/proc` or `/sys` dependency**.

### Bare-Metal Wayland Prerequisites (FreeBSD / GhostBSD)
WayPlank on FreeBSD is **Wayland-only** (it does not run on legacy X11/Xorg sessions). On bare-metal hardware, make sure:
1. A kernel DRM/KMS GPU driver is loaded (`drm-kmod` for Intel `i915kms` / AMD `amdgpu`, or `nvidia-drm-kmod`, exposing `/dev/dri/card0`).
2. `dbus` and `seatd` services are enabled and your user belongs to the `video` group (`sudo sysrc dbus_enable="YES" seatd_enable="YES" && sudo pw groupmod video -m "$USER"`).
3. You are logged into a Wayland compositor (**KDE Plasma 6 Wayland (`KWin`)**, **GNOME Wayland (`Mutter`)**, **Labwc (`wlroots`)**, or **XFCE 4.20 Wayland**).
4. *(Laptop Hardware Brightness Note)* Native internal panel brightness uses `/dev/backlight/*` (`drm-kmod`, requires `video` group) or `acpi_video(4)` (`kldload acpi_video`); external monitors are supported via `ddcutil`.

### Prebuilt `.pkg` vs. Building from Source (FreeBSD ABI Note)
- The prebuilt archive in **`build/bsd/wayplank-<ver>.pkg`** targets **`FreeBSD:15:amd64`** (ready to install on **FreeBSD 15.x / GhostBSD 15.x `amd64`** via `sudo pkg add -f ./build/bsd/wayplank-<ver>.pkg`).
- On **FreeBSD 14.x**, **`aarch64` (ARM64)**, or custom `ports` trees, build natively in ~2 minutes with `./builders/bsd/BuildPkg.sh` so `pkg create` binds your exact local ABI and library versions.
- *(For Linux maintainers setting up a FreeBSD/GhostBSD build & FAT test VM — including VMware/VirtualBox fullscreen Wayland without `/dev/dri/card0` — see [`FAT/Test Files/WAYPLANK_BSD_TEST_CHEATSHEET.md`](FAT/Test%20Files/WAYPLANK_BSD_TEST_CHEATSHEET.md).)*

### Host Build Dependencies (FreeBSD)
```sh
sudo pkg install -y \
    git vala pkgconf gmake gettext-tools python3 \
    gtk3 gtk-layer-shell libgee json-glib wayland wayland-protocols \
    ImageMagick7-nox11
```
*(Optional Wayland desktop/runtime tools: `labwc`, `seatd`, `dbus`, `gvfs`, `grim`, `slurp`, `swaylock`, `dunst`.)*

### Option A: Automated FreeBSD Binary & Native `.pkg` Builder (Recommended)
```sh
# Build standalone ELF binary (enforces all 8 HAL Purity Firewall gates -> build/bsd/wayplank):
./builders/bsd/BuildBsd.sh

# Build + package native FreeBSD .pkg archive (-> build/bsd/wayplank-<ver>.pkg):
./builders/bsd/BuildPkg.sh

# Install the generated FreeBSD package under /usr/local:
sudo pkg add -f ./build/bsd/wayplank-0.8.0.pkg
```

### Option B: Manual Step-by-Step FreeBSD Compilation
If you prefer compiling manually in a POSIX `/bin/sh` terminal on FreeBSD (mirroring `./builders/bsd/BuildBsd.sh`):

```sh
# Step 1: Generate embedded .mo localization catalogs & GResource C source
python3 po/generate_translations.py
rm -rf data/locale
EMBEDDED_LANGS=""
LOCALE_XML_ENTRIES=""
for po in po/*.po; do
    lang="$(basename "$po" .po)"
    mkdir -p "data/locale/${lang}"
    msgfmt "$po" -o "data/locale/${lang}/wayplank.mo"
    EMBEDDED_LANGS="${EMBEDDED_LANGS:+${EMBEDDED_LANGS}:}${lang}"
    LOCALE_XML_ENTRIES="${LOCALE_XML_ENTRIES}		<file compressed=\"true\">locale/${lang}/wayplank.mo</file>\n"
done
awk -v entries="$LOCALE_XML_ENTRIES" '/<\/gresource>/ { printf "%s", entries } { print }' \
    data/plank.gresource.xml > data/.plank.build.gresource.xml
glib-compile-schemas data/glib-2.0/schemas
glib-compile-resources --sourcedir=data --target=lib/resources.c --generate-source data/.plank.build.gresource.xml
rm -rf data/locale

# Step 2: Compile native monolithic FreeBSD ELF binary (Vala + C bridges -> build/bsd/wayplank)
read_ver() { awk -F'=' -v k="$1" '/^\[Release\]/{s=1;next}/^\[/{s=0}s&&$1==k{sub(/^[^=]*=/,"");gsub(/^[ \t]+|[ \t]+$/,"");print;exit}' VERSION; }
PKG_VER="$(read_ver Version)"
PKG_DECO="$(read_ver Decoration)"
PKG_YEAR="$(read_ver Year)"
PKG_URL="$(read_ver Homepage)"
PKG_ISSUES="$(read_ver IssuesUrl)"
mkdir -p build/bsd
valac -g \
    --gresources=data/.plank.build.gresource.xml \
    --gresourcesdir=data \
    --vapidir=vapi/core --vapidir=vapi/freedesktop --vapidir=vapi/bsd \
    --pkg posix --pkg gio-unix-2.0 --pkg gtk+-3.0 --pkg gtk-layer-shell-0 \
    --pkg json-glib-1.0 --pkg gee-0.8 --pkg compat --pkg unix-compat --pkg config \
    --pkg wlr-bridge --pkg bsd-kernel-bridge \
    -X -DGETTEXT_PACKAGE=\"wayplank\" \
    -X -DPACKAGE_VERSION=\"${PKG_VER}\" \
    -X "-DPACKAGE_VERSION_DECO=\"${PKG_DECO}\"" \
    -X -DPACKAGE_YEAR=\"${PKG_YEAR}\" \
    -X -DPACKAGE_URL=\"${PKG_URL}\" \
    -X -DPACKAGE_BUGREPORT=\"${PKG_ISSUES}\" \
    -X -DWAYPLANK_EMBEDDED_LANGS=\"${EMBEDDED_LANGS}\" \
    -X -Ilib -X -Ihal/Freedesktop/Wlroots -X -Ihal/BSD -X -Iinclude \
    -X -include -X include/config.h \
    -X -w -X -lprocstat -X -lkvm -X -ldevstat -X -lm -X -lwayland-client \
    $(find hal/Interfaces hal/Freedesktop hal/BSD lib src -name "*.vala" | sort) \
    lib/resources.c lib/gtk-compat.c \
    hal/Freedesktop/Wlroots/wlr-foreign-toplevel-management-protocol.c \
    hal/Freedesktop/Wlroots/wlr-toplevel-bridge.c \
    hal/BSD/bsd-kernel-bridge.c \
    -o build/bsd/wayplank
rm -f lib/resources.c data/.plank.build.gresource.xml

# Run directly from the build tree before installing the .pkg:
GSETTINGS_SCHEMA_DIR="$PWD/data/glib-2.0/schemas" ./build/bsd/wayplank -v
```

---

## 6. WINDOWS ZERO-DLL CROSS-COMPILATION (Linux Host ➔ Windows 7 ⟷ 11+)

WayPlank cross-compiles its native Windows monolith (`build/windows/wayplank.exe`, **0 external DLLs**) **100% on Linux** using MinGW-w64 and a gitignored 4-Tier 16-library static sysroot (`./deps/win32/sysroot`, including a built-in static `lunasvg` SVG loader compiled directly into `libgdk_pixbuf-2.0.a`).

### Host Cross-Build Dependencies (Linux)
In addition to the standard Linux build tools (`valac`, `meson`, `ninja`, `cmake`, `pkg-config`, `make`, `curl`, `tar`, `xz`, `python3`, `msgfmt`, `glib-compile-resources`, `glib-compile-schemas`):
- **Debian / Ubuntu:**
  ```bash
  sudo apt update && sudo apt install -y gcc-mingw-w64-x86-64 g++-mingw-w64-x86-64 meson ninja-build cmake
  ```
- **Fedora / RHEL:**
  ```bash
  sudo dnf install -y mingw64-gcc mingw64-gcc-c++ meson ninja-build cmake
  ```
- **Arch Linux:**
  ```bash
  sudo pacman -S --needed mingw-w64-gcc meson ninja cmake
  ```

### Option A: Automated Windows Cross-Build Script (Recommended)

```bash
chmod +x builders/windows/BuildWin.sh
./builders/windows/BuildWin.sh
```

- **First run:** Downloads and statically cross-compiles all 16 upstream libraries (Tiers 1–4 + `lunasvg` static SVG loader) into `./deps/win32/sysroot` (gitignored and cached via per-library `.built` stamps), then transpiles Zone 1 + Zone 2 + `hal/Windows/`, links **`build/windows/wayplank.exe`**, strips it, and verifies via `x86_64-w64-mingw32-objdump -p` that **only evergreen Windows OS DLLs** are imported.
- **Subsequent runs:** Reuses the cached sysroot and rebuilds **`build/windows/wayplank.exe`** in seconds.
- **Helper flags:**
  - `./builders/windows/BuildWin.sh --build-sysroot` — build/cache the 4-Tier static sysroot only.
  - `./builders/windows/BuildWin.sh --rebuild-lib <name>` — force-rebuild a single sysroot library (e.g. `gdk-pixbuf` or `gtk3`).
  - `WAYPLANK_NO_PROMPT=1 ./builders/windows/BuildWin.sh` — non-interactive / CI mode.

### Option B: Manual Step-by-Step Windows Cross-Compilation

If you prefer executing the Windows cross-build steps manually after preparing the static sysroot:

```bash
# Step 1: Build and cache the 4-Tier 16-library static MinGW sysroot (one-time)
./builders/windows/BuildWin.sh --build-sysroot

# Step 2: Generate embedded .mo locales, gschemas.compiled, and GResource C source
python3 po/generate_translations.py
rm -rf data/locale
EMBEDDED_LANGS=""
EXTRA_XML_ENTRIES=""
for po in po/*.po; do
    lang="$(basename "$po" .po)"
    mkdir -p "data/locale/${lang}"
    msgfmt "$po" -o "data/locale/${lang}/wayplank.mo"
    EMBEDDED_LANGS="${EMBEDDED_LANGS:+${EMBEDDED_LANGS}:}${lang}"
    EXTRA_XML_ENTRIES="${EXTRA_XML_ENTRIES}		<file compressed=\"true\">locale/${lang}/wayplank.mo</file>\n"
done
glib-compile-schemas data/glib-2.0/schemas
EXTRA_XML_ENTRIES="${EXTRA_XML_ENTRIES}		<file compressed=\"true\">glib-2.0/schemas/gschemas.compiled</file>\n"
awk -v entries="$EXTRA_XML_ENTRIES" '/<\/gresource>/ { printf "%s", entries } { print }' \
    data/plank.gresource.xml > data/.plank.win.gresource.xml
mkdir -p build/windows/win_c
glib-compile-resources --sourcedir=data --target=build/windows/win_c/resources.c --generate-source data/.plank.win.gresource.xml
rm -rf data/locale

# Step 3: Transpile Zone 1 + Zone 2 + hal/Windows/ Vala sources to portable C (0 Unix/Wayland packages)
valac -C -d build/windows/win_c \
    --gresources=data/.plank.win.gresource.xml \
    --gresourcesdir=data \
    --vapidir=vapi/core --vapidir=vapi/windows \
    --pkg gtk+-3.0 --pkg gee-0.8 --pkg json-glib-1.0 --pkg compat --pkg config \
    --pkg win32-bridge --pkg win32-app-bridge --pkg win32-sys-bridge --pkg win32-media-bridge \
    $(find hal/Interfaces hal/Windows lib src -name "*.vala" | sort)

# Step 4: Compile Windows manifest resource, cross-compile C, link static Zero-DLL PE32+, strip & verify
read_ver() { awk -F'=' -v k="$1" '/^\[Release\]/{s=1;next}/^\[/{s=0}s&&$1==k{sub(/^[^=]*=/,"");gsub(/^[ \t]+|[ \t]+$/,"");print;exit}' VERSION; }
PKG_VER="$(read_ver Version)"
PKG_DECO="$(read_ver Decoration)"
PKG_YEAR="$(read_ver Year)"
PKG_URL="$(read_ver Homepage)"
PKG_ISSUES="$(read_ver IssuesUrl)"
WIN_PKG_CONFIG="./deps/win32/sysroot/bin/x86_64-w64-mingw32-pkg-config"
x86_64-w64-mingw32-windres -DWAYPLANK_VER_STR="\"${PKG_VER}\"" -I hal/Windows hal/Windows/wayplank.rc -O coff -o build/windows/win_c/wayplank.res.o

x86_64-w64-mingw32-g++-posix -static -static-libgcc -static-libstdc++ -mwindows -O2 \
    -D_WIN32_WINNT=0x0601 -DWINVER=0x0601 \
    -DGLIB_STATIC_COMPILATION -DGOBJECT_STATIC_COMPILATION -DGIO_STATIC_COMPILATION -DGMODULE_STATIC_COMPILATION -DCAIRO_WIN32_STATIC_BUILD \
    -DGETTEXT_PACKAGE=\"wayplank\" -DPACKAGE_VERSION=\"${PKG_VER}\" "-DPACKAGE_VERSION_DECO=\"${PKG_DECO}\"" \
    -DPACKAGE_YEAR=\"${PKG_YEAR}\" -DPACKAGE_URL=\"${PKG_URL}\" -DPACKAGE_BUGREPORT=\"${PKG_ISSUES}\" \
    -DWAYPLANK_EMBEDDED_LANGS=\"${EMBEDDED_LANGS}\" \
    -Ilib -Iinclude -Ihal/Windows/Compositor -Ihal/Windows/AppSystem -Ihal/Windows/Telemetry -Ihal/Windows/Bus \
    -include include/config.h -w \
    $("$WIN_PKG_CONFIG" --cflags gtk+-3.0 gee-0.8 json-glib-1.0) \
    $(find build/windows/win_c -name "*.c" | sort) lib/gtk-compat.c $(find hal/Windows -name "*.c" | sort) \
    build/windows/win_c/wayplank.res.o \
    -L./deps/win32/sysroot/lib -Wl,--start-group \
    $("$WIN_PKG_CONFIG" --libs gtk+-3.0 gee-0.8 json-glib-1.0) \
    -llunasvg -lgtk-3 -lgdk-3 -latk-1.0 -lpangowin32-1.0 -lpangocairo-1.0 -lpango-1.0 \
    -lharfbuzz -lfribidi -lcairo-gobject -lcairo -lpixman-1 -lfreetype \
    -lgdk_pixbuf-2.0 -lpng16 -lepoxy -lgee-0.8 -ljson-glib-1.0 \
    -lgio-2.0 -lgobject-2.0 -lgmodule-2.0 -lgthread-2.0 -lglib-2.0 \
    -lintl -liconv -lpcre2-8 -lffi -lz -Wl,--end-group \
    -limm32 -lwinmm -lgdi32 -lmsimg32 -lshell32 -lshlwapi -lcomctl32 -lcomdlg32 \
    -lole32 -loleaut32 -luuid -ldwmapi -luxtheme -lws2_32 -lwinhttp -liphlpapi \
    -ldnsapi -lsetupapi -lhid -lwtsapi32 -ldxva2 -lpowrprof -luser32 -ladvapi32 -lkernel32 -lm \
    -o build/windows/wayplank.exe

x86_64-w64-mingw32-strip --strip-all build/windows/wayplank.exe
x86_64-w64-mingw32-objdump -p build/windows/wayplank.exe | grep "DLL Name:"
rm -f data/.plank.win.gresource.xml
```

- **Automated 64-Bit Windows Installer (`builders/windows/BuildNsis.sh`, Optional — requires `sudo apt install nsis`):**
  ```bash
  chmod +x builders/windows/BuildNsis.sh
  ./builders/windows/BuildNsis.sh
  ```
  Invokes `./builders/windows/BuildWin.sh` and packages `build/windows/wayplank.exe` into **`build/windows/WayPlank-0.8.0-Setup.exe`** (`8.2 MB` LZMA) supporting both System-Wide Admin (`C:\Program Files\WayPlank`) and Per-User (`%LOCALAPPDATA%\Programs\WayPlank`) installs, Start Menu/Desktop shortcuts, optional Autostart, de-elevated Finish launch, and a clean `Uninstall.exe`.

### Windows Deployment & Runtime Paths
- **Zero-Installer Portable Run:** Copy `build/windows/wayplank.exe` anywhere on Windows `7 ⟷ 11+` and double-click — no external DLLs, no GTK/MSYS2 runtime, and no installer required.
- **Auto-Extracted GSettings Schema:** `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas\gschemas.compiled` *(automatically unpacked from embedded `GResource` on startup)*.
- **Windows Config, Launchers, Themes & Cache:** `%LOCALAPPDATA%\wayplank\` *(plus `%LOCALAPPDATA%\WayPlank\` for `.lnk` index and extracted schemas)*.
- **Windows Registry (`GRegistrySettingsBackend`):** `HKEY_CURRENT_USER\Software\GSettings\net\launchpad\plank\docks\dock1` *(plus `dock2`–`dock4`, root `enabled-docks` under `...\plank`, and autostart under `HKCU\Software\Microsoft\Windows\CurrentVersion\Run\WayPlank`)*.

---

# RUNTIME DIRECTORIES & CONFIGURATION MIGRATION

Wayplank operates under its own isolated namespace across standard XDG locations (Linux & FreeBSD) and native Windows directories/Registry:

- **Configuration Directory & Unified Registry:** `~/.config/wayplank/` *(Windows: `%LOCALAPPDATA%\wayplank\`)* — `latch-state.ini` (`[DockPreferences]`, `[LatchState]`, `[MultiDock]`, `[Dock2]`–`[Dock4]`), `launcher-names.ini`, `launcher-icons.ini`, `world-clocks.ini`, and `folders/`
- **Per-Dock Application, Folder & Docklet Launchers:** `~/.config/wayplank/dock1/launchers/` *(up to `dock4/launchers/`; Windows: `%LOCALAPPDATA%\wayplank\dock1..4\launchers\`)*
- **Global Usage Ranking Vector (Smart Pinned Accordion):** `~/.local/share/wayplank/app_usage.json` *(Windows: `%LOCALAPPDATA%\wayplank\app_usage.json`)*
- **Local User Themes:** `~/.local/share/wayplank/themes/` *(Windows: `%LOCALAPPDATA%\wayplank\themes\`; all 6 built-in stock themes are embedded directly in binary `GResource` RAM; legacy Plank user/system paths `~/.local/share/plank/themes/` and `/usr/share/plank/themes/` remain readable on Linux/FreeBSD)*
- **GSettings / Windows Registry Store:** Linux & FreeBSD `dconf` schema `net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/`; Windows Registry `HKCU\Software\GSettings\net\launchpad\plank\docks\dock1`

**Theme Configuration:**
Wayplank inspects both system and user theme paths natively. To change dock appearance:

```bash
wayplank --preferences
```

**Debug & Verbose Logging:**
To inspect running window hooks and debug output:

```bash
wayplank -d
```

---

# PROJECT ROADMAP & THE WAYLAND MILESTONES

- [x] Phase 1 (Completed) v0.1.0: Decoupled Standalone Fork
  - [x] Complete breakaway from unmaintained upstream Plank.
  - [x] Full namespace migration to 'wayplank' (configs, directories, launchers).
  - [x] Modern monolithic build system replacing broken autotools/autogen scripts.
  - [x] Multi-distro compatibility and standalone Debian packaging pipeline.

- [x] Phase 2 (Completed) v0.2.0: Application Discovery and Dock Lifecycle
  - [x] Implemented generic application discovery from running processes and desktop files.
  - [x] Added persistent pinned application handling and temporary running application icons.
  - [x] Implemented running-instance marking and multi-instance application management.

- [x] Phase 3 (Completed) v0.3.0: Declaration of Independence from X11 & Native Wayland Integration
  - [x] Implementation of Wayland native protocols.
  - [x] Complete phasing out of X11/XWayland dependencies. Support one compositor.
    This will be Kwin because it is the one I know the best.
  - [x] Full fractional scaling and native Wayland compositor window tracking.

- [x] Phase 4 (Completed) v0.4.0, v0.4.1, v0.4.2: KWin Stabilization, Monolithic Docklets & Bug Fixes
  - [x] Hardened KWin scripting bridge, overlap detection, and multi-monitor tracking.
  - [x] Implemented 8 embedded monolithic docklets (Trash, Clocks, Battery, CPU/RAM, Show Desktop, MPRIS, Volume).
  - [x] Bi-directional KWin & Plasma D-Bus trash bridge synchronization.
  - [x] Resolved icon bounce regressions, portal file launching, and process replacement (`--replace` / `-r`).

- [x] Phase 5 (Completed) v0.4.3: Multi-Compositor HAL & Support for Other Compositors (Labwc, wlroots, Mutter)
  - [x] Defined and implemented the modular Hardware Abstraction Layer (`WindowBackend` / `WindowControl`).
  - [x] Added native Labwc & wlroots support via `zwlr_foreign_toplevel_manager_v1` protocol and C bridge (v0.4.3).
  - [x] Zero-configuration runtime dynamic compositor auto-probing (Labwc vs KWin vs Mutter).
  - [x] Reactive Cairo indicator dots and cross-compositor Show Desktop toggle engine.
  - [x] State-based Dodge & Honest UI Matrix for Labwc (`DODGE_MAXIMIZED`, UI filtering, transparent fallback; validated on LXQt 2.x and XFCE 4.20).
  - [x] Native GNOME Shell / Mutter bridge integration (Phase 1): monolithic self-deploying GNOME Shell extension via D-Bus (`MutterBackend`), window state tracking, zero-notification banners, centered dialogs, and edge positioning (v0.4.3).
  - [x] Strict HAL coordinate isolation: native Layer Shell margins for KWin/Labwc and dedicated absolute screen positioning for Mutter (v0.4.3).
  - [x] Finalize GNOME Shell extension bridge for window geometry retrieval to support Intellihide & Dodge on Mutter.

- [x] Phase 6 (Completed) v0.5.0 - v0.6.2.3: Visual Ergonomics, Advanced Theming & Community Features
  - [x] Comprehensive 16-docklet suite (14 in the 7×2 Docklets grid + Trash + Preferences, including Do Not Disturb, Network, Screenshot, Brightness, Weather, Removable Drive Ejector).
  - [x] Semantic categorized multi-zone dock layout (`[Folders] | [Docklets] | [Pinned Apps] | [Transients] | [Trash]`).
  - [x] Cairo folder launcher menus and full application drawers with active window indicators.
  - [x] Universal Cairo multi-window preview cards with live thumbnails on KWin and GNOME Mutter.
  - [x] Real-time dark/light theme switching with native Theme Manager and portal synchronization.
  - [x] Advanced ergonomics: remote URL drag-and-drop, hover-to-raise window activation, recent files jump lists.
  - [x] Configurable System Menu Access modes, Panel Mode (`ReserveSpace`), and Fullscreen Auto-Hide with 0px edge passthrough.
  - [x] Multi-distribution packaging parity (Debian `.deb` & openSUSE/Fedora `.rpm`).
  - [x] Incorporate community user contributions, bug reports, and UX requests ahead of Public Beta.

- [x] Phase 7 (Completed — Public Beta Series `v0.7.0` ➔ `V0.7.5` Concluded) WayPlank Public Beta (`v0.7.x`)
  - [x] **Official Launch of Public Beta 1 (v0.7.0) on GitHub (`FAT/2026-11-05 FAT 0.7.0.txt` concluded & frozen at `359/377` = `95.2% PASS`)!**
  - [x] Monolithic embedded gettext localization engine (`GResource`) with 100% in-memory string resolution (`522/522` strings across 7 languages + English, Zero Host Pollution) and browser auto-translated User Guide (`switch_lang.sh` compatible + China-safe fallback).
  - [x] Configurable Category & Docklet Layout Engine (`Apps & Layout` tab): two-position Docklets (`Docklets on Right` System Tray layout vs. Default Left), symmetric `WayPlank Always Left` (`MONLMIP Rank 1`) & `Show Trash` edge anchors, and one-click `Align by Type` in Free Mode.
  - [x] **`v0.7.1` / `v0.7.1.2` (Public Beta 2 + Burn-In Hotfix — CONCLUDED & FROZEN at 100.0% FAT Qualified, [`FAT/2026-11-13 FAT 0.7.1.txt`](FAT/2026-11-13%20FAT%200.7.1.txt) — `375/375` Applicable)**: First-Run Onboarding (`Classic` vs `Explorer`) & read-only `~/.config/plank` migration, Smart Pinned Apps Accordion (`›|`/`«|`), Chrome D-Bus multi-profile & browser-family isolation (`#30`), `latch-state.ini` 43-key persistence & `/usr/local` schema guard (`#33`), GNOME single-monitor hotplug strut sync (`#32`), `AnticipateZoom` headroom clamp (`#34`), universal `_Docklets` submenu (`#35`), and 2-Tab Credits / Easter Egg.
  - [x] Broaden community field testing across additional wlroots compositors (Sway, Hyprland, Wayfire).
  - [x] **`v0.7.2` (Public Beta 3 — CONCLUDED 2026-11-18 at 100.0% FAT Qualified: Concentrated Linux HAL/Bus Freeze & Single-Process Multi-Dock Engine, [`Changelogs/CHANGELOG_v0.7.2.md`](Changelogs/CHANGELOG_v0.7.2.md) & [`FAT/2026-11-18 FAT 0.7.2.txt`](FAT/2026-11-18%20FAT%200.7.2.txt) — `402` Tests Defined)**: Physical extraction of all diffused Linux compositor drivers ([`HAL_COMPOSITORS.md`](Documentation/Architecture/HAL_COMPOSITORS.md)), Session/System D-Bus endpoints ([`HAL_BUSES.md`](Documentation/Architecture/HAL_BUSES.md)), and `.desktop`/`/proc`/`/sys` adapters ([`APPLICATION_IDENTITY_ENGINE.md`](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md)) into `hal/{Interfaces,Freedesktop,Linux}/` per [`Architecture/README.md`](Documentation/Architecture/README.md), plus the single-process **Multi-Dock Engine (`dock1`–`dock4`)** with full-width Preferences dock selector, 2D `(Screen, Edge)` collision gray-out, `dock1`-exclusive WayPlank icon & unpinned running apps, cross-dock drag/pinning, and Labwc zero-stall hardening — **Moves 1–6 (`M1` ➔ `M6`) 100% complete, 8-Gate HAL Purity Firewall `GREEN` (`0` leaks) & 65,025-case Identity Matrix `100.0% PASS`; live 3-compositor `FAT 0.7.2` `100.0% PASSED` (`397/397` applicable, `5 [NA]`, `0 [ko]`): GNOME `Mutter` `135/135`, KDE Plasma 6 `KWin` `134/134` & `Labwc` `128/128`**.
  - [x] **`v0.7.3` / `v0.7.3.2` (Public Beta 4 + Hotfix — CONCLUDED & FROZEN 2026-11-22 at `100.0%` 4-Platform FAT Qualified `529/529`, `0 [ko]`: First Unified Linux Wayland & Native Windows Zero-DLL Monolith, [`Changelogs/CHANGELOG_v0.7.3.md`](Changelogs/CHANGELOG_v0.7.3.md) & [`FAT/2026-11-22 FAT 0.7.3.txt`](FAT/2026-11-22%20FAT%200.7.3.txt) — `537` Tests Defined)**: Plugged complete native **Windows `7 ⟷ 11+`** drivers (`hal/Windows/{Compositor,Bus,AppSystem,Telemetry}/`), `./BuildWin.sh` (`24 MB` Zero-DLL `build/wayplank.exe`, 25 stock Windows OS DLLs only, built-in static `lunasvg` SVG loader + embedded GTK3 GSchemas), and `./BuildNsis.sh` (`8.9 MB` 64-bit `build/WayPlank-0.7.3.2-Setup.exe` with auto-close upgrade) directly into the frozen `v0.7.2` `hal/Interfaces/` contracts, followed by **`v0.7.3.2` Hotfix** (`< 0.5 s` startup `.lnk` cache, Windows Taskbar suppression, WinRT GSMTC Media Player, Windows COM `IApplicationDocumentLists` per-app Recent Files, instant Linux folder `Change Icon...`, live Light/Dark popups, folder-pinned app suppression, per-family Chromium profiles, universal `Rename Shortcut...`, unified `VERSION` GResource metadata, and `572/572` 8-language localization — **Windows 11 `136/136`, GNOME `Mutter` `133/133`, KDE Plasma 6 `KWin` `133/133`, `Labwc` `127/127` = `529/529` (`100.0%`), `8 [NA]`, `0 [ko]`**).
  - [x] **`v0.7.4` / `V0.7.4.2+` (Public Beta 5 — CONCLUDED & FROZEN `2026-12-03` at `100.0%` 7-Platform FAT Qualified `970/970`, `0 [ko]`: Native FreeBSD Backend `hal/BSD/`, System Tray Option A `PR #47` & `Win32TrayBus`, `WindowEvalCache` DnD Hardening, Applications Menu `PR #46`, Smart Accordion Free Mode `#31`, Windows 4-Tier Brightness `#38`, Labwc Live Thumbnails `#43` & Russian `ru` PR `#40`, [`Changelogs/CHANGELOG_v0.7.4.md`](Changelogs/CHANGELOG_v0.7.4.md) & [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt) — `986` Tests Defined)**: Reuses 100% of Zone 1 (`src/`, `lib/`), Zone 2 (`hal/Interfaces/`), and Freedesktop userland (`hal/Freedesktop/`) while plugging native FreeBSD kernel drivers in `hal/BSD/` (`libprocstat`/`sysctl` process inspection, OpenZFS ARC-aware RAM & `libdevstat` Disk I/O, ACPI battery, PipeWire/PulseAudio + OSS `/dev/mixer*`, `<sys/backlight.h>` + `hw.acpi.video.*`, `getifaddrs`/`SIOCGIFMEDIA`/`IEEE80211_IOC_SSID`/`PF_ROUTE` network telemetry, `ConsoleKit2` session power, `builders/bsd/{BuildBsd,BuildPkg}.sh` ➔ `build/bsd/wayplank-0.7.4.2.pkg`), unifying all builders & outputs under `builders/{linux,bsd,windows}/` ➔ `build/{linux,bsd,windows}/`, adding the Applications Menu docklet (`docklet://applications`, PR `#46` / `#45`), **System Tray Option A** (`PR #47` / `#44`, `ITrayBus` + `StatusNotifierHost` SNI/DBusMenu + lightweight Windows background-app tray bridge `Win32TrayBus`, per-dock `Dock1..4ShowTray`, compact scaled slots & grab-to-reorder), `WindowEvalCache` Desktop DnD/focus freeze elimination, Smart Accordion in Free Mode with damped-L² folder scoring and per-dock Mode/Count (`#31`), 4-tier Windows hardware brightness hardening (`#38`), and capability-driven multi-OS **`Workspace Only`** filtering (FreeBSD GNOME `142/142`, FreeBSD KDE `142/142`, FreeBSD Labwc `137/137`, Windows 11 `141/141`, Linux GNOME `138/138`, Linux KDE `138/138`, Linux Labwc `132/132` = **`970/970` (`100.0%`)**, `16 [NA]`, `0 [ko]`; see [`HAL_BSD_BACKEND.md`](Documentation/Architecture/HAL_BSD_BACKEND.md)).
  - [x] **`V0.7.5` (Public Beta 6 — CONCLUDED & FROZEN `2026-12-06` at `100.0%` 7-Platform FAT Qualified `984/984`, `0 [ko]`, `0 [  ]` — Mirrored `Add Effect` Arrival, Triple-Agency Off-Thread Synoptic Weather Map, Interactive Solar World Clock `docklet://worldclock`, `8×2` Docklets Grid & `MOC-0.7.5-HAL-PARITY-001` `36/36` Zero-Stub HAL Parity, [`Changelogs/CHANGELOG_v0.7.5.md`](Changelogs/CHANGELOG_v0.7.5.md) & [`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt) — `1,000` Tests Defined)**: Zone 1 Core features plus `MOC-0.7.5-HAL-PARITY-001` (`36/36` `100.0%` Zero-Stub HAL Convergence across `P1` `11/11`, `P2` `14/14`, `P3` `11/11`), introducing the independent **`Add Effect`** (`pin-animation` `0..8`) chooser in a 4-card 35-style bar with live 60 FPS in-dock zoom-synchronized rendering, pre-drop Smart Pinned Accordion auto-unfold, silent `PinAnimation = UnpinAnimation` upgrade migration, the unified **`2×` overzone physical-political atlas** powering both **World Clock (`docklet://worldclock`, `FAT 6.22` `7/7` PASS)** and the dedicated **Triple-Agency Off-Thread Band-Parallel Weather Map (`WeatherMapWindow`, `FAT 6.11` `7/7` PASS)** (`V5` volumetric clouds, 78h timeline, one-shot `📍 Pick on Map`, embedded SRTM `1080×540` 3D Relief + `10,229` highways/shields `A/SS` + rivers/lakes, permanent disk-cached `90m` DEM, Radar/Temp/Relief/A/SS/H/L/Wind/TZ layers, zero-ban `45-min` disk-cached global synoptic grid with automatic `Open-Meteo → MET Norway` / `OpenTopoData` / `Photon` / `Nominatim` failover, `60 s`-debounced `↻` Refresh, 491 offline cities, cross-OS DST, completing the symmetrical **`8×2` = 16 Docklets** grid, `18` built-in docklets, `108` SVGs), native Windows COM `IDropTarget` live external DnD, bidirectional Windows 11 DND (`IQuietHoursSettings` + WNF), `$Recycle.Bin\<SID>` live Trash sync, VMware NIC filter, `48` GSettings keys, and `671/671` 9-language localization (FreeBSD GNOME `144/144`, FreeBSD KDE `144/144`, FreeBSD Labwc `139/139`, Windows 11 `143/143`, Linux GNOME `140/140`, Linux KDE `140/140`, Linux Labwc `134/134` = **`984/984` (`100.0%`)**, `16 [NA]`, `0 [ko]`).
- [ ] Phase 8 (Active — January 2027 ➔ June 2027) WayPlank Release Candidate (`v0.8.x`)
  - [ ] **Strict Feature Freeze Active (`V0.8.0` RC1 — Target `2027-01-01`):** Integrates all accepted community feature requests and fixes received through **December 31, 2026**; all new feature requests are now **CLOSED** except for **blocking issues (including critical slow-PC / low-power hardware usability & performance blockers)** and real bugs. 6 months dedicated exclusively to bug fixes, stability, and field hardening across Linux Wayland, FreeBSD Wayland, and Windows `7 ⟷ 11+` (outstanding HAL-compliant, FAT-verified community PRs and translations remain welcome forever).
  - [ ] Systematic memory leak profiling (Valgrind / AddressSanitizer) and CPU efficiency audits.
  - [ ] Distribution packaging parity: official Debian (`.deb`), Fedora/openSUSE (`.rpm`), Arch Linux AUR `PKGBUILD`, FreeBSD `.pkg`, and Windows 64-bit NSIS installer.
- [ ] Phase 9 (Planned — July 2027 ➔ Late 2028) WayPlank Long-Term Production Stabilization (`v0.9.x` — Semi-Annual Cadence)
  - [ ] The official daily-driver production milestone, rock-solid across all major Linux compositors (`KWin`, `Mutter`, `Labwc`), native **FreeBSD**, and native **Windows `7 ⟷ 11+`**.
  - [ ] Predictable **6-month maintenance cadence** (`v0.9.0`, `v0.9.1`, `v0.9.2`, `v0.9.3`) over ~2 years of proven daily production stability as Wayland protocols, BSD kernels, and Windows DWM stacks evolve.
- [ ] Phase 10 (Long-Term Horizon — 2029) WayPlank `1.0.0` Grand Milestone
  - [ ] The definitive landmark celebration after 2 years of proven daily production stability and mature multi-OS protocol integration.
---

# 📝 Release Highlights & Changelog

> 🏛️ **HISTORIC MILESTONE CLOSURE — END OF THE ALPHA & PRE-BETA ERA (`v0.1.0` → `v0.6.2.3`) & LAUNCH OF PUBLIC BETA 1 (`v0.7.0`):**  
> Following the final qualification and sign-off of **`v0.6.2.3`** on **November 1, 2026**, the foundational **Alpha & Pre-Beta Engineering Cycle** of WayPlank is permanently **CLOSED**. Across **15 consecutive releases** in 43 days, over **112,000 lines of legacy X11/Autotools code** were purged, a **3-compositor native Wayland HAL** (**KDE Plasma 6 / KWin**, **GNOME Shell / Mutter**, and **Labwc / wlroots**) was built from the ground up, **107 unique functional & architectural bugs** were squashed across **2,037+ formal ISA-88 test executions**, and all **368/368 applicable FAT validation points** achieved a **100% PASS** rate with **0 open defects**. WayPlank now officially stands in the **Public Beta Era (`v0.7.0` — Public Beta 1)**! 🚀

Here is a recap of the journey so far! For complete technical breakdown and FAT test matrix, see [`Changelogs/`](Changelogs/) and [`FAT/`](FAT/). 🚀

* 🚀 **V0.8.0 (Release Candidate 1 — Official Feature Freeze: All Accepted Feature Requests Through Dec 31, 2026, Per-Dock `[Dock2..4]` + `●` UX, Issue `#48` GNOME Deadzone + Layer-Shell/AppBar Fixes, Arabic `ar` PR `#52` 10 Languages, Folder Contrast `FAT 1.8`, Ejector Error Toast `FAT 6.9`, Windows Focus/Icons/Autostart GC/PATH & Slow-PC Hardening) — 2026-12-31 [CONCLUDED & FROZEN / 100.0% 7-PLATFORM FAT PASSED — 984/984 Applicable | `FAT/2026-12-31 FAT 0.8.0.txt` | `Changelogs/CHANGELOG_v0.8.0.md`]**:  
  **All 7 Platforms live-certified (`984/984` = `100.0%`: FreeBSD GNOME `144/144`, FreeBSD KDE `144/144`, FreeBSD Labwc `139/139`, Windows 11 `143/143`, Linux GNOME `140/140`, Linux KDE `140/140`, Linux Labwc `134/134` — `931 [ok]` + `53 [ko->ok]` [`+6` on `0. Crashes` = `59` verifications across `12` unique IDs], `0 [ko->imp]`, `0 [ko->test]`, `0 [  ]`, `16 [NA]`, `0 [ko]` • `684/684` 10-language localization • `8/8` HAL Purity Firewall GREEN on Linux & FreeBSD • Zero-DLL Gate GREEN at 25 stock Windows OS DLLs):** Official Feature Freeze (all new feature requests CLOSED except blocking issues such as slow-PC blockers and real bugs); adds per-dock Edge Alignment (`Alignment`, `Offset`, `ItemsAlignment` in `[Dock2]`–`[Dock4]`, `15` per-dock keys) with silent backward-compatible `latch-state.ini` upgrade, 100% global Behaviour tab (dock selector auto-hidden) and blue-dot (`●`) scope indicators, per-dock System Tray `Off` / `Inline` / `Popup 2×2` mode (`TrayMosaicDockItem` + `TrayPopupWindow`), one-shot Appearance Dark/Light theme switcher, World Clock `📍 Pin on Map` & `(DST)`, 45s Atlas idle RAM reclamation, Drive Ejector busy/failure desktop error toast (`FAT 6.9`), GNOME/Mutter post-login *Reserve Screen Space* deadzone fix (`#48`), KWin/Labwc Layer-Shell reserve-space popup double-offset fix (`LayerShellDockShell.vala`), Windows pre-realize deferred AppBar strut fix (`Win32Shell.vala`), Multi-Dock `Close/Delete This Dock` strong-ref + Idle teardown UAF fix (`AbstractMain.vala`), `DrawingService.ensure_icon_contrast()` monochrome folder icon auto-inversion (`FAT 1.8`) + in-RAM PNG decoding eliminating `gdk-pixbuf 2.44`/`gvfsd-metadata` livelock freezes (`0. Crashes`), Windows UWP/MSIX `GetApplicationUserModelId(pid)` & Squirrel `Update.exe --processStart` focus matching, `SHIL_JUMBO`/UWP `trim_and_center_icon_rgba()` icon sizing, `HKCU`/`HKLM`/`WOW6432Node` + `StartupApproved` self-healing & startup/installer Autostart deduplication + NSIS `ExecWait` `PATH` CLI registration (`FAT 15.4`/`15.6`), and Weather Map `LiveRadarJob` slow-PC quality governor hysteresis + `PinAnimationActive` completion guard.
* 🚀 **V0.7.5 (Public Beta 6 — Mirrored `Add Effect` Arrival, Triple-Agency Off-Thread Synoptic Weather Map, Interactive Solar World Clock `docklet://worldclock`, `8×2` Docklets Grid & `MOC-0.7.5-HAL-PARITY-001` `36/36` Zero-Stub) — 2026-12-06 [CONCLUDED & FROZEN / 100.0% 7-PLATFORM FAT PASSED — 984/984 Applicable | `Changelogs/CHANGELOG_v0.7.5.md`]**:  
  **All 7 Platforms live-certified (`984/984` = `100.0%`: FreeBSD GNOME `144/144`, FreeBSD KDE `144/144`, FreeBSD Labwc `139/139`, Windows 11 `143/143`, Linux GNOME `140/140`, Linux KDE `140/140`, Linux Labwc `134/134` — `877 [ok]` + `99 [ko->ok]` [`+6` on `0. Crashes` = `105` verifications across `37` unique IDs] + `8 [ko->imp]`, `16 [NA]`, `0 [ko]`, `0 [  ]` • `MOC-0.7.5-HAL-PARITY-001` `36/36` `100.0%` PASS • `8/8` HAL Purity Firewall GREEN on Linux & FreeBSD • Zero-DLL Gate GREEN at 25 stock Windows OS DLLs • `671/671` 9-language localization • `108` SVGs • `5` embedded offline atlas datasets • `48` GSettings keys):** Independent **`Add Effect`** (`pin-animation` `0..8`) & **`Remove Effect`** (`unpin-animation` `0..8`) in a homogeneous **4-card Icons Visual Effects bar** (**35 total styles** sharing `EffectDuration` `300–1500 ms`), live 60 FPS in-dock zoom-synchronized rendering (`DockRenderer.pin_anims` sharing `PoofWindow.render_effect_frame()` at exact zoomed `draw_region`, zero snap/flash under `Icon Zoom`, `skip_slot_expand` gap continuity, 5-level cascade hardening), **pre-drop Smart Pinned Accordion auto-unfold**, silent `PinAnimation = UnpinAnimation` upgrade migration, the unified **`2×` overzone physical-political atlas** powering both the **Interactive Solar World Clock (`docklet://worldclock`, `FAT 6.22` `7/7` PASS)** and **Triple-Agency Off-Thread Band-Parallel Weather Map (`WeatherMapWindow`, `FAT 6.11` `7/7` PASS)** (`V5` volumetric clouds, 78h animated timeline, one-shot `📍 Pick on Map`, embedded SRTM `1080×540` 3D Relief + `10,229` motorways/shields `A/SS` + rivers/lakes, permanent disk-cached `90m` DEM, Radar/Temp/None + Relief + A/SS + H/L + Wind + optional TZ layers, zero-ban `45-min` disk-cached global synoptic grid with automatic `Open-Meteo → MET Norway` / `OpenTopoData` / `Photon` / `Nominatim` multi-server failover, `60 s`-debounced manual `↻` Refresh, 491 offline cities, NOAA sunrise/sunset, cross-OS DST, completing the symmetrical **`8×2` = 16 Docklets** grid), and **Full-HAL Zero-Stub Convergence (`36/36` `100.0%`)** including Windows native COM `IDropTarget` live pre-drop gap/accordion unfold, bidirectional Windows 11 DND (`IQuietHoursSettings` + WNF push), `$Recycle.Bin\<SID>` kernel `FileMonitor` live Trash sync, VMware host-only NIC filter, de-elevated NSIS Finish launch, KWin per-dock/per-monitor reserve & DND, Labwc `ext-image-copy-capture-v1` transforms, FreeBSD Wi-Fi RSSI / backlight / ConsoleKit2, and Linux `amixer` fallback.
* 🚀 **v0.7.4 / V0.7.4.2 (Public Beta 5 + Hotfix 1 — Native FreeBSD Kernel Backend `hal/BSD/`, System Tray Option A `PR #47` & `Win32TrayBus`, Applications Menu `PR #46`, `WindowEvalCache` DnD/Focus Hardening, Smart Accordion Free Mode & Per-Dock `#31`, Windows 4-Tier Brightness `#38`, Multi-OS Priority Network + Live RX/TX, Capability-Driven `Workspace Only`, Caption-Storm & `HideManager` Intellihide Flip-Flop Hardening & Unified 3-OS Delivery) — 2026-11-25 / 2026-12-03 [CONCLUDED & FROZEN / 100.0% 7-PLATFORM FAT PASSED — 970/970 Applicable | `Changelogs/CHANGELOG_v0.7.4.md`]**:  
  **All 5 FreeBSD Milestones (`B1`–`B5`) + final pre-freeze polish (`#31`, `#38`) + `V0.7.4.2` Public Beta 5 Hotfix 1 live-certified across all 7 platforms (`970/970` = `100.0%`: FreeBSD GNOME `142/142`, FreeBSD KDE `142/142`, FreeBSD Labwc `137/137`, Windows 11 `141/141`, Linux GNOME `138/138`, Linux KDE `138/138`, Linux Labwc `132/132` — `878 [ok]` + `92 [ko->ok]` + `4 [ko->ok]` on `0. Crashes` [`96` verifications across `20` unique IDs], `16 [NA]`, `0 [ko]`, `0 [  ]`):** Native FreeBSD 14.x / 15.x & GhostBSD kernel backend (`hal/BSD/` + `bsd-kernel-bridge.c`, **0 `/proc`**, **0 `/sys`**, **8/8 HAL Purity Firewall GREEN**): `libprocstat(3)`/`sysctl(3)` process/child/FD/env inspection, OpenZFS ARC-aware RAM (`kstat.zfs.misc.arcstats`) + `libdevstat(3)` Disk I/O, ACPI battery, PipeWire/PulseAudio + native OSS `/dev/mixer*` `ioctl`, `<sys/backlight.h>` + `hw.acpi.video.*` backlight, `getifaddrs`/`SIOCGIFMEDIA`/`IEEE80211_IOC_SSID`/`PF_ROUTE` network probe, `ConsoleKit2`/`acpiconf`/`shutdown` session power, `setproctitle`/`KERN_PROC_PATHNAME`/`SIGWINCH` hot-reload, native `pkg create` (`builders/bsd/BuildPkg.sh` ➔ `build/bsd/wayplank-0.7.4.2.pkg`), **System Tray Option A (`PR #47` / `#44`, `ITrayBus` + Freedesktop `StatusNotifierHost` SNI/DBusMenu + lightweight Windows `Win32TrayBus`, per-dock `Dock1..4ShowTray`, compact scaled slots `50–100%`, rightmost `[Tray]` zone & grab-to-reorder, `-symbolic` icon fallback, `tray_manual_expanded` persistence, vertical-dock `Docklets ▸` submenu fix & `0 [CRITICAL]` lifecycle)**, **Applications Menu Docklet (`PR #46` / `#45`, Windows category parity & Wayland `xdg_popup.grab` hardening)**, **`WindowEvalCache` O(1) Desktop DnD/focus freeze elimination & cross-OS deadlock hardening (`FAT 11.9`)**, KDE Plasma 6 async `org.kde.Spectacle` D-Bus screenshot (`FAT 6.4`), unified embedded GResource battery SVGs (`FAT 6.16`), **Symmetric Smart Accordions (`Accordion (Pinned)` & `Accordion (Docklets)` in Categorized Mode, `Accordion (All)` & `Accordion (N/A)` in Free Mode)** (unified global pool with damped-L² folder scoring, pure-file click fallback, docklet click + `3 s` scroll tracking, outer-edge tie-break, universal `Keep Always Visible`, Free Mode drag-expand, persistent `›|`/`«|` active indicators, group-hover expansion + early `«|` collapse, clean 5-row *Categories & Layout* UI, and independent **Per-Dock Mode & Count** for both Pinned and Docklets with silent migration & downgrade-safe mirroring — `#31`), **4-tier Windows hardware brightness hardening** (`WMI Active==TRUE` ➔ `\\.\LCD` IOCTL level snapping ➔ `DXVA2` High-Level ➔ `VCP 0x10` Low-Level, `G_LOCK`, async coalesced scroll writer, `ProbeVersion=2` — `#38`), capability-driven multi-OS **`Workspace Only`** filtering (KWin, Mutter & Windows 10/11+ COM `IVirtualDesktopManager` + dynamic unavailable-reason tooltips on Labwc & Windows 7/8), multi-OS priority **Network Docklet** with live 1s RX/TX menu, per-interface & Copy-All IP actions, and embedded 4-arc Wi-Fi SVGs (`107` SVGs), Folder `Change Icon...` parity (`CustomIconService`), HiDPI Preferences Docklets icons, atomic GNOME Mutter `move_resize_frame` + native `xdg_popup` SIGSEGV guard + transient parent focus (`v074_bridge_8`), KWin/Mutter/Labwc `50 ms` caption-storm freeze hardening, cross-OS **Intellihide & Dodge Active** parent-focus retention + `V0.7.4.2` Zone 1 Core `HideManager` `compute_disabled()` / `pointer_inside` / `GRAB`+`UNGRAB` / `PRIORITY_LOW` `schedule_interaction_sync()` fix & `/proc/fd` cache, deferred popup reposition & `NetworkDockItem` teardown safety, one-click `OK` cleanup of stale internal `.dockitem` files, handmade fixed-geometry 3-tab `About WayPlank` dialog (`604/604` 9-language localization including Russian `ru` via PR `#40`), non-square themed icon centering (`PR #41`), **native Labwc `0.20+` / wlroots live window preview thumbnails via `ext-image-copy-capture-v1`** (`#43`, verified live on Linux & FreeBSD), GNOME login bridge `if (code_changed)` guard (`#39`), build-time `q20` JPEG HTML guide banner compression (`#42`, `-1.75 MB` across all 3 OS binaries), zoom-consistent master `SurfaceCache` rendering, exact XDG category token matching in Explorer smart folders, and unified 3-OS `builders/{linux,bsd,windows}/` ➔ `build/{linux,bsd,windows}/` repository layout. **Final Public Beta under internal freeze awaiting bug reports before the January 2027 `v0.8.x` Release Candidate Feature Freeze.**
* 🚀 **v0.7.3.2 (Public Beta 4 + Hotfix — Unified Linux Wayland & Native Windows Zero-DLL Monolith `wayplank.exe` & 64-Bit NSIS Installer) — 2026-11-22 [CONCLUDED & FROZEN / 100.0% 4-PLATFORM FAT PASSED — 529/529 Applicable | `Changelogs/CHANGELOG_v0.7.3.md`]**:  
  **All 6 Windows Milestones (`W1` ➔ `W6`) + `v0.7.3.2` Public Beta 4 Hotfix live-certified across all 4 platforms (`529/529` = `100.0%`: Windows 11 `136/136`, GNOME `133/133`, KDE Plasma 6 `133/133`, Labwc `127/127`, `463 [ok]` + `66 [ko->ok]`, `8 [NA]`, `0 [ko]` • `build/wayplank.exe` `24 MB` at 25 stock Windows OS DLLs + `build/WayPlank-0.7.3.2-Setup.exe` `8.9 MB`):** `< 0.5 s` Windows startup via persistent `.lnk` index cache (`lnk-index-cache.ini`), Windows Taskbar suppression (`ITaskbarList::DeleteTab` + `taskbar_hidden` guard), 1st-click minimize, WinRT `GSMTC` Media Player, WMI+`DXVA2` brightness, Explorer icon stores, Windows COM `IApplicationDocumentLists` per-app Recent Files (with strict default-handler fallback), instant Linux folder `Change Icon...` (`Hal.Apps.is_folder_metadata_file()` + debounced `FileDockItem`/`ApplicationDiscovery` refresh + non-destructive `XdgAppSystem` cache pruning), live Light/Dark popups (`HoverWindow`/`FolderMenuWindow`/`WindowCardsWindow`), cross-dock folder-pinned app suppression, per-family Chromium `Local State` profiles (`Edge:`, `Brave:`, `Vivaldi:`, `Chromium:`, `Opera:`, `Chrome:`), universal non-destructive **`Rename Shortcut...`** (`launcher-names.ini`), unified `VERSION` GResource metadata (`ReleaseMetadata.vala`), `572/572` 8-language localization, `0` non-`_full` `Gdk.threads_add_*` calls, `0` Pitfall #14 UAFs, and `8/8` HAL Purity Firewall `GREEN`.
* 🚀 **v0.7.2 (Public Beta 3: 3-Zone Linux HAL & Bus Structural Freeze + Multi-Dock Engine) — 2026-11-18 [`Changelogs/CHANGELOG_v0.7.2.md`]**:  
  Complete 3-Zone Dichotomic HAL extraction (`hal/{Interfaces,Freedesktop,Linux}/`) across 7 pure Vala boundary contracts (`IDockShell`, `IWindowBackend`, `IThumbnailProvider`, `IBusBackend`, `ISystemTelemetry`, `IPlatformRuntime`, `IAppSystem`) with pre-compile 8-Gate HAL Purity & Isolation Firewall (`0` leaks) and `65,025/65,025` (`100.0%`) Identity Engine SHA-256 parity; single-process **Multi-Dock Engine (`dock1`–`dock4`)** in unified `~/.config/wayplank/latch-state.ini` (`[MultiDock]`) with Multi-Seat logical `Screen 1..4` lowest-index hotplug arbitration, **2D `(Screen, Edge)` collision gray-out** across `Position`, `Screen`, `On Primary Display`, and `Open Dock...`, full-width **Preferences `<Dock> - [Screen X - ]<Position>` dock selector dropdown**, `Open Dock...` ↔ `Close This Dock` (preserve config) / `Delete This Dock...` (wipe config), **`dock1`-exclusive WayPlank icon & `dock1`-exclusive unpinned running apps (`TransientDockItem`)**, automatic secondary-dock self-deletion when emptied (`0` items = `Delete This Dock`), deterministic Mutter `1..4` dock slot reuse (`v072_bridge_5`), cross-dock Folder/App/Docklet drag & pinning, cross-dock pinned-suppresses-unpinned, strict `(Same Type) ∧ (Target Zone)` accordion unfold, `Add Folder...` dialog, bidirectional `Pinned <-> Folder` moves, global `O(log N)` dichotomic `AppUsageService` ranking vector, and non-destructive RAM-only fault recovery across 9 `Test environments.sh` profiles; zero-timer `inotify` Chrome session watcher, bidirectional `--app=URL` ↔ `--app-id=` web-app symmetry, Deduplicate-to-Last-Pinned, `.sh` wrapper / `Type=Link` URL-drop forwarding (`MOC Rev 2.1`), and `.DirIcon` bundle icon persistence (`MOC Rev 2.2`); Mutter 51 `BEFORE_REDRAW` cable hot-unplug `SIGABRT` fix (`v072_bridge_2`), focus-retaining `PreferencesWindow`, `_Docklets` submenu `Apply` button, per-PID `ProcessSnapshot` cache, per-output Labwc Dodge Maximized/Fullscreen, and **Labwc zero-stall / low-CPU hardening** (`AppMenuDbusService` registrar guard, reverse-DNS PID matching in `LinuxProcessInspector`, persistent `GTK_USE_PORTAL=0` with clean child `AppLaunchContext`, and safe `PositionManager` transient fallback).
* 🚀 **v0.7.1.2 (Public Beta 2 + Burn-In Hotfix) — 2026-11-14 [CONCLUDED & FROZEN / 100.0% FAT PASSED — 375/375 Applicable | `Changelogs/CHANGELOG_v0.7.1.md`]**:  
  First-Run Onboarding (`Classic` vs `Explorer`) with read-only `~/.config/plank` migration, frecency Pinned Apps Accordion (`›|`/`«|`), Chrome multi-profile D-Bus & browser-family isolation (`#30`), fault-tolerant 43-key `latch-state.ini` persistence & `/usr/local` schema priority (`#33`), GNOME Mutter single-monitor hotplug strut synchronization (`#32`, bridge `v5`), `AnticipateZoom` input-mask clamping (`#34`), universal `_Docklets` chooser submenu (`#35`), auto-translated HTML User Guide, `522/522` in-RAM localization, and 2-Tab Credits / Pango CJK Easter Egg.
* 🚀 **v0.7.0 (Public Beta 1) — 2026-11-06 [CONCLUDED & FROZEN / 95.2% FAT PASSED | `Changelogs/CHANGELOG_v0.7.0.md`]**:  
  Monolithic in-RAM `GResource` localization & stock themes, Category & Docklet Layout Engine (`Docklets on Right`, `WayPlank Always Left`, `Align by Type`), 26-style Icons Visual Effects suite (`300–1500 ms`), 3×3 `Session & Power` control center, GNOME live Primary Display, 60 FPS hover popup filtering (`0.1%` idle CPU), and `SIGWINCH` live package reload.
* 🌟 **v0.6.2.3 (Final Pre-Beta: Community & Visual Enhancements) — 2026-11-01 [COMPLETED / 100% FAT PASSED]**:  
  Universal Cairo multi-window preview cards with live thumbnails on KWin and GNOME Mutter, real-time light/dark theme switching, built-in Do Not Disturb docklet, configurable System Menu Access, Panel Mode (`ReserveSpace`), Fullscreen Inhibit with 0px edge click passthrough (Issue #10), two-stage hysteresis input mask (`AnticipateZoom`, Issue #12), QEMU multi-VM isolation with Labwc `/proc` cold-relaunch synthesis (Issue #14), dynamic top panel avoidance, folder launcher indicators, and recent files jump lists. Permanently closed the Alpha & Pre-Beta cycle!
* 🌟 **v0.6.2.2 (Round 2, Pre-Beta) — 2026-10-21 [COMPLETED / 100% FAT PASSED]**:  
  Remote web URL & browser shortcut DND delivery (`DesktopAppInfo.launch_uris`), hover-to-raise target window activation,  
  real-time dark/light portal color-scheme synchronization (`org.freedesktop.portal.Settings`), interactive Theme Manager  
  with native portal file chooser and archive installer (.zip/.tar.gz), strict FreeDesktop MIME type drop validation,  
  canonical launcher deduplication (`Posix.realpath` & `File.equal`), and clean KISS drag-off removal with instant poof animation.
* 🌟 **v0.6.2.1 (Round 1, Pre-Beta) — 2026-10-19 [COMPLETED / 100% FAT PASSED]**:  
  Native openSUSE/Fedora/RHEL RPM packaging (`BuildRpm.sh`), launcher deduplication & item reuse, ghost bridge window shield,  
  dock overflow smooth scrolling with tachometer redline capacity indicator, and multi-monitor DDC/CI sync with SP/PV decoupling.
* 💡 **v0.6.1 (Alpha) — 2026-10-15:** The Bug Hunting Release — Multi-monitor KWin brightness sync, unified Global System Pressure engine, drag-and-drop payload delivery & 0-byte MIME fix, docklet icon standardization & adaptive dynamic Gtk+ theme engine.
* ✨ **v0.6.0 (Alpha) — 2026-10-11:** Smart first-run auto-configuration (categorized English app drawers, auto-detected pinned apps, docklets & trash), universal "Change Icon..." dialog with FreeDesktop & GIO metadata, integrated User Guide, and clean release polish.
* 🚀 **v0.5.2 (Alpha) — 2026-10-09:** Cairo folder launcher menu, 14 built-in docklets, category layout grouping and deep audit fixing stack overflows & GObject assertions.
* 🛠️ **v0.5.1 (Alpha) — 2026-10-08:** Fixed KWin resume freeze on Plasma 6 with 50ms debouncer, native screenshot docklet and 100% FAT pass rate.
* 🖥️ **v0.5.0 (Alpha) — 2026-10-07:** Solved multi-monitor duplicate ID collisions, live monitor hotplugging and Mutter drag race fixes.
* 🧩 **v0.4.3 (Pre-Alpha) — 2026-10-05:** Modular Multi-Compositor HAL: dynamic auto-probing for KWin, Labwc (via `zwlr_foreign_toplevel`) and GNOME Shell bridge.
* 📦 **v0.4.2 (Pre-Alpha) — 2026-10-02:** First 8 monolithic docklets (Trash, Clock, Battery, etc.), total purge of X11 libs and `--replace` flag.
* ⚙️ **v0.4.1 (Pre-Alpha) — 2026-09-25:** Multi-monitor config persistence, secondary display tooltip fix and smooth zoom without micro-stutters.
* 🪟 **v0.4.0 (Pre-Alpha) — 2026-09-24:** KWin D-Bus scripting bridge, real-time window Dodge/Intellihide and layer-shell input region negotiation.
* 📌 **v0.3.0 (Pre-Alpha) — 2026-09-23:** Drag-and-drop icon pinning, running app dots and native compositor-safe window tracking.
* 🏗️ **v0.2.0 (Pre-Alpha) — 2026-09-22:** Native `gtk-layer-shell` integration, `/proc` process scanner and standalone packaging scripts.
* 🌱 **v0.1.0 (Pre-Alpha) — 2026-09-19:** Initial standalone fork from Plank, clean namespace migration to `wayplank` and XDG isolated paths.

👉 *Read the full detailed commits and milestone notes in [`Changelogs/`](Changelogs/).*
 

---

## ⚖️ License & Integrated Assets Attribution

Wayplank is free software licensed under the **GNU General Public License v3.0 or later** ([GPL-3.0-or-later](LICENSE)).

### 1. Core Project & Codebase
* **License**: GNU General Public License v3.0 or later ([GPL-3.0-or-later](LICENSE)).
* **Original Plank Codebase**: © 2011–2015 Robert Dyer, Michal Hruby, Rico Tzschichholz, and Plank contributors.
* **Wayplank Fork & Architecture**: © 2026-2027 Sergio Melas (<sergiomelas@gmail.com>).

### 2. Integrated Fallback Assets & Vector Artwork
Wayplank incorporates high-definition vector assets compiled directly into the binary executable via GLib GResources (`/net/launchpad/plank/docklets/`) to provide self-contained, standalone operation on any desktop or minimal distribution:
* **Docklet Fallback Icons** (`data/docklets/`):
  * **Volume Scale**: Overamplified (>100%), High, Medium, Low, Muted (`volume-*.svg`).
  * **Battery Scale**: Full, Good, Low, Caution, Empty, Full-Charging, Good-Charging, Low-Charging, Caution-Charging, Empty-Charging, AC-Adapter, Missing (`battery-*.svg`).
  * **Brightness Scale**: High, Medium, Low, Base (`brightness-*.svg`).
  * **Weather Forecast Scale**: Clear, Few Clouds, Overcast, Showers, Snow, Storm, Fog (`weather-*.svg`).
  * **Clock & Time**: Analog Clock (`clock.svg`), Digital LED Clock (`digital-clock.svg`).
  * **System & Hardware**: Trash empty/full (`trash.svg`, `trash-full.svg`), Global System Pressure Monitor (`cpu.svg`), Network Monitor (`network.svg`), Do Not Disturb (`dnd.svg`), Show Desktop (`desktop.svg`), MPRIS Media Player (`mpris.svg`, `mpris-play.svg`, `mpris-pause.svg`), Screenshot (`screenshot.svg`), Session/Power (`session.svg`), Wayplank Preferences (`preferences.svg`), Removable Drive Ejector (`ejector.svg`).
* **Attribution & Upstream**: Derived from FreeDesktop & KDE Breeze icon specifications © KDE Community / Breeze Icon Artists, licensed under **LGPL-3.0-or-later** / **GPL-3.0-or-later**.
* **Zero Host Pollution**: All fallback icons are strictly compiled into the internal executable binary; no extra icon files are installed into `/usr/share/icons/hicolor/`, ensuring pure standalone behavior and complete distribution independence.


