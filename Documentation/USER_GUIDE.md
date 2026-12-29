# WayPlank User Guide & Reference Manual

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **Release Version:** `V0.8.0` (**Release Candidate 1 — Per-Dock Edge Alignment `[Dock2..4]`, System Tray `Off`/`Inline`/`Popup 2×2`, Global Behaviour & Blue-Dot `●` UX, 10 Languages (`684/684`), Unified Linux Wayland, Native FreeBSD & Native Windows Release**)  
> *Trademark Notice: WayPlank is an independent, non-commercial open-source project licensed under GPLv3 and is not affiliated with, endorsed by, or sponsored by Microsoft Corporation, Apple Inc., Google LLC, The Linux Foundation, or The FreeBSD Foundation. Windows, macOS, Chrome, Linux, FreeBSD, and all related names/logos are trademarks of their respective owners.*

Welcome to **WayPlank**, the fast, lightweight, and modern dock engineered from one 100% OS-agnostic Core across **Linux Wayland** (**KDE Plasma**, **GNOME**, **Labwc**, and beyond), **FreeBSD / GhostBSD Wayland** (**KDE Plasma**, **GNOME**, **Labwc**), and **Windows (`7 ⟷ 11+`)**.

This manual provides an in-depth reference for all features, configuration options, gestures, and advanced setups—such as folder-based application menus, docklets, accordion collapsing, multi-monitor layouts, and our modular Hardware Abstraction Layer (HAL).

---

