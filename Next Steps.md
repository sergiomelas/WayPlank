# 🗺️ WayPlank — Public Next Steps & Upcoming Roadmap (`V0.7.5` ➔ `V0.8.x` RC)

> **Maintainer:** Sergio Melas (sergiomelas@gmail.com)  
> **Last Updated:** `2026-12-04`  
> **Hotfix Versioning Law:** Base release (`0.7.5`) is implicitly `.1` (unwritten). Hotfixes **always** start at `.2` (`0.7.5.2` = Hotfix 1, `0.7.5.3` = Hotfix 2, … — **never** `.1`).  
> **Master Architecture Specs:** [Documentation/Architecture/README.md](Documentation/Architecture/README.md) • [HAL_COMPOSITORS.md](Documentation/Architecture/HAL_COMPOSITORS.md) • [HAL_BUSES.md](Documentation/Architecture/HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](Documentation/Architecture/HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](Documentation/Architecture/HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](Documentation/Architecture/HAL_WINDOWS_BACKEND.md)

---

## 📌 1. Current Baseline (`V0.7.5` Public Beta 6 & Frozen `V0.7.4.2`)

- **Prior Qualified Baseline (`V0.7.4.2` — `CONCLUDED & FROZEN`):** [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt) — **`970 / 970` (`100.0%`)**, `0 [ko]`, `0 [  ]` across **3 Linux Wayland compositors** (`KWin`, `Mutter`, `Labwc`), **3 FreeBSD Wayland compositors** (`KWin`, `Mutter`, `Labwc`), and **Windows `7 ⟷ 11+`**.
- **Active Milestone (`V0.7.5` Public Beta 6 — Gate 1 Built / Open Gate 2):** [`FAT/2026-12-04 FAT 0.7.5.txt`](FAT/2026-12-04%20FAT%200.7.5.txt) — **`938 / 984` (`95.3%`, `1,000` defined)**, `46 [  ]` pending live Gate 2 across 7 platforms (`1.4`, `1.14`, `7.17` `[ko->ok]` pre-verified on Linux KDE Plasma 6), `0 [ko]`.
- **Recently Integrated & Qualified (`V0.7.4.2` ➔ `V0.7.5`):**
  - **Mirrored `Add Effect` Pin/Drop Arrival Engine & Pre-Drop Pinned Accordion (`V0.7.5` — Gate 1 Built / Linux KDE Pre-Verified):** Independent `Add Effect` (`pin-animation` `0..8`) + `Remove Effect` (`unpin-animation` `0..8`) in a homogeneous 4-card Icons Visual Effects bar (`35` styles), 60 FPS live zoomed in-dock arrival rendering (`DockRenderer.pin_anims` sharing `PoofWindow.render_effect_frame()`), pre-drop Smart Pinned Accordion auto-unfold, silent `PinAnimation = UnpinAnimation` upgrade migration, and `48` GSettings keys.
  - **Interactive Cairo Solar World Clock Docklet (`docklet://worldclock`, `V0.7.5` — Gate 1 Built):** Completes the symmetrical **`8×2` = 16 Docklets** grid (`18` total built-in docklets, `108` SVGs) with a live Cairo globe icon, equirectangular vector world map with real-time solar Day/Night terminator, 491 offline cities + live online geocoding with cross-OS DST, day/night mini analog clocks, instant search, click-to-copy, and `world-clocks.ini` persistence.
  - **System Tray Option A (`#44` / `PR #47` by `@sfs-pra` + Maintainer UX & Win32 HAL — Qualified `7/7` in `V0.7.4.2`):** Native Freedesktop `StatusNotifierHost` (`SNI` + `DBusMenu`), 8th Zone 2 contract `ITrayBus`, per-dock `Dock1..4ShowTray`, compact scaled slots (`50–100%`), rightmost `[Tray]` zone with grab-to-reorder & independent `›|`/`«|` accordion, `-symbolic` fallback, `tray_manual_expanded` persistence, and lightweight Zero-DLL Windows background-app bridge `Win32TrayBus`.
  - **Applications Menu Docklet (`docklet://applications`, `PR #46` / `#45` by `@sfs-pra` — Qualified `7/7` in `V0.7.4.2`):** Plank-style categorized Applications Menu with Windows category parity, embedded SVG fallback, and Wayland `xdg_popup.grab` hardening.
  - **Cross-OS Deadlock & Performance Hardening (`FAT 11.9` — Qualified `7/7` in `V0.7.4.2`):** Non-blocking async dialogs/overlays across all 3 OSes, `HideManager` `GTK_GRAB`/`UNGRAB` recovery, `KWinBridge` resume guard, and `WindowEvalCache` O(1) elimination of main-thread CPU stalls during Desktop DnD and focus changes.
  - **Live Window Previews on all 4 compositors:** KWin (`ScreenShot2`), Mutter (`v074_bridge_8`), Labwc / wlroots `0.20+` (`ext-image-copy-capture-v1`, `#43`), and Windows DWM (`PrintWindow`).
  - **9 Languages (`637/637`, `100%` In-RAM):** `zh_CN`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru` (`PR #40`), and `en`.

