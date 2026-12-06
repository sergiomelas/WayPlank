# 🗺️ WayPlank — Public Next Steps & Upcoming Roadmap (`V0.7.5` ➔ `V0.8.x` RC)

> **Maintainer:** Sergio Melas (sergiomelas@gmail.com)  
> **Last Updated:** `2026-12-06`  
> **Hotfix Versioning Law:** Base release (`0.7.5`) is implicitly `.1` (unwritten). Hotfixes **always** start at `.2` (`0.7.5.2` = Hotfix 1, `0.7.5.3` = Hotfix 2, … — **never** `.1`). *(Note: `V0.7.5` Public Beta 6 is permanently feature-closed with no `V0.7.5.x` hotfix — all December feedback & hardening items land directly in `V0.8.0` RC1 in January 2027.)*  
> **Master Architecture Specs:** [Documentation/Architecture/README.md](Documentation/Architecture/README.md) • [HAL_COMPOSITORS.md](Documentation/Architecture/HAL_COMPOSITORS.md) • [HAL_BUSES.md](Documentation/Architecture/HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](Documentation/Architecture/HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](Documentation/Architecture/HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](Documentation/Architecture/HAL_WINDOWS_BACKEND.md) • [WEATHER_ATLAS_ENGINE.md](Documentation/Architecture/WEATHER_ATLAS_ENGINE.md)

---

## 📌 1. Current Baseline (`V0.7.5` Public Beta 6 & Frozen `V0.7.4.2`)

- **Prior Qualified Baseline (`V0.7.4.2` — `CONCLUDED & FROZEN`):** [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt) — **`970 / 970` (`100.0%`)**, `0 [ko]`, `0 [  ]` across **3 Linux Wayland compositors** (`KWin`, `Mutter`, `Labwc`), **3 FreeBSD Wayland compositors** (`KWin`, `Mutter`, `Labwc`), and **Windows `7 ⟷ 11+`**.
- **Active Milestone (`V0.7.5` Public Beta 6 — Gate 1 Built / Open Gate 2):** [`FAT/2026-12-05 FAT 0.7.5.txt`](FAT/2026-12-05%20FAT%200.7.5.txt) — **`928 / 984` (`94.3%`, `1,000` defined)**, `911 [ok] | 11 [ko->ok] | 6 [ko->imp] | 6 [ko->test]` (Win `1.4`/`1.8`/`6.11`/`6.14`/`14.6`/`15.5`) + `50 [  ]` pending live Gate 2 on Windows `S4` (**all 6 Unix platforms FreeBSD + Linux `841/841 = 100.0%` & Sub-Gate `P3` `11/11 = 100.0%` PASSED**), `16 [NA]`, `0 [ko]`.
- **Recently Integrated & Qualified (`V0.7.4.2` ➔ `V0.7.5`):**
  - **Mirrored `Add Effect` Pin/Drop Arrival Engine & Pre-Drop Pinned Accordion (`V0.7.5` — Gate 1 Built / Linux KDE Pre-Verified):** Independent `Add Effect` (`pin-animation` `0..8`) + `Remove Effect` (`unpin-animation` `0..8`) in a homogeneous 4-card Icons Visual Effects bar (`35` styles), 60 FPS live zoomed in-dock arrival rendering (`DockRenderer.pin_anims` sharing `PoofWindow.render_effect_frame()`), pre-drop Smart Pinned Accordion auto-unfold, silent `PinAnimation = UnpinAnimation` upgrade migration, and `48` GSettings keys.
  - **Interactive Cairo Solar World Clock Docklet (`docklet://worldclock`, `V0.7.5` — Gate 1 Built):** Completes the symmetrical **`8×2` = 16 Docklets** grid (`18` total built-in docklets, `108` SVGs) with a live Cairo globe icon, equirectangular vector world map with real-time solar Day/Night terminator, 491 offline cities + live online geocoding with cross-OS DST, day/night mini analog clocks, instant search, click-to-copy, and `world-clocks.ini` persistence.
  - **System Tray Option A (`#44` / `PR #47` by `@sfs-pra` + Maintainer UX & Win32 HAL — Qualified `7/7` in `V0.7.4.2`):** Native Freedesktop `StatusNotifierHost` (`SNI` + `DBusMenu`), 8th Zone 2 contract `ITrayBus`, per-dock `Dock1..4ShowTray`, compact scaled slots (`50–100%`), rightmost `[Tray]` zone with grab-to-reorder & independent `›|`/`«|` accordion, `-symbolic` fallback, `tray_manual_expanded` persistence, and lightweight Zero-DLL Windows background-app bridge `Win32TrayBus`.
  - **Applications Menu Docklet (`docklet://applications`, `PR #46` / `#45` by `@sfs-pra` — Qualified `7/7` in `V0.7.4.2`):** Plank-style categorized Applications Menu with Windows category parity, embedded SVG fallback, and Wayland `xdg_popup.grab` hardening.
  - **Cross-OS Deadlock & Performance Hardening (`FAT 11.9` — Qualified `7/7` in `V0.7.4.2`):** Non-blocking async dialogs/overlays across all 3 OSes, `HideManager` `GTK_GRAB`/`UNGRAB` recovery, `KWinBridge` resume guard, and `WindowEvalCache` O(1) elimination of main-thread CPU stalls during Desktop DnD and focus changes.
  - **Live Window Previews on all 4 compositors:** KWin (`ScreenShot2`), Mutter (`v074_bridge_8`), Labwc / wlroots `0.20+` (`ext-image-copy-capture-v1`, `#43`), and Windows DWM (`PrintWindow`).
  - **9 Languages (`671/671`, `100%` In-RAM):** `zh_CN`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru` (`PR #40`), and `en`.

