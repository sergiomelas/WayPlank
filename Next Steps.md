# 🗺️ WayPlank — Public Next Steps & Upcoming Roadmap (`V0.7.4.2+` ➔ `V0.8.x` RC)

> **Maintainer:** Sergio Melas (sergiomelas@gmail.com)  
> **Last Updated:** `2026-12-03`  
> **Hotfix Versioning Law:** Base release (`0.7.4`) is implicitly `.1` (unwritten). Hotfixes **always** start at `.2` (`0.7.4.2` = Hotfix 1, `0.7.4.3` = Hotfix 2, … — **never** `.1`).  
> **Master Architecture Specs:** [Documentation/Architecture/README.md](Documentation/Architecture/README.md) • [HAL_COMPOSITORS.md](Documentation/Architecture/HAL_COMPOSITORS.md) • [HAL_BUSES.md](Documentation/Architecture/HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](Documentation/Architecture/HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](Documentation/Architecture/HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](Documentation/Architecture/HAL_WINDOWS_BACKEND.md)

---

## 📌 1. Current Baseline (`V0.7.4.2+` — Public Beta 5)

- **7-Platform ISA-88 FAT (`CONCLUDED & FROZEN`):** [`FAT/2026-12-01 FAT 0.7.4.txt`](FAT/2026-12-01%20FAT%200.7.4.txt) — **`956 / 956` (`100.0%`)**, `0 [ko]` across **3 Linux Wayland compositors** (`KWin`, `Mutter`, `Labwc`), **3 FreeBSD Wayland compositors** (`KWin`, `Mutter`, `Labwc`), and **Windows `7 ⟷ 11+`**.
- **Recently Integrated & Qualified:**
  - **Applications Menu Docklet (`docklet://applications`, `PR #46` / `#45` by `@sfs-pra`):** Plank-style categorized Applications Menu with Windows category parity, embedded SVG fallback, and Wayland `xdg_popup.grab` hardening.
  - **Cross-OS Deadlock & Performance Hardening:** Non-blocking async dialogs/overlays across all 3 OSes, `HideManager` `GTK_GRAB`/`UNGRAB` recovery, `KWinBridge` resume guard, and elimination of $O(W \times L \times N \times N_{\text{webapp}})$ main-thread CPU stalls during Desktop DnD and focus changes.
  - **Live Window Previews on all 4 compositors:** KWin (`ScreenShot2`), Mutter (`v074_bridge_8`), Labwc / wlroots `0.20+` (`ext-image-copy-capture-v1`, `#43`), and Windows DWM (`PrintWindow`).
  - **9 Languages (`604/604`, `100%` In-RAM):** `zh_CN`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru` (`PR #40`), and `en`.

---

## 🚧 2. Active Work in Progress (`V0.7.4.2+` ➔ `V0.7.4.3`)

| Status | Item | Contributor | Scope & Qualification Notes |
| :---: | :---: | :---: | :--- |
| **In Live Test** | **System Tray (`#44` / `PR #47`) — Option A Cross-OS** | `@sfs-pra` + Maintainer UX & Win32 HAL | **Linux & FreeBSD:** Native Freedesktop `StatusNotifierItem` + `DBusMenu` (`ITrayBus`, `StatusNotifierHost`, `TrayDockItem`) with async teardown hardening and bounded `350 ms` menu timeout.<br>**Windows (`Win32TrayBus`, Zero-DLL):** Lightweight pure Zone 3D driver reusing `Win32AppSystem` (`discover_installed_apps` + `scan_user_processes`) and `Hal.Windows` (no second identity engine, 0 extra DLLs) to surface running installed background apps with `0` visible taskbar windows (click to open/bring to front).<br>**Shared Zone 1 UX:** Dedicated rightmost `[Tray]` zone before Trash, per-dock `Dock1..4ShowTray` activation (backward-compatible), 1-visible collapsible expander on mixed docks (full bar on dedicated Tray-only docks), compact scaled slot spacing for `TrayIconScale` (`50%–100%`), right-click `Docklets` toggle, and full-width Preferences slider. |
| **Parked** | **[#36](https://github.com/sergiomelas/WayPlank/issues/36)** | Community | **`Reserve Screen Space` + `Icon Zoom` coexistence:** parked due to Wayland layer-shell geometry / input-mask constraints unless a clean, non-regressing approach emerges. |

---

## 🚀 3. Detailed Upcoming Roadmap (`V0.7.5` / Pre-`V0.8.0` Feature Freeze)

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

### 3.2 Mirrored Pin / Drop Arrival Effect (Reverse of Unpin Animations)
Add symmetrical visual feedback when pinning or dropping an application/folder onto the dock:
1. **Mirrored 3-Beat FSM (`p: 1 ➔ 0`):** Reverse all **8 `PoofWindow` removal animations** (Poof, Dissolve, Shrink, Implode, Vortex, Burn, Shatter, Vaporize) so newly pinned items materialize cleanly into their target slot.
2. **Strict Trigger Scope:** Fire **exclusively** on explicit user pin actions (context menu *Keep in Dock*, dragging a transient running app across the divider, or external/folder drop-to-pin) — **never** on startup, transient running window appearances, or Smart Accordion expand/collapse transitions.
3. **Shared `EffectDuration` & Zero-Stall Timing:** Reuse the existing `EffectDuration` slider and ensure zero input-mask or compositor frame-drop regressions across all 7 platforms.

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

- **December 2026 (`V0.7.4.3` / `V0.7.5`):** Complete community PRs (`#44` / `PR #47` System Tray + `Win32TrayBus`), System Tray Option B (2×2 live mosaic + popup), Mirrored Pin Effect, and selected community polish before the year-end feature freeze.
- **January 2027 (`V0.8.x` RC):** **Strict Feature Freeze** — hotfixes, stability, and polish only (no new features).
- **Mid-2027 (`V0.9.x` LTS ➔ `V1.0.0`):** 6-month LTS stabilization cadence leading to `V1.0.0`.
