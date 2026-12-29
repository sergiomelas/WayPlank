# 🤝 Contributing to WayPlank

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027

First off, thank you for considering contributing to WayPlank! 🎉 

WayPlank is a high-performance, standalone, monolithic dock designed natively for the Wayland desktop ecosystem. With hundreds of community users, thousands of lifetime downloads, and active contributors across the world, community feedback and contributions are what make WayPlank thrive.

Whether you are reporting a bug, contributing translations, improving themes, testing on a new compositor, or submitting code, this guide will help you get started quickly.

---

## 📌 Table of Contents

1. [Current Project Status & Roadmap](#-current-project-status--roadmap)
2. [Active Community Tracks, Issues & Discussions Status](#-active-community-tracks-issues--discussions-status)
3. [How to Contribute](#-how-to-contribute)
   - [Track 1: Localization & Translations (i18n)](#track-1-localization--translations-i18n)
   - [Track 2: Reporting Bugs & Feature Requests](#track-2-reporting-bugs--feature-requests)
   - [Track 3: Testing on Other Compositors](#track-3-testing-on-other-compositors)
   - [Track 4: Themes & Visual Customization](#track-4-themes--visual-customization)
   - [Track 5: Distribution Packaging](#track-5-distribution-packaging)
4. [Development & Coding Standards](#-development--coding-standards)
   - [The HAL Rule (Compositor Independence)](#the-hal-rule-compositor-independence)
   - [Building Locally](#building-locally)
   - [Testing & Quality Assurance (FAT)](#testing--quality-assurance-fat)
5. [Submitting Pull Requests (PRs)](#-submitting-pull-requests-prs)

---

## 🗺️ Current Project Status & Roadmap

* **Active Release Candidate (`V0.8.0` RC1 — `CONCLUDED & FROZEN` `100.0%` 7-Platform Qualified `984/984` — Feature Freeze):** Includes all accepted community feature requests received through **December 31, 2026** (`15` per-dock `[Dock2]`–`[Dock4]` settings including System Tray `Off` / `Inline` / `Popup 2×2`, 100% Global Behaviour with auto-hidden selector, Multi-Dock blue-dot `●` UX & `Close/Delete This Dock` strong-ref UAF fix, Arabic `ar` `684/684` 10-language localization via `PR #52`, Issue `#48` startup deadzone + Layer-Shell popup offset + Windows deferred AppBar fixes, Drive Ejector busy error toast `FAT 6.9`, `FAT 1.3`/`1.8` folder contrast, `Type=Link` web shortcuts & unpinned→folder DnD guard, World Clock `📍 Pin on Map`/`1-per-IANA`/`(DST)` & zoom-preserving `⌂` Home, one-shot `🌙`/`☀️` switch, and Windows UWP/Squirrel focus, tiny-icon trim, `HKCU`/`HKLM` Autostart GC/deduplication & NSIS `PATH` polish — see [`Changelogs/CHANGELOG_v0.8.0.md`](Changelogs/CHANGELOG_v0.8.0.md) & [`FAT/2026-12-31 FAT 0.8.0.txt`](FAT/2026-12-31%20FAT%200.8.0.txt)). **All new feature requests are now CLOSED** except **blocking issues** (such as blockers on slower PCs) and real bugs.
* **Prior Qualified Public Beta Baseline**: `V0.7.5` (**Public Beta 6 — Mirrored `Add Effect` Arrival, Unified Physical/Synoptic Weather Map, Interactive Solar World Clock & `MOC-0.7.5-HAL-PARITY-001` `36/36` Zero-Stub**: **CONCLUDED & FROZEN at `100.0%` (`984/984`, `1,000` defined, `0 [ko]`, `0 [  ]`)** across all 7 platforms in [`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt), building on **`V0.7.4.2+` Public Beta 5 CONCLUDED & FROZEN at `100.0%` (`970/970`)** in [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt); `v0.7.3.2` concluded at `100.0%` (`529/529`), `v0.7.2` at `100.0%` (`397/397`), `v0.7.1.2` at `100.0%` (`375/375`), and `v0.7.0` at `95.2% PASS`).
* **Release Roadmap (`v0.7.x` ➔ `V0.8.x` RC ➔ `V1.0.0`)**: **`v0.7.1.2`** (*Concluded*), **`v0.7.2`** (*Concluded 2026-11-18*: **3-Zone HAL & Bus Freeze + Multi-Dock Engine** in `hal/{Interfaces,Freedesktop,Linux}/`), **`v0.7.3` / `v0.7.3.2`** (*Concluded 2026-11-22*: **Native Windows Zero-DLL Monolith** `hal/Windows/`), **`v0.7.4` / `V0.7.4.2+`** (*Concluded & Frozen 2026-12-03*: **Native FreeBSD Kernel Backend** `hal/BSD/`, System Tray `PR #47`, Applications Menu `PR #46`, Labwc live thumbnails `#43`, Russian `ru` `#40` — see [CHANGELOG_v0.7.4.md](Changelogs/CHANGELOG_v0.7.4.md)), **`V0.7.5`** (*Concluded & Frozen 2026-12-06*: **Mirrored `Add Effect`**, **Weather Atlas**, **Solar World Clock**, `8×2` Docklets & `36/36` HAL Parity — see [CHANGELOG_v0.7.5.md](Changelogs/CHANGELOG_v0.7.5.md)), and **`V0.8.0` Release Candidate 1** (*Active Feature Freeze — Target `2027-01-01`*, see [CHANGELOG_v0.8.0.md](Changelogs/CHANGELOG_v0.8.0.md)), entering multi-OS stabilization toward **`V1.0.0`**.
* **Completed Foundation Release**: `v0.6.2.3` (Official Closure of the Alpha & Pre-Beta Era).
* **7 Qualified Tier 1 Desktop Platforms**:
  - **Linux Wayland (`hal/Linux/` + `hal/Freedesktop/`):** **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **`Labwc` (`wlroots`)**.
  - **FreeBSD 14.x / 15.x & GhostBSD Wayland (`hal/BSD/` + `hal/Freedesktop/`):** **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **`Labwc` (`wlroots`)** — native `libprocstat`/`sysctl`/OpenZFS ARC/OSS/ACPI/ConsoleKit2 kernel backend with zero `/proc` and zero `/sys`.
  - **Windows (`Win32 / DWM`, `Windows 7 ⟷ 11+`, `hal/Windows/`):** Zero-DLL PE32+ monolith (`build/windows/wayplank.exe`), `SetWinEventHook` + `EnumWindows`, off-thread 60 FPS `PrintWindow` preview cards, `SHAppBarMessage` Panel Mode struts, `IVirtualDesktopManager` Workspace Only, COM `IShellLinkW` / UWP `AUMID`, WinRT GSMTC, CoreAudio / WMI+`DXVA2` / `WinHTTP` / Recycle Bin / Ejector.

---

## 🚀 Active Community Tracks, Issues & Discussions Status

### 🌟 Community Roll of Honor & Heartfelt Thanks

A warm, heartfelt thank you to every contributor, translator, tester, and bug reporter who has helped shape WayPlank across KDE Plasma, GNOME Shell, and Labwc:

* **[@IFtiger-hu-hub](https://github.com/IFtiger-hu-hub) — 史有虎 (IFtiger-hu)**: Author of the WayPlank community fork, contributor of native RPM packaging (`builders/linux/BuildRpm.sh`), overflow smooth scrolling, launcher deduplication, Flatpak & matcher hardening ([PR #15](https://github.com/sergiomelas/WayPlank/pull/15)), Simplified Chinese (`zh_CN`) localization, and Windows brightness widget feedback ([#38](https://github.com/sergiomelas/WayPlank/issues/38)).
* **[@reni001](https://github.com/reni001) — Renate Schwiedernoch**: Author and maintainer of the German (`de`) localization catalog ([#7](https://github.com/sergiomelas/WayPlank/issues/7)), Arch / Garuda Linux manual binary installation documentation improvements ([#28](https://github.com/sergiomelas/WayPlank/issues/28)), and `v0.7.1`/`v0.7.3` Garuda Linux startup & terminal diagnostic reporting ([#29](https://github.com/sergiomelas/WayPlank/issues/29), [#37](https://github.com/sergiomelas/WayPlank/issues/37)).
* **[@Gabenoh](https://github.com/Gabenoh) — Michailo Buchko**: Author of the Ukrainian (`uk`) localization catalog ([#8](https://github.com/sergiomelas/WayPlank/issues/8)), minimalist docklets / `SystemMenuAccess` ergonomics proposal ([Discussion #3](https://github.com/sergiomelas/WayPlank/discussions/3)), and layer-shell click passthrough & above-dock input-mask deadzone testing ([#12](https://github.com/sergiomelas/WayPlank/issues/12), [#34](https://github.com/sergiomelas/WayPlank/issues/34)).
* **[@sfs-pra](https://github.com/sfs-pra) — sfs**: Contributor of Labwc/wlroots live window preview thumbnails via `ext-image-copy-capture-v1` ([#43](https://github.com/sergiomelas/WayPlank/issues/43)), Plank-style Applications Menu docklet ([PR #46](https://github.com/sergiomelas/WayPlank/pull/46) / [#45](https://github.com/sergiomelas/WayPlank/issues/45)), System Tray `StatusNotifierItem` (`SNI`) + `DBusMenu` integration ([PR #47](https://github.com/sergiomelas/WayPlank/pull/47) / [#44](https://github.com/sergiomelas/WayPlank/issues/44)), non-square themed icon centering ([PR #41](https://github.com/sergiomelas/WayPlank/pull/41)), Russian (`ru`) localization (`604/604` strings, [PR #40](https://github.com/sergiomelas/WayPlank/pull/40)), and build-time guide banner compression ([#42](https://github.com/sergiomelas/WayPlank/issues/42)).
* **[@ds1s1s1](https://github.com/ds1s1s1) — ds1s1s1**: Author of the Arabic (`ar`) localization catalog (`684/684` strings, [PR #52](https://github.com/sergiomelas/WayPlank/pull/52)).
* **[@tcliuqiang](https://github.com/tcliuqiang)**: Extensive multi-compositor bug hunting and feature proposals — Cold-start HiDPI 4K@1.5x fractional scaling ([#5](https://github.com/sergiomelas/WayPlank/issues/5)), Reserve Screen Space / Panel Mode & SR Flip-Flop ([#9](https://github.com/sergiomelas/WayPlank/issues/9), [#17](https://github.com/sergiomelas/WayPlank/issues/17), [#36](https://github.com/sergiomelas/WayPlank/issues/36)), Fullscreen Auto-Hide ([#10](https://github.com/sergiomelas/WayPlank/issues/10)), Show Desktop persistence ([#13](https://github.com/sergiomelas/WayPlank/issues/13)), CLI/QEMU/AppImage discovery ([#14](https://github.com/sergiomelas/WayPlank/issues/14), [#16](https://github.com/sergiomelas/WayPlank/issues/16)), screen lock / DPMS self-healing ([#18](https://github.com/sergiomelas/WayPlank/issues/18)), and `v0.7.1` GNOME re-layout upward dock drift reporting ([#32](https://github.com/sergiomelas/WayPlank/issues/32)).
* **[@winteriscariot](https://github.com/winteriscariot)**: Multi-monitor primary display resolution ([#1](https://github.com/sergiomelas/WayPlank/issues/1)) and Application Identity / Chromium PWA isolation testing ([#6](https://github.com/sergiomelas/WayPlank/issues/6)), and `v0.7.x` browser-tab / terminal app-matching regression reporting ([#30](https://github.com/sergiomelas/WayPlank/issues/30)).
* **[@Jolmas](https://github.com/Jolmas)**: Labwc / wlroots multi-workspace dock visibility reporting and verification ([#11](https://github.com/sergiomelas/WayPlank/issues/11)).
* **[@polpodan](https://github.com/polpodan)**: KDE Plasma 6 Desktop & Panel Edit Mode interaction reporting ([#27](https://github.com/sergiomelas/WayPlank/issues/27)).
* **[@Play-Forward](https://github.com/Play-Forward)**: Garuda Linux (Arch) / KDE Plasma 6 settings persistence reporting ([#33](https://github.com/sergiomelas/WayPlank/issues/33)).

---

### 📋 Live Issue & Regression Tracker Summary

We actively track all community suggestions, bug reports, post-release audits, and translations on [GitHub Issues](https://github.com/sergiomelas/WayPlank/issues) and [GitHub Discussions](https://github.com/sergiomelas/WayPlank/discussions):

> **Current Status (`2026-12-31` — `V0.8.0` RC1 `CONCLUDED & FROZEN` `984/984` `100.0%` across 7 Platforms; Feature Freeze Active):** **`4` Tracked Open Issues (`#36` Parked, `#48` Fixed & Verified in `V0.8.0` RC1, `#50` Cinnamon/Muffin Planned RC2, `#51` Awaiting Plasma `6.8.4` Logs) • `0` Open PRs** • **`45` Closed/Merged Community Issues, PRs & Discussions Preserved in FINO ("First In, Never Out") Pile (`1` in `V0.8.0` RC1: `PR #52` • `9` in `V0.7.4.2+`: `#39`, `PR #40`, `PR #41`, `#42`, `#43`, `#44`, `#45`, `PR #46`, `PR #47` • `3` in `v0.7.4`: `#31`, `#37`, `#38` • `5` in `v0.7.1.2`: `#30`, `#32` – `#35` • `10` in `#20` – `#29` • `9` in `#11` – `#19` • `8` in `#1` – `#10` & `Discussion #3`)**

<details>

<summary><b>🔴 Open GitHub Issues & Proposals (4 Tracked: #36, #48, #50, #51) — Click to expand</b></summary>

| Issue | Author | Title | Area | Status | Technical Summary & Target Milestone |
|:---:|:---:|---|---|:---:|---|
| **[#51](https://github.com/sergiomelas/WayPlank/issues/51)** | [@reni001](https://github.com/reni001) | **KDE Plasma `6.8.4` "Show Panel Configuration" closes immediately** | KDE Plasma / KWin | `[Open]` (Awaiting Logs) | Works cleanly on Plasma `6.7.4`; awaiting reporter's `wayplank -d` and `busctl` `editMode` output on Garuda/Arch Plasma `6.8.4`. |
| **[#50](https://github.com/sergiomelas/WayPlank/issues/50)** | [@Phigen](https://github.com/Phigen) | **Focus on window app (Linux Mint 27 Cinnamon Wayland / Muffin)** | Zone 3A Compositor HAL | `[Open]` (Planned RC1/RC2) | Cinnamon Wayland (`Muffin`) lacks a native window-tracking bridge in `V0.7.5`; dedicated Zone 3A Cinnamon JS bridge planned for `V0.8.0` RC1 or RC2. *(Parallel Windows audit also resolved UWP `get_process_aumid` and Squirrel `Update.exe --processStart` matching in `V0.8.0` RC1.)* |
| **[#48](https://github.com/sergiomelas/WayPlank/issues/48)** | [@tcliuqiang](https://github.com/tcliuqiang) | **GNOME/Mutter post-login deadzone above dock under `Reserve Screen Space`** | Zone 1 `DockWindow` | `[Verified in RC1]` (`FAT 3.10`/`14.2` `[ko->ok]` ×7) | Remediated in `lib/Widgets/DockWindow.vala` (`!get_mapped()` guard, `unmap`/`map_event` cache reset, post-map idle, `configure_event` & `scale-factor` input-mask re-apply); verified live `100.0%` across Linux & FreeBSD GNOME/Mutter (`V0.8.0` RC1). |
| **[#36](https://github.com/sergiomelas/WayPlank/issues/36)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Feature Request] Allow "Reserve Screen Space" and "Icon Zoom" to coexist like traditional Plank** | Core UX / Geometry & Layer-Shell | `[Open]` (Parked / Waiting for PR) | Requests allowing `Reserve Screen Space` (Panel Mode) and `Icon Zoom` simultaneously rather than mutually excluded by the SR Flip-Flop (`#17`); parked due to Wayland layer-shell geometry/input-mask regression risk unless a non-regressing community PR is proposed. |

</details>

<details>

<summary><b>🟢 Merged PRs in V0.8.0 RC1 (1 Item — FINO Pile Layer 6) — Click to expand</b></summary>

| PR | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[PR #52](https://github.com/sergiomelas/WayPlank/pull/52)** | [@ds1s1s1](https://github.com/ds1s1s1) | **Add Arabic (`ar`) translation** | i18n / Localization | `[Merged]` (`V0.8.0` RC1, `684/684`) | Merged via `git merge --no-ff` preserving author SHAs (`dad5601`, `e93443d`), aligned to `684/684` strings across all 9 `.po` catalogs + English (**10 languages total**), wired User Guide selector + `zvoMap['ar'] = 'arabic'`, and updated `switch_lang.{sh,ps1}`. |

</details>

<details>

<summary><b>🟢 Closed & Merged Issues/PRs #31, #37 – #47 (12 Items — FINO Pile Layer 5, Qualified / Gate 2 in v0.7.4 / V0.7.4.2+) — Click to expand</b></summary>

| Issue | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[PR #47](https://github.com/sergiomelas/WayPlank/pull/47)** / **[#44](https://github.com/sergiomelas/WayPlank/issues/44)** | [@sfs-pra](https://github.com/sfs-pra) | **System tray (StatusNotifierItem) icons as docklets** | Zone 1 + Zone 2 MOC (`ITrayBus`) + Zone 3A/3D | `[Merged]` (`V0.7.4.2+`, `FAT 6.21 [ko->ok]`) | Integrated `ITrayBus` (8th Zone 2 contract, `MOC-0.7.4-TRAY-002`) + Freedesktop `StatusNotifierHost` (`SNI` + `DBusMenu`) + Option A UX (per-dock `Dock1..4ShowTray`, compact scaled slots `50–100%`, dedicated rightmost `[Tray]` zone before Trash with grab-to-reorder & independent `›\|`/`«\|` expander, Tray-only dock persistence, `0 [CRITICAL]` lifecycle, `-symbolic` fallback & `tray_manual_expanded`) + lightweight Windows background-app tray mockup **`Win32TrayBus`** (`hal/Windows/Bus/Win32TrayBus.vala`, `0` extra DLLs), verified `[ko->ok]` across all 7 platforms. |
| **[PR #46](https://github.com/sergiomelas/WayPlank/pull/46)** / **[#45](https://github.com/sergiomelas/WayPlank/issues/45)** | [@sfs-pra](https://github.com/sfs-pra) | **Plank-style Applications docklet with category submenus** | Zone 1 Core / Docklets & Windows Parity | `[Merged]` (`V0.7.4.2+`, `FAT 6.20 [ko->ok]`) | Integrated classic `docklet://applications` menu launcher (11 translated categories, lazy submenu population, Windows category parity in `Win32AppSystem`, embedded vector icon fallbacks, and Wayland `GDK_BUTTON_PRESS` `xdg_popup.grab` hardening), qualified `7/7` platforms. |
| **[#43](https://github.com/sergiomelas/WayPlank/issues/43)** | [@sfs-pra](https://github.com/sfs-pra) | **[Feature Proposal] Live window previews on labwc / wlroots via ext-image-copy-capture-v1** | wlroots HAL / Live Previews | `[Closed]` (`V0.7.4.2`, Zone 3A) | Integrated `WlrootsThumbnailService` (`IThumbnailProvider`) and on-demand `wl_shm` `ext-capture-bridge.c` (`ext-foreign-toplevel-list-v1` + `ext-image-capture-source-v1` + `ext-image-copy-capture-v1`) in `hal/Freedesktop/Wlroots/` for live window preview thumbnails on Labwc `0.20+` / wlroots `0.20+` (verified live on FreeBSD Labwc `0.20.2` & Linux; zero edits to Zone 1/2, zero impact on KWin/Mutter/Windows). |
| **[#42](https://github.com/sergiomelas/WayPlank/issues/42)** | [@sfs-pra](https://github.com/sfs-pra) | **[Suggestion] Embedded release banner adds ~1.9 MB to the binary** | Packaging / Binary Size | `[Closed]` (`V0.7.4.2`) | Preserved single-source `Beta Release Pic - github.png` (`1.8 MB`) for GitHub and added build-time JPEG compression via `builders/prepare_guide_banner.sh` (`magick`/`convert`, `~67 KB` at quality 20) across `BuildBin.sh`, `BuildBsd.sh`, and `BuildWin.sh` with `doc/banner.jpg` (`image/jpeg`) + `doc/banner.png` fallback in `AbstractMain.vala`, saving `~1.75 MB` in all 3 OS monoliths. |
| **[PR #41](https://github.com/sergiomelas/WayPlank/pull/41)** | [@sfs-pra](https://github.com/sfs-pra) | **Center themed icons that are not square** | Zone 1 Core / Cairo Rendering | `[Merged]` (`V0.7.4.2`) | Centered non-square themed `Cairo.ImageSurface` icons (e.g. 4:3 keyboard layout flags) in `DockItem.draw_icon()` matching HiDPI pixbuf centering with `0` offset change on square icons. |
| **[PR #40](https://github.com/sergiomelas/WayPlank/pull/40)** | [@sfs-pra](https://github.com/sfs-pra) | **Russian (ru) translation** | i18n / Localization | `[Merged]` (`V0.7.4.2`, `588/588`) | Added complete Russian (`ru`) catalog (`po/generate_translations.py`, `po/ru.po`, `po/README.md`, `AbstractMain.vala` selector + `zvoMap`, `VERSION` credits, `switch_lang.{sh,ps1}`), expanding WayPlank to **9 languages (`588/588`)** with `0` edits to existing catalogs. |
| **[#39](https://github.com/sergiomelas/WayPlank/issues/39)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Bug] WayPlank dock fails to appear on GNOME login, and "WayPlank Bridge" extension is stuck in a greyed-out enabled state (v0.7.4)** | GNOME Mutter / Bridge Reload | `[Closed]` (`V0.7.4.2`) | Fixed `BRIDGE_GEN` vs `this._bridgeGen` mismatch (`v074_bridge_8`) in `MutterBackend.vala` (which triggered a spurious `DisableExtension`/`EnableExtension` cycle on every GNOME login in `v0.7.4`) and guarded disk writes in `ensure_extension_installed()` with `if (code_changed)` to eliminate startup file-write races. |
| **[#38](https://github.com/sergiomelas/WayPlank/issues/38)** | [@IFtiger-hu-hub](https://github.com/IFtiger-hu-hub) | **Windows feedback: works very well overall, but the brightness widget cannot adjust brightness** | Windows HAL / Brightness | `[Closed]` (`FAT 6.10a/b [ok]`) | Implemented 4-tier thread-safe (`G_LOCK`) Windows brightness cascade in `hal/Windows/Telemetry/{win32-sys-bridge.c,Win32Telemetry.vala}`: WMI `ROOT\WMI` (`Active == TRUE` preference + first-instance fallback, `CoSetProxyBlanket`), kernel `\\.\LCD` IOCTL with `IOCTL_VIDEO_QUERY_SUPPORTED_BRIGHTNESS` snapping, dynamic `dxva2.dll` High-Level `Get/SetMonitorBrightness`, and Low-Level `VCP 0x10` Luminance fallback, plus `ProbeVersion=2` cache invalidation and single-worker coalesced async scroll writing. |
| **[#37](https://github.com/sergiomelas/WayPlank/issues/37)** | [@reni001](https://github.com/reni001) | **wayplank 0.7.3 on Arch - most errors fixed** | Arch / Garuda Linux Diagnostics | `[Closed]` (`v0.7.4`) | Confirmed previous Garuda Linux errors resolved and system icon theme integration working cleanly; remaining logs audited and confirmed already fixed in `v0.7.3.2`/`v0.7.4` (reporter had an older `v0.7.0` binary earlier in `$PATH`). |
| **[#31](https://github.com/sergiomelas/WayPlank/issues/31)** | [@sergiomelas](https://github.com/sergiomelas) | **[Feature Proposal] Smart Accordion in Free Mode (Categorize Items OFF) — Community Feedback Welcome!** | Core UX / Smart Accordion | `[Closed]` (`FAT 6.19, 7.9, 7.17, 14.6 [ok]`) | Implemented pure Zone 1 / Tier 1 Smart Accordion in Free Mode (`Auto-Fit` & `Top Most Used` `1..20`) ranking apps, folders (damped L² norm over contained apps + click fallback for pure-file folders), and docklets in one unified global pool behind a single `›\|` / `«\|` expander, with universal `Keep Always Visible`, folder-with-running-app protection, Free Mode drag-expand, clean 5-row *Categories & Layout* UI, and independent per-dock `Dock1..4PinnedAccordionMode/Count` with silent legacy migration. |

</details>

<details>

<summary><b>🟢 Closed Issues #30 – #35 (5 Issues: #30, #32 – #35 — FINO Pile Layer 4, Qualified in v0.7.1.2) — Click to expand</b></summary>

| Issue | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[#30](https://github.com/sergiomelas/WayPlank/issues/30)** | [@winteriscariot](https://github.com/winteriscariot) | **Bad application matching: make it match app_id *only*** | Core / Matching | `[Closed]` (`FAT 2.14 [ko->ok]`) | Remediated & qualified `[ko->ok]` across all 3 compositors in `v0.7.1.2` (`ApplicationIdentity.vala`, `ApplicationDiscovery.vala`): added Beta/Dev/Nightly & Flatpak browser IDs, browser-family isolation (`get_window_browser_family()` / `is_google_chrome_window()` / `shares_browser_family_with()` preventing Chrome `Local State` profiles from cross-matching Brave/Firefox/Chromium/Edge), `" - brave browser"` suffixes, Wayland base browser `app_id` caption guard, and `is_terminal_app` guard for terminal child processes (`kitty` → `kate`/`neovide`). |
| **[#32](https://github.com/sergiomelas/WayPlank/issues/32)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Regression] Dock drifts upwards from the bottom edge on desktop refresh/re-layout in v0.7.1** | GNOME Mutter / Geometry | `[Closed]` (`FAT 3.10 [ko->ok]`) | Remediated & qualified `[ko->ok]` on GNOME Mutter in `v0.7.1.2` (`MutterBackend.vala`, `BRIDGE_GEN = "v0712_bridge_2"`, extension `version: 5`): anchored `_baseWorkArea()` & `_syncReserveStrut()` strictly to physical `monGeo` + primary `Main.panel.height` (Rule §5.9), synchronized `_strutActor` to WayPlank's active monitor across `PositionDock` and cable hotplug/unplug (`_lastDockOnPrimary` + persistent `trackFullscreen: false` chrome actor), and added 1-shot `workareas-changed` self-healing + `_applyDockPosition` re-assertion. |
| **[#33](https://github.com/sergiomelas/WayPlank/issues/33)** | [@Play-Forward](https://github.com/Play-Forward) | **Most settings aren't saved** | Preferences / Persistence | `[Closed]` (`FAT 7.17 [ko->ok]`) | Remediated & qualified `[ko->ok]` across all 3 compositors in `v0.7.1.2` (`Utils.vala`, `README.md`): added `"/usr/local/share/glib-2.0/schemas"` ahead of `"/usr/share/glib-2.0/schemas"` and required `schema.has_key ("effect-duration")` in `Utils.get_schema_source()` so legacy `plank` schemas never shadow WayPlank's 43-key schema, and documented `dconf` + `sudo pacman -Rns plank` in Arch/Garuda prerequisites. |
| **[#34](https://github.com/sergiomelas/WayPlank/issues/34)** | [@Gabenoh](https://github.com/Gabenoh) | **Wayplank blocks mouse clicks on windows behind it when a non-fullscreen window is active V 2** | Layer Shell / Input Mask | `[Closed]` (`FAT 5.4 [ko->ok]`) | Remediated & qualified `[ko->ok]` across all 3 compositors (`KDE Plasma 6`, `GNOME Mutter`, `Labwc`) in `v0.7.1.2` (`PositionManager.vala`): clamped `allow_anticipate` perpendicular input-mask expansion from `static_dock_region` strictly to `zoom_headroom = ZoomIconSize - IconSize` across `BOTTOM`/`TOP`/`LEFT`/`RIGHT`, freeing the upper `UrgentBounceHeight` air-space for 100% click and cursor passthrough. |
| **[#35](https://github.com/sergiomelas/WayPlank/issues/35)** | [@sergiomelas](https://github.com/sergiomelas) | **Add the 'Docklets' selector submenu to all docklets' right-click context menus** | Core UI / Docklets | `[Closed]` (`FAT 6.12 [ko->ok]`) | Remediated & qualified `[ko->ok]` across all 3 compositors in `v0.7.1.2` (`PreferencesDockItem.vala`, `DockWindow.vala`): extracted `PreferencesDockItem.create_docklets_submenu_item()` and prepended `_Docklets` checkbox submenu on all docklets and `TrashDockItem` in `SystemMenuAccess == 4`. |

</details>

<details>

<summary><b>🟢 Closed Issues #20 – #29 (10 Issues — FINO Pile Layer 3, Qualified in v0.7.1) — Click to expand</b></summary>

| Issue | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[#20](https://github.com/sergiomelas/WayPlank/issues/20)** | [@sergiomelas](https://github.com/sergiomelas) | **[Bug] Normal Google Chrome Windows Misassigned to Specialized `.sh` Profile Wrapper (FAT 1.11)** | Core / Matching | `[Closed]` (`FAT 1.11 [ko->ok]`) | Remediated & qualified `[ko->ok]` in `v0.7.1`: full 6-Layer Application Identity Engine (`ApplicationIdentity.vala`, `ApplicationDiscovery.vala`) with strict `AND` conjunction across differentiating `.sh` wrapper flags (`--user-agent`, `--incognito`, `--user-data-dir`, `--profile-directory`), multi-profile PWA `119 -> 120/0` resolution, and `.dockitem` `BrowserProfile` metadata scoring. |
| **[#21](https://github.com/sergiomelas/WayPlank/issues/21)** | [@sergiomelas](https://github.com/sergiomelas) | **[Regression] Mouse, Scroll & Modifier Shortcut Regressions on Dock Icons & Preview Cards (FAT 5.6, 7.11, 10.4, 12.4)** | Core UI / Gestures | `[Closed]` (`FAT 7.11, 10.4, 12.4 [ko->ok]`) | Remediated & qualified `[ko->ok]` in `v0.7.1`: `FAT 5.6` graduated `[ok]`, plus `Shift+Left Click` reverse window cycling, 2-phase Accordion slot/vertical animation, `About WayPlank` 2-Tab Credits (`7.11`), `item_captures_scroll()` overflow scroll exemption (`10.4`), and `Middle-Click` close on `WindowCardsWindow` (`12.4`). |
| **[#22](https://github.com/sergiomelas/WayPlank/issues/22)** | [@sergiomelas](https://github.com/sergiomelas) | **[Regression] Multi-Compositor HAL Signal & Preview Thumbnail Cache Regressions (FAT 2.7, 2.9, 12.6)** | Compositor HAL / Previews | `[Closed]` (`FAT 2.7, 2.9, 12.6 [ko->ok]`) | Remediated & qualified `[ko->ok]` in `v0.7.1`: GNOME Mutter urgent/demands-attention `WindowsChanged` emission & `MinimizedSequence` ordering (`2.7`), KWin `window.captionChanged` dynamic title sync (`2.9`), and `KWinThumbnailService` refresh/eviction, debug cleanup, and Labwc D-Bus guard (`12.6`). |
| **[#23](https://github.com/sergiomelas/WayPlank/issues/23)** | [@sergiomelas](https://github.com/sergiomelas) | **[Bug] Labwc Do Not Disturb Toggle Failure & Cross-Desktop Docklet Settings Routing (FAT 6.12, 6.18)** | Docklets / Cross-DE | `[Closed]` (`FAT 6.12, 6.18 [ko->ok]`) | Remediated & qualified `[ko->ok]` in `v0.7.1`: guarded GNOME `gsettings` branch in `DoNotDisturbDockItem.inhibit()`/`uninhibit()` on Labwc (`6.18`) and centralized `XDG_CURRENT_DESKTOP`-aware priority in `System.launch_desktop_utility()` (`6.12`). |
| **[#24](https://github.com/sergiomelas/WayPlank/issues/24)** | [@sergiomelas](https://github.com/sergiomelas) | **[Bug] Preferences Runtime Polish & CLI Short Flag Collision (FAT 1.11, 10.8, 13.8)** | Preferences / CLI | `[Closed]` (`FAT 10.8, 13.8 [ok]`) | Resolved in `v0.7.1`: wired `ShowRunningIndicators` on Folder Drawers + live redraw notification, centralized `EffectDuration` / `VERSION` constants, added `ReverseRoundness` 40px skirt to redline capacity math, and routed CLI `-V` to `--verbose`. |
| **[#25](https://github.com/sergiomelas/WayPlank/issues/25)** | [@sergiomelas](https://github.com/sergiomelas) | **[Bug] Custom Image File Icons on Folders Fail to Apply Reliably or Persist (FAT 1.10)** | Core UI / Icons | `[Closed]` (`FAT 1.10 [ok]`) | Resolved in `v0.7.1`: preserved canonical `file://` URIs in `metadata::custom-icon`, handled absolute `/` paths in `DrawingService.get_icon_from_file()`, and added `CustomIcon` persistence in `DockItemPreferences` (`.dockitem`). |
| **[#26](https://github.com/sergiomelas/WayPlank/issues/26)** | [@sergiomelas](https://github.com/sergiomelas) | **[Feature Proposal] Smart Usage-Adaptive Accordion for Pinned Applications (Community Feedback Welcome!)** | Core UX / Feature | `[Closed]` (`FAT 6.14 [ko->ok]`) | Implemented & qualified `[ko->ok]` in `v0.7.1` (`AppUsageService.vala`, `PinnedExpanderDockItem.vala`): GNOME `shell-app-usage.c` frecency-based accordion for `[Pinned Apps]` (`Off` / `Auto-Fit Capacity` / `Top 1..20 Most Used`) keeping top-used, running, and urgent launchers visible in manual left-to-right order with `›|`/`«|` 2-phase animation, `'Click to Expand/Compress'`, `KeepVisible` override, and live expansion while `Preferences` is open. |
| **[#27](https://github.com/sergiomelas/WayPlank/issues/27)** | [@polpodan](https://github.com/polpodan) | **Unable to enter Edit Mode in KDE Plasma while Wayplank is running** | Compositor HAL / Show Desktop | `[Closed]` (`FAT 6.1 [ko->ok]`) | Resolved & qualified `[ko->ok]` in `v0.7.1` (`KWinBridge.vala`, `MutterBackend.vala`, FAT Point `6.1`): tracked `org.kde.PlasmaShell.editMode` via `PropertiesChanged` and synchronous D-Bus query in `on_showing_desktop_changed()` so desktop-initiated `showingDesktop=true` (KDE Plasma Edit Mode & `WidgetExplorer`) hides WayPlank via `fullscreen_window_intersects()` (`FullscreenInhibit`), while user-initiated `Super + D` keeps WayPlank visible. |
| **[#28](https://github.com/sergiomelas/WayPlank/issues/28)** | [@reni001](https://github.com/reni001) | **Suggested Readme update: missing folders during binary installation** | Documentation / Packaging | `[Closed]` (`README.md`) | Resolved in `v0.7.1`: updated `README.md` ("Step 4: Install Binary and Desktop Assets") with explicit `sudo mkdir -p` directory creation commands for `/usr/local/share/applications`, `/usr/local/share/icons/hicolor`, and `/usr/local/share/glib-2.0/schemas` on Arch / Garuda Linux and fresh distributions. |
| **[#29](https://github.com/sergiomelas/WayPlank/issues/29)** | [@reni001](https://github.com/reni001) | **critical error: plank_dock_renderer_reset_buffers: assertion 'self != NULL' failed** | Core / Initialization | `[Closed]` (`DockWindow.vala`) | Resolved in `v0.7.1`: guarded `controller.renderer.reset_buffers()` with `if (controller.renderer != null)` and added early `if (win_rect.width <= 0 || win_rect.height <= 0) return;` guard in `DockWindow.update_size_and_position()` so pre-theme startup initialization never triggers `self != NULL` or `width > 0` assertions. |

</details>

<details>

<summary><b>🟢 Closed Issues & PRs #11 – #19 (9 Issues/PRs — FINO Pile Layer 2, v0.6.2.3 – v0.7.1) — Click to expand</b></summary>

| Issue / PR | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[#11](https://github.com/sergiomelas/WayPlank/issues/11)** | [@Jolmas](https://github.com/Jolmas) | **Wayplank not appear in other workspace (Labwc)** | Labwc (wlroots) / Workspaces | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 4.1 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): added `t->active` check in `wlr_toplevel_bridge_any_window_intersects` and `wlr_toplevel_bridge_maximized_window_intersects` (`wlr-toplevel-bridge.c`) so inactive-workspace windows on Labwc no longer trigger dodge/hide on empty workspaces; connected `win.connect('workspace-changed')` in `MutterBackend.vala`. |
| **[#12](https://github.com/sergiomelas/WayPlank/issues/12)** | [@Gabenoh](https://github.com/Gabenoh) | **Wayplank blocks mouse clicks on windows behind it when a non-fullscreen window is active** | Layer Shell / Input Mask | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 5.4 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): reported by Gabenoh, clicks swallowed on transparent extended allocations when a window rests behind the dock. Implemented two-stage hysteresis flip-flop and configurable `AnticipateZoom` toggle in Preferences -> Behaviour. |
| **[#13](https://github.com/sergiomelas/WayPlank/issues/13)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Bug/Feature] WayPlank hides when triggering "Show Desktop" (Super + D) on Ubuntu 26.04 LTS** | Compositor HAL / Layer Shell | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 6.1 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): intercepted `showingDesktopChanged` D-Bus signal in `KWinBridge.vala` on KDE Plasma 6; invoked `win.hide_from_window_list()` on dock/hover/poof surfaces and connected `global.workspace_manager.connect('showing-desktop-changed')` in `MutterBackend.vala` on GNOME Shell; gated intersection checks on `t->active` in `wlr-toplevel-bridge.c` on Labwc. |
| **[#14](https://github.com/sergiomelas/WayPlank/issues/14)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Bug] QEMU virtual machine window icon is missing from WayPlank dock** | Core / Matching | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 2.15 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): indexed Exec-less `NoDisplay=true` desktop templates (`qemu.desktop`), synthesized dedicated launchers in `~/.local/share/applications/` with `gc_synthetic_launchers()` garbage collection, enforced multi-VM argument isolation in `ApplicationIdentity.vala`, and added `O(1)`-cached `/proc` PID & cmdline resolution (`resolve_toplevel_process`) in `LabwcBackend.vala`. |
| **[#15](https://github.com/sergiomelas/WayPlank/pull/15)** | [@IFtiger-hu-hub](https://github.com/IFtiger-hu-hub) | **fix matcher Flatpak App Icon** *(PR)* | Core / Matching | `[Closed]` (Merged) | Resolved in v0.6.2.3: handled Flatpak delimiters (`@@`, `@@u`), `--command=` target parsing, strict token-level basename matching (with `-bin` suffix handling), and canonical `DesktopFileName` match shortcut. Preserved original commit authorship in git history (`90c1d5e`). |
| **[#16](https://github.com/sergiomelas/WayPlank/issues/16)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Regression] Command-line launched GUI apps (QEMU, Obsidian) are no longer monitored in v0.7.0 Beta 1** | Core / Matching | `[Closed]` (`FAT 2.15 [ok]`) | Resolved in `v0.7.0` Hotfix & graduated `[ok]` in `v0.7.1` (FAT Point `2.15`): expanded `DataDirFolders` for Snap/Flatpak desktop paths, resolved CLI AppImage FUSE paths via `/proc/<pid>/environ` (`APPIMAGE=`), stabilized synthetic launcher binding across dynamic title updates, and replaced `matched_exec_less_desktop` with zero-hardcoding dialog masking. |
| **[#17](https://github.com/sergiomelas/WayPlank/issues/17)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Bug/UX] "Reserve Screen Space" toggle is greyed out and cannot be enabled in v0.7.0 Beta 1** | Preferences UX / Geometry | `[Closed]` (Solved) | Confirmed & closed by reporter (`2026-11-04`), and further refined in `v0.7.0` Hotfix (FAT Point 3.10 `[ko->ok]`): replaced the disabled/greyed-out sensitivity lock on `Reserve Screen Space` with a deterministic edge-triggered SR Flip-Flop in `DockPreferences.vala` (`S = ↑ReserveSpace` automatically turns off `Hide Dock` and `Icon Zoom`; `R = ↑HideDock ∨ ↑IconZoom` automatically turns off `ReserveSpace`), keeping all three toggles 100% clickable across GUI and CLI `gsettings`. |
| **[#18](https://github.com/sergiomelas/WayPlank/issues/18)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Bug] WayPlank dock disappears after running for a while and requires manual CLI refresh to reappear** | Compositor HAL / Lifecycle | `[Closed]` (`FAT 9.9/9.10 [ok]`) | Resolved in `v0.7.0` Hotfix & graduated `[ok]` in `v0.7.1` (FAT Point `9.9/9.10`): broke the GNOME Mutter `PositionDock` / `DockWindow.hide()` Catch-22 deadlock across `unlock-dialog` extension disable/re-enable cycles via `_lastDockGeo` caching, wired `monitors-changed` + `bridge_reconnected` + `org.gnome.ScreenSaver` + `login1.Session.Unlock` to `schedule_dock_refresh()`, and added `dock_unmapped` recovery. |
| **[#19](https://github.com/sergiomelas/WayPlank/issues/19)** | [@sergiomelas](https://github.com/sergiomelas) | **[Regression] "Recent Documents" Jump List submenu missing from application right-click menus** | Core UI / Menus | `[Closed]` (`FAT 12.2 [ok]`) | Resolved in `v0.7.1` (FAT Point `12.2` `[ok]`): implemented `RecentFilesService.vala` (`Gtk.RecentManager`) and wired the localized *"Recent Files"* jump-list submenu into `ApplicationDockItem` and `FolderMenuWindow` context menus. |

</details>

<details>

<summary><b>🟢 Closed Issues & Discussions #1 – #10 (8 Issues/Discussions: #1, #5 – #10 & Discussion #3 — FINO Pile Layer 1, Foundation) — Click to expand</b></summary>

| Issue / Topic | Author | Title | Area | Status | Technical Details & FAT Reference |
|:---:|:---:|---|---|:---:|---|
| **[#1](https://github.com/sergiomelas/WayPlank/issues/1)** | [@winteriscariot](https://github.com/winteriscariot) | **How is primary display determined?** | Multi-Monitor / Geometry | `[Closed]` (Solved) | Resolved in v0.6.0 (`5d59821`): implemented native `Gdk.Display.get_primary_monitor()` fallback with duplicate display disambiguation and monitor index mapping. |
| **[Discussion #3](https://github.com/sergiomelas/WayPlank/discussions/3)** | [@Gabenoh](https://github.com/Gabenoh) | **Hide Preferences Icon & Minimalist Docklets Mode** | Core UI / Ergonomics | `[Closed]` (Solved) | Resolved in v0.6.2.3: suggested by Gabenoh, implemented 4-position `SystemMenuAccess` engine (Docklets Only, All Icons, Dedicated Icon) and global `Ctrl + Right Click` access shortcut. *(Note: the subsequent pointer input issue discussed at the end of this thread was branched into dedicated Issue #12).* |
| **[#5](https://github.com/sergiomelas/WayPlank/issues/5)** | [@tcliuqiang](https://github.com/tcliuqiang) | **Wayland can not suite the HIDPI display (3840x2160@1.5x)** | GNOME Mutter / HiDPI | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 7.7 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): added dynamic `notify["scale-factor"]` listener on the dock window in `PositionManager.vala`, tracked `last_scale_factor` in `screen_changed()` to reset Cairo renderer buffers and recompute layout when fractional scaling updates asynchronously on cold start, and forced `current_monitor = null` refresh on monitor preference changes. |
| **[#6](https://github.com/sergiomelas/WayPlank/issues/6)** | [@winteriscariot](https://github.com/winteriscariot) | **WayPlank is mixing up icons, titles, and desktop files, and others are missing** | Core / Matching | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 2.14 `[ko->ok]`): exact primary matching on `DesktopFileName`, `ApplicationId`, and `StartupWMClass` (`crx_<id>`), word-boundary Unicode parsing in `ApplicationIdentity.vala` eliminating substring hijacking (e.g. Gram for Instagram, Web for Open WebUI), and `is_best_launcher_for_window` in `ApplicationDockItemProvider.vala` allowing PWA windows to instantiate distinct transient dock items. |
| **[#7](https://github.com/sergiomelas/WayPlank/issues/7)** | [@reni001](https://github.com/reni001) | **German translation** | i18n / Translations | `[Closed]` (Solved) | Resolved in v0.6.2.3: complete German catalog (`po/de.po`, 326 strings; expanded to 522/522 in `v0.7.1`) contributed by reni001 and integrated into `po/generate_translations.py`. |
| **[#8](https://github.com/sergiomelas/WayPlank/issues/8)** | [@Gabenoh](https://github.com/Gabenoh) | **Ukrainian translation** | i18n / Translations | `[Closed]` (Solved) | Resolved in v0.6.2.3: complete Ukrainian catalog (`po/uk.po`, 326 strings; expanded to 522/522 in `v0.7.1`) contributed by Gabenoh and integrated into `po/generate_translations.py`. |
| **[#9](https://github.com/sergiomelas/WayPlank/issues/9)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Feature Request] Add an option to reserve screen space to prevent overlapping with application windows** | Layer Shell / Geometry | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 3.10 `[ok]`, verified 100% across KWin, Mutter & Labwc): added configurable `ReserveSpace` (Panel Mode) in Preferences -> Behaviour (`reserve-space` GSettings key). Negotiates `gtk_layer_shell_set_exclusive_zone` matching visual dock thickness on KDE Plasma 6 (KWin) and Labwc (wlroots); deploys dynamic synthetic strut (`affectsStruts`) on GNOME Shell (Mutter) anchored to physical monitor geometry with top panel offset and `user_op=true` unconstrained placement. |
| **[#10](https://github.com/sergiomelas/WayPlank/issues/10)** | [@tcliuqiang](https://github.com/tcliuqiang) | **[Feature Request] Auto-hide WayPlank dock when applications (e.g., Remmina, QEMU) enter fullscreen mode** | Window Tracking / UX | `[Closed]` (Solved) | Resolved in v0.6.2.3 (FAT Point 3.9 `[ko->ok]`, verified 100% across KWin, Mutter & Labwc): added `Fullscreen` window state tracking and `fullscreen_window_intersects()` across KWin (`client.fullScreen` + `fullScreenChanged`), GNOME Mutter (`win.is_fullscreen()` + `notify::fullscreen`), and Labwc (`t->fullscreen`), with `FullscreenInhibit` in `HideManager.vala` and `{ 0, 0, 0, 0 }` input region for 100% `0px` edge click passthrough. |

</details>

---

## 🛠️ How to Contribute

### Track 1: Localization & Translations (i18n)

WayPlank features a standalone translation architecture managed through a central dictionary script: [`po/generate_translations.py`](po/generate_translations.py).

Currently, **9 translated languages + English (10 languages total)** are qualified at **100% (672/672 strings)**:

* **Natively Maintained by Author** *(Complete & Closed)*:
  - English (`en`) — In-source native fallback
  - Italiano (`it`) — Sergio Melas
  - Español (`es`) — Sergio Melas
  - Français (`fr`) — Sergio Melas
  - Català (`ca`) — Sergio Melas
* **Community-Contributed Catalogs** *(100% Qualified)*:
  - 简体中文 (`zh_CN`) — 史有虎 (IFtiger-hu)
  - Deutsch (`de`) — Renate Schwiedernoch
  - Українська (`uk`) — Michailo Buchko
  - Русский (`ru`) — sfs ([@sfs-pra](https://github.com/sfs-pra))
  - العربية (`ar`) — ds1s1s1 ([@ds1s1s1](https://github.com/ds1s1s1))

> [!NOTE]
> Contributions for **new languages** (e.g., Polish, Portuguese, Dutch, Japanese, Turkish, Swedish, etc.) are warmly welcome! If you speak a language not listed above, follow the steps below to contribute.

#### How to Add a New Language or Refine Existing Translations:
1. Open [`po/generate_translations.py`](po/generate_translations.py).
2. Add your language code (e.g., `pl`, `pt_BR`, `ja`) to the `translations` dictionary entries and the `languages` configuration list at the bottom.
3. **⚠️ Critical Rule for Ampersands (`&`)**:
   - `Session & Power`: Used for plain text window titles -> use literal `&`.
   - `Session &amp; Power`: Used inside GTK Pango XML markup (`title_label.set_markup`) -> **MUST keep `&amp;`**! Unescaped ampersands cause Pango runtime XML parse errors.
4. Regenerate all `.po` files:
   ```bash
   python3 po/generate_translations.py
   ```
5. Verify that `msgfmt` compiles with 0 errors:
   ```bash
   msgfmt -c -v po/<lang>.po -o /dev/null
   ```

---

### Track 2: Reporting Bugs & Feature Requests

When opening a new issue on GitHub, please include:
1. **Operating System & Distribution**: (e.g. Ubuntu 26.04, Fedora 41, Arch Linux, openSUSE Tumbleweed).
2. **Desktop Environment & Compositor**: (e.g. KDE Plasma 6.2 / KWin, GNOME 47 / Mutter, Labwc 0.8).
3. **WayPlank Version**: (run `wayplank -v`).
4. **Steps to Reproduce**: Detailed steps showing the behavior.
5. **Debug Log Output**: Launch WayPlank in debug mode from terminal and capture logs:
   ```bash
   wayplank -d
   ```

---

### Track 3: Testing on Other Compositors

WayPlank's goal is to be the universal dock for the entire Wayland desktop ecosystem. Community testing is especially welcome on:
* **Sway** (wlroots)
* **Hyprland** (wlroots / custom layer-shell)
* **Wayfire** (wlroots 3D)
* **Cosmic Desktop** (cosmic-comp)
* **Mir / Miriway**

If you test WayPlank on any of these compositors, please report your findings in [GitHub Discussions](https://github.com/sergiomelas/WayPlank/discussions)!

---

### Track 4: Themes & Visual Customization

WayPlank supports modular themes compatible with the Plank/WayPlank theme specification (`dock.theme`).
* Themes can be installed dynamically via the **Theme Manager** (`wayplank --preferences` -> Theme tab) by importing `.zip`, `.tar.gz`, or `.theme` archives.
* Community themes can be contributed to `data/themes/` or shared in Discussions.

---

### Track 5: Distribution Packaging

We currently provide native & cross-build scripts under [`builders/`](builders/README.md) outputting to [`build/`](build/README.md):
* **Debian / Ubuntu** (`.deb`): `./builders/linux/BuildDeb.sh` ➔ `build/linux/`
* **Fedora / openSUSE / RHEL** (`.rpm`): `./builders/linux/BuildRpm.sh` ➔ `build/linux/`
* **FreeBSD / GhostBSD** (`.pkg`, native on FreeBSD): `./builders/bsd/BuildPkg.sh` ➔ `build/bsd/`
* **Windows (`7 ⟷ 11+`, Linux-hosted cross-build)** (Zero-DLL `.exe` & 64-bit NSIS installer): `./builders/windows/BuildWin.sh` & `./builders/windows/BuildNsis.sh` ➔ `build/windows/`

Community packages for other package managers are warmly welcome:
* **Arch Linux AUR** (`PKGBUILD`)
* **Nix / NixOS Flakes**
* **Gentoo ebuilds**
* **Alpine Linux APK**
* **Flatpak**

---

## 💻 Development & Coding Standards

### The HAL Rule (Compositor Independence)

> [!IMPORTANT]
> **Prime Architectural Directive**:
> `HAL = any part of the repository that depends on the window manager / compositor.`

* WayPlank runs seamlessly across **KWin**, **Mutter**, and **Labwc** (with physical multi-OS HAL and Bus isolation documented in [Documentation/Architecture/README.md](Documentation/Architecture/README.md), [HAL_COMPOSITORS.md](Documentation/Architecture/HAL_COMPOSITORS.md), [HAL_BUSES.md](Documentation/Architecture/HAL_BUSES.md), and [APPLICATION_IDENTITY_ENGINE.md](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md)). 
* **Never write compositor-specific or OS-specific logic inside core dock code** (`lib/Widgets/`, `lib/Items/`, `src/`).
* All compositor-specific and OS-bus interactions (window tracking, thumbnails, active desktop detection, panel avoidance, IPC buses, launcher/process discovery) MUST reside strictly behind the frozen Zone 2 HAL contracts (`hal/Interfaces/`) inside `hal/{Freedesktop,Linux,BSD,Windows}/` (enforced at every build by the 8-Gate Dual-Zone HAL Purity Firewall per [Documentation/Architecture/HAL_COMPOSITORS.md](Documentation/Architecture/HAL_COMPOSITORS.md), [Documentation/Architecture/HAL_BUSES.md](Documentation/Architecture/HAL_BUSES.md), [Documentation/Architecture/HAL_LINUX_BACKEND.md](Documentation/Architecture/HAL_LINUX_BACKEND.md), [Documentation/Architecture/HAL_BSD_BACKEND.md](Documentation/Architecture/HAL_BSD_BACKEND.md), and [Documentation/Architecture/HAL_WINDOWS_BACKEND.md](Documentation/Architecture/HAL_WINDOWS_BACKEND.md)).
* Any fix for one compositor **must be verified not to break other compositors**.
* 🛑 **MANDATORY PR & FORK QUALIFICATION POLICY**:
  - **No pull request from forks will be accepted or merged without an accompanying verified FAT document.**
  - Every PR modifying code, UI, or dock behavior must include its corresponding FAT test document generated directly from the official template ([`FAT/Template/FAT Template.txt`](FAT/Template/FAT%20Template.txt)), strictly named:
    ```
    FAT/<YYYY-MM-DD> FAT from <Contributor Name> <version>.txt
    ```
    *(e.g., `FAT/2027-01-05 FAT from JohnDoe V0.8.0.txt`)*.
  - The project maintainer will **NOT** test unverified third-party PRs across multiple compositors on your behalf. Submissions without a complete FAT run are rejected outright.

### Building Locally

WayPlank uses native, high-speed compilation scripts under [`builders/`](builders/README.md) with zero complex build systems:

```bash
# Clone the repository
git clone https://github.com/sergiomelas/WayPlank.git
cd WayPlank

# Linux: Build standalone monolithic executable (or full packages via WAYPLANK_NO_PROMPT=1 ./builders/linux/BuildDeb.sh / ./builders/linux/BuildRpm.sh)
./builders/linux/BuildBin.sh

# Run locally in debug mode
./build/linux/wayplank -d

# Replace any existing running instance
./build/linux/wayplank -r
```

### Testing & Quality Assurance (FAT)

WayPlank adheres to a rigorous **Factory Acceptance Test (FAT)** protocol covering **1,000** validation points (**`984` applicable**) across all **7 Tier 1 platforms** (3 FreeBSD + 1 Windows + 3 Linux — `359/377` = `95.2% PASS` in [`FAT/2026-11-05 FAT 0.7.0.txt`](FAT/2026-11-05%20FAT%200.7.0.txt), `375/375` = `100.0% PASS` in [`FAT/2026-11-13 FAT 0.7.1.txt`](FAT/2026-11-13%20FAT%200.7.1.txt), `397/397` = `100.0% PASS` in [`FAT/2026-11-18 FAT 0.7.2.txt`](FAT/2026-11-18%20FAT%200.7.2.txt), `529/529` = `100.0% PASS` in [`FAT/2026-11-22 FAT 0.7.3.txt`](FAT/2026-11-22%20FAT%200.7.3.txt), `970/970` = `100.0% PASS` in [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt), `984/984` = `100.0% PASS` in [`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt), and **`984/984` = `100.0% PASS` CONCLUDED & FROZEN** in [`FAT/2026-12-31 FAT 0.8.0.txt`](FAT/2026-12-31%20FAT%200.8.0.txt)):
* Test protocols and matrices are maintained in [`FAT/`](FAT/).
* Any PR introducing new UI, docklets, or window management changes **MUST** be accompanied by verification against the checklist in [`FAT/Template/FAT Template.txt`](FAT/Template/FAT%20Template.txt).
* Fill out the template across tested compositors, save it as `FAT/<date> FAT from <Contributor name> <version>.txt`, and commit it as part of your pull request.

---

## 📬 Submitting Pull Requests (PRs)

1. **Fork the repo** and create your branch from `main`:
   ```bash
   git checkout -b feature/my-cool-feature
   ```
2. **Keep PRs focused**: One feature or bugfix per PR.
3. **Ensure a clean build**: `./builders/linux/BuildBin.sh` (or `./builders/bsd/BuildBsd.sh` / `./builders/windows/BuildWin.sh`) must compile with 0 errors and all HAL Firewall gates `GREEN`.
4. **Mandatory FAT Verification Attached**: Execute the tests against [`FAT/Template/FAT Template.txt`](FAT/Template/FAT%20Template.txt) and commit your completed `FAT/<date> FAT from <Contributor name> <version>.txt` file. PRs without an executed FAT document will be closed without review.
5. **Follow commit conventions**: Use clear, concise commit messages (e.g. `feat(docklet): ...`, `fix(mutter): ...`, `i18n(uk): ...`).
6. **Open your Pull Request**: Reference any relevant issue (e.g., `Fixes #6` or `Addresses #10`).

Thank you for helping make WayPlank the best dock on Wayland! 🚀