---

## 🚧 2. Active Work in Progress (`V0.7.5` Gate 2 Closeout)

| Status | Item | Contributor | Scope & Qualification Notes |
| :---: | :---: | :---: | :--- |
| **In Gate 2 Test** | **Mirrored `Add Effect` Arrival, Weather Atlas (`6.11`), World Clock (`6.22`), Accordion (`6.14`) & `MOC-0.7.5-HAL-PARITY-001` (`36/36` Zero-Stub)** | Maintainer | All 6 Unix platforms (`S1–S3` FreeBSD + `S5–S7` Linux = `841/841`) & `P3` (`11/11`) **100.0% PASSED**; complete final `50 [  ]` + `6 [ko->test]` live Gate 2 verifications on **Windows 11 (`S4`)** (`FAT/2026-12-05 FAT 0.7.5.txt`). |
| **Parked** | **[#36](https://github.com/sergiomelas/WayPlank/issues/36)** | Community | **`Reserve Screen Space` + `Icon Zoom` coexistence:** parked due to Wayland layer-shell geometry / input-mask constraints unless a clean, non-regressing approach emerges. |

---

## 🚀 3. Detailed Upcoming Roadmap (`V0.8.0` RC1 — January 2027)

> **Policy:** No roadmap or next-step items land before **`V0.8.0` RC1** (`V0.7.5` Public Beta 6 is permanently feature-closed with no `V0.7.5.x` hotfix). Every open item below (§3.1, §3.3, §3.4) targets **`V0.8.0` RC1** in January 2027.

### 3.1 System Tray Option B — Single 2×2 Live Mosaic Icon + WayPlank Floating Popup
Evolve System Tray from Option A (inline rightmost `[Tray]` zone with `1` visible icon + `›|` expander) into a **compact single dock tile** matching WayPlank's Folder Drawer design language:
1. **Single 2×2 Live Mosaic Tile (`TrayMosaicDockItem` / `TrayDockItem`):**
   - Renders up to **4 live tray icons** in a crisp 2×2 grid inside a single dock slot (matching `FileDockItem`'s Folder Drawer aesthetic, with automatic HiDPI scaling and theme-matched subtle container backdrop).
   - If `0` tray icons are active, the tile stays hidden on mixed docks (or shows a minimal tray emblem on a dedicated Tray-only dock).
   - If any tray item reports `Status == "NeedsAttention"`, promote it to the primary tile / surface an attention ring so urgent notifications are immediately visible without opening the popup.
2. **WayPlank-Styled Floating Popup (`TrayPopupWindow`, mirroring `FolderMenuWindow`):**
   - Click (or hover, following `AccordionClickToExpand`) opens a clean Light/Dark theme-synchronized floating popup anchored cleanly to the dock edge (Horizontal & Vertical docks, `Bottom`/`Top`/`Left`/`Right`).
   - Displays all active tray icons in a compact grid/list with live tooltips, left-click `activate()`, middle-click `secondary_activate()`, wheel `scroll()`, and right-click `DBusMenu` / `Open` menu.
   - **Multi-Compositor `xdg_popup` Qualification Gate:** Must pass nested `Gtk.Menu` (`DBusMenu`) opening, dismissal, grab-broken recovery, and `HideManager` focus-retention across **KDE Plasma 6 / KWin**, **GNOME / Mutter**, **Labwc / wlroots**, and **Windows (`Win32TrayBus`)** without compositor lockups or `SIGABRT`.
3. **Windows `Win32TrayBus` Polish (Optional Refinement):**
   - Evaluate adding a lightweight optional preference filter (e.g. *Show all installed background apps* vs *Pinned/Folder apps only*) and optional per-app mute/ignore list based on Windows live feedback — always strictly reusing `Win32AppSystem` without introducing any second identity engine.

### 3.2 ✅ Mirrored Pin / Drop Arrival Effect — *Implemented in `V0.7.5`*
Shipped in **`V0.7.5`** (`100%` Zone 1 Core, `0` HAL edits — see [`Changelogs/CHANGELOG_v0.7.5.md`](Changelogs/CHANGELOG_v0.7.5.md)):
1. **Live 60 FPS In-Dock Reversed Rendering (`DockRenderer.pin_anims` + `PoofWindow.render_effect_frame()`):** Mirrors all 8 constructive arrival styles (`Add Effect` / `pin-animation` `0..8`) directly inside the zoomed dock slot with zero jump under `Icon Zoom` and zero 1-frame flash.
2. **Strict Trigger Scope & Pre-Drop Accordion:** Fires exclusively on explicit user pin/drop actions, unfolds collapsed Smart Pinned Accordion before external drop, and migrates legacy profiles silently (`PinAnimation = UnpinAnimation`).
3. **Shared `EffectDuration` (`300–1500 ms`) & 4-Card Bar:** Integrated alongside `Launch Effect`, `Focused App`, and `Remove Effect` (`35` total styles, `671/671` strings across 9 languages).

### 3.3 Community Fork Candidates (Under Review — Pending 3-Zone HAL Adaptation)
Evaluated from community forks and issues; each candidate requires full 3-Zone HAL compliance and 7-platform verification before integration:

| Candidate | Risk / Zone | Summary & Adaptation Notes |
| :---: | :---: | :--- |
| **C1 — Renderer Final-Frame Guard** | 🟢 Low (`Zone 1`) | Prevent 30fps throttling from dropping the final completion frame of an animation (`DockRenderer.vala` / `Renderer.vala`). |
| **C2 — Multi-Monitor Brightness Sync & Anti-Rebound** | 🟡 Medium (`Zone 1 + Zone 3`) | Eliminate brightness slider bounce-back during writes and re-sync multi-monitor brightness after suspend/resume across `LinuxSysfsBacklight`, `BsdBacklight`, and `Win32Telemetry`. |
| **C3 — User-Added Persistent Manual Separators** | 🟡 Medium (`Zone 1`) | Allow users to place persistent manual separators between pinned launchers while preserving Free Mode, Categorized Mode, Smart Accordions, and Trash/Tray boundaries. |
| **C4 — Cross-Theme Icon Picker & `Shift+Left-Click` Window Cycle** | 🟡 Medium (`Zone 1`) | Allow `IconChooserDialog` to browse icons across all installed icon themes and add `Shift+Left-Click` window cycling. |
| **C5 — Dual Overflow Viewports** | 🔴 High (`Zone 1`) | Deferred unless specifically needed due to interaction complexity with Smart Accordions (`#31`) and `AnticipateZoom` input masks (`#34`). |

### 3.4 🛡️ Strongly Suggested Stability & Hardening Improvements for `V0.8.0` RC1 (January 2027)
Pre-RC code-audit backlog queued for the opening of **`V0.8.0` RC1** *(any item reproduced live during `V0.7.5` Gate 2 FAT is immediately promoted to a blocking defect and fixed inline)*:

| Priority | Area & Location | Technical Summary & Planned Fix |
| :---: | :--- | :--- |
| **P0 — Strongly Suggested** | **Off-Thread Widget Finalization Guard** (`WeatherMapWindow.vala` ×8 + `WorldClockWindow.vala` ×2) | Move all `new Thread<int>` spawners inside `WeatherSynopticMapArea`, `WeatherMapWindow`, `WorldMapArea`, and `WorldClockWindow` into `private static` helpers (matching `WeatherDockItem.spawn_weather_worker`) so Vala `BlockNData` never holds a strong `g_object_ref(self)` that could drop refcount `1 → 0` (`gtk_widget_finalize`) off the GTK main thread when closing a map mid-load. |
| **P0 — Strongly Suggested** | **Weather `LiveRadarJob` Quality Governor Hysteresis** (`WeatherMapWindow.vala:6192, 6356-6368`) | Prevent `quality_tier` `0 ↔ 1` oscillation on VMs/laptops where Tier 0 exceeds `480 ms` while Tier 1 completes under `140 ms` (`5×–8×` speedup): avoid re-triggering an immediate job on tier adjustment (unidirectional per-session downgrade or apply tier change only on next user pan/zoom). |
| **P0 — Strongly Suggested** | **`PinAnimationActive` Completion Guard** (`DockRenderer.vala:587-592, 620-626` + `DockController.vala:75`) | In `clear_pin_animations()`, if `pin_anims.size == 0` and `pin_done_idle_id > 0U`, cancel `pin_done_idle_id` **and** emit `pin_animations_changed (false)` so `HideManager` / accordions can never stay locked; also clear `pin_anims` before the `new_items.size <= 0` early return in `initialize_frame()` and call `drag_manager.flush_active_pin ()` in `set_arbitration_suspended (true)`. |
| **P1 — Strongly Suggested** | **Atlas RAM Reclamation on Map Close (`~160 MB → ~75 MB` idle RSS)** (`WorldClockWindow.vala`, `WeatherMapWindow.vala`) | After a `30–60 s` grace period with both `WeatherMapWindow` and `WorldClockWindow` closed (keeping rapid reopen instant at `0 ms`), release decompressed RAM copies of `WorldMapData` HD datasets (`50m` Natural Earth, `140k+` GeoNames, `LocalDemGrid`) and large `2×` overzone / `SatelliteEnsemble` / timeline buffers with **zero extra disk writes** (all raw assets are already cached in `atlas_cache/` or `GResource`); on next open, render base `110m` in `~10 ms` and re-hydrate HD/synoptic/satellite layers from local disk cache in `~50–100 ms` (`0` network calls), returning idle dock RAM to `~65–80 MB` across Linux, FreeBSD, and Windows. |
| **P1 — Recommended** | **Cross-OS `http_get_file_sync` Download Hardening** (`win32-sys-bridge.c:1979, 2025, 2073` + `LinuxPlatformRuntime.vala:97` + `BsdPlatformRuntime.vala:117`) | On Windows WinHTTP: guard `LoadLibraryW(L"winhttp.dll")` with `g_once_init_enter`/`leave`, track `WinHttpQueryDataAvailable`/`WinHttpReadData` errors explicitly so mid-stream drops never overwrite valid `< 6 h` stale cache PNGs as EOF, and NUL-terminate `full_path[2047]`. On Linux/FreeBSD: use unique per-call `.tmp.<pid>.<time>` staging filenames + `curl -L` + `st_size > 0` check before `rename()`. |
| **P1 — Recommended** | **Weather Offline Retry & Geocoder Locking** (`WeatherMapWindow.vala:5214, 5251` + `WorldClockWindow.vala:174`) | Track the `15 s / 45 s` offline retry `Timeout.add_seconds` ID in `cleanup_signals()` (and check `torn_down`), allow `force_refresh_weather()` to supersede an in-flight non-forced global fetch, and snapshot/lock `WorldClockConfig.all_cities` during worker geocoder fallback. |
| **P2 — Polish** | **Dynamic Monochrome Folder Icon Auto-Contrast (`FAT 1.8 [ko->imp]`)** (`DrawingService.vala`, `FolderMenuWindow.vala`, `FileDockItem.vala`) | Add pure Zone 1 theme-aware `DrawingService.ensure_icon_contrast (pixbuf, dark_bg)`: detect monochrome (`avg_chroma < 28`) alpha-cutout silhouettes (`transparent > 10%`) with low contrast against the active background (`dark_bg && luma < 60`, or `!dark_bg && luma > 215`) and dynamically invert RGB while preserving alpha (e.g., black ChatGPT/GitHub logos render crisp white on Dark folders and crisp black on Light folders, live across Dark ↔ Light switches in both `FolderMenuWindow` and `FileDockItem` 2×2 folder tiles). |
| **P2 — Polish** | **World Clock One-Shot `📍 Pin on Map` Button** (`WorldClockWindow.vala`) | Mirror `WeatherMapWindow`'s safe one-shot `📍 Pick on Map` UX (`MOC-0.7.5-SATIR-005`): add an opt-in one-shot **`📍 Pin on Map`** button (`pin_mode = false` by default) to pin a new city by clicking the solar map, auto-disarming immediately after pinning (`Esc` disarms) so accidental clicks while panning/zooming never pin unintended cities. |
| **P2 — Polish** | **Builder Hygiene** (`BuildWin.sh:99`, `Build{Bin,Bsd,Win}.sh`) | Add `data/.guide-banner.jpg`, `data/.guide-images`, and `${WIN_C_DIR}_schemas` to `BuildWin.sh`'s `cleanup_win_temps()` trap, and add a PNG fallback warning if `prepare_guide_banner.sh` fails on a minimal build host. |

---

## 🔭 4. Release Horizon (`2027+`)

- **December 2026 (`V0.7.5` Public Beta 6 — Feature-Closed):** Close `V0.7.5` 7-platform Gate 2 FAT; collect community bug reports and high-value improvement proposals during the **December 6 – December 31, 2026** final window (**no `V0.7.5.x` Beta 6 hotfix** — all verified fixes roll directly into `V0.8.0` RC1).
- **January 2027 (`V0.8.0` RC1 ➔ `V0.8.x` RC):** **Strict Bug-Fix-Only Feature Freeze** — integrate the §3.4 hardening improvements and all December community bug fixes into `V0.8.0` RC1, followed by 6 months dedicated exclusively to stability and multi-OS hardening (outstanding, HAL-compliant, FAT-verified community PRs remain welcome forever).
- **Mid-2027 (`V0.9.x` LTS ➔ `V1.0.0`):** 6-month LTS stabilization cadence leading to `V1.0.0`.