---

## 🚧 2. Active Work in Progress (`V0.7.5` Gate 2 Closeout)

| Status | Item | Contributor | Scope & Qualification Notes |
| :---: | :---: | :---: | :--- |
| **In Gate 2 Test** | **Mirrored `Add Effect` Arrival & Solar World Clock (`V0.7.5`)** | Maintainer | Complete remaining `46 [  ]` live Gate 2 verifications across FreeBSD, Windows 11, Linux GNOME, Linux KDE (`6.22`, `11.8`, `13.8`), and Linux Labwc (`FAT/2026-12-04 FAT 0.7.5.txt`). |
| **Parked** | **[#36](https://github.com/sergiomelas/WayPlank/issues/36)** | Community | **`Reserve Screen Space` + `Icon Zoom` coexistence:** parked due to Wayland layer-shell geometry / input-mask constraints unless a clean, non-regressing approach emerges. |

---

## 🚀 3. Detailed Upcoming Roadmap (`V0.7.x` ➔ Pre-`V0.8.0` Feature Freeze)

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
3. **Shared `EffectDuration` (`300–1500 ms`) & 4-Card Bar:** Integrated alongside `Launch Effect`, `Focused App`, and `Remove Effect` (`35` total styles, `637/637` strings across 9 languages).

### 3.3 Community Fork Candidates (Under Review — Pending 3-Zone HAL Adaptation)
Evaluated from community forks and issues; each candidate requires full 3-Zone HAL compliance and 7-platform verification before integration:

| Candidate | Risk / Zone | Summary & Adaptation Notes |
| :---: | :---: | :--- |
| **C1 — Renderer Final-Frame Guard** | 🟢 Low (`Zone 1`) | Prevent 30fps throttling from dropping the final completion frame of an animation (`DockRenderer.vala` / `Renderer.vala`). |
| **C2 — Multi-Monitor Brightness Sync & Anti-Rebound** | 🟡 Medium (`Zone 1 + Zone 3`) | Eliminate brightness slider bounce-back during writes and re-sync multi-monitor brightness after suspend/resume across `LinuxSysfsBacklight`, `BsdBacklight`, and `Win32Telemetry`. |
| **C3 — User-Added Persistent Manual Separators** | 🟡 Medium (`Zone 1`) | Allow users to place persistent manual separators between pinned launchers while preserving Free Mode, Categorized Mode, Smart Accordions, and Trash/Tray boundaries. |
| **C4 — Cross-Theme Icon Picker & `Shift+Left-Click` Window Cycle** | 🟡 Medium (`Zone 1`) | Allow `IconChooserDialog` to browse icons across all installed icon themes and add `Shift+Left-Click` window cycling. |
| **C5 — Dual Overflow Viewports** | 🔴 High (`Zone 1`) | Deferred unless specifically needed due to interaction complexity with Smart Accordions (`#31`) and `AnticipateZoom` input masks (`#34`). |

---

## 🔭 4. Release Horizon (`2027+`)

- **December 2026 (`V0.7.5` ➔ `V0.7.x`):** Close `V0.7.5` 7-platform Gate 2 (`Add Effect` + Pre-Drop Accordion), evaluate System Tray Option B (2×2 live mosaic + popup) and selected community polish before the year-end feature freeze.
- **January 2027 (`V0.8.x` RC):** **Strict Feature Freeze** — hotfixes, stability, and polish only (no new features).
- **Mid-2027 (`V0.9.x` LTS ➔ `V1.0.0`):** 6-month LTS stabilization cadence leading to `V1.0.0`.