## Table of Contents
1. [Introduction](#1-introduction)
2. [Quick Start & Interface Layout](#2-quick-start--interface-layout)
   - [First-Run Onboarding (`WayPlank Classic` vs. `WayPlank Explorer`) & Legacy Plank Migration](#first-run-onboarding-wayplank-classic-vs-wayplank-explorer--legacy-plank-migration)
   - [Multi-Window Navigation & Cairo Preview Cards](#multi-window-navigation--cairo-preview-cards)
3. [Preferences Complete Visual Reference (Dock Chooser, Global vs. Per-Dock & All 4 Tabs)](#3-preferences-complete-visual-reference-dock-chooser-global-vs-per-dock--all-4-tabs)
   - [Multi-Dock Chooser Bar (`Dock 1` – `Dock 4`)](#multi-dock-chooser-bar-dock-1--dock-4)
   - [What Is Global vs. What Is Per-Dock?](#what-is-global-vs-what-is-per-dock)
   - [Tab 1: Appearance (Every Control Explained)](#tab-1-appearance-every-control-explained)
   - [Tab 2: Behaviour & 4-Card Icons Visual Effects](#tab-2-behaviour--4-card-icons-visual-effects-100-global--applies-to-all-docks)
   - [Tab 3: Apps & Layout (Window Management & Smart Accordions)](#tab-3-apps--layout-window-management--smart-accordions)
   - [Tab 4: Docklets (`8×2` Grid & System Tray)](#tab-4-docklets-82-grid--system-tray)
4. [Folder Launchers (App Drawer Menus)](#4-folder-launchers-app-drawer-menus)
   - [How Folder Launchers Work](#how-folder-launchers-work)
   - [Default First-Run Folders](#default-first-run-folders)
   - [Creating Custom Folders](#creating-custom-folders)
   - [Adding and Managing Applications](#adding-and-managing-applications)
   - [Folder Running Dots & Wheel Window Cycling](#folder-running-dots--wheel-window-cycling)
   - [Customizing Icons (Launchers, Folders & Docklets)](#customizing-icons-launchers-folders--docklets)
5. [Built-in Docklets, System Tray & Accordion Mode](#5-built-in-docklets-system-tray--accordion-mode)
   - [Complete List of 18 Built-in Docklets](#complete-list-of-18-built-in-docklets)
   - [Interactive Solar World Clock (`docklet://worldclock`)](#interactive-solar-world-clock-dockletworldclock)
   - [Choosing Docklet Position (Left vs. Right System Tray Style)](#choosing-docklet-position-left-vs-right-system-tray-style)
   - [Accordion Mode (Symmetric Smart Accordions for Pinned Items & Docklets)](#accordion-mode-symmetric-smart-accordions-for-pinned-items--docklets)
   - [3×3 Session & Power Control Center](#33-session--power-control-center)
   - [Configuring the Weather Docklet & Interactive Synoptic Weather Map](#configuring-the-weather-docklet--interactive-synoptic-weather-map)
   - [Complete Right-Click Context Menus Reference (Apps, Folders, System Menu & All 18 Docklets)](#complete-right-click-context-menus-reference-apps-folders-system-menu--all-18-docklets)
6. [Categorization, Dynamic Separators & System Menu Access](#6-categorization-dynamic-separators--system-menu-access)
   - [Categorized Layout Order & Custom Category Positioning](#categorized-layout-order--custom-category-positioning)
   - [Permanent Trash Anchoring, WayPlank Far-Left Anchor & Persistent SR Latch Memory](#permanent-trash-anchoring-wayplank-far-left-anchor--persistent-sr-latch-memory)
   - [Dynamic Separators](#dynamic-separators)
   - [4-Position System Menu Access Hierarchy](#4-position-system-menu-access-hierarchy)
   - [Minimalist Dock Setup & Emergency Settings Access](#minimalist-dock-setup--emergency-settings-access)
   - [Dynamic Scale Capacity Redline Teardrop & Topology Auto-Shrink](#dynamic-scale-capacity-redline-teardrop--topology-auto-shrink)
   - [Launcher Deduplication & Item Reuse](#launcher-deduplication--item-reuse)
7. [CLI Virtual Machines & Multi-VM Independent Tracking](#7-cli-virtual-machines--multi-vm-independent-tracking-issue-14)
   - [Automatic CLI QEMU Window Detection](#automatic-cli-qemu-window-detection)
   - [Multi-Instance Isolation & Independent Dock Items](#multi-instance-isolation--independent-dock-items)
   - [Independent Pinning & Cold Relaunch](#independent-pinning--cold-relaunch)
   - [Chromium PWA & Web App Matching](#chromium-pwa--web-app-matching)
   - [Multi-Profile Browser Isolation (`<Browser>:<Profile>` & `BrowserProfile`)](#multi-profile-browser-isolation-browserprofile--browserprofile)
8. [Mouse Gestures, Shortcuts & Non-Obvious Power Features](#8-mouse-gestures-shortcuts--non-obvious-power-features)
   - [Click Actions](#click-actions)
   - [Scroll Gestures](#scroll-gestures)
   - [Drag & Drop Interactions](#drag--drop-interactions)
   - [Non-Obvious & Hidden Productivity Features](#non-obvious--hidden-productivity-features)
   - [Quick Settings Access & In-App Help](#quick-settings-access--in-app-help)
9. [Multi-Monitor Setup, Multi-Dock Engine & Screen Ergonomics](#9-multi-monitor-setup-multi-dock-engine--screen-ergonomics)
   - [Single-Process Multi-Dock Engine (`dock1`–`dock4`)](#single-process-multi-dock-engine-dock1dock4)
   - [Monitor Selection & Alignment](#monitor-selection--alignment)
   - [Intelligent Hide & Edge Pressure](#intelligent-hide--edge-pressure)
   - [Option to Reserve Screen Space (Panel Mode)](#option-to-reserve-screen-space-panel-mode---issues-9-17)
   - [Multi-Monitor Topology & DPMS Wake Stability](#multi-monitor-topology--dpms-wake-stability)
   - [Layer-Shell Input Passthrough & Transparent Window Clipping](#layer-shell-input-passthrough--transparent-window-clipping)
   - [Multi-Monitor Hardware Brightness Control (SP/PV Decoupling)](#multi-monitor-hardware-brightness-control-sppv-decoupling)
10. [Hardware Abstraction Layer (HAL) & Compositor Architecture](#10-hardware-abstraction-layer-hal--compositor-architecture)
    - [What Users Get Out of the Box (Zero Configuration)](#what-users-get-out-of-the-box-zero-configuration)
11. [Themes & Visual Customization](#11-themes--visual-customization)
    - [Built-in Themes & Classic Suite](#built-in-themes--classic-suite)
    - [True Dynamic Real-Time Light/Dark System Theming](#true-dynamic-real-time-lightdark-system-theming)
    - [Interactive Theme Manager (One-Click Archive Install & Removal)](#interactive-theme-manager-one-click-archive-install--removal)
    - [Dock Size, Zoom Level & Icons Visual Effects](#dock-size-zoom-level--icons-visual-effects)
12. [About WayPlank & The Captain's Hidden Challenge (Easter Egg)](#12-about-wayplank--the-captains-hidden-challenge-easter-egg)
13. [Developer Tools & Debugging](#13-developer-tools--debugging)
    - [How to Invoke the Developer Tools Menu](#how-to-invoke-the-developer-tools-menu)
    - [Dock-Level Developer Actions](#dock-level-developer-actions)
    - [Item-Level Developer Actions](#item-level-developer-actions)
    - [Diagnostic CLI Flags & Environment Recovery](#diagnostic-cli-flags--environment-recovery)
14. [Command Line Usage, Localization & Packaging](#14-command-line-usage-localization--packaging)
    - [CLI Commands](#cli-commands)
    - [Multi-Language Translation Catalogs (Release Candidate `V0.8.0`)](#multi-language-translation-catalogs-release-candidate-v080)
    - [Automated Packaging (Linux `.deb`/`.rpm`, FreeBSD `.pkg` & Windows)](#automated-packaging-linux-debrpm-freebsd-pkg--windows)
    - [Configuration File Paths](#configuration-file-paths)
    - [GSettings Database & Windows Registry Keys](#gsettings-database--windows-registry-keys)
15. [Troubleshooting & FAQ](#15-troubleshooting--faq)

---

## 1. Introduction

WayPlank is a native port and evolution of the classic Plank dock, rebuilt around a 3-Zone Hardware Abstraction Layer (`hal/`) to run natively on **Linux Wayland**, **FreeBSD / GhostBSD Wayland**, and **Windows (`7 ⟷ 11+`)** without X11 or XWayland workarounds.

### Key Highlights
- **3-OS / 7-Platform Native HAL:** Zero-configuration runtime detection and high-performance window tracking across **Linux & FreeBSD Wayland** (**KDE Plasma 6 / KWin**, **GNOME Shell / Mutter**, and **Labwc / wlroots**) plus **Windows `7 ⟷ 11+`** (`Win32 / DWM`, standalone Zero-DLL `wayplank.exe`).
- **Hardware-Level Brightness Control:** Multi-monitor synchronization across **Linux** (KWin DRM `kscreen-doctor`, `/sys/class/backlight`, `ddcutil`), **FreeBSD** (`<sys/backlight.h>`, `hw.acpi.video.*`, `ddcutil`), and **Windows** (4-tier cascade: `WMI` / `\\.\LCD` IOCTL / `DXVA2` High-Level / `VCP 0x10`).
- **Categorized Dock Layout:** Automatic visual grouping of Folders, Docklets, Pinned Launchers, Running Windows, and the Trash can.
- **Folder Launchers:** Turn any directory into a Cairo-Dock style popup application menu with 60 FPS dynamic zoom elevation.
- **Accordion Docklets:** Keep system widgets accessible without cluttering your desktop space.
- **Fluid Animations:** Smooth zoom, bounce on launch, window attention indicators, and smoke poof animations when unpinning.
- **Sub-Second Instant Boot:** 0.74s instantaneous launch with asynchronous compositor handshake.

---

## 2. Quick Start & Interface Layout

### First-Run Onboarding (`WayPlank Classic` vs. `WayPlank Explorer`) & Legacy Plank Migration
When WayPlank starts for the very first time (when `~/.config/wayplank/dock1/launchers` — or `%LOCALAPPDATA%\wayplank\dock1\launchers` on Windows — is created and `onboarding-done` does not yet exist):
- **100% Read-Only Migration from Legacy `~/.config/plank` *(Linux & FreeBSD)***: If an existing `~/.config/plank/dock1/launchers` directory is detected, WayPlank copies all compatible `.dockitem` launchers, user folders, and supported docklets into `~/.config/wayplank/dock1/launchers` and preserves your compatible GSettings preferences **without ever modifying, moving, or deleting anything inside `~/.config/plank`**, ensuring full dual-session compatibility if you also log into an X11 session running legacy Plank.
- **Interactive First-Run Choice (`FirstRunWindow`)**: A centered welcome window lets you choose how to initialize your dock (100% non-destructively—neither option ever deletes existing user launchers or folders):
  1. **🏛️ WayPlank Classic** (*"Start classical near old Plank and discover at your pace"*): Keeps your dock minimal in Free Mode (`CategorizeItems = false`, `AnchorAlwaysLeft = false`, `DockletAccordionMode = 0`, `PinnedAccordionMode = 0`) with your existing/migrated launchers and folders (or core pinned apps + Trash on a fresh install) without auto-adding category folders or accordion drawers.
  2. **🚀 WayPlank Explorer** (*"Start modern with all new features in the best experience spot"*): Preserves all existing items and adds the 4 Smart Application Folder Drawers (`Internet`, `Office`, `Media`, `Games/Utilities`), System Tray in compact **`Popup 2×2`** mode (`TrayMode = 2`, auto-hidden when 0 tray icons are active), System Tray Docklets with Smart Docklet Accordion (`Top Most Used`, `N = 1`), Smart Pinned Apps Accordion (`Top Most Used`, `N = 6`), WayPlank Always on Left, and Multi-Window Preview Cards (`CategorizeItems = true`, `AnchorAlwaysLeft = true`, `DockletsOnRight = true`, `DockletAccordionMode = 2`, `DockletAccordionCount = 1`, `PinnedAccordionMode = 2`, `PinnedAccordionCount = 6`, `ShowWindowCards = true`, `TrayMode = 2`).

![WayPlank First-Run Onboarding (Classic vs Explorer)](images/first-run-onboarding.png)

When running in **WayPlank Explorer** (or Categorized Mode), the dock is arranged into clean, logical visual sections separated by dynamic dividers (**Default System Tray Layout — `Docklets on Right = ON`**):

```mermaid
flowchart LR
    F["📁 Folders (Internet, Office, Media, Games)"] --- P["🌐 Pinned Apps (Browser, Files, Terminal, Editor + ›| / «|)"]
    P --- O["📝 Open Apps (Running Windows)"]
    O --- D["🎛️ Docklets (Desktop, Volume, Preferences... + ›| / «|)"]
    D --- T["🗑️ Trash"]
```

In **Preferences → Apps & Layout**, you can also place the **Docklets** group on the left after Folders (`Docklets on Right = OFF`) or anchor the **WayPlank** icon permanently at the far left (`WayPlank Always Left`):

```mermaid
flowchart LR
    W["⚙️ WayPlank"] --- F["📁 Folders (Internet, Office, Media)"]
    F --- D["🎛️ Docklets (Clock, Volume, Battery, DND... + ›| / «|)"]
    D --- P["🌐 Pinned Apps (Browser, Files, Terminal + ›| / «|)"]
    P --- O["📝 Open Apps (Running Windows)"]
    O --- T["🗑️ Trash"]
```

- **WayPlank Far-Left Anchor (Optional — `WayPlank Always Left`):** Keeps the WayPlank icon fixed at position `0` on the far left with its own vertical separator (paired via `MONLMIP Rank 1` and a persistent SR latch in `~/.config/wayplank/latch-state.ini` with `System Menu Access = Dedicated Icon`).
- **Folders (Left):** Categorized application menus for fast access to your software library.
- **Pinned Applications & Smart Pinned Accordion (`›|` / `«|`):** Direct single-click access to your pinned daily tools (with optional **Auto-Fit Capacity** or **Top Most Used** (`1..20`, default `6`) frecency collapsing onto a half-slot separator-chevron expander `›|` / `«|`) followed immediately by temporary running windows (`[Pinned Apps] ›| [Open Apps]`), keeping drag-to-pin and drag-to-unpin across their separator 100% seamless in both layouts.
- **Docklets (Default on Right — Configurable Left or Right with Smart `Accordion (Docklets)` `›|` / `«|`):** Interactive system widgets with full symmetric accordion modes (**Off**, **Auto-Fit Capacity**, or **Top Most Used** `1..14`, default `1`) ranked by live usage with outer-edge tie-break (collapsing onto the rightmost docklet when on the right, and onto the leftmost docklet when on the left), placed by default on the right immediately before the Trash (`Docklets on Right = ON`, System Tray style) or on the left after Folders (`Docklets on Right = OFF`).
- **Trash (Far-Right Anchor — `Show Trash`):** Anchored permanently at the far end of the dock (toggled via **Show Trash** at the bottom-center of **Preferences → Docklets**).

### Multi-Window Navigation & Cairo Preview Cards
Starting in **v0.6.2.3**, WayPlank provides modern elevated Cairo preview cards when clicking applications with multiple open windows (while hovering displays the application tooltip):
- **Live Compositor Thumbnails**:
  - Under **KDE Plasma 6 (KWin)** (Linux & FreeBSD), live window previews are captured via `org.kde.KWin.ScreenShot2` D-Bus IPC.
  - Under **GNOME Shell (Mutter)** (Linux & FreeBSD), live window previews are captured via the companion `wayplank-bridge@wayplank.org` extension (`org.wayplank.GnomeBridge.CaptureWindow` ➔ `/dev/shm/wayplank_thumb_*.png`).
  - Under **Windows (`7 ⟷ 11+`)**, live window previews are captured off-thread at 60 FPS via `PrintWindow(PW_RENDERFULLCONTENT)` with `BitBlt` fallback.
  - Under **Labwc / wlroots (`0.20+`)** (Linux & FreeBSD), live window previews are captured natively on demand via Wayland `ext-image-copy-capture-v1` + `ext-foreign-toplevel-list-v1` (`WlrootsThumbnailService`, Issue `#43`); older wlroots compositors (`< 0.20`) automatically degrade to clean high-DPI fallback cards showing the application icon, live window title, and interactive action controls.
- **Card Controls**:
  - **Left-Click Card**: Activates and raises the target window to the foreground (`WindowManager.activate()`).
  - **Close Button (X)** or **Middle-Click**: Closes that specific window instance directly (`WindowManager.close_window()`).
- **Preferences Toggle**:
  - In **Preferences → Behaviour**, you can toggle **Window Preview Cards** between visual window preview cards and classic cyclic window switching, and enable capability-driven **Workspace Only** filtering on **KWin**, **Mutter**, and **Windows 10/11+** (`IVirtualDesktopManager`, automatically disabled with an explanatory tooltip on **Labwc** and **Windows 7/8**).
- **Recent Files Jump List**:
  - Right-clicking compatible applications reveals a "Recent Files" submenu powered by FreeDesktop `Gtk.RecentManager` on Linux/FreeBSD and native COM `IApplicationDocumentLists` (Taskbar Jump Lists) on Windows, allowing one-click reopening of recently accessed documents.

---

## 3. Preferences Complete Visual Reference (Dock Chooser, Global vs. Per-Dock & All 4 Tabs)

WayPlank's Preferences dialog is organized into **4 dedicated tabs** (**Appearance**, **Behaviour**, **Apps & Layout**, and **Docklets**) plus an automatic **Multi-Dock Chooser Bar** at the top whenever you run more than one dock (`dock1`–`dock4`).

### Multi-Dock Chooser Bar (`Dock 1` – `Dock 4`)
When you open a second dock via right-click **`Open Dock...`**, a full-width **Dock Selector** bar appears at the top of Preferences so you can switch live between `Dock 1`, `Dock 2`, `Dock 3`, and `Dock 4` without closing the window:
- **Dock Selector Dropdown:** Shows each active dock with its screen and edge (e.g. `Dock 1 — Screen 1 — Bottom`, `Dock 2 — Screen 1 — Right`). Selecting any dock immediately reloads all Per-Dock controls for that dock while keeping your current tab open. *(Automatically hidden on the **Behaviour** tab because every setting on Behaviour is 100% Global.)*
- **Visual Per-Dock Scope Indicator (`●`):** Whenever 2 or more docks are active, every Per-Dock label on **Appearance**, **Apps & Layout**, and **Docklets** displays a subtle blue dot (`●`) paired with a one-line legend under the dropdown (`● Applies only to Dock X — Unmarked settings apply to all docks`); unmarked settings apply globally to all docks. With a single dock, the dot and legend hide automatically.
- **Collision-Aware Placement:** Edges/monitors already occupied by another active dock are automatically greyed out and labeled with the occupying dock's name (e.g. `Bottom (Dock1)`) so two docks can never collide on the same `(Screen, Edge)`.
- **Secondary Dock Lifecycle Buttons (bottom-left on `Dock 2`–`Dock 4`):**
  - **`Close This Dock`:** Hides the secondary dock (`Enabled=false`) while preserving all its pinned apps, folders, and docklets on disk for later reopening.
  - **`Delete This Dock...`:** Permanently deletes the secondary dock and its configuration folder (`Dock 1` is permanently protected against accidental deletion).

### What Is Global vs. What Is Per-Dock?
Because **Appearance**, **Apps & Layout**, and **Docklets** show shared and per-dock controls cleanly side-by-side, WayPlank marks Per-Dock controls with a blue dot (`●`) whenever 2+ docks are active (and automatically hides the dock selector bar on **Behaviour**, which is **100% Global**). The exact architectural split (`DockPreferences.is_per_dock_property()`) follows a clean daily-use rule — **edge placement and dock contents are Per-Dock**, while **all Behaviour, sizing, theme, and animations remain Global**:

| Scope | Settings | Practical Effect |
| :--- | :--- | :--- |
| **Per-Dock (`●`)** *(Independent for `Dock 1`–`Dock 4`, persisted in `[MultiDock]` + `[Dock2]`–`[Dock4]`)* | **Position** (`Bottom`/`Top`/`Left`/`Right`), **Monitor** (`On Primary Display` / pinned display), **Alignment**, **Offset**, **Icon Alignment**, **Pinned Items / Folders / Docklets / Show Trash** (`dock-items`, `free-dock-items`, `categorized-dock-items`), **Accordion (Pinned / All) Mode & Count**, **Accordion (Docklets) Mode & Count**, **System Tray (`Off` / `Inline` / `Popup 2×2`)**, and **Dock Enabled/Disabled slot** | Changing any of these affects **only** the dock currently selected in the Dock Chooser bar. Example: keep `Dock 1` centered at the bottom with `Popup 2×2` Tray and `Dock 2` panel-filled on the top/right as a dedicated Inline Tray/Docklets bar! |
| **Global** *(Auto-Synced Across ALL Active Docks)* | **Entire Behaviour tab** (**Hide Dock / Hide Mode / Delays / Pressure Reveal**, **Reserve Screen Space**, **Icon Zoom & Zoom Percent**, **Anticipate Icon Zoom**, **Lock Icons**, **Start on Login**, all **4 Icons Visual Effects & Effect Duration**), **Theme**, **Icon Size (`24px..128px`)**, **Scroll on Overflow**, **Icon Tooltips**, **Preferences & System Menu**, **WayPlank Always Left**, **Click Behavior**, **Window Preview Cards**, **Restore Minimized**, **Show Unpinned** *(locked OFF on `Dock 2–4`)*, **Workspace Only**, **Show Running / Attention Indicators**, **Categorize Items**, **Collapse Delay**, **Click to Expand/Compress**, **Docklets on Right**, and **Tray Icon Size (%)** | Changing any of these updates every active dock (`dock1`–`dock4`) together so your desktop keeps one cohesive visual identity, uniform icon sizing, and a single predictable `Reserve Screen Space` ↔ `Hide Dock`/`Icon Zoom` SR Flip-Flop. |

---

### Tab 1: Appearance (Every Control Explained)

![WayPlank Preferences — Appearance Tab](images/preferences-appearance.png)

- **Theme** *(Global)* + **`+` (Install Theme)** + **Trash (Delete Theme)** + **`🌙` / `☀️` (One-Shot Dark / Light Switch):** Selects one of the 6 embedded themes (`Default`, `Arian Theme Light/Dark`, `IFtiger Theme Light/Dark`, `Transparent`) or any installed user theme. Click **`+`** to install `.zip`, `.tar.gz`, `.tar.xz`, `.tar.bz2`, or `.theme` archives (including multi-theme packs); click the **Trash** icon to delete a user-installed theme (built-in themes are protected). Click the compact **`🌙` / `☀️`** button for a one-click global flip of all active docks and WayPlank custom surfaces (Folder Drawers, Tray Popup, tooltips, preview cards, atlases) between Light and Dark without locking out future OS theme sync *(by design, native GTK windows such as Preferences and right-click `Gtk.Menu` context menus continue following the desktop OS GTK theme)*.
- **Position** *(Per-Dock)*: Places the selected dock on `Bottom`, `Top`, `Left`, or `Right`.
- **On Primary Display** + **Monitor Dropdown** *(Per-Dock)*: When ON, automatically tracks the desktop's primary display in real time (KWin, Mutter, Windows); turn OFF to pin the dock to a specific monitor connector. *(On Labwc/wlroots, Honest UI disables `On Primary Display` and keeps the monitor dropdown directly active.)*
- **Alignment** + **Offset (`-100%..+100%`)** *(Per-Dock)*: Anchors the selected dock to `Center`, `Start`, `End`, or `Fill` (panel-width bar) along its edge, with fine percentage offset.
- **Icon Alignment** *(Per-Dock)*: Active when Alignment is set to `Fill` — aligns icons `Center`, `Start`, or `End` inside the full-edge bar.
- **Icon Size (`24px..128px`)** *(Global)*: Sets base icon size across all active docks. If the chosen size exceeds the physical monitor width/height, the slider turns into a **redline gradient with a red teardrop marker** and shows `"⚠️ Limited to XXpx by screen space (auto-shrunk)"`.
- **Scroll on Overflow** *(Global)*: When icons exceed screen width/height, enables smooth mouse-wheel panning along the dock instead of shrinking icons.
- **Icon Tooltips** *(Global)*: Toggles floating name tooltips (`HoverWindow`) on icon hover.
- **Preferences & System Menu (`1..4`)** *(Global)*: Controls where the WayPlank system menu appears (`Docklets Only`, `Docklets Only with fallback`, `All Icons integrated`, or `Dedicated Icon on dock`).
- **WayPlank Always Left** *(Global)*: Pins the WayPlank icon permanently at slot `0` (far left) with its own vertical separator (`MONLMIP Rank 1` SR latch with Mode 4).
- **Show Trash** *(Per-Dock)*: Toggles the permanent far-right Trash icon (`docklet://trash`) on the selected dock.

---

### Tab 2: Behaviour & 4-Card Icons Visual Effects *(100% Global — Applies to All Docks)*

![WayPlank Preferences — Behaviour Tab](images/preferences-behaviour.png)

- **Hide Dock** *(Global)* + **Hide Mode** *(Global)*: Enables auto-hiding across active docks using `Intellihide` (dodges overlapping active app family), `Autohide` (always hides on pointer leave), `Dodge Maximized`, `Window Dodge` (dodges any overlapping window), or `Dodge Active`. *(Clickable SR Flip-Flop: enabling Hide Dock automatically clears `Reserve Screen Space`.)*
- **Hide Delay (ms)** & **Unhide Delay (ms)** *(Global)*: Fine-tune hide/reveal timing (`0–2500 ms`).
- **Pressure Reveal** *(Global)*: When ON, requires hitting the `1 px` physical screen edge to reveal a hidden dock (prevents accidental triggers near screen edges or between monitors); when OFF, uses a `10 px` hover strip.
- **Reserve Screen Space** *(Global)*: Converts active docks into stationary Panel Mode bars reserving exclusive screen struts so maximized windows stop flush against each dock. *(Clickable SR Flip-Flop: saves your current `Hide Dock` mode and `Icon Zoom` state in `[LatchState]` inside `latch-state.ini`, turns both off while active, and restores both when turned OFF.)*
- **Icon Zoom** + **Zoom Percent (`100%..200%`)** *(Global)*: Enables smooth parabolic hover magnification uniformly across all active docks. *(Clickable SR Flip-Flop with `Reserve Screen Space`.)*
- **Anticipate Icon Zoom** *(Global)*: When ON, begins magnifying icons as the pointer approaches above the dock (classic Plank feel); when OFF, clamps the input mask strictly to the visible dock pill until an icon is hovered (100% click passthrough to underlying editor scrollbars/windows).
- **Lock Icons** *(Global)*: Locks every icon against accidental drag-off removal, reordering, renaming, or `Keep Always Visible` edits.
- **Start on Login** *(Global)*: Registers/unregisters WayPlank autostart (`~/.config/autostart/wayplank.desktop` with KDE `ScreenShot2` D-Bus whitelist on Linux/FreeBSD, or `HKCU\...\Run` on Windows).
- **Icons Visual Effects (Homogeneous 4-Card Bar — 35 Styles) & Effect Duration (`300–1500 ms`)** *(Global)*:
  1. **Launch Effect (9 styles):** `Bounce`, `Elastic`, `Pulse`, `Spring`, `Ripple`, `Flip`, `Swing`, `Flash`, `None`.
  2. **Focused App (8 styles):** `Classic Box`, `Icon Glow`, `Spotlight`, `Rounded Card`, `Accent Bar`, `Rim Halo`, `Floor Reflection`, `None`.
  3. **Add Effect (9 constructive arrival styles):** `Poof Appear`, `Grow & Fade`, `Unwind Spin`, `Shard Assemble`, `Materialize`, `3D Flip In`, `Pulse Converge`, `Pixel Assemble`, `None` — rendered live at 60 FPS inside the zoomed dock slot on explicit pin/drop actions.
  4. **Remove Effect (9 styles):** `Poof Cloud`, `Shrink & Fade`, `Implode Spin`, `Shatter Burst`, `Vaporize`, `3D Tumble`, `Shockwave`, `Pixel Dissolve`, `None`.
  - **Effect Duration:** Unified `300–1500 ms` speed slider (default `600 ms`; automatically hidden when all four choosers are set to `None`).

---

### Tab 3: Apps & Layout (Window Management & Smart Accordions)

![WayPlank Preferences — Apps & Layout Tab](images/preferences-apps-layout.png)

- **Click Behavior** *(Global)*: Choose how clicking a running app behaves — `Smart: Focus, toggle or cycle windows` (focuses unfocused app, minimizes active single window, or opens cards/cycles multi-window), `Focus or Cycle` (never minimizes), or `Cycle Windows`.
- **Window Preview Cards** *(Global)*: Toggles live floating Cairo preview cards (`WindowCardsWindow`) when clicking multi-window applications.
- **Restore Minimized** *(Global)*: Automatically unminimizes minimized windows when clicking their dock icon.
- **Show Unpinned** *(Global — `Dock 1` Exclusive)*: Shows temporary icons for running unpinned apps on `Dock 1` (automatically locked OFF on `Dock 2`–`Dock 4` to prevent duplicate running icons).
- **Workspace Only** *(Global)*: Filters running dots and window lists strictly to the active virtual desktop (supported on KWin, Mutter, and Windows 10/11+; gracefully disabled with tooltip on Labwc and Windows 7/8).
- **Show Running** & **Show Attention** *(Global)*: Toggle running-app indicator dots and urgent-attention animations/badges.
- **Categorize Items** *(Global)* + **`Align by Type` Button**: When ON, automatically separates `[Folders] | [Pinned Apps] | [Running Apps] | [Docklets] | [Tray] | [Trash]`. When OFF (**Free Mode**), unlocks the one-shot **`Align by Type`** sort button while allowing arbitrary manual icon ordering.
- **Accordion (Pinned / All)** *(Per-Dock)* + **Count (`1..20`)**: `Off`, `Auto-Fit Capacity`, or `Top Most Used` ranked by frecency (manages pinned apps in Categorized Mode, or ALL items in Free Mode).
- **Accordion (Docklets)** *(Per-Dock)* + **Count (`1..14`)**: `Off`, `Auto-Fit Capacity`, or `Top Most Used` for the Docklets group in Categorized Mode (greys out as `Accordion (N/A)` in Free Mode).
- **Collapse Delay (`0.5s..20.0s`)** *(Global)*: Timeout before hover-expanded accordions auto-collapse after the pointer leaves the dock (greyed out when `Click to Expand/Compress` is ON).
- **Click to Expand/Compress** *(Global)*: Switches accordions between **Hover-to-expand + timeout collapse** (`OFF`) and **Pure manual click toggle with reboot-persistent latch memory** (`ON`).
- **Docklets on Right** *(Global)*: Anchors the Docklets group on the right before Trash (`ON`, System Tray style) or on the left after Folders (`OFF`).

---

### Tab 4: Docklets (`8×2` Grid & System Tray)

![WayPlank Preferences — Docklets Tab](images/preferences-docklets.png)

- **Symmetrical `8×2` = 16 Built-in Docklets Grid** *(Per-Dock — adds/removes docklets on the selected dock)*: One-click switches for `CPU & RAM Monitor`, `Do Not Disturb`, `Analog Clock`, `Show Desktop`, `Digital Clock`, `Media Player`, `Battery Monitor`, `Volume Control`, `Screenshot`, `Session / Power`, `Screen Brightness`, `Removable Drives`, `Weather Forecast`, `Network / Wi-Fi`, `Applications Menu`, and `World Clock`.
- **System Tray** *(Per-Dock — `Off` / `Inline` / `Popup 2×2`)* + **Size (%) (`50%..100%`)** *(Global, shown only in `Inline` mode)*: Choose between **`Off`**, **`Inline`** (classic side-by-side tray icons in the rightmost `[Tray]` zone with compact scaling slider), or **`Popup 2×2`** (a single live 2×2 mosaic tile matching Folder Drawer aesthetics that opens a vertical icon + name floating popup across all 4 screen edges). Works via native `StatusNotifierItem` + `DBusMenu` on Linux/FreeBSD and `Win32TrayBus` on Windows.

---

## 4. Folder Launchers (App Drawer Menus)

Folder Launchers provide a clean way to organize dozens of applications into compact menus directly on your dock.

### How Folder Launchers Work
When a dock item points to a directory (e.g., `Launcher=file:///path/to/directory` on Linux/FreeBSD or `Launcher=file:///C:/Users/...` on Windows), WayPlank treats it as an application drawer. Clicking on it opens a menu displaying all `.desktop` applications (Linux/FreeBSD), `.lnk`/`.exe` shortcuts (Windows), web link shortcuts (`Type=Link` / `.url`, rendered with their real title and icon and launched directly in the browser), and files found inside that folder. Monochrome alpha-silhouette icons inside both the 2×2 folder mosaic, custom folder icon overrides, and popup rows automatically adapt contrast across Light and Dark themes.

### Default First-Run Folders
When WayPlank starts for the first time without an existing configuration, it automatically creates and populates four core folders under `~/.config/wayplank/folders/` *(Windows: `%LOCALAPPDATA%\wayplank\folders\`)*:

1. **`Internet`**: Web browsers (Chrome, Firefox, Brave), email clients, messengers (Telegram, Discord), and network tools.
2. **`Office`**: Productivity suites (LibreOffice), text editors, calculators, document viewers, and IDEs.
3. **`Media`**: Media players (VLC, Totem), graphics software (GIMP, Inkscape), audio streamers (Spotify), and video recorders.
4. **`Games`**: Game launchers (Steam, Lutris, Heroic), emulators, and games (falls back to `Utilities` if no games are detected on the system).

### Creating Custom Folders
You can create or pin as many custom folder drawers as you like — no terminal required:

1. **Drag & Drop Any Existing Folder Directly Onto the Dock (Fastest):** Drag **any folder** from your Desktop or file manager onto the dock background or between icons — WayPlank immediately creates a corresponding `.dockitem` and adds it as an interactive **Folder Drawer** inside the `[Folders]` zone! *(Dropping a folder directly onto a compatible app icon such as Dolphin, Kate, or VS Code opens the folder in that application instead.)*
2. **Right-Click System Menu → `Add Folder...`:** Right-click the WayPlank icon (or `Ctrl + Right-Click` anywhere on the dock) and select **`Add Folder...`** to pick an existing folder or create a new one graphically.
3. *(Optional)* **Managed WayPlank Folders Directory:** You can also keep dedicated app-drawer directories under `~/.config/wayplank/folders/` *(Windows: `%LOCALAPPDATA%\wayplank\folders\`)* — e.g. `mkdir -p ~/.config/wayplank/folders/"My Tools"` on Linux/FreeBSD or `mkdir "%LOCALAPPDATA%\wayplank\folders\My Tools"` / File Explorer *New Folder* on Windows — and drag them onto the dock.

### Adding and Managing Applications
To add applications, subfolders, or files to a folder drawer:
- **Via Direct Drag & Drop (Onto Folder Icon or Open Popup):** Drag any `.desktop`/`.lnk` launcher, **running unpinned dock app**, subfolder, or file directly onto a pinned folder icon on the dock—**or directly onto its open `FolderMenuWindow` popup menu**—or use right-click **`Move to Folder`** / **`Move to Dock`**. WayPlank updates the folder live without restarting, and any application pinned inside a folder automatically suppresses duplicate unpinned running icons across all active docks (`dock1`–`dock4`).
- **Via File Manager:** Navigate to `/usr/share/applications/` or `~/.local/share/applications/` on Linux/FreeBSD (or Start Menu `.lnk` shortcuts / `Win + R` → `shell:AppsFolder` → *Create shortcut* on Windows) and copy or symlink shortcuts into your folder directory (`~/.config/wayplank/folders/<FolderName>/` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\folders\<FolderName>\` on Windows).

### Folder Running Dots & Wheel Window Cycling
Starting in **v0.6.2.3**, Folder Drawers are fully integrated with WayPlank's native window manager:
- **Running Indicator Dots**: When one or more applications contained inside a folder drawer are currently running on your desktop, an active running indicator dot automatically appears under that folder's dock icon and next to the matching row inside the popup.
- **Mouse Wheel Window Focus Cycling**: You do not even need to open the folder drawer to switch between running documents! Scrolling your mouse wheel while hovering over the folder drawer icon dynamically cycles focus through all open window instances of applications stored inside that folder.

### Renaming Shortcuts (`Rename Shortcut...` — Non-Destructive)
You can assign a custom display name to any pinned application launcher on the dock or inside any folder drawer without modifying the underlying system `.desktop` or `.lnk` file:
1. **Right-click** any pinned dock icon or folder drawer item and choose **Rename Shortcut...** *(respects `Lock Icons`)*.
2. Enter your preferred label (the dialog shows the original default name as a hint, and lets you override even profile-formatted labels such as `Edge:Profile 1` → `Microsoft Edge`) or click **Reset Default** to revert.
3. Custom names are persisted non-destructively in `launcher-names.ini`, update open folder menus live, and automatically follow the shortcut when moved between the dock and a folder (`Move to Folder` ↔ `Move to Dock`).

### Customizing Icons (Launchers, Folders & Docklets)
WayPlank provides an integrated, one-click icon personalization system directly from the dock:
1. **Right-click** on any application launcher, folder drawer, or docklet (`Preferences`, `Show Desktop`, `Session`, `Screenshot`, `Ejector`).
2. Select **Change Icon...** from the context menu.
3. The interactive **Icon Chooser** dialog will open:
   - **Live Theme Search:** Instant filtering across all 20,000+ icons in your active desktop theme.
   - **Browse File:** Select any custom image file (PNG, SVG, ICO, JPG) from your disk.
   - **Restore Default:** Reverts the item to its factory appearance.
4. Click **Apply** to update the icon immediately with zero restart needed.

> 💡 **Technical Note:**
> - **Application launchers:** Custom icons are stored non-destructively in **`launcher-icons.ini`** (`~/.config/wayplank/launcher-icons.ini` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\launcher-icons.ini` on Windows) without ever modifying system `.desktop` or `.lnk` files or breaking Plank migration, and follow the launcher automatically between the dock and folder drawers.
> - **Folder drawers:** Custom icons are persisted in the folder's `.dockitem` (`CustomIcon=`) across **all 3 OSes** (`~/.config/wayplank/dock<1..4>/launchers/*.dockitem` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\dock<1..4>\launchers\*.dockitem` on Windows), with optional native GIO `metadata::custom-icon` sync on Linux/FreeBSD (Nautilus/Dolphin).
> - **Docklets:** Custom icon overrides are persisted in the docklet's `.dockitem` (`DockletIcon=`) on all 3 OSes.
>
> 🔄 **Theme Switching Resiliency:** When switching desktop icon themes, if an icon customized for a folder drawer does not exist in the new theme, WayPlank automatically restores the item to its default folder presentation (with 4-item card preview and folder styling), preventing missing/blank icon cards. Empty folder drawers also display a centered folder glyph so they are never rendered blank.

---

## 5. Built-in Docklets, System Tray & Accordion Mode

WayPlank includes **18 built-in docklets** (a symmetrical **8×2 = 16** grid in **Preferences → Docklets** plus Trash and Preferences) that provide live system controls, application launching, world timezones, and status indicators.

### Complete List of 18 Built-in Docklets

| Docklet URI | Description |
| :--- | :--- |
| `docklet://applications` | Classic categorized Applications Menu launcher (11 translated categories, lazy submenu population, Windows category parity, and embedded vector icon fallbacks). |
| `docklet://worldclock` | Interactive **World Clock & Unified Physical-Political Solar Map** (`100%` Zone 1 Core): live Cairo globe icon with real-time day/night shading, multi-timezone hover tooltip, and a **`2×` overzone offscreen-cached world map** with embedded **NASA SRTM `1080×540` 3D NW hillshade**, **`10,229` motorways & highways (`A`/`E`/`I`/`SS`) + `4,097` route shields**, rivers & lakes, permanent disk-cached **adaptive `90m` DEM**, **`Relief` & `A/SS` toggles**, **real-time solar Day/Night terminator + NOAA sunrise/sunset**, **491 embedded offline cities** + **multi-server online geocoding (`Open-Meteo → Photon → Nominatim`)**, automatic cross-OS DST (Linux/FreeBSD IANA + Windows Registry), live day/night mini analog clocks, instant search, click-to-copy, and `world-clocks.ini` persistence (`~/.config/wayplank/world-clocks.ini` · Windows: `%LOCALAPPDATA%\wayplank\world-clocks.ini`). |
| `docklet://trash` | Trash can indicator with fill status, empty action, and drag-to-delete (FreeDesktop Trash on Linux/FreeBSD; native Windows Recycle Bin `$Recycle.Bin` + `SHQueryRecycleBinW` on Windows). |
| `docklet://desktop` | Show/Hide Desktop toggle (minimizes or unminimizes all windows). |
| `docklet://preferences` | One-click access to WayPlank Preferences dialog. |
| `docklet://dnd` (or `docklet://donotdisturb`) | One-click toggle for desktop notification silencing (Do Not Disturb) with native integration across Linux/FreeBSD (FreeDesktop / Plasma / GNOME / Mako / Dunst) and Windows 10/11+ (Focus Assist / `IQuietHoursSettings` + WNF push) and dynamic active/silenced bell icon indicators. |
| `docklet://network` | Priority multi-interface network monitor (`Wi-Fi → Physical Ethernet → Virtual`) with 4-arc Wi-Fi signal icons, live 1s `↓ RX / ↑ TX` throughput menu, per-interface & Copy-All IP actions, and quick launch to network settings. |
| `docklet://volume` | Audio volume level with scroll-to-adjust and mute toggle (PipeWire/PulseAudio/ALSA on Linux, PipeWire/PulseAudio/OSS `/dev/mixer*` on FreeBSD, CoreAudio on Windows). |
| `docklet://brightness` | Multi-monitor hardware screen brightness control with scroll-to-adjust (KWin DRM / sysfs / DDC/CI on Linux, `<sys/backlight.h>` / ACPI / DDC/CI on FreeBSD, 4-tier WMI / `\\.\LCD` / `DXVA2` / `VCP 0x10` on Windows). |
| `docklet://battery` | Battery charge percentage and charging status for laptops. |
| `docklet://cpu` | Real-time Global System Pressure monitor (CPU, RAM with OpenZFS ARC accounting on FreeBSD, and Disk I/O). |
| `docklet://weather` | Real-time weather conditions and temperature. |
| `docklet://clock` | Classic analog clock showing system time. |
| `docklet://digital-clock` | Digital 12h/24h time display. |
| `docklet://mpris` | Media player controller (Play/Pause, Next, Previous track via MPRIS2 on Linux/FreeBSD and WinRT GSMTC on Windows). |
| `docklet://screenshot` | Instant desktop screen capture utility (full screen, active window, or region) with automatic multi-dock concealment (`alpha = 0` during capture across `dock1`–`dock4` and hover tooltips, restoring to `alpha = 1` immediately afterward without disrupting window layout or struts). |
| `docklet://session` | 3×3 Session & Power center (Lock Screen, Switch User, Log Out, Suspend, Hibernate, Hybrid Sleep, Restart, UEFI / BIOS firmware setup, Shut Down) with automatic capability detection (`systemd-logind` on Linux, `ConsoleKit2`/`acpiconf`/`shutdown` on FreeBSD, `PowrProf`/`ExitWindowsEx` on Windows). |
| `docklet://ejector` | Safe removal and unmounting of removable USB drives and volumes. |

### Interactive Solar World Clock (`docklet://worldclock`)
Clicking the **World Clock** docklet opens the unified **Conformal Web Mercator (`EPSG:3857`) Physical-Political Solar Atlas** with live day/night terminator, offline NOAA sunrise/sunset, 491 embedded offline cities + online geocoding (`Open-Meteo → Photon → Nominatim`), automatic cross-OS DST (displaying **`(DST)`** next to `UTC±X` whenever daylight saving time is active), mini analog day/night clocks, click-to-copy time buttons, and `world-clocks.ini` persistence (`~/.config/wayplank/world-clocks.ini` · Windows: `%LOCALAPPDATA%\wayplank\world-clocks.ini`):
- **Safe One-Shot `📍 Pin on Map`, Zoom-Preserving `⌂` Home & Selected-Only Map Pins:** By default, the map is in **Explore Mode** (drag to pan, scroll/pinch to zoom, **`⌂`** or double-click centers on your Home city without changing your current zoom level) so accidental clicks never modify your clock list. Toggle **`📍 Pin on Map`** (cursor turns into a crosshair; press **`Esc`** to disarm) and click any city or town on the map to pin it; the button disarms automatically after picking. Only your selected cities appear as pins on the map (no unselected phantom OS-timezone pin), with an automatic emerald **`🏠`** badge marking your local-timezone city.
- **1 City per IANA Timezone (Zero DST Ambiguity):** Because every place sharing an IANA zone (e.g. `Europe/Rome`) follows the exact same clock and DST rules year-round, adding a new city in the same IANA zone (e.g. picking Florence or Rosignano while Rome is listed) replaces the previous city **in-place** on the same row and smoothly scrolls new additions into view — while cities in distinct IANA zones (such as `Europe/Paris`, `Europe/Berlin`, `Africa/Lagos`, or `America/Phoenix`) stay completely independent.

![WayPlank Interactive Solar World Clock Atlas](images/world-clock-atlas.png)

### Choosing Docklet Position (Left vs. Right System Tray Style)
WayPlank lets you choose where the **Docklets** category block is positioned on the dock (**Preferences → Apps & Layout**):
- **System Tray Position (`Docklets on Right = ON`, Default)**: Moves the entire Docklets group (Clock, Volume, Battery, CPU/RAM, Brightness, Network, Weather, Do Not Disturb, etc.) to the right side of the dock immediately before the Trash (`[Folders] | [Pinned Apps] | [Running Apps] | [Docklets] | [Trash]`), mimicking a traditional desktop system tray while keeping Folders and Applications on the left. When Accordion Mode is active with `Docklets on Right = ON`, the accordion collapses symmetrically onto the **rightmost** docklet icon.
- **Left Position (`Docklets on Right = OFF`)**: Places the Docklets group on the left side immediately after Folder Drawers and before Pinned Applications (`[Folders] | [Docklets] | [Pinned Apps] | [Running Apps] | [Trash]`), collapsing the accordion onto the **leftmost** docklet icon.
- **Symmetric Left & Right Edge Anchors (`WayPlank Always Left` & `Show Trash`)**: In **Preferences → Apps & Layout**, you can toggle **WayPlank Always Left** (pinning the WayPlank icon at position `0` on the far left with its own separator, backed by `MONLMIP Rank 1` and a persistent SR latch in `latch-state.ini` — `~/.config/wayplank/latch-state.ini` on Linux/FreeBSD, `%LOCALAPPDATA%\wayplank\latch-state.ini` on Windows), and at the bottom-center of **Preferences → Docklets** you can toggle **Show Trash** (anchoring the Trash bin at the far right). Even when `Docklets on Right` is enabled alongside `WayPlank Always Left`, the accordion hover/collapse zone strictly bounds only the right-hand Docklets group.

### Accordion Mode (Symmetric Smart Accordions for Pinned Items & Docklets)
In **Preferences → Apps & Layout**, WayPlank provides two **100% symmetric, independent, per-dock** smart accordions that share the unified **`›|` / `«|`** half-slot separator-chevron expander, the **Click to Expand/Compress** switch, and the **Collapse Delay** slider (`0.5s` to `20.0s`, plus **Reset App Usage Counter**), alongside the **Icon Tooltips** switch (`tooltips-enabled` in **Preferences → Behaviour**):

1. **`Accordion (Pinned)` / `Accordion (All)` (`pinned-accordion-mode`: `Off`, `Auto-Fit Capacity`, `Top Most Used` + SpinButton `1..20`, default `6` — Independent Per Dock, Works in Both Categorized & Free Mode)**:
   - **Per-Dock Independence (`dock1`–`dock4`)**: Each dock maintains its own **Mode** and **Top Most Used Count (`1..20`)** (`Dock1..4PinnedAccordionMode` & `Dock1..4PinnedAccordionCount` in `[MultiDock]`), letting you keep more visible icons on your main dock and a compact Top-N on secondary docks.
   - **Auto-Fit Capacity (`1`)**: Automatically calculates how many candidate icons fit cleanly on your monitor without overflowing or shrinking icons, collapsing the least-used overflow items behind the compact half-slot **`›|`** expander.
   - **Top Most Used (`2`)**: Keeps your top N (`pinned-accordion-count`, configurable via the inline numeric SpinButton from `1` to `20`, default `6`, shown only in `Top Most Used` mode) most frequently and recently used items visible on the dock and collapses the rest behind **`›|`**.
   - **Categorized Mode vs. Free Mode**: In **Categorized Mode**, the row is labeled **`Accordion (Pinned)`** and manages pinned applications while **`Accordion (Docklets)`** independently manages docklets. In **Free Mode** (`Categorize Items = OFF`), the label automatically switches to **`Accordion (All)`** (while the second row greys out cleanly as **`Accordion (N/A)`**) and ranks **pinned applications, folder drawers, and docklets together in one unified global pool** behind a single **`›|` / `«|`** expander (with tooltips `Hidden items: N` / `Collapse hidden items`).
2. **`Accordion (Docklets)` / `Accordion (N/A)` (`docklet-accordion-mode`: `Off`, `Auto-Fit Capacity`, `Top Most Used` + SpinButton `1..14`, default `1` — Independent Per Dock, Categorized Mode)**:
   - **Full Feature Symmetry**: Uses the exact same **Off**, **Auto-Fit Capacity**, and **Top Most Used (`1..14`)** engine as `Accordion (Pinned)`—each dock (`dock1`–`dock4`) keeps its own mode and count (`Dock1..4DockletAccordionMode` & `Dock1..4DockletAccordionCount`), with silent backward-compatible migration from legacy `AccordionDocklets` profiles and downgrade-safe mirroring on save.
   - **Usage-Ranked with Classic Outer-Edge Tie-Break**: Ranks active docklets via `AppUsageService` (tracking left/middle/right clicks as well as `3 s` debounced scroll-wheel adjustments on **Volume**, **Brightness**, and **MPRIS**). Ties—and cold starts with zero history—break from the outer anchor edge (rightmost first when `Docklets on Right = ON`, leftmost first when `Docklets on Right = OFF`), matching the classic single-edge docklet anchor when `N = 1`.
   - **Deterministic Coexistence with `Auto-Fit Capacity`**: When both accordions use `Auto-Fit Capacity`, pinned apps compress first and docklets compress only for any remaining overflow in a single deterministic pass with zero oscillation.
   - **Keep Always Visible for Docklets**: Right-clicking any docklet while its accordion is active reveals **Keep Always Visible** (`KeepVisible=true`), exempting that docklet from hiding in both `Auto-Fit Capacity` and `Top Most Used` modes.
3. **Shared Engine, Active Indicator (`›|` / `«|`) & Hover / Click Ergonomics**:
   - **Event-Driven Frecency & Damped-L² Folder Engine (`AppUsageService`)**: Modelled on GNOME Shell's `shell-app-usage.c` (with read-only import of `~/.local/share/gnome-shell/application_state` on GNOME), tracking application launches (+1.0), active focus sessions (≥ 5s threshold ignoring `Alt+Tab` sweeps, up to `+3.0/session`, rescaled to `SCORE_MAX = 100.0`), docklet clicks/scrolls, and folder scores via a **per-app damped Euclidean (L²) norm** over contained apps (`S_apps(F) = √(∑ (0.5^(j-1) s_((j)))²)`, with automatic click-count fallback for pure-file folders) with a 14-day lazy exponential half-life (τ = 14 days) persisted in `app_usage.json` (`~/.local/share/wayplank/app_usage.json` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\app_usage.json` on Windows) and zero background timers. Inspect any icon's live score via `Ctrl + Alt + Shift + Right-Click` ➔ **Print usage score**.
   - **Smart Visibility Exemptions**: Running applications, applications requesting urgent attention, **folders containing running or urgent applications**, `Trash`, `Preferences`, transient unpinned apps, and any app, folder, or docklet with **Keep Always Visible** (`KeepVisible=true`) checked in its right-click context menu are **never** hidden.
   - **Half-Slot Interactive Separator-Expander (`›|` / `«|`), Active Indicator & Fixed `1.0` Zoom**: Both accordions use `PinnedExpanderDockItem` (`›|` when collapsed, `«|` when expanded) with a crisp vertical separator bar on its right edge matching standard dock separators. It occupies **half an icon slot (`0.5` width)**, maintains a **fixed `1.0` scale during icon zoom**, **automatically suppresses any adjacent `SeparatorDockItem` (`|`)** to avoid double spacing, and **remains visible as `›|` even when `0` items are currently hidden** (`Hidden ...: 0`) so you can always see at a glance that the accordion is active (disappearing only when set to `Off`, when the group is empty, or for Docklets in Free Mode).
   - **Hover Mode (`Click to Expand/Compress = OFF`) with Early Manual Close**: Moving the pointer over **any icon in the group** (or over its `›|`) automatically expands that accordion when hidden items exist, and collapses both accordions after **Collapse Delay** when leaving the dock. Clicking **`«|`** while expanded immediately collapses that group ahead of the timeout and suppresses accidental hover re-opening until the pointer leaves that group's zone.
   - **Pure Manual Toggle Mode (`Click to Expand/Compress = ON`) & Independent `latch-state.ini` Memory**: Disables hover-open and auto-collapse timeouts (greying out the **Collapse Delay** row in `Preferences`), turning both `›|` / `«|` items into pure manual click toggles. Each accordion independently remembers its open/closed state across restarts and reboots via `DockletsExpanded` and `PinnedExpanded` in `latch-state.ini` (`~/.config/wayplank/latch-state.ini` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\latch-state.ini` on Windows).
   - **Live Responsiveness, Popups & Drag-and-Drop Retention**: Both accordions remain 100% live while the **Preferences** window is open, stay expanded while context menus, Folder Drawers, Window Preview Cards, Icon Chooser, Weather, Calendar, or Session popups are open, and automatically unfold on zone-matched drag-and-drop.

### System Tray (Per-Dock `Off` / `Inline` / `Popup 2×2` Modes & Compact Scaling)
WayPlank includes a built-in **System Tray** (`TrayMode = 0 Off` by default on Classic, `2 Popup 2×2` by default on **WayPlank Explorer**; zero idle CPU when disabled) configurable independently **per dock (`dock1`–`dock4`)** from **Preferences → Docklets** (Row 10: fixed-width **`Off` / `Inline` / `Popup 2×2`** dropdown, with the **`Size (%): [50..100]`** compact slider visible exclusively in `Inline` mode) or toggled quickly from the right-click **Docklets** submenu (**System Tray**, below the Trash separator):
- **Option A — `Inline` Mode (Dedicated Rightmost `[Tray]` Zone & Accordion):** Live tray icons appear side-by-side in their own `[Tray]` group immediately before Trash in both Categorized and Free Mode (`... | [Docklets] | [Tray] | [Trash]`). Lowering **Size (%)** (`50%`–`100%`) tightens icons and spacing proportionally, mixed docks with >1 icon collapse cleanly behind a dedicated **`›|` / `«|`** tray expander (promoting `NeedsAttention` icons), and tray icons can be reordered inside `[Tray]` via drag-and-drop without ever unpinning them (`can_be_removed = false`).
- **Option B — `Popup 2×2` Mode (Live Mosaic Tile + Vertical Floating Popup):** Replaces individual tray slots with a single crisp **2×2 live mosaic tile** matching Folder Drawer aesthetics (promoting `NeedsAttention` icons to slot #1 with an amber border, auto-hidden on mixed docks when 0 tray icons are active). Left-clicking the tile toggles a Light/Dark theme-synchronized vertical **icon + name** floating popup across all 4 screen edges (`Bottom`/`Top`/`Left`/`Right`) supporting left-click activate, middle-click secondary activate, wheel scroll, and right-click native **`DBusMenu`** context menus.
- **Dedicated Tray-Only Docks & Backward-Compatible Registry:** Dedicated Tray-only secondary docks (e.g. `dock2` with System Tray enabled and zero launchers) survive restarts cleanly. Settings persist per-dock in `Dock1..4TrayMode` mirrored bidirectionally with legacy `ShowTray` / `Dock1..4ShowTray` for silent pre-`V0.8.0` upgrades and downgrade safety.
- **Platform Backends (`ITrayBus`)**:
  - **Linux & FreeBSD (`StatusNotifierHost`)**: Native Freedesktop `StatusNotifierItem` (`org.kde.StatusNotifierWatcher` / `org.kde.StatusNotifierItem`) and `com.canonical.dbusmenu` menus (left-click activate, middle-click secondary activate, wheel scroll, right-click native app menu + WayPlank system menu per `SystemMenuAccess`). Works out of the box with SNI-capable apps (VLC, Telegram, Nextcloud, Discord, OBS, nm-applet, etc.).
  - **Windows (`Win32TrayBus` — Lightweight Background-App Bridge)**: Because Windows keeps `explorer.exe`'s private `Shell_NotifyIcon` notification area closed to third-party docks, WayPlank provides a clean, zero-hack background-app tray bridge reusing `Win32AppSystem` + `Hal.Windows` (zero extra DLLs). It surfaces installed third-party user applications currently running in the background with `0` visible windows (excluding `C:\Windows\*`, `wayplank.exe`, browsers, and OS wrappers); left-click or right-click **Open** launches/activates the application.

### 3×3 Session & Power Control Center
Clicking the **Session / Power** docklet (`docklet://session`) opens a centered **3×3 control center** (9 actions organized into 3 logical rows), also accessible via the docklet's right-click context menu:
- **Row 1 — User Session**:
  - **Lock Screen**: Immediately locks the active desktop session (`org.gnome.ScreenSaver`, `org.freedesktop.ScreenSaver`, `SwitchToGreeter`, `swaylock`/`waylock`/`hyprlock`, or `loginctl lock-sessions` on Linux/FreeBSD; `LockWorkStation` on Windows).
  - **Switch User**: Transitions to the display manager greeter (`org.freedesktop.DisplayManager.Seat.SwitchToGreeter` / `dm-tool` on Linux/FreeBSD; `WTSDisconnectSession` on Windows).
  - **Log Out**: Opens an in-place confirmation view before terminating the active desktop session (`ExitWindowsEx(EWX_LOGOFF)` on Windows).
- **Row 2 — Sleep & Hibernation States**:
  - **Suspend**: Puts the system into low-power RAM sleep (`systemctl suspend` on Linux; `acpiconf -s 3` / `ConsoleKit2` on FreeBSD; `SetSuspendState(FALSE, ...)` via `PowrProf` on Windows).
  - **Hibernate**: Saves the full session state to disk and powers off (`systemctl hibernate` on Linux; `acpiconf -s 4` / `ConsoleKit2` on FreeBSD; `SetSuspendState(TRUE, ...)` on Windows).
  - **Hybrid Sleep**: Saves the session state to disk while entering low-power RAM sleep (`systemctl hybrid-sleep` on Linux; auto-disabled where unsupported), providing instant wake-up with zero data loss if battery power is exhausted.
- **Row 3 — System Reboot, Firmware & Power Off**:
  - **Restart**: Opens an in-place confirmation view before rebooting the operating system.
  - **UEFI / BIOS**: Opens an in-place confirmation view and reboots directly into the motherboard's UEFI / BIOS firmware setup interface (`systemctl reboot --firmware-setup` / `SetRebootToFirmwareSetup` on Linux; `shutdown /r /fw /t 0` on Windows).
  - **Shut Down**: Opens a destructive-styled confirmation view before powering off the machine.
- **Automatic Hardware & OS Capability Detection (`systemd-logind` / `ConsoleKit2` / `PowrProf`)**: When the Session & Power dialog or context menu opens, WayPlank queries the active OS power backend (`org.freedesktop.login1.Manager` on Linux, `ConsoleKit2` / `acpiconf` / `shutdown` on FreeBSD, or `PowrProf` / `ExitWindowsEx` on Windows). If a capability is unavailable on the host machine (for example, when swap hibernation is unconfigured, blocked by Secure Boot kernel lockdown, or running on a legacy non-UEFI system), the corresponding button is automatically disabled (`sensitive = false`) with an explanatory tooltip so an unsupported action can never be triggered accidentally.

### Configuring the Weather Docklet & Interactive Synoptic Weather Map
The Weather docklet (`docklet://weather`) fetches live local meteorological forecasts (`Open-Meteo` with automatic `MET Norway` failover) and includes a full **Interactive Physical & Synoptic Weather Map** (`WeatherMapWindow`, `100%` Zone 1 Core):
1. **Weather Forecast Popup (`Left-Click`) & Chained Window Navigation:**
   - Displays current temperature, high/low, feels-like, humidity, wind, sea-level pressure (`hPa`), localized 3-day cards (linking to Yr.no), a **`🔄 Refresh`** button protected by a **60-second anti-ban cooldown**, and the **`🌍 City Chooser / Weather Map`** button.
   - **Clean Window Chaining & Multi-Dock Single-Instance:** Clicking **`🌍 City Chooser / Weather Map`** inside the 3-day popup automatically closes the 3-day window while opening the Weather Map; closing the Weather Map automatically reopens the 3-day forecast (already synced to any new city chosen on the map). Across multi-dock setups, all docklet windows (`Weather`, `Weather Map`, `World Clock`, `Calendar`, `Session`) remain strictly single-instance — clicking the docklet on another dock raises and focuses the active window rather than spawning duplicates.

![WayPlank 3-Day Weather Forecast Popup](images/weather-forecast-popup.png)

2. **Interactive Synoptic Weather Map (`City Chooser / Weather Map` or Right-Click `Set Location...`):**
   - **Band-Parallel Off-Thread 60 FPS Engine:** Heavy `V5` volumetric satellite cloud rendering (`1440×900` pixels) runs off the GTK main thread across `min(4, CPU cores)` disjoint row-band worker threads (`terrain_overzone_cache` separated from meteo updates + `60 ms` startup coalescing + `< 2 ms` cooperative `BakeCancelToken` exit on close), keeping the WayPlank dock permanently locked at **60 FPS** even while the map is maximized with all layers enabled!

![WayPlank Interactive Weather Map — Radar V5 Satellite IR, Isobars, Wind & 78h Timeline](images/weather-map-radar.png)

![WayPlank Interactive Weather Map — Temperature Layer & Isotherms](images/weather-map-temp.png)
   - **Conformal Web Mercator (`EPSG:3857`) & Offline Physical Atlas:** Embedded offline **NASA SRTM `1080×540` 3D Relief**, **`10,229` motorways/highways (`A`/`E`/`I`/`SS`) + `4,097` route shields**, rivers & lakes (works 100% offline up to `5.5×`), progressive HD `50m`/`10m` coastlines & `140k+` towns, and zoom-adaptive **`90m` DEM** cached permanently on disk (`Open-Meteo → OpenTopoData` failover).
   - **Triple-Agency Self-Healing Satellite IR (`V5` Volumetric Clouds) & Zero-Ban Cache:** Fuses live geostationary infrared imagery from three independent agencies (**NOAA/NWS `nowCOAST` 2K** + **UW-Madison SSEC `globalir`** + **EUMETSAT `worldcloudmap_ir108`**) via **6-Gate Integrity, 3-Fold Round-Robin Cross-Validation & Byzantine Outlier Rejection**, with persistent Last-Known-Good calibration (`sat_calibration.ini`), smooth degradation down to a pure `36×15` C² cubic B-spline numerical model, and **`45-minute`** disk-cached synoptic grids (`Open-Meteo → MET Norway` failover, `0` extra API calls during zoom, pan, or reopen).
   - **78-Hour (`-6h → Live → +72h`) 3-Day Animated Weather Timeline:**
     - Click **`▶`** to cycle playback speed (**`▶` Paused → `▶ 1×` → `▶ 2×` → `▶ 4×` → `▶` Paused** at smooth `20 FPS`), press **`Spacebar`** to start/pause, scrub the slider smoothly at **60 FPS** (`-6h | Live | +6h | +1d | +2d | +3d`), or click **`● Live`** to jump back to current time. Any map click, scroll, slider move, or keypress automatically pauses playback.
     - **Past (`-6h .. -0.5h` — Blue `Satellite (6/6)` badge):** Real observed hourly satellite IR imagery (`NOAA + SSEC + EUMETSAT`) smoothly morphed across 30-minute steps along `500 hPa` steering winds.
     - **Live (`0h` — Green `● Live` badge):** Current 3-agency fused geostationary clouds, radar precipitation, isobars, pressure centers, and wind field.
     - **Near Future (`+0.5h .. +6h` — Amber `Forecast` badge):** Live `2K` satellite cloud systems advected forward along `500 hPa` jet streams (`RK2` back-trajectory) and smoothly cross-morphed with the Open-Meteo forecast.
     - **3-Day Synoptic Forecast (`+6h .. +72h` — `+1d / +2d / +3d` with weekday clock):** Full hourly Open-Meteo forecast for isobars, `H/L` pressure centers, hybrid Ekman + `10m` wind vectors, temperatures, Doppler rain, solar Day/Night terminator, and wind-drifted `V5` 3D volumetric clouds — baked **on-demand in the background** only when you press Play or scrub beyond `+6h`.
     - **100% Offline After Initial Load:** All **79 hours (`-6h .. +72h`)** download in **1 single `~221 KB` call** cached on disk for `45 min` (`0` repeated network calls when reopening), and historical satellite frames cache for `12 h`.
   - **Reading the Weather Map & Multilingual Bottom Legend:**
     The bottom-center HUD legend adapts automatically to your active layers and system language (`9` languages):
     - **Rain Intensity (`mm/h` — `Radar` layer):** White-to-slate-blue textured cloud systems show real satellite cloud cover and vertical thickness (3D NW sunlight relief). Colored cells inside clouds indicate **precipitation intensity**: **Cyan (`0.1–1 mm/h`)** = drizzle / light rain; **Green (`1–3 mm/h`)** = moderate rain; **Yellow (`3–7 mm/h`)** = heavy rain; **Orange / Red / Magenta (`7–12+ mm/h`)** = intense downpour / thunderstorm.
     - **Temperature (`°C` or `°F` — `Temp` layer):** Smooth thermal gradient from freezing violet/blue (`-15°C` / `5°F`) through cyan (`0°C` / `32°F`) and mild green/yellow (`+20°C` / `68°F`) to hot red (`+40°C` / `104°F`), paired with temperature pills and isotherms.
     - **Elevation (`m` — `Relief` layer):** Hypsometric terrain relief from lowland green (`0 m`) through foothills/plateaus (`1000–2000 m`) to alpine peaks (`3000+ m`).
     - **Wind Vectors (`km/h` or `mph` — `Wind` toggle):** Arrows point in the direction the wind is **blowing toward**. Arrow **length**, **color**, and **tail barbs** match the legend's 4 Beaufort tiers: **short teal (`<12 km/h` / `<7 mph`)** = light breeze; **medium cyan (`12–25 km/h` / `7–15 mph`)** = moderate wind; **long amber + 1 barb (`26–47 km/h` / `16–29 mph`)** = strong wind; **bold red + 2 barbs (`48+ km/h` / `30+ mph`)** = gale-force wind. On global views, surface arrows follow **Ekman-Geostrophic circulation** (spiraling clockwise outward from `H` and counterclockwise inward toward `L` in the Northern Hemisphere; reversed in the Southern Hemisphere).
     - **Isobars & Pressure Centers (`H / L (hPa)` — `H/L` toggle):** Smooth Centripetal Catmull-Rom lines of equal sea-level pressure (`2/4 hPa` steps). Blue **`H`** (**High**) marks an anticyclone (higher pressure, typically calmer/clearer weather); red **`L`** (**Low**) marks a cyclone/depression (lower pressure, fronts, clouds, stronger winds, and rain).
     - **Hover Inspector, Zoom-Preserving `⌂` Home & Safe One-Shot `📍 Pick on Map` City Selection:** Hover anywhere on the map to read exact coordinates, elevation, temperature, pressure, wind speed/compass direction, cloud cover, and rain rate. By default, the map is in **Explore Mode** (drag to pan, scroll/pinch to zoom, **`⌂`** or double-click centers on your weather city while keeping your current zoom level, click while playing to pause) so accidental clicks never overwrite your saved city. To change location, either search worldwide in the search bar (`Open-Meteo → Photon → Nominatim`) or toggle **`📍 Pick on Map`** (cursor turns into a crosshair → click any city or point on the map → location updates and `Pick on Map` automatically turns OFF; press **`Esc`** to cancel pick mode without closing the window).

### Complete Right-Click Context Menus Reference (Apps, Folders, System Menu & All 18 Docklets)

Every element on WayPlank exposes a tailored **Right-Click** context menu (with WayPlank's System Menu automatically appended per your **System Menu Access** mode, or forced unconditionally via **`Ctrl + Right-Click`**):

#### A. Applications, Folders, Files, System Menu & System Tray
| Target | Right-Click Context Menu Items |
| :--- | :--- |
| **Pinned / Running Application** | Open window list (jump to window), **`Close`** / **`Close All`**, native `.desktop` **Desktop Actions / Quicklists** (e.g. *New Private Window*), **Recent Files** submenu (`Gtk.RecentManager` / Windows COM Jump Lists), **`Keep in Dock`**, **`Keep Always Visible`** *(when Smart Accordion is active)*, **`Move to Folder`** *(choose any pinned folder drawer)*, **`Change Icon...`**, **`Rename Shortcut...`** *(non-destructive)* |
| **Folder Drawer (`FileDockItem` directory)** | **`Keep in Dock`**, **`Keep Always Visible`** *(when Free Mode Accordion is active)*, **`Open in File Browser`**, **`Change Icon...`** *(note: right-clicking an individual app inside an open folder popup offers `Move to Dock`, `Rename Shortcut...`, `Change Icon...`, and `Open`)* |
| **Pinned File** | **`Keep in Dock`**, **`Open`**, **`Open Containing Folder`**, **`Change Icon...`** |
| **WayPlank Icon / Empty Space / Separator / `Ctrl + Right-Click`** *(Full System Menu)* | **`Docklets ▸`** *(persistent multi-choice checkbox submenu for all 16 docklets + Trash + System Tray with batched **`Apply`** button!)*, **`Add Folder...`**, **`Open Dock...`** *(multi-dock creator)*, **`Preferences...`** *(plus direct tab shortcuts: `Appearance...`, `Behaviour...`, `Applications...`, `Docklets...`)*, **`Shortcuts & Gestures...`**, **`User Guide...`** *(auto-translated HTML manual)*, **`Report a Bug Online...`**, **`About`**, **`Close This Dock`** *(on `Dock 2`–`Dock 4`)*, **`Quit`** |
| **System Tray Item (`[Tray]`)** | Native application **`DBusMenu`** hierarchy (checkmarks, radio items, submenus, icons) on Linux/FreeBSD; **`Open`** on Windows |

#### B. All 18 Built-in Docklets Right-Click Menus
*(When `Accordion (Docklets)` is active and `Lock Icons` is OFF, every docklet below also includes **`Keep Always Visible`**!)*

| Docklet | Right-Click Menu Actions |
| :--- | :--- |
| **Applications Menu** (`applications`) | *Left-click* opens categorized 11-category app menu; *Right-click*: **`Remove from Dock`** (+ System Menu) |
| **World Clock** (`worldclock`) | **`Open World Clock & Map...`**, **`24-Hour Format`** toggle, **`Show Seconds`** toggle, **`Change Icon...`**, **`Remove from Dock`** |
| **Weather Forecast** (`weather`) | **`Refresh Weather`** *(60s cooldown)*, **`Set Location...`** *(opens Weather Map)*, **`Switch to °F / °C`**, **`Remove from Dock`** |
| **Analog Clock** (`clock`) | **`Copy Time`** *(copies formatted time to clipboard)*, **`Remove from Dock`** |
| **Digital Clock** (`digital-clock`) | **`Copy Time`**, **`Remove from Dock`** |
| **Volume Control** (`volume`) | **`Mute`** / **`Unmute`**, **`Audio Settings...`**, **`Remove from Dock`** *(scroll wheel adjusts up to `150%`)* |
| **Screen Brightness** (`brightness`) | Read-only **`Brightness: XX% (Maximum/Minimum)`** readout, **`Display Settings...`**, **`Remove from Dock`** *(scroll wheel adjusts `±5%`)* |
| **Battery Monitor** (`battery`) | **`Power Settings...`**, **`Remove from Dock`** |
| **CPU & RAM Monitor** (`cpu`) | **`System Monitor...`** *(launches desktop system monitor)*, **`Remove from Dock`** |
| **Network / Wi-Fi** (`network`) | Live status header (`Wi-Fi SSID (%)` / `Ethernet` / `Virtual` / `Disconnected` + `Gateway` + live `↓ RX / ↑ TX`), per-interface **`IP: ...`** items, **`Copy IP Address`** *(also Middle-Click!)*, **`Network Settings...`**, **`Remove from Dock`** |
| **Do Not Disturb** (`dnd`) | Status header (`Do Not Disturb`), **`Resume Notifications`** / **`Silence Notifications`**, **`Notification Settings...`**, **`Remove from Dock`** |
| **Media Player** (`mpris`) | Playback state header (`Playing` / `Paused` / `Stopped`), active player selector radio items *(when multiple players run)*, **`Play / Pause`** *(also Middle-Click!)*, **`Next Track`**, **`Previous Track`** *(also Scroll Wheel!)*, **`Remove from Dock`** |
| **Screenshot** (`screenshot`) | **`Capture Area / Rectangular...`**, **`Capture Entire Screen`**, **`Capture Active Window`**, **`Open Screenshots Folder`**, **`Change Icon...`**, **`Remove from Dock`** *(all captures auto-conceal `dock1–4` cleanly!)* |
| **Session / Power** (`session`) | **`Lock Screen`**, **`Switch User...`**, **`Log Out...`**, **`Suspend`**, **`Hibernate`**, **`Hybrid Sleep`**, **`Restart...`**, **`UEFI / BIOS...`**, **`Shut Down...`**, **`Session Dialog...`** *(3×3 center)*, **`Change Icon...`**, **`Remove from Dock`** *(unsupported OS actions auto-disabled)* |
| **Show Desktop** (`desktop`) | **`Show / Hide Desktop`**, **`Change Icon...`**, **`Remove from Dock`** |
| **Removable Drives** (`ejector`) | **`Eject '<Drive>'`** *(one entry per mounted removable volume)*, **`Eject All Devices`** *(or `No Removable Devices`)*, **`Change Icon...`**, **`Remove from Dock`** |
| **Trash** (`trash`) | **`Open Trash`**, **`Empty Trash`**, **`Remove from Dock`** |
| **Preferences / WayPlank** (`preferences`) | Full System Menu (see Section A above) + **`Change Icon...`**, **`Remove from Dock`** *(safely switches to Mode 2/3 so settings are never lost)* |
3. **Manual File Configuration (`~/.config/wayplank/dock1/launchers/weather.dockitem` · Windows: `%LOCALAPPDATA%\wayplank\dock1\launchers\weather.dockitem`):**
   ```ini
   [PlankDockItemPreferences]
   Launcher=docklet://weather

   [PlankWeatherDockItemPreferences]
   # Leave empty for automatic IP-based location, or enter your city name:
   City=Rome
   # Temperature unit: C (Celsius) or F (Fahrenheit)
   Units=C
   ```
   Changes take effect immediately upon saving the file.

---

## 6. Categorization, Dynamic Separators & System Menu Access

WayPlank features a smart sorting engine that eliminates dock clutter.

### Categorized Layout Order & Custom Category Positioning
When **Categorize Items** is enabled (`categorize-items = true` in **Preferences → Apps & Layout**), WayPlank automatically arranges all items into clean, non-overlapping compartments while keeping **Pinned Apps** and **Running Unpinned Apps** strictly adjacent so drag-to-pin and drag-to-unpin across their divider always work effortlessly:

1. **Default System Tray Layout (`Docklets on Right = ON` / `docklets-on-right = true`)**:
   **Folders → Pinned Apps → Running Apps → Docklets → Trash**
   - Places all system docklets (Clock, Battery, CPU/RAM, Volume, Weather, Network, Do Not Disturb, Preferences) on the right side immediately before the Trash, mimicking a classic desktop system tray while keeping Folders and Applications up front on the left. When Accordion Mode is enabled, the group collapses symmetrically onto the **rightmost** docklet icon.

2. **Left Docklets Layout (`Docklets on Right = OFF` / `docklets-on-right = false`)**:
   **Folders → Docklets → Pinned Apps → Running Apps → Trash**
   - Places the Docklets group on the left after Folders, collapsing the accordion onto the **leftmost** docklet icon.

- You can freely reorder items *within* their category group.
- Items are never mixed across categories accidentally.

### Permanent Trash Anchoring, WayPlank Far-Left Anchor & Persistent SR Latch Memory
WayPlank's 4-tab Preferences dialog (**Appearance**, **Behaviour**, **Apps & Layout**, **Docklets**) is engineered via Multi-Objective Mixed-Integer Nonlinear Programming (**MONLMIP Rank 1**) for **zero cross-tab side effects (`J_cross = 0.0`)** and **full fault-tolerant profile & SR Flip-Flop disk persistence across reboots** (`~/.config/wayplank/latch-state.ini` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\latch-state.ini` on Windows):
- **WayPlank Always Left (`anchor-always-left = true`, in `Preferences -> Apps & Layout`)**: Permanently pins the dedicated WayPlank icon at position `0` (far left of the dock) with its own dedicated vertical separator (`[WayPlank] | [Folders] | ...`). Powered by **`MONLMIP Rank 1`**, `WayPlank Always Left` remains clickable at all times: toggling it ON while in Free Mode (`Categorize Items = OFF`) automatically promotes `Categorize Items = ON` and sets `System Menu Access` to **Mode 4 (`Dedicated Icon`)**; switching `System Menu Access` away from Mode 4 saves the `WayPlank Always Left` state into `latch-state.ini` and automatically restores it when you return to Mode 4—even after rebooting your PC.
- **Reserve Screen Space SR Latch (`reserve-space = true`, Global in `Preferences -> Behaviour`)**: Co-located in the **Behaviour** tab alongside **Hide Dock** and **Icon Zoom**. Enabling **Reserve Screen Space** saves your current **Hide Dock** mode and **Icon Zoom** state into `[LatchState]` inside `latch-state.ini` and turns both off for Panel Mode; unchecking **Reserve Screen Space** automatically restores your previous **Hide Dock** mode and **Icon Zoom** state across reboots.
- **Full Profile Persistence & Startup Validation (`latch-state.ini`, `FAT 7.17`)**: All **49 dock preferences (`[DockPreferences]` for `dock1` + global style/behaviour/sizing, `[MultiDock]` for `dock1`–`dock4` topology/items/accordions/tray, and `[Dock2]`–`[Dock4]` for secondary-dock edge `Alignment`/`Offset`/`ItemsAlignment` and accordion latches)** plus **7 latch/accordion states (`[LatchState]`)** are persisted in `latch-state.ini` (`~/.config/wayplank/latch-state.ini` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\latch-state.ini` on Windows). Pre-`V0.8.0` profiles without `[Dock2]`–`[Dock4]` upgrade silently on startup without popups by inheriting prior global values onto secondary docks and flushing `[Dock2]`–`[Dock4]` to disk. On every startup, WayPlank probes `latch-state.ini` in an isolated child process, validates every setting against schema ranges and path/theme/monitor invariants, quarantines corrupted or path-traversal `.dockitem` files, and presents a localized `"Load environment failed"` dialog listing any settings defaulted or `.dockitem` files discarded (testable with `FAT/Test Files/Freedesktop/Environment/Test environments.sh` on Linux/FreeBSD or `FAT/Test Files/Windows/Environment/Test-Environments.ps1` on Windows).
- **Trash at Far Right (`Show Trash`, at the bottom-center of `Preferences -> Docklets`)**: The Trash docklet (`docklet://trash`) is permanently anchored to the far end of the dock and can be toggled on or off live from the bottom-center of the **Docklets** tab.

### Dynamic Separators
WayPlank automatically inserts subtle vertical separator lines between adjacent, non-empty category groups:
- If you have Folders, Docklets, and Apps active, two separators are placed: `[Folders] | [Docklets] | [Apps]`.
- When an unpinned application opens, a separator appears before it: `[Apps] | [Active App] | [Trash]`.
- When the application closes, the separator cleanly vanishes without animation stutter.

### 4-Position System Menu Access Hierarchy
Starting in **v0.6.2.3**, WayPlank introduces an ergonomic **System Menu Access** hierarchy (**Preferences → Apps & Layout**), allowing complete control over where WayPlank system options (*Preferences*, *About*, *Shortcuts & Gestures*, *Quit*) appear:
1. **Mode 1: Docklets Only**:
   - The dedicated Preferences gear icon is completely hidden from the dock.
   - Right-clicking on any docklet displays the full WayPlank system menu.
   - Right-clicking on application icons displays **strictly application-native actions** (zero WayPlank system items appended), keeping application menus clean and uncluttered.
2. **Mode 2: Docklets Only (with fallback)** *(Recommended Default for Minimalist Docks)*:
   - The dedicated Preferences gear icon is hidden from the dock.
   - Right-clicking on docklets opens the full system menu.
   - If no docklets are active on the dock, right-clicking on any application icon automatically serves as a fallback to ensure settings access is never lost.
3. **Mode 3: All Icons (integrated)**:
   - The dedicated Preferences gear icon is hidden.
   - Right-clicking on **any** icon (application, folder drawer, or docklet) integrates the full WayPlank system menu at the bottom of the context menu.
4. **Mode 4: Dedicated Icon (on dock)**:
   - The classic dedicated Preferences gear icon is anchored directly to the dock surface.

### Minimalist Dock Setup & Emergency Settings Access
- **One-Click Preferences Removal**: In Mode 4, simply right-click the Preferences gear icon and select **Remove from Dock**. The icon is removed immediately with a cartoon poof animation, and WayPlank automatically transitions to **Mode 2** (or **Mode 3** in Free Mode) so you are never locked out of settings.
- **Universal Emergency Access**: If you ever hide all docklets or need immediate access to settings, **`Ctrl + Right Click`** on **any** icon or dock surface unconditionally opens the complete WayPlank system menu at all times.
- **Free Mode (Uncategorized) Protection & Align by Type**: When **Categorize Items** is toggled off (Free Mode), docklet-only options are dynamically hidden from Preferences, and WayPlank automatically migrates to **Mode 3 (All Icons)**. In Free Mode, an **Align by Type** button becomes available in **Preferences → Apps & Layout** to perform a one-shot sort following your last chosen category layout (`[Folders] -> [Docklets] -> [Apps] -> [Trash]` or `[Folders] -> [Apps] -> [Docklets] -> [Trash]` when `Docklets on Right` was enabled) while retaining free manual drag reordering.

### Dynamic Scale Capacity Redline Teardrop & Topology Auto-Shrink
When pinning a high number of applications or operating on compact displays, dock items may approach or exceed the monitor's physical boundary:
- **Dynamic CSS Redline Gradient**: In the Preferences dialog (**Appearance → Icon Size**), if the selected icon size exceeds the screen's maximum physical capacity, the slider track dynamically illuminates with a warning CSS redline gradient for all values beyond safe capacity.
- **Vector Teardrop Badge & Dual-Color Split**: Dragging the slider into the exceeded zone displays a red warning teardrop indicator badge and splits the track highlight (blue in the safe zone, red in the exceeded zone) with a clear notification: `"⚠️ Limited to XXpx by screen space (auto-shrunk)"`.
- **Display Topology Real-Time Auto-Shrink**: When switching between displays or reconfiguring monitor layouts, WayPlank recalculates physical screen limits in real time and automatically scales down icon sizes to guarantee that the dock always fits within the active screen geometry without clipping.
- **Boundary Clamping & Smooth Mouse Wheel Panning**: WayPlank automatically clamps its background rendering strictly to the monitor's visible dimensions (`int.min(monitor_geo.width, background_width)`). With **Scroll on Overflow** enabled (**Preferences → Behaviour**), rotating your mouse wheel over the dock surface shifts items smoothly with interpolated motion (`scroll_offset += (target_scroll_offset - scroll_offset) * 0.35`). Scrolling specifically over the Volume docklet continues to adjust audio volume without triggering overflow dock pan.

### Launcher Deduplication & Item Reuse
To maintain a clean and reliable configuration:
- **Canonical Deduplication on Load & Drop**: When initializing launchers or receiving drag-and-drop items, WayPlank resolves canonical file paths (`Posix.realpath`), percent-encoded URIs (`GLib.File.equal`), and desktop IDs. If an item already exists in the dock, WayPlank reuses and repositions its existing `.dockitem` file instead of spawning redundant incremented filenames (such as `app-1.dockitem` or `app-2.dockitem`).
- **KISS Drag-Off Removal & Poof Animation**: Dragging an unpinned application off the dock inspects actual running windows (`window_count_for_app > 0`). If the app has zero open windows, it is instantly deleted from disk with a clean Cairo `PoofWindow` cloud particle animation, eliminating transient icon ghosting or hopping into the unpinned section. If active windows remain, it cleanly transitions to an unpinned running item until its windows are closed.
- **Auxiliary Bridge Window Shielding**: Internal background windows—such as `xwaylandvideobridge` surfaces used by Discord, Slack, and OBS for Wayland screen-sharing—are automatically detected and filtered out, preventing phantom 1×1 ghost launcher icons from cluttering your running apps list.

---

## 7. CLI Virtual Machines & Multi-VM Independent Tracking (Issue #14)

Starting in **v0.6.2.3**, WayPlank provides full first-class support for command-line spawned virtual machines (e.g. QEMU `qemu-system-x86_64`), complex terminal applications, and Chromium Progressive Web Apps (PWAs).

### Automatic CLI QEMU Window Detection
CLI-launched virtual machines typically lack desktop launcher entries (`.desktop` files) or specify `NoDisplay=true` with no `Exec=` key (such as `/usr/share/applications/qemu.desktop`). Previously, this caused CLI-spawned VM windows to appear without an icon or fail to spawn a dock item.
- **NoDisplay Desktop Indexing**: WayPlank indexes all installed application entries—including those with `NoDisplay=true`—allowing it to match running window processes to canonical application metadata, icons, and display titles.
- **Dedicated Synthetic Launcher Synthesis (Issues #14 & #16)**: When a CLI-launched GUI application, virtual machine, or standalone AppImage (`/proc/<pid>/environ` `APPIMAGE=` FUSE path) opens without an installed desktop launcher, WayPlank synthesizes an executable `.desktop` launcher under `~/.local/share/applications/` (bound stably by window class across dynamic title changes and automatically cleaned up on close if unpinned), while masking transient CLI helper dialogs (`WindowInfo.IsDialog` and `NoDisplay=true` utility entries such as `zenity` or `kdialog`).

### Multi-Instance Isolation & Independent Dock Items
When running multiple distinct virtual machines simultaneously (for example, `VM-Alpha` and `VM-Beta`):
- **Independent Dock Items**: Each VM window is tracked as its own independent dock item with its dedicated title (`QEMU (VM-Alpha)`, `QEMU (VM-Beta)`), active running dot, and window controls.
- **Hypervisor Argument Stopword Filtering**: WayPlank's argument parser automatically filters out generic runtime flags (`-accel kvm`, `-m 512M`, `-enable-kvm`), preventing common hypervisor options from causing distinct VM instances to collapse onto a single dock icon.
- **Instance Isolation Guard**: Synthetic launchers are strictly matched against the window's sanitized instance name, ensuring `VM-Beta` can never be hijacked by `VM-Alpha`'s dock item.

### Independent Pinning & Cold Relaunch
- **Keep in Dock**: Right-click any running VM dock item and select **"Keep in Dock"**.
- **Cold Relaunch**: When the VM is shut down, its pinned dock item remains in place. Clicking the pinned icon cold-relaunches that exact VM with all its original command-line parameters (kernel image, memory allocation, drive images, and network flags) exactly as originally invoked!

### Chromium PWA & Web App Matching
WayPlank accurately discriminates between standalone Progressive Web Apps (PWAs) launched via Chromium, Chrome, Brave, or Edge (using `--app=...` or `--app-id=...`) and regular browser windows:
- **Strict Identity Scoping**: PWAs are assigned their dedicated dock icons and never collapse into the main browser window item.
- **Word-Boundary Token Matching**: Application titles are parsed using strict word-boundary matching rather than substring searches, preventing unrelated applications from being misidentified.

### Multi-Profile Browser Isolation (`<Browser>:<Profile>` & `BrowserProfile`)
Even when multiple Google Chrome, Microsoft Edge, Brave, Vivaldi, Opera, or Chromium windows run inside a **single shared browser process (`PID`)** under Wayland or Windows, WayPlank isolates each browser profile onto its own dock icon:
- **Per-Family Event-Driven Multi-Profile Introspection (`com.canonical.dbusmenu` / `AUMID` + `Local State`)**: Whenever a browser window opens or updates its menu layout, WayPlank resolves its profile directory (`Default`, `Profile 1`, `Profile 2`, ...) strictly against **that browser family's own `Local State` file** (so Edge profiles never cross-read Google Chrome's profile map) and locks each window to its exact profile.
- **`<Browser>:<Profile>` Dock Tooltips**: Hovering over a profile-specific browser dock icon displays a concise family-prefixed tooltip (for example, `Chrome:Work`, `Edge:Personal`, `Brave:Dev`) so you can immediately distinguish multiple pinned or running browser profiles (and optionally override any label via **Rename Shortcut...**).
- **Pinning & Customizing Profile Launchers**: You can isolate browser profiles via `.desktop` / `.sh` flags on Linux/FreeBSD or `.lnk` target arguments on Windows (`--profile-directory="Profile 1"`, `--user-data-dir=...`, `firefox -P <profile>`), or by setting `BrowserProfile=<Profile Directory or Display Name>` directly under `[PlankDockItemPreferences]` in any `.dockitem` file (`~/.config/wayplank/dock1/launchers/*.dockitem` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\dock1\launchers\*.dockitem` on Windows).

---

## 8. Mouse Gestures, Shortcuts & Non-Obvious Power Features

WayPlank offers an extensive set of mouse gestures and keyboard shortcuts designed for maximum productivity:

### Click Actions
- **Left Click**: Launch an application, or bring its existing window(s) to the foreground (or open floating Cairo Window Preview Cards when 2+ windows are open).
- **Long-Press (Left Click Held)**: Opens the item's right-click context menu automatically — ideal for touchscreens and trackpads!
- **Middle Click** (or **Ctrl + Left Click**): Force launch a **NEW** instance of the application.
- **Middle Click on Window Preview Card**: Directly close that specific window instance.
- **Middle Click on Folder Drawer**: Opens that folder directly in your system file manager.
- **Middle Click on Network Docklet**: Copies your active IP address straight to the clipboard.
- **Middle Click on MPRIS Docklet**: Directly toggles media playback (Play / Pause).
- **Middle Click on System Tray Item**: Triggers the app's native SNI Secondary Activate action.
- **Right Click**: Open the application's or docklet's tailored context menu.
- **Ctrl + Right Click (Any Icon or Dock Surface)**: Unconditionally opens the full WayPlank System Menu at all times, guaranteeing instant access to *Preferences*, *Shortcuts & Gestures*, *User Guide*, *About*, and *Quit* even in minimalist modes.
- **Shift + Left Click**: Cycle focus in reverse through open windows of that application.

### Scroll Gestures
- **Mouse Scroll on App Icon**: Smoothly cycle through all open windows of that application.
- **Mouse Scroll on Folder Drawer**: Smoothly cycle focus through all open windows of applications stored inside that folder.
- **Mouse Scroll on Dock Surface (Overflow Mode)**: When dock items exceed available display boundaries and overflow scrolling is active, smoothly pan the dock items left/right or up/down.
- **Mouse Scroll on Volume Docklet**: Directly raise or lower the master system volume.
- **Mouse Scroll on Screen Brightness Docklet**: Adjust backlight intensity up or down in discrete 5% steps.
- **Mouse Scroll on MPRIS Docklet**: Skip directly to the next or previous media track.
- **Ctrl + Mouse Scroll Up**: Dynamically increase dock icon size in real time.
- **Ctrl + Mouse Scroll Down**: Dynamically decrease dock icon size in real time.

### Drag & Drop Interactions
- **Drag icon off the dock**: Unpin and remove a launcher with the configured **Remove Effect** (default classic cartoon smoke `"Poof Cloud"`, zero-ghosting KISS cleanup).
- **Drop onto empty dock space / Pinning**: Pins files, folders, or `.desktop`/`.lnk`/`.exe` launchers as new dock items (powered by Wayland DnD on Linux/FreeBSD and native COM `IDropTarget` on Windows) with the configured **Add Effect** rendered live at 60 FPS inside the zoomed dock slot (matching Icon Zoom magnification seamlessly with zero jump). When Smart Pinned Accordion is collapsed, hovering over the pinned apps zone during an external drag automatically unfolds the accordion *before* drop so you can place the icon at the exact target slot.
- **Drag icon along the dock**: Reorder launchers within their category.
- **Drop file onto an application icon**: Directly opens the dropped file in the target application (supports 0-byte files, multi-file payloads, full FreeDesktop `%U`/`%F` parameters on Linux/FreeBSD and Win32 argument passing on Windows, icon bounce feedback, and automatic window activation).
- **Strict MIME / File-Association Validation**: Dropped files are validated against target applications' declared `.desktop` `MimeType=` entries on Linux/FreeBSD and native Windows file-extension / handler associations on Windows. Incompatible files (e.g. dropping a PDF file onto a plain text editor or file manager) are cleanly bounced and rejected, preventing unexpected app crashes or accidental pinning.
- **Hover-To-Raise Target Window**: Pausing hover over a running application dock item for >500ms during an active drag operation triggers an automated focus request (`WindowManager.activate()`), bringing that application's window to the foreground so you can drop files or text directly into the application's workspace without manual task switching.
- **Drop web URL onto dock background**: Dropping links or URLs dragged from web browsers (Firefox, Chrome, Edge, Brave) directly onto empty dock space opens the target URL in the system default web browser.
- **Drop web URL onto web browser dock icon**: Dropping a URL onto a specific web browser launcher opens the link in a new tab within that browser.
- **Internet Desktop Link Shortcuts**: Dragging and dropping `.desktop` files of `Type=Link` (supporting standard `URL=` and KDE expanded `URL[$e]=` keys) or Windows `.url` Internet Shortcuts will either pin the shortcut or open the destination URL directly. Pinning always takes strict precedence when dropping launcher files onto the dock.
- **Drop folder onto a folder or directory-aware application**: Drops into a folder drawer to copy files, or onto a code editor/file manager (like Kate, Dolphin, Explorer, VS Code) to open the project folder.
- **Drop onto empty dock space**: Pins files or folders as new dock items, or adds new application launchers from `.desktop` / `.lnk` / `.exe` files.

### Non-Obvious & Hidden Productivity Features
Several high-value capabilities work quietly behind the scenes without cluttering the UI:
- **Batched Multi-Select `_Docklets` Submenu:** Right-clicking the System Menu ➔ **Docklets** opens a persistent checkbox menu — tick or untick as many docklets (plus Trash and System Tray) as you want, then press **`Apply`** once to update the dock atomically!
- **Cross-Separator Drag Pin/Unpin:** In Categorized Mode, dragging a running unpinned app across the divider into `[Pinned Apps]` pins it in place; dragging a pinned running app across into `[Running Apps]` unpins it without closing the app.
- **`Keep Always Visible` Accordion Exemption:** Right-click any pinned app, folder, or docklet while Smart Accordion is active and tick **`Keep Always Visible`** so that specific icon stays permanently outside the collapsed drawer.
- **Smart Scroll Exemption:** Even when **Scroll on Overflow** is enabled, scrolling over a **multi-window app**, **Volume** (supports up to `150%` over-amplification), **Brightness**, or **MPRIS** automatically prioritizes that item's native scroll action instead of panning the dock.
- **Multi-Dock Screenshot Auto-Conceal:** Triggering any capture from the **Screenshot** docklet transparently conceals all active docks (`dock1`–`dock4`) and hover tooltips (`alpha = 0`) during the shot without shifting windows or Panel Mode struts, restoring them seamlessly afterward.
- **Weather Map Keyboard Shortcuts:** **`Space`** plays/pauses the 78-hour timeline; **`Esc`** first disarms `📍 Pick on Map`, then clears the search box, then closes the window (reopening the 3-day popup automatically); **double-click** recenters on your Home city; clicking the map while playing strictly pauses playback.
- **Fault-Tolerant Profile Recovery:** Every startup validates `latch-state.ini` (`~/.config/wayplank/latch-state.ini` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\latch-state.ini` on Windows) in an isolated subprocess (`--validate-latch`) and quarantines malformed `.dockitem` files without ever deleting broken user data, allowing safe inspection and recovery.

### Quick Settings Access & In-App Help
- **Right Click (Docklets, Empty Dock Space, or All Icons in Mode 3)**: Access to **Shortcuts & Gestures...**, **Preferences...**, **User Guide...**, **About**, and **Quit** according to your configured **System Menu Access** mode.
- **Ctrl + Right Click (Anywhere)**: Unconditionally opens the full WayPlank System Menu, even when clicking over an active application icon in Mode 1 or Mode 2.
- **Shortcuts & Gestures Dialog**: Visual reference dialog (`HelpWindow`) with categorized tabs explaining dock operations, gestures, and keyboard combinations.
- **Terminal CLI Cheatsheet**: Run `wayplank --help` or `wayplank --shortcuts` in the terminal for a full quick-reference guide.
- **Developer Tools (`Ctrl + Alt + Shift + Right-Click`)**: See [Chapter 13: Developer Tools & Debugging](#13-developer-tools--debugging).
- **Hidden Easter Egg Challenge**: See [Chapter 12: About WayPlank & The Captain's Hidden Challenge](#12-about-wayplank--the-captains-hidden-challenge-easter-egg).

---

## 9. Multi-Monitor Setup, Multi-Dock Engine & Screen Ergonomics

WayPlank is architected from the ground up for modern multi-monitor Wayland workstations, whether utilizing homogeneous 4K displays, heterogeneous multi-output setups with mixed fractional scaling, or up to **4 simultaneous docks** inside a single lightweight process.

### Single-Process Multi-Dock Engine (`dock1`–`dock4`)
WayPlank supports up to **4 concurrent, independently positioned docks (`dock1`–`dock4`)** hosted inside **one single `wayplank` process** (zero extra background daemons or inter-process IPC):
- **Isolated Per-Dock Items & Edge Alignment, Shared Global Behaviour & Style:** Each dock maintains its own isolated launcher/folder/docklet directory (`~/.config/wayplank/dock1..4/launchers/` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\dock1..4\launchers\` on Windows) plus independent per-dock edge placement (`Position`, `Monitor`, `Alignment`, `Offset`, `ItemsAlignment`), Accordions, and System Tray (`TrayMode`) persisted in `[MultiDock]` and `[Dock2]`–`[Dock4]` inside `latch-state.ini`, while all Behaviour (`HideMode`, `ReserveSpace`, `Icon Zoom`, all 4 Icons Visual Effects), `Theme`, `IconSize`, `TrayIconScale`, tooltips, and window-management rules stay globally synced across all active docks.
- **Opening, Closing & Deleting Secondary Docks:**
  - **`Open Dock...`** *(Right-click the WayPlank icon or dock background)*: Opens the **Open Dock** dialog, automatically suggesting the next free `(Screen, Edge)` slot to create a new dock or re-open a previously closed one.
  - **`Close This Dock`** *(Bottom-left of Preferences on `dock2`–`dock4`)*: Hides the dock (`Enabled=false`) while **keeping all of its pinned apps, folders, and docklets on disk** so you can re-open it intact anytime.
  - **`Delete This Dock...`** *(Bottom-left of Preferences on `dock2`–`dock4`)*: Permanently removes the dock, deletes its `dock<k>/` folder (`~/.config/wayplank/dock<k>/` on Linux/FreeBSD; `%LOCALAPPDATA%\wayplank\dock<k>\` on Windows), and resets its slot (`Enabled=null`).
  - **Empty-Dock Auto-Lifecycle:** Removing the last remaining item from any secondary dock (`dock2`–`dock4`) automatically deletes and wipes that dock (`0` items = `Delete This Dock`). Primary **`dock1`** is permanently undeletable and unclosable—if `dock1` is ever emptied, WayPlank automatically restores the dedicated WayPlank icon (`SystemMenuAccess = 4`) so Preferences remain reachable.
- **Live Preferences Dock Selector Dropdown:** Whenever 2 or more docks are active, a full-width bold dropdown bar (`Dock1 - Screen 1 - Bottom`, `Dock2 - Screen 2 - Bottom`, …) appears at the top of **Preferences**, letting you switch which dock you are configuring live across all 4 tabs without closing the dialog.
- **2D `(Screen, Edge)` Collision Prevention & Multi-Seat Arbitration:**
  - Two active docks **can** share the same edge on **different** screens (for example, `Dock1` on `Screen 1 - Bottom` and `Dock2` on `Screen 2 - Bottom`), and can **never** occupy the same `(Screen, Edge)` location.
  - Occupied edges in **Position**, occupied screens in **Screen**, and **On Primary Display** (whenever toggling ON would collide on `Screen 1`) are automatically **grayed out** with the occupying dock's name (e.g. `Bottom (Dock1)`, `Screen 2 (Dock2)`) across both **Preferences** and **Open Dock...**.
  - **Lowest-Index Hotplug Arbitration (`dock1` → `dock4`):** If an external monitor is unplugged and a secondary dock would clamp onto an edge already held by a lower-index dock, the colliding higher-index dock suspends non-destructively and automatically returns when the monitor is reconnected.
- **Primary (`dock1`) Exclusivity & Cross-Dock Drag / Pinning:**
  - Both the **WayPlank anchor icon** and **unpinned running applications (`Show Unpinned`)** belong exclusively to **`dock1`** (`Show Unpinned` is automatically OFF and locked on `dock2`–`dock4`), eliminating duplicate running icons across docks.
  - **Direct Cross-Dock Drag (`dockA <-> dockB`):** Drag Folders, Pinned Apps, Unpinned Running Apps, Docklets, or Folder-Drawer apps directly from one dock onto another (preserving custom icons and browser profile configs). Any running app pinned on a visible secondary dock suppresses duplicate unpinned icons on `dock1`; unpinning a running app off `dock2`–`dock4` automatically returns its running icon to `dock1`.
  - **Zone-Matched Accordion Unfold:** Dragging a Docklet unfolds only the Docklets accordion, and dragging an App unfolds only the Pinned Apps accordion (Folders and Trash never trigger accidental accordion unfolds).

### Monitor Selection & Alignment
- **Position**: Place the dock on the `Bottom`, `Top`, `Left`, or `Right` edge of your screen.
- **Alignment**: Align the dock to `Center`, `Start` (Left/Top), or `End` (Right/Bottom).
- **On Primary Display & Monitor Pinning**: In the Preferences dialog (**Preferences → Appearance**):
  - **GNOME Shell (Mutter) & KDE Plasma 6 (KWin)**: The **On Primary Display** switch is enabled and dynamically tracks your desktop's designated Primary Display (and primary desktop panel) in real time via the compositor HAL bridge. Turning the switch OFF unlocks the output monitor dropdown so you can pin WayPlank to any specific monitor (e.g., `eDP-1`, `DP-1`, `HDMI-A-1`).
  - **Labwc (wlroots)**: Because the pure Wayland / wlroots protocol has no native concept of a "Primary Display" (unlike Mutter and KWin), WayPlank's **Honest UI** disables the **On Primary Display** switch on Labwc with the universal tooltip `"Not supported by this compositor"` and leaves the output monitor dropdown immediately active so you can directly select whichever physical screen you want the dock anchored to. Because `wlroots-0.20` omits legacy `wl_output` `make`/`model` strings (`"Unknown"`), WayPlank automatically normalizes fallback monitor labels to `Monitor [WxH @ X,Y]` (or `Monitor (1)`, `Monitor (2)`, `Monitor (3)` across multiple displays).

### Intelligent Hide & Edge Pressure
- **Hide Modes**:
  - `None`: Dock stays permanently on screen and does not dodge or hide (panel mode can be enabled via Reserve Screen Space).
  - `Intelligent`: Dock automatically slides out of view only when an active window overlaps its territory.
  - `Autohide`: Dock hides whenever the mouse leaves its boundary.
  - `Dodge Active Window`: Dock hides only when the focused window overlaps it.
- **Pressure Reveal**: Requires touching the physical screen edge (1px barrier) before the dock reveals itself, preventing accidental triggers when moving the mouse across monitor boundaries or working near the border. When disabled, the dock unhides smoothly 10px before reaching the edge for fluid everyday access.
- **Direct Fullscreen Auto-Hide & 0px Edge Click Passthrough (Issue #10)**: Whenever an active window enters fullscreen on the dock's monitor—including applications transitioning directly from a normal unmaximized state into fullscreen (such as Remmina remote desktop, MPV, QEMU, or web browser `F11`)—WayPlank activates **`FullscreenInhibit`**:
  - The dock hides immediately across **all** Hide Modes (including `None` / Always Visible).
  - The Cairo input mask (`get_cursor_region()`) shrinks to `{ 0, 0, 0, 0 }`, disabling the `10px`/`1px` edge reveal zone so moving the mouse to the screen edge never unhides the dock during fullscreen sessions and 100% of `0px` screen-edge clicks pass directly through to the fullscreen application.

### Option to Reserve Screen Space (Panel Mode - Issues #9, #17)
WayPlank supports a configurable **Reserve Screen Space** mode (**Preferences → Behaviour → Reserve Screen Space** or GSettings key `reserve-space`), converting the dock into a stationary system panel:
- **Maximized Window Tiling**: When enabled, the dock negotiates an exclusive screen boundary matching its exact calculated visual thickness. Maximized and tiled windows (browsers, terminals, IDEs) stop flush against the edge of the dock without overlapping or obscuring any icons.
- **Clickable Edge-Triggered SR Flip-Flop**: Panel mode requires a permanent dock without icon clipping, while keeping **Reserve Screen Space**, **Hide Dock**, and **Icon Zoom** 100% clickable at all times (never grayed out): enabling **Reserve Screen Space** automatically switches off **Hide Dock** and **Icon Zoom**, and enabling **Hide Dock** or **Icon Zoom** automatically switches off **Reserve Screen Space**—working identically in the Preferences dialog and via CLI `gsettings set`.
- **Cross-Compositor & Cross-OS Architecture**:
  - **KDE Plasma 6 (KWin) & Labwc (wlroots)**: Uses `gtk-layer-shell` to dynamically assign `GtkLayerShell.set_exclusive_zone` matching `VisibleDockHeight` / `VisibleDockWidth`, placing the window surface on `Layer.BOTTOM`.
  - **GNOME Shell (Mutter)**: Deploys a synthetic strut actor (`affectsStruts: true`) via the WayPlank GNOME Bridge extension. Window coordinates anchor strictly to physical monitor geometry (`monGeo`) with top panel offset, utilizing unconstrained `user_op = true` placement to eliminate Mutter's `constrain_fully_onscreen` feedback loop.
  - **Windows (`Win32Shell`, Windows 7–11+)**: Registers a native desktop AppBar via `SHAppBarMessage` (`ABM_NEW` / `ABM_QUERYPOS` / `ABM_SETPOS`) so maximized windows stop flush against the dock edge across single and multi-monitor displays.

### Multi-Monitor Topology & DPMS Wake Stability
In complex multi-monitor environments, dynamic display changes—such as hotplugging an external screen, changing physical layout topology, or waking from system suspend / DPMS sleep—frequently cause race conditions in Wayland clients:
- **50ms Debounced Topology Sync**: WayPlank intercepts Gdk/Wayland display configuration events through a non-blocking 50ms debouncer, preventing display flicker or multiple surface rebuilds while displays renegotiate modes.
- **Persistent Output Mapping**: Monitor connector identifiers are tracked across sleep and resume cycles, ensuring the dock never jumps unexpectedly between displays when external docks or monitors re-enumerate.
- **Heterogeneous DPI & Fractional Scaling**: Layer-shell geometry and Cairo surface buffers automatically adjust scaling factors when moved across displays with differing device pixel ratios (HiDPI / LoDPI).

### Layer-Shell Input Passthrough & Transparent Window Clipping
On Wayland compositors supporting `gtk-layer-shell` (KDE Plasma, Labwc) and GNOME Shell (Mutter):
- **Zero Desktop Panel Displacement**: When Reserve Screen Space is disabled (default), WayPlank maintains `exclusive_zone` at 0 even when Hide Mode is `None`. This guarantees the dock never collides with or displaces system panels (such as KDE Plasma top/bottom panels or Labwc bars). When Reserve Screen Space is enabled, it claims exclusive desktop boundaries without disturbing existing system bars.
- **Cairo Input Shape Pass-Through**: WayPlank dynamically clips its Cairo input region (`window.input_shape_combine_region`) strictly to the visible dock pill during realization and mapping. Transparent areas outside the dock items pass mouse clicks directly through to underlying desktop windows and icons via `wl_surface.set_input_region`, eliminating the classic Wayland issue where transparent layer-shell window margins block clicks.
- **Dynamic Hysteresis Flip-Flop & Anticipate Icon Zoom (Issue #12)**: In classic Plank tradition, an anticipatory runway begins expanding icon magnification as the cursor approaches the dock. In Wayland environments, this invisible runway could intercept pointer events intended for overlapping windows placed behind or immediately above the dock (such as text editor scrollbars, terminal buffers, or Kate line selections). WayPlank implements a two-stage hysteresis flip-flop and an **Anticipate Icon Zoom** toggle in **Preferences → Behaviour**:
  - **Enabled (`true`, Default)**: Preserves 100% of classic Plank's smooth anticipatory approach feel out of the box.
  - **Disabled (`false`)**: Strictly clamps the layer-shell input region to the 60px visual dock pill when the mouse is at rest, dynamically expanding the input mask upward only while an icon is actively hovered and collapsing it immediately upon pointer leave. This provides 100% transparent click passthrough (I-beam selection, button clicks, status bar interaction) to underlying windows.

### Multi-Monitor Hardware Brightness Control (SP/PV Decoupling)
WayPlank's integrated Screen Brightness docklet features per-monitor hardware backlight and DDC/CI level synchronization:
- **KWin DRM & Sysfs Integration (Linux)**: On KDE Plasma, WayPlank synchronizes brightness levels through KWin's DRM `kscreen-doctor` bridge and `/sys/class/backlight` interfaces without requiring root permissions or external daemons; on GNOME/Mutter and Labwc/wlroots, a dedicated background worker serializes `ddcutil` / `brightnessctl` I2C calls with rapid target coalescing.
- **Native FreeBSD Backlight (`hal/BSD/`)**: Uses official `<sys/backlight.h>` (`/dev/backlight/*` `ioctl`) and `hw.acpi.video.*` `sysctl` for internal laptop panels, with `ddcutil` fallback for external monitors.
- **Windows 4-Tier Hardware Brightness Cascade (`hal/Windows/`)**: Serialized behind `G_LOCK` with a single-worker coalesced async scroll writer: (1) WMI `ROOT\WMI` (`Active == TRUE` preference + first-instance fallback), (2) kernel `\\.\LCD` IOCTL with discrete supported-level snapping, (3) dynamic `dxva2.dll` High-Level `Get/SetMonitorBrightness`, and (4) Low-Level `VCP 0x10` Luminance fallback.
- **Set Point (SP) vs Process Variable (PV) Decoupling**: In industrial process control, an operator's commanded Set Point must never be clobbered by delayed sensor feedback. WayPlank implements an authoritative SP architecture: once you dial a brightness value, background polling cannot overwrite your target.
- **8-Second Settling Window & ±3% Deadband**: External D-Bus/hardware property updates originating from self-echoes or intermediate hardware steps are filtered through an 8-second settling window and a ±3% deadband, preventing badge bounce, slider flicker, and hardware oscillation across external HDMI/DP monitors and internal laptop panels.

---

## 10. Hardware Abstraction Layer (HAL) & Compositor Architecture

Unlike legacy X11—where any client could inspect global window lists and coordinates—the **Wayland security model** isolates applications from one another. To deliver running indicators, window activation, live preview cards, Dodge/Intellihide overlap tracking, and multi-monitor brightness sync with **zero user configuration** across **Linux**, **FreeBSD**, and **Windows**, WayPlank routes all OS, compositor, and system bus communication through a unified **Hardware & Bus Abstraction Layer (`hal/Interfaces/`)**.

For complete developer specifications, see the official architectural blueprints in the repository `Documentation/Architecture/` folder:
- 🏗️ **Master System Architecture Overview:** [`Documentation/Architecture/README.md`](Architecture/README.md)
- 🏛️ **Master Compositor & Shell HAL Specification:** [`Documentation/Architecture/HAL_COMPOSITORS.md`](Architecture/HAL_COMPOSITORS.md)
- 🚌 **Master IPC & System Bus HAL Specification:** [`Documentation/Architecture/HAL_BUSES.md`](Architecture/HAL_BUSES.md)
- 🎯 **Application Identity Engine & `IAppSystem` Data Abstraction:** [`Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md`](Architecture/APPLICATION_IDENTITY_ENGINE.md)
- 🐧 **Linux Kernel Backend (`hal/Linux/`):** [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](Architecture/HAL_LINUX_BACKEND.md)
- 😈 **FreeBSD Kernel Backend (`hal/BSD/`):** [`Documentation/Architecture/HAL_BSD_BACKEND.md`](Architecture/HAL_BSD_BACKEND.md)
- 🪟 **Windows Compositor/Bus Backend (`wayplank.exe`, `7 ⟷ 11+`):** [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](Architecture/HAL_WINDOWS_BACKEND.md)

```mermaid
flowchart TD
    subgraph CORE ["🎨 WayPlank Portable Frontend & Dock Engine (src/ + lib/)"]
        UI["Cairo Dock Renderer, Zoom Physics, Preview Cards & Folder Drawers"]
        DOCKLETS["16 Monolithic Docklets, Accordions & Preferences UI"]
        ID["6-Layer Application Identity & Discovery Engine"]
    end

    subgraph HAL_IFACE ["🔌 Unified HAL & Bus Abstraction Interface (hal/Interfaces/ — Frozen in v0.7.2)"]
        C_IFACE["Compositor & Surface Contracts (IDockShell • IWindowBackend • IThumbnailProvider)"]
        B_IFACE["System Bus, App & Telemetry Contracts (IBusBackend • IAppSystem • ISystemTelemetry)"]
    end

    subgraph COMP_TARGETS ["🪟 Compositor Drivers Below the Interface (HAL_COMPOSITORS.md)"]
        KWIN["KWin (KDE Plasma 6 — Linux & FreeBSD)"]
        MUTTER["Mutter (GNOME Shell — Linux & FreeBSD)"]
        LABWC["Labwc / wlroots (Linux & FreeBSD)"]
        WINCOMP["Windows Compositor (Win 7 ⟷ 11+ Pure Win32 + Dynamic DWM)"]
    end

    subgraph BUS_TARGETS ["🚌 System, Kernel & IPC Bus Drivers Below the Interface"]
        DBUS["Freedesktop D-Bus + Linux Kernel (hal/Linux/)"]
        BSD["Freedesktop D-Bus + FreeBSD Kernel (hal/BSD/ — V0.8.0 RC1)"]
        WINBUS["Windows Bus (Named Pipes / SetWinEventHook / CoreAudio / DXVA2)"]
    end

    UI & DOCKLETS & ID ==> HAL_IFACE
    C_IFACE ==>|"Zero-Config Auto-Bind (Linux & FreeBSD)"| KWIN & MUTTER & LABWC
    C_IFACE ==>|"Native Win32 Zero-DLL (V0.8.0 RC1)"| WINCOMP
    B_IFACE ==>|"Event-Driven Broker + /proc & /sys"| DBUS
    B_IFACE ==>|"libprocstat / sysctl / OpenZFS ARC / OSS"| BSD
    B_IFACE ==>|"Native Win32 Telemetry & IPC (V0.8.0 RC1)"| WINBUS
```

### What Users Get Out of the Box (Zero Configuration)
- **Automatic Session Detection**: At startup, WayPlank detects your active OS and compositor automatically—no CLI flags, config edits, or manual plugin setup needed.
- **Linux Wayland (`hal/Freedesktop/` + `hal/Linux/`)**: Native `.deb` and `.rpm` packages (`build/linux/`) across **KDE Plasma 6 (`KWin`)** (0% idle polling, live `ScreenShot2` previews, auto-healing on `kwin_wayland --replace`, DRM backlight), **GNOME Shell (`Mutter`)** (sub-second startup via self-deploying `v074_bridge_8` extension with live previews, Intellihide, Panel Mode struts, and multi-monitor stage reveal), and **Labwc / `wlroots`** (`gtk-layer-shell` + `zwlr_foreign_toplevel` C bridge with Honest UI adaptation).
- **FreeBSD 14.x / 15.x & GhostBSD Wayland (`hal/Freedesktop/` + `hal/BSD/`)**: Native FreeBSD ELF & `.pkg` (`build/bsd/wayplank-0.8.0.pkg`) sharing 100% of KWin, Mutter, and Labwc support while using pure FreeBSD kernel APIs (`libprocstat`, `sysctl`, OpenZFS ARC-aware memory, `libdevstat`, ACPI battery, PipeWire/PulseAudio + OSS `/dev/mixer*`, `<sys/backlight.h>`, `getifaddrs`/`PF_ROUTE` network telemetry, and `ConsoleKit2` session power — zero `/proc`, zero `/sys`).
- **Windows (`Win32 / DWM`, `Windows 7 ⟷ 11+`, `hal/Windows/`)**: Zero-DLL standalone PE32+ executable (`build/windows/wayplank.exe`, **25 stock Windows OS DLLs only**) + 64-bit NSIS installer (`build/windows/WayPlank-0.8.0-Setup.exe`) with `< 0.5 s` startup via persistent Start Menu `.lnk` index cache (`lnk-index-cache.ini`), Windows Taskbar suppression (`ITaskbarList::DeleteTab`), `SetWinEventHook` window tracking, 1st-click active window minimize, off-thread 60 FPS `PrintWindow` preview cards, `SHAppBarMessage` Panel Mode struts, `IVirtualDesktopManager` Workspace Only, COM `IShellLinkW` / UWP `AUMID`, Explorer icon stores, WinRT GSMTC Media Player, 4-tier WMI/`\\.\LCD`/`DXVA2`/`VCP 0x10` brightness, CoreAudio, `WinHTTP` Weather, Recycle Bin, and USB Ejector docklets.

---

## 11. Themes & Visual Customization

### Built-in Themes & Classic Suite
WayPlank ships with 6 built-in themes and an adaptive dynamic GTK theme engine:
1. **Default**: Modern adaptive GTK engine with translucent glass styling and desktop accent color wiring.
2. **Arian Theme Dark**: Modern dark translucent glass with subtle border illumination.
3. **Arian Theme Light**: Clean frosted glass designed for light desktop environments.
4. **IFtiger Theme Dark**: Sleek high-contrast dark theme with reverse fillet skirt contributed by downstream collaborator 史有虎 (IFtiger-hu).
5. **IFtiger Theme Light**: Crisp, clean light theme with subtle frosted edges.
6. **Transparent**: Ultra-minimalist borderless design showing only floating icons.

### True Dynamic Real-Time Light/Dark System Theming
Starting in **v0.6.2.3**, WayPlank features multi-bus and filesystem convergence for instantaneous system theme tracking:
- **FreeDesktop Settings Portal (Linux & FreeBSD)**: Intercepts `color-scheme` key changes over D-Bus (`org.freedesktop.portal.Settings`).
- **GNOME Shell GSettings (Linux & FreeBSD)**: Directly tracks `org.gnome.desktop.interface.color-scheme`.
- **KDE Plasma Inotify Monitoring (Linux & FreeBSD)**: Monitors `~/.config/kdeglobals` for immediate color changes under KDE Plasma 6.
- **Windows Personalization Registry (`AppsUseLightTheme`)**: Watches `HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\AppsUseLightTheme` (`RegNotifyChangeKeyValue`) for instant Dark/Light mode tracking on Windows 10/11+.
- **Dynamic Counterpart Swapping & Live Popup Sync**: When the desktop toggles between Dark and Light mode (Linux Portal/GSettings/KDE or Windows `AppsUseLightTheme`), WayPlank automatically switches between paired counterpart themes (*Arian Theme Light* ↔ *Arian Theme Dark*, *IFtiger Theme Light* ↔ *IFtiger Theme Dark*), updates the adaptive `Default` theme, and live-synchronizes `HoverWindow`, `FolderMenuWindow`, `TrayPopupWindow`, and `WindowCardsWindow` with zero dock restarts required.

### Interactive Theme Manager (One-Click Archive Install & Removal)
Starting in **v0.6.2.2**, WayPlank includes an integrated Theme Manager directly within the Preferences dialog (**Preferences → Appearance**):
- **Install Theme (`+` Button)**: Opens a native file chooser dialog (`Gtk.FileChooserNative`). Select any theme archive (`.zip`, `.tar.gz`, `.tar.xz`, `.tar.bz2`) or standalone `.theme` file. WayPlank automatically unpacks, verifies the `dock.theme` structure, presents an interactive multi-theme selection checklist if multiple themes are packaged together, installs it into `~/.local/share/wayplank/themes/` *(Windows: `%LOCALAPPDATA%\wayplank\themes\`)*, and applies it instantaneously!
- **Delete Theme (Trash Button)**: Select any user-installed theme from the dropdown menu and click the trash button to permanently delete it. Built-in system themes are protected against accidental deletion.
- **Manual Installation (100% Plank Compatibility)**: You can also manually drop folders containing `dock.theme` into:
```text
# Linux & FreeBSD
~/.local/share/wayplank/themes/<ThemeName>/dock.theme
~/.local/share/plank/themes/<ThemeName>/dock.theme
~/.themes/<ThemeName>/dock.theme
/usr/share/wayplank/themes/<ThemeName>/dock.theme
/usr/share/plank/themes/<ThemeName>/dock.theme

# Windows
%LOCALAPPDATA%\wayplank\themes\<ThemeName>\dock.theme
```
They will instantly appear in the **Preferences → Theme** dropdown menu.

### Dock Size, Zoom Level & Icons Visual Effects
- **Icon Size**: Adjustable from 24px up to 128px in Preferences → Appearance.
- **Icon Zoom (Magnification)**: When enabled, icons smoothly magnify up to 200% under the mouse cursor, with physics-based smooth interpolation.
- **Anticipate Icon Zoom Toggle**: Located in **Preferences → Behaviour**. Controls whether the zoom engine claims an anticipatory approach runway above the dock (`true`, classic Plank behavior) or operates via an on-demand hysteresis flip-flop (`false`, maximum click passthrough for overlapping windows behind the dock).
- **Icons Visual Effects & Effect Duration**: At the bottom of **Preferences → Behaviour**, configure **35 independent visual effect styles** across four homogeneous choosers plus a unified speed slider:
  - **Launch Effect** (`launch-animation`): `Bounce` *(default)*, `Elastic`, `Pulse`, `Spring`, `Ripple`, `Flip`, `Swing`, `Flash`, or `None`.
  - **Focused App** (`active-highlight`): `Classic Box` *(default)*, `Icon Glow`, `Spotlight`, `Rounded Card`, `Accent Bar`, `Rim Halo`, `Floor Reflection`, or `None`.
  - **Add Effect** (`pin-animation`): `Poof Appear` *(default)*, `Grow & Fade`, `Unwind Spin`, `Shard Assemble`, `Materialize`, `3D Flip In`, `Pulse Converge`, `Pixel Assemble`, or `None` — constructive arrival animations rendered live at 60 FPS inside the dock slot (tracking live Icon Zoom scale with zero jump). Fires exclusively on explicit user pin/drop actions (never on startup, transient windows, or accordion expand/collapse). On upgrades from older profiles, automatically initializes to mirror your configured `Remove Effect` with zero error popups.
  - **Remove Effect** (`unpin-animation`): `Poof Cloud` *(default)*, `Shrink & Fade`, `Implode Spin`, `Shatter Burst`, `Vaporize`, `3D Tumble`, `Shockwave`, `Pixel Dissolve`, or `None`.
  - **Effect Duration** (`effect-duration`): Continuous `300 ms` – `1500 ms` slider (default `600 ms`, automatically hidden when all four effects are set to `None`).

---

## 12. About WayPlank & The Captain's Hidden Challenge (Easter Egg)

Open **System Menu ➔ About** to view the **About WayPlank** dialog, organized into three top cards:
- **About:** Displays the active release metadata (version, supported operating systems & compositors, homepage link, and GPLv3 license notice).
- **Credits:** Lists WayPlank's maintainer, community contributors, translators, and historic upstream Plank authors.
- **License:** Renders the complete embedded GNU General Public License v3.0 text offline from `GResource`.

![About WayPlank Dialog](images/about-dialog.png)

### 🏴‍☠️ The Captain's Hidden Challenge (Can You Find the Easter Egg?)
Hidden right inside the **About WayPlank** window is a full-dock interactive **Disco & Ocean Anchor Choreography** that wakes up every icon, cycles all launch animations and focus halos in rhythm, and turns your entire dock into a live show!

We won't spoil it directly — here is your **Captain's Clue**:
> *Read [Chapter 13 (Developer Tools)](#13-developer-tools--debugging) below to see the **secret 3-modifier keyboard chord** used by WayPlank developers. Now open **About WayPlank**, hold that **exact same developer chord**, and use the **opposite mouse button** right on the **WayPlank anchor logo**!*
> *(Press any key or click anywhere at any time to stop the show cleanly.)*

---

## 13. Developer Tools & Debugging

WayPlank embeds a lightweight, zero-overhead **Developer Tools** inspector directly into the dock so theme authors, power users, and contributors can inspect live `.dockitem` bindings, launcher files, themes, and Smart Accordion frecency scores without hunting through hidden directories.

### How to Invoke the Developer Tools Menu
Hold all **three** modifier keys together and right-click:

> **`Ctrl + Alt + Shift + Right-Click`**

*(Note the difference: **`Ctrl + Right-Click`** alone forces the standard System Menu; adding **`Alt + Shift`** appends the **`Developer Tools ▸`** submenu at the bottom.)*

### Dock-Level Developer Actions
Invoke **`Ctrl + Alt + Shift + Right-Click`** on **empty dock space, a separator, a placeholder, or an accordion expander (`›|` / `«|`)**:
- **`Open config folder`:** Opens the active dock's configuration directory (`~/.config/wayplank/<dock>/` on Linux/FreeBSD or `%LOCALAPPDATA%\wayplank\<dock>\` on Windows) directly in your file manager.
- **`Open current theme file`:** Opens the active theme's `dock.theme` file directly in your default text editor for live inspection/tweaking.
- **`Print app usage ranking`:** Prints the live Top-20 **Smart Accordion frecency ranking** (14-day half-life scores) to `stdout` *(run `wayplank` from a terminal to view the live table)*.

### Item-Level Developer Actions
Invoke **`Ctrl + Alt + Shift + Right-Click`** on **any application launcher, folder drawer, or docklet**:
- **`Print info to stdout`:** Prints the item's live runtime properties (`DockItemFile`, `Text`, `Icon`, `Launcher`, `CustomIcon`, `BrowserProfile`, and `KeepVisible`) to `stdout`.
- **`Open dockitem file`:** Opens that item's `.dockitem` INI file in your default text editor.
- **`Open launcher file`:** Opens the underlying `.desktop` / `.lnk` launcher file in your default text editor.
- **`Print usage score`:** Prints that single item's exact Smart Accordion frecency score breakdown to `stdout`.

### Diagnostic CLI Flags & Environment Recovery
When debugging from a terminal, launch WayPlank with:
```bash
wayplank --replace --debug      # Structured debug logs (HAL detection, window matching, IPC)
wayplank --replace --verbose    # Full verbose trace (including per-event scoring & geometry)
wayplank --shortcuts            # Print full keyboard & mouse cheatsheet in terminal
wayplank --validate-latch PATH  # Run isolated syntax validation on a latch-state.ini profile
```

---

## 14. Command Line Usage, Localization & Packaging

### CLI Commands
```bash
# Start WayPlank
wayplank

# Reload / replace a running WayPlank instance cleanly
wayplank -r
# or: wayplank --reload / wayplank --replace

# Open the Preferences dialog directly
wayplank -p
# or: wayplank --preferences

# Open the Shortcuts & Gestures reference dialog directly
wayplank -s
# or: wayplank --shortcuts

# Run in debug or verbose logging mode
wayplank -d
wayplank -V

# Start or target a specific named dock instance (defaults to dock1)
wayplank -n dock1

# Show current version and build information
wayplank -v
# or: wayplank --version
```

### Multi-Language Translation Catalogs (Release Candidate `V0.8.0`)
WayPlank ships with complete multi-language translation catalogs and an automated translation framework via `po/generate_translations.py`:
- **Complete String Catalogs Ready**: All **684** user-facing strings, tooltips, onboarding cards, settings labels, per-dock scope legends, System Tray mode labels, rename dialogs, visual effect names, map layers, `📍 Pick on Map` / `📍 Pin on Map`, and docklet strings have been fully translated across **9 translated languages** (plus native English `en` = **10 languages total**):
  1. **Simplified Chinese (`zh_CN`)** — Community contribution by 史有虎 (IFtiger-hu).
  2. **Italian (`it`)**
  3. **Spanish (`es`)**
  4. **French (`fr`)**
  5. **Catalan (`ca`)**
  6. **German (`de`)** — Community contribution by Renate Schwiedernoch.
  7. **Ukrainian (`uk`)** — Community contribution by Michailo Buchko.
  8. **Russian (`ru`)** — Community contribution by sfs (`@sfs-pra`).
  9. **Arabic (`ar`)** — Community contribution by ds1s1s1 (`@ds1s1s1`). *(Note: In right-to-left [RTL] locales such as Arabic, WayPlank mirrors the horizontal dock automatically — start/WayPlank anchor on the right, Docklets/System Tray/Trash on the left — and aligns Arabic directional labels accordingly.)*
- **Monolithic Embedded Localization Architecture**: All 9 embedded language catalogs (`684/684` strings — 100%, plus native English = **10 languages**) are designed for monolithic in-memory `GResource` resolution with **Zero Host Pollution** (`0` external files installed in `/usr/share/locale/`), dynamically rendering the dock UI in the user's desktop language based on `LANG` / `LC_MESSAGES` on Linux/FreeBSD and Windows UI locale on Windows.
- **Automatic Browser Translation of the User Guide (`wayplank_user_guide.html`, `FAT 2.6`)**: Opening the User Guide from **Shortcuts & Gestures → Open Complete User Guide (Browser)** extracts `wayplank_user_guide.html` and automatically translates the manual into your active WayPlank locale (`LANGUAGE` / `LC_ALL` / `LC_MESSAGES` / `LANG`, 100% compatible with `"FAT/Test Files/Freedesktop/Localization/switch_lang.sh"` and `switch_lang.ps1` without changing the OS language), complete with a floating top-right language selector (`#wp-lang-select`), mainland China fallback (`res.zvo.cn/translate/translate.js`), and `notranslate` protection for code blocks and Mermaid diagrams.
- **Balanced 600×520 Preferences Geometry**: The Preferences window layout is engineered with compact 600×520 constraints to guarantee that all localized strings fit cleanly with zero horizontal label truncation.
- **Call for Translators**: Contributors can easily add new languages or refine existing strings directly in `po/generate_translations.py`.

### Automated Packaging (Linux `.deb`/`.rpm`, FreeBSD `.pkg` & Windows)
WayPlank provides native, standalone packaging scripts under `builders/{linux,bsd,windows}/` outputting cleanly to `build/{linux,bsd,windows}/`:

- **Debian, Ubuntu & Derivatives (`.deb`)**:
  ```bash
  chmod +x builders/linux/BuildDeb.sh
  ./builders/linux/BuildDeb.sh
  sudo apt install ./build/linux/wayplank_0.8.0_amd64.deb
  ```
  *(Installing or upgrading the `.deb` package automatically signals any running WayPlank process via `SIGWINCH` to re-exec cleanly into the newly installed binary with zero downtime.)*

- **openSUSE, Fedora & RHEL (`.rpm`)**:
  ```bash
  chmod +x builders/linux/BuildRpm.sh
  ./builders/linux/BuildRpm.sh
  # On openSUSE:
  sudo zypper install ./build/linux/wayplank-0.8.0-1.x86_64.rpm
  # On Fedora / RHEL:
  sudo dnf install ./build/linux/wayplank-0.8.0-1.x86_64.rpm
  ```

- **FreeBSD 14.x / 15.x & GhostBSD (`.pkg`, Native on FreeBSD)**:
  ```sh
  chmod +x builders/bsd/BuildPkg.sh
  ./builders/bsd/BuildPkg.sh
  sudo pkg add -f ./build/bsd/wayplank-0.8.0.pkg
  ```

- **Windows `7 ⟷ 11+` (Zero-DLL `.exe` & 64-Bit NSIS Installer, Cross-Compiled on Linux)**:
  ```bash
  WAYPLANK_NO_PROMPT=1 ./builders/windows/BuildNsis.sh
  # Produces build/windows/wayplank.exe (portable Zero-DLL) and build/windows/WayPlank-0.8.0-Setup.exe
  ```

> 💡 **Headless / CI Automation**: All build scripts support non-interactive execution via `WAYPLANK_NO_PROMPT=1` (e.g., `WAYPLANK_NO_PROMPT=1 ./builders/linux/BuildDeb.sh`).

### Configuration File Paths
- **Per-Dock Launchers Directories (`dock1`–`dock4`)**: `~/.config/wayplank/dock<1..4>/launchers/` *(Windows: `%LOCALAPPDATA%\wayplank\dock<1..4>\launchers\`)*
- **First-Run Onboarding Marker**: `~/.config/wayplank/dock1/onboarding-done` *(Windows: `%LOCALAPPDATA%\wayplank\dock1\onboarding-done`)*
- **Persistent Full Profile, `[MultiDock]` Topology & SR Latch Memory**: `~/.config/wayplank/latch-state.ini` *(Windows: `%LOCALAPPDATA%\wayplank\latch-state.ini`)*
- **Non-Destructive Custom Shortcut Names (`Rename Shortcut...`)**: `~/.config/wayplank/launcher-names.ini` *(Windows: `%LOCALAPPDATA%\wayplank\launcher-names.ini`)*
- **Non-Destructive Custom Shortcut Icons (`Change Icon...`)**: `~/.config/wayplank/launcher-icons.ini` *(Windows: `%LOCALAPPDATA%\wayplank\launcher-icons.ini`)*
- **World Clock Selected Cities & Format (`docklet://worldclock`)**: `~/.config/wayplank/world-clocks.ini` *(Windows: `%LOCALAPPDATA%\wayplank\world-clocks.ini`)*
- **Smart LRU App Usage Database**: `~/.local/share/wayplank/app_usage.json` *(Windows: `%LOCALAPPDATA%\wayplank\app_usage.json`)*
- **Folder Drawers**: `~/.config/wayplank/folders/` *(Windows: `%LOCALAPPDATA%\wayplank\folders\`)*
- **Custom Themes**: `~/.local/share/wayplank/themes/` (and legacy `~/.local/share/plank/themes/`; *Windows: `%LOCALAPPDATA%\wayplank\themes\`*)
- **Cache & Temporary Files**: `~/.cache/wayplank/` *(Windows caches, `.lnk` index & auto-extracted GSettings schemas: `%LOCALAPPDATA%\WayPlank\` and `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas\`)*

### GSettings Database & Windows Registry Keys
WayPlank uses GLib **GSettings** across every operating system, backed natively by **dconf** on Linux & FreeBSD and by **`GRegistrySettingsBackend`** (Windows Registry) on Windows.

#### Linux & FreeBSD (`gsettings` / `dconf`)
All per-dock settings are stored in the relocatable schema `net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/` (and `dock2`–`dock4`), with `enabled-docks` under the root schema `net.launchpad.plank`:
```bash
# Read all current dock settings
gsettings list-recursively net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/

# Toggle categorized items, docklets on right (System Tray mode, default true), and WayPlank far-left anchor
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ categorize-items true
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ docklets-on-right true
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ anchor-always-left false

# Set System Tray presentation mode (0 = Off, 1 = Inline, 2 = Popup 2x2) and Inline icon scale (50..100)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ tray-mode 2
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ tray-icon-scale 100

# Configure symmetric Smart Accordions (0 = Off, 1 = Auto-Fit Capacity, 2 = Top Most Used) and click-to-expand mode
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pinned-accordion-mode 2
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pinned-accordion-count 6
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ docklet-accordion-mode 2
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ docklet-accordion-count 1
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ accordion-click-to-expand true

# Toggle dock overflow smooth scrolling
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ scroll-overflow true

# Toggle floating Cairo window preview cards on multi-window click
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ show-window-cards true

# Set window click behavior (0 = Smart, 1 = Focus, 2 = Cycle)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ window-click-behavior 0

# Toggle 1px edge pressure reveal barrier
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pressure-reveal false

# Change dock theme
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ theme 'Arian Theme Light'

# Set system menu access mode (1 = Docklets Only, 2 = Docklets Fallback, 3 = All Icons, 4 = Dedicated Icon)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ system-menu-access 2

# Toggle anticipatory icon zoom runway (false = strict click passthrough for overlapping windows)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ anticipate-zoom true

# Toggle screen space reservation / panel mode (SR flip-flop automatically disables Hide Dock & Icon Zoom)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ reserve-space true

# Configure Icons Visual Effects & Effect Duration (300–1500 ms)
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ launch-animation 0
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ active-highlight 0
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ pin-animation 0
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ unpin-animation 0
gsettings set net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/ effect-duration 600
```

#### Windows (`GRegistrySettingsBackend` — Windows Registry)
On Windows, WayPlank compiles and auto-extracts its GSettings schemas to `%LOCALAPPDATA%\WayPlank\glib-2.0\schemas\` at startup and stores **all 49 keys** (using the exact same key names listed below) natively in the Windows Registry:
- **Dock 1 settings (`dock1`, plus `dock2`–`dock4` when active):** `HKEY_CURRENT_USER\Software\GSettings\net\launchpad\plank\docks\dock1`
- **Root schema (`enabled-docks`):** `HKEY_CURRENT_USER\Software\GSettings\net\launchpad\plank`
- **Start on Login (`Autostart`):** `HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run` (value `WayPlank`)

```cmd
:: Read all customized WayPlank settings from the Windows Registry (Command Prompt / PowerShell)
reg query "HKCU\Software\GSettings\net\launchpad\plank\docks\dock1"

:: Change dock theme (string values are stored as REG_SZ)
reg add "HKCU\Software\GSettings\net\launchpad\plank\docks\dock1" /v theme /t REG_SZ /d "Arian Theme Dark" /f

:: Set icon size or booleans (integers and booleans 0/1 are stored as REG_DWORD)
reg add "HKCU\Software\GSettings\net\launchpad\plank\docks\dock1" /v icon-size /t REG_DWORD /d 48 /f
reg add "HKCU\Software\GSettings\net\launchpad\plank\docks\dock1" /v reserve-space /t REG_DWORD /d 1 /f

:: Inspect Start on Login autostart entry
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v WayPlank
```
*(Keys that have never been modified from their schema defaults do not appear in `reg query` until changed once; WayPlank also mirrors per-dock `[MultiDock]` overrides and `[LatchState]` in `%LOCALAPPDATA%\wayplank\latch-state.ini`.)*

#### Complete 49-Key GSettings Reference (`net.launchpad.plank.dock.settings`)

| GSettings Key | Type | Default | Description |
| :--- | :---: | :---: | :--- |
| `theme` | `s` | `'Arian Theme Light'` | Active dock theme (`Default`, `Arian Theme Dark/Light`, `IFtiger Theme Dark/Light`, `Transparent`, or custom). |
| `position` | `enum` | `'bottom'` | Screen edge placement (`bottom`, `top`, `left`, `right`). |
| `monitor` | `s` | `''` | Connector name of the pinned monitor (`''` = automatically follow the desktop's Primary Display). |
| `alignment` | `enum` | `'center'` | Dock placement along the screen edge (`fill`, `start`, `end`, `center`). |
| `items-alignment` | `enum` | `'center'` | Icon alignment inside `fill` panel mode (`start`, `end`, `center`). |
| `icon-size` | `i` | `48` | Base icon size in pixels (`24`–`128`). |
| `offset` | `i` | `0` | Dock offset along the screen edge (`-100` to `100` percent). |
| `zoom-enabled` | `b` | `true` | Enable smooth cursor hover icon magnification. |
| `zoom-percent` | `i` | `150` | Icon magnification percentage when `zoom-enabled` is `true` (`100`–`200`). |
| `anticipate-zoom` | `b` | `true` | Claim anticipatory hover runway (`false` = strict 60px input mask passthrough until hover). |
| `hide-mode` | `enum` | `'intelligent'` | Auto-hide behavior (`none`, `intelligent`, `auto`, `dodge-maximized`, `window-dodge`, `dodge-active`). |
| `hide-delay` | `i` | `0` | Delay in milliseconds before hiding the dock (`0`–`5000`). |
| `unhide-delay` | `i` | `0` | Delay in milliseconds before revealing the dock (`0`–`5000`). |
| `pressure-reveal` | `b` | `false` | Require 1px physical screen-edge contact to reveal the hidden dock. |
| `reserve-space` | `b` | `false` | Reserve exclusive screen strut space (Panel Mode; SR latch with `hide-mode` and `zoom-enabled`). |
| `scroll-overflow` | `b` | `false` | Enable smooth mouse-wheel panning when icons exceed monitor width/height. |
| `tooltips-enabled` | `b` | `true` | Show text tooltips (`HoverWindow`) when hovering dock icons. |
| `lock-items` | `b` | `false` | Lock dock icons against drag-off unpinning or drag reordering. |
| `auto-pinning` | `b` | `true` | Automatically pin newly dropped launchers. |
| `launch-animation` | `i` | `0` | Icon launch animation (`0` Bounce, `1` Elastic, `2` Pulse, `3` Spring, `4` Ripple, `5` Flip, `6` Swing, `7` Flash, `8` None). |
| `active-highlight` | `i` | `0` | Focused app indicator (`0` Classic Box, `1` Icon Glow, `2` Spotlight, `3` Rounded Card, `4` Accent Bar, `5` Rim Halo, `6` Floor Reflection, `7` None). |
| `pin-animation` | `i` | `0` | Pin/drop arrival effect (`0` Poof Appear, `1` Grow & Fade, `2` Unwind Spin, `3` Shard Assemble, `4` Materialize, `5` 3D Flip In, `6` Pulse Converge, `7` Pixel Assemble, `8` None). |
| `unpin-animation` | `i` | `0` | Unpin removal effect (`0` Poof Cloud, `1` Shrink & Fade, `2` Implode Spin, `3` Shatter Burst, `4` Vaporize, `5` 3D Tumble, `6` Shockwave, `7` Pixel Dissolve, `8` None). |
| `effect-duration` | `i` | `600` | Visual effect duration in milliseconds (`300`–`1500`). |
| `window-click-behavior` | `i` | `0` | Click action on running apps (`0` Smart Focus/Minimize, `1` Focus Only, `2` Cycle Windows). |
| `show-window-cards` | `b` | `true` | Open floating Cairo `WindowCardsWindow` when clicking multi-window apps. |
| `restore-minimized-windows` | `b` | `true` | Unminimize windows when activating an application. |
| `pinned-only` | `b` | `false` | Show only pinned launchers (`false` = show unpinned running apps). |
| `current-workspace-only` | `b` | `false` | Track and display only windows on the active virtual workspace (KWin, Mutter & Windows 10/11+). |
| `show-running-indicators` | `b` | `true` | Render illuminated dots beneath running applications and folders. |
| `show-attention-indicators` | `b` | `true` | Animate and highlight applications requesting urgent attention. |
| `categorize-items` | `b` | `true` | Automatically group items into `[Folders] | [Pinned Apps] | [Running Apps] | [Docklets] | [Trash]`. |
| `docklets-on-right` | `b` | `true` | Place Docklets before Trash in System Tray style (`false` = place Docklets after Folders). |
| `anchor-always-left` | `b` | `true` | Pin the dedicated WayPlank icon at index `0` on the far left (`MONLMIP Rank 1`). |
| `tray-mode` | `i` | `0` | System Tray presentation mode (`0` Off, `1` Inline icons, `2` Popup `2×2` mosaic icon; per-dock `Dock1..4TrayMode` in `[MultiDock]`; defaults to `2` in *WayPlank Explorer*). |
| `show-tray` | `b` | `false` | Legacy boolean mirror synchronized with `tray-mode != 0` (independent per dock `Dock1..4ShowTray` in `[MultiDock]`). |
| `tray-icon-scale` | `i` | `100` | Compact icon & slot scale percentage for **Inline** System Tray icons (`50`–`100`; hidden in `Off` and `Popup 2×2` modes). |
| `system-menu-access` | `i` | `4` | System Menu access (`1` Docklets Only, `2` Docklets with Fallback, `3` All Icons, `4` Dedicated Icon). |
| `show-dock-item` | `b` | `false` | Legacy Plank alias synchronized with `system-menu-access = 4`. |
| `accordion-docklets` | `b` | `true` | Legacy mirror synchronized with `docklet-accordion-mode != 0` for downgrade safety. |
| `docklet-accordion-mode` | `i` | `2` | Smart Docklet Accordion (`0` Off, `1` Auto-Fit Capacity, `2` Top Most Used; per-dock in `[MultiDock]`). |
| `docklet-accordion-count` | `i` | `1` | Number of most-used docklets kept visible in `Top Most Used` mode (`1`–`14`; per-dock in `[MultiDock]`). |
| `pinned-accordion-mode` | `i` | `2` | Smart Pinned / All Accordion (`0` Off, `1` Auto-Fit Capacity, `2` Top Most Used; works in Categorized & Free Mode; per-dock in `[MultiDock]`). |
| `pinned-accordion-count` | `i` | `6` | Number of most-used items kept visible in `Top Most Used` mode (`1`–`20`; per-dock in `[MultiDock]`). |
| `accordion-click-to-expand` | `b` | `true` | Expand accordions on click instead of pointer hover. |
| `accordion-delay` | `u` | `1000` | Auto-collapse delay in milliseconds (`500`–`20000`). |
| `dock-items` / `free-dock-items` / `categorized-dock-items` | `as` | `[]` | Ordered `.dockitem` filename arrays for active, free, and categorized item order. |

*(Plus `enabled-docks` (`as`, default `['dock1']`) under the root `net.launchpad.plank` schema.)*

#### Per-Item `.dockitem` Keys (`~/.config/wayplank/dock1/launchers/*.dockitem` · Windows: `%LOCALAPPDATA%\wayplank\dock1\launchers\*.dockitem`)
- `Launcher`: Target URI (`file:///.../*.desktop` on Linux/FreeBSD; `file:///C:/.../*.lnk`, `file:///C:/.../*.exe`, or `aumid://<AppUserModelID>` on Windows; directory `file:///...`; or `docklet://<name>`).
- `KeepVisible`: When `true`, exempts this pinned launcher from being collapsed by the Smart Pinned Apps Accordion (**Keep Always Visible** in the right-click menu).
- `BrowserProfile`: Optional browser profile directory (`Default`, `Profile 1`, ...) or display name binding this launcher to a specific Chrome/Chromium/Brave/Edge profile.
- `Locked`: Per-item lock flag.
- `CustomIcon`: Optional custom icon override for folder drawers (`Change Icon...`, persisted across Linux, FreeBSD, and Windows).
- `DockletIcon`: Optional custom icon override for docklets (`Change Icon...`).

---

## 15. Troubleshooting & FAQ

#### Q: How do I open Preferences if the preferences icon is missing?
**A:** Press **`Ctrl + Right-Click`** on **any** application icon, folder drawer, docklet, or empty dock surface to open the WayPlank System Menu unconditionally. You can also run `wayplank --preferences` (or `wayplank.exe --preferences` on Windows) in a terminal.

#### Q: Why do my virtual machines (QEMU) get distinct dock icons?
**A:** WayPlank features an advanced hypervisor instance isolation engine (Issue #14). When running multiple VMs (e.g. `VM-Alpha` and `VM-Beta`), WayPlank inspects each process's command line (Linux `/proc/<pid>/cmdline`, FreeBSD `libprocstat`, Windows PEB/WOW64), ignores generic flags (`-accel kvm`, `-m 512M`), and synthesizes dedicated launchers for each VM. You can pin each VM separately, and clicking a pinned VM icon cold-relaunches that specific machine with its original disk image and flags.

#### Q: Do I need to reboot or log out of GNOME Shell after an update or extension crash?
**A:** **Normally no.** WayPlank's `MutterBackend` deploys its GNOME Shell companion bridge through a content-hashed ES module loader (`impl-<hash>.js`) and runs `gnome-extensions reset` before cycling the extension, clearing `ExtensionState.ERROR` and hot-reloading updated bridge implementations live without ending your session. A one-time GNOME Wayland **log-out / log-in** is only required when upgrading across a release that updates the top-level `extension.js` loader or `metadata.json` version, because GNOME Shell 45+ caches top-level ES module URIs per login session.

#### Q: How do I add an application that is not in the default folders?
**A:**
- **Linux & FreeBSD:** Open your Application Menu (KDE Kickoff, GNOME Dash, Labwc menu) or your file manager (Dolphin, Nautilus, Thunar) at `/usr/share/applications/` (or `~/.local/share/applications/`), and drag the `.desktop` file onto WayPlank — or simply launch the app and right-click its dock icon → **Keep in Dock**.
- **Windows:**
  - Drag any `.lnk` shortcut or `.exe` directly from File Explorer, the Desktop, or your Start Menu (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\` and `%ProgramData%\Microsoft\Windows\Start Menu\Programs\`) onto WayPlank.
  - For **all** installed apps — including **Microsoft Store / UWP / MSIX** apps — press **`Win + R` → `shell:AppsFolder`** (Windows' built-in All Apps virtual folder), right-click any app → **Create shortcut** (creates a real `.lnk` with its `AUMID` on your Desktop), and drag that `.lnk` onto WayPlank.
  - Even faster: every `shell:AppsFolder` app is automatically listed in WayPlank's built-in **Applications Menu** docklet, or you can simply launch the app and right-click its dock icon → **Keep in Dock**.

#### Q: Can I reset WayPlank to its initial default state?
**A:** Yes. On **all platforms** (Linux, FreeBSD, and Windows), you can click **Reset to Default** directly inside the **Preferences** window. For a manual full wipe:
- **Linux & FreeBSD** *(or select option `7) EmptyProfile` in `"FAT/Test Files/Freedesktop/Environment/Test environments.sh"`)*:
  ```bash
  killall wayplank
  rm -rf ~/.config/wayplank/dock1/ ~/.config/wayplank/latch-state.ini
  wayplank &
  ```
- **Windows** *(Command Prompt)*:
  ```cmd
  taskkill /F /IM wayplank.exe
  rmdir /S /Q "%LOCALAPPDATA%\wayplank\dock1"
  del /F /Q "%LOCALAPPDATA%\wayplank\latch-state.ini"
  reg delete "HKCU\Software\GSettings\net\launchpad\plank" /f
  ```
  Then relaunch `wayplank.exe` from the Start Menu or installation folder.

WayPlank will automatically regenerate the clean defaults and present the First-Run Onboarding choice (`WayPlank Classic` vs. `WayPlank Explorer`).

#### Q: WayPlank freezes or fails to start with `Failed to register: Timeout was reached` on Linux (`gdk-pixbuf 2.44+` / `gvfsd-metadata`) — what should I do?
**A:** On modern Linux distributions shipping `gdk-pixbuf 2.44+` with `glycin` (e.g. Ubuntu 25.10/26.04, Fedora 43+, Arch, Debian Sid), an upstream `gvfsd-metadata` loop (`top` shows `gvfsd-metadata` stuck near `100%` CPU, and `journalctl --user` reports `Error: Timeout was reached`) can stall GTK3 icon loading for 25 seconds per SVG icon across GTK apps.
- **Immediate Recovery (no desktop protections disabled):** Restart the hung user metadata daemon and relaunch WayPlank:
  ```bash
  systemctl --user restart gvfs-metadata.service
  killall -9 wayplank
  wayplank &
  ```
- **Capturing a Freeze / Deadlock Stack Trace for a GitHub Bug Report:** Before killing a frozen `wayplank` process on Linux or FreeBSD, capture its live stack trace so the issue can be diagnosed to the exact line:
  ```bash
  # Linux (gdb — requires gdb installed)
  sudo gdb -batch -ex "set pagination off" -ex "thread apply all bt" -p "$(pgrep -n -x wayplank)"

  # FreeBSD (kernel + user stack trace)
  procstat -kk "$(pgrep -n -x wayplank)"
  ```
  Attach that output together with `wayplank -d` logs when opening an issue on GitHub.

---

*WayPlank is free software licensed under the GNU General Public License v3.*  
*Copyright © 2011–2015 Plank Developers | Copyright © 2026-2027 Sergio Melas & WayPlank Contributors.*

