# WayPlank V0.7.5 (Public Beta 6 — Mirrored `Add Effect` Pin/Drop Arrival, Unified Physical-Political Atlas & Interactive Synoptic Weather Map, Solar World Clock `docklet://worldclock` & `8×2` Docklets Grid) Detailed Technical Changelog

> [!NOTE]
> **🧪 ISA-88 QUALIFICATION STATUS: `V0.7.5` PUBLIC BETA 6 — GATE 1 BUILT / OPEN GATE 2 (`945/984` = `96.0%` — `942 [ok]` Qualified [incl. `6.11` Weather Map & `6.22` World Clock Atlas across all 7 platforms] + `3 [ko->ok]` Linux KDE Pre-Verified, `39 [  ]` Pending Gate 2, `16 [NA]`, `0 [ko]` — `2026-12-04`)**  
> `V0.7.5` extends the `100.0%` 7-platform qualified & frozen **`V0.7.4.2`** baseline ([`FAT/2026-12-01 FAT 0.7.4.txt`](../FAT/2026-12-01%20FAT%200.7.4.txt), `970/970`) with Zone 1 Core additions + 1 minimal additive `IPlatformRuntime.http_get_file_sync` binary download helper (`MOC-0.7.5-SATIR-001`, zero compositor/windowing/DnD/Tray HAL edits, `0` new Windows DLLs):
> 1. **Mirrored Pin / Drop Arrival Effects Engine (`Add Effect` / `pin-animation`)**: Homogeneous **4-card Icons Visual Effects bar** (`35` total styles), **live 60 FPS in-dock zoom-synchronized arrival rendering**, **silent upgrade migration** (`PinAnimation = UnpinAnimation`), and **pre-drop Smart Pinned Accordion auto-unfold**.
> 2. **Unified Physical-Political Atlas & Interactive Cairo Solar World Clock (`docklet://worldclock`, `FAT 6.22 [ok]` 7/7)**: Closes the final empty slot in **Preferences → Docklets** into a symmetrical **`8×2` = 16 Docklets grid** (`18` total built-in docklets + opt-in System Tray), delivering a live Cairo globe icon, **`2×` overzone offscreen-cached physical-political world map** with embedded **NASA SRTM `1080×540` 3D NW hillshade**, **`10,229` motorways/highways (`A`/`E`/`I`/`SS`) + `4,097` route shields**, rivers & lakes, permanent disk-cached **adaptive `90m` Copernicus/SRTM DEM**, **real-time solar Day/Night terminator + offline NOAA sunrise/sunset**, **491 embedded offline cities + multi-server online geocoding (`Open-Meteo → Photon → Nominatim`)**, automatic cross-OS DST (Linux/FreeBSD IANA + Windows Registry, zero `#ifdef`), day/night mini analog clocks, instant search, click-to-copy, **`108` embedded SVGs**, and **`659/659` 9-language localization**.
> 3. **Interactive Synoptic Weather Map & Zero-Ban Multi-Server Engine (`lib/Widgets/WeatherMapWindow.vala`, `FAT 6.11 [ok]` 7/7)**: Dedicated resizable/maximizable physical & meteorological atlas sharing the exact same **`2×` overzone** & embedded physical-political engine, featuring **Radar / Temp / None** mutually-exclusive overlays (`512 px` $C^2$ cubic B-spline + quintic rotated-fBm 3D-lit cloud groups + cellular Doppler precipitation OR bicubic thermal heatmap + isotherms), independent **`Relief`**, **`A/SS`**, **`H/L` (Catmull-Rom isobars)**, **`Wind`** (Beaufort arrows + barbs + speed pills), and optional **`TZ` (timezones + solar terminator)** toggles, **`45-minute` disk-cached global synoptic snapshot (`9×5`) + phase-locked `36×15` (`10°`) unified world cloud lattice with `60°×40°` (`7×5`) regional detail tiles** (zero zoom/pan API bursts, zero drag/zoom cloud shifts), automatic **`Open-Meteo → MET Norway (api.met.no)`** multi-server failover (`SynopticQuotaGuard`), and a **`60 s`-debounced manual `↻` Refresh button** synchronized between `WeatherMapWindow` and `WeatherWindow`.
> 4. **Multi-Dock Screenshot Auto-Conceal (`AbstractMain.vala`, `DockWindow.vala`, `ScreenshotDockItem.vala`)**: Clicking the Screenshot docklet transparently conceals all active docks (`dock1`–`dock4`, `alpha = 0` via `Cairo.Operator.CLEAR`) and hover tooltips prior to capture (`200 ms`) without unmapping Wayland/Win32 surfaces or disturbing struts, restoring `alpha = 1` automatically once capture completes.  
> Active 7-Platform FAT Protocol: [`FAT/2026-12-04 FAT 0.7.5.txt`](../FAT/2026-12-04%20FAT%200.7.5.txt) (**`1,000` tests defined / `984` applicable** across 7 platforms: `942 [ok]` qualified + `3 [ko->ok]` pre-verified live on Linux KDE Plasma 6 [`1.4`, `1.14`, `7.17`] + `39 [  ]` pending live Gate 2 across FreeBSD GNOME/KDE/Labwc, Windows 11, and Linux GNOME/KDE/Labwc + `16 [NA]`, `0 [ko]`).

Release Series: **V0.7.x Series (Public Beta 6 — Pre-`V0.8.x` RC Feature Freeze)**  
Current Milestone: **V0.7.5 (Public Beta 6 — Mirrored `Add Effect` Arrival, Unified Physical/Synoptic Weather Map, Interactive Solar World Clock & `8×2` Docklets Grid)**  
Status: **GATE 1 BUILT / OPEN GATE 2 (`945/984` = `96.0%`, `39 [  ]` Pending Live Verification, `0 [ko]`, 8/8 HAL Purity Firewall GREEN on Linux & FreeBSD, Zero-DLL Gate GREEN at 25 Stock OS DLLs on Windows)**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001` Rev `2.14`)
- [`Documentation/Architecture/HAL_COMPOSITORS.md`](../Documentation/Architecture/HAL_COMPOSITORS.md) (`DOC-ARCH-COMP-002`)
- [`Documentation/Architecture/HAL_BUSES.md`](../Documentation/Architecture/HAL_BUSES.md) (`DOC-ARCH-BUS-003`)
- [`Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md`](../Documentation/Architecture/APPLICATION_IDENTITY_ENGINE.md) (`DOC-ARCH-ID-004`)
- [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) (`DOC-ARCH-LIN-007`)
- [`Documentation/Architecture/HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) (`DOC-ARCH-BSD-006`)
- [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md) (`DOC-ARCH-WIN-005`)
- [`Documentation/Architecture/WEATHER_ATLAS_ENGINE.md`](../Documentation/Architecture/WEATHER_ATLAS_ENGINE.md) (`DOC-ARCH-ATLAS-008` Rev `1.1` — `MOC-0.7.5-SATIR-001`)

---

## 1. ✨ Mirrored `Add Effect` Pin / Drop Arrival Engine (`100%` Zone 1 Core — `FAT 1.14`, `13.8`)

- **Independent `Add Effect` (`pin-animation` / `PinAnimation`, `0..8`) & `Remove Effect` (`unpin-animation` / `UnpinAnimation`, `0..8`):**
  - Added `<key name="pin-animation" type="i">` (`0..8`, default `0`) to [`data/glib-2.0/schemas/net.launchpad.plank.gschema.xml`](../data/glib-2.0/schemas/net.launchpad.plank.gschema.xml) (bringing `net.launchpad.plank.dock.settings` to **`48` keys**) and `MAX_PIN_ANIMATION = 8` / `PinAnimation` validation to [`lib/DockPreferences.vala`](../lib/DockPreferences.vala).
  - Upgraded Row 9 `box_visual_effects` (`spacing=8`, `homogeneous=True`) in [`data/ui/preferences.ui`](../data/ui/preferences.ui) and [`lib/Widgets/PreferencesWindow.vala`](../lib/Widgets/PreferencesWindow.vala) into a symmetric **4-card Icons Visual Effects bar** (**`35` independent visual effect styles**):
    1. **`Launch Effect`** (`launch-animation`, 9 styles)
    2. **`Focused App`** (`active-highlight`, 8 styles)
    3. **`Add Effect`** (`pin-animation`, 9 constructive arrival styles): `Poof Appear`, `Grow & Fade`, `Unwind Spin`, `Shard Assemble`, `Materialize`, `3D Flip In`, `Pulse Converge`, `Pixel Assemble`, `None`
    4. **`Remove Effect`** (`unpin-animation`, 9 styles): `Poof Cloud`, `Shrink & Fade`, `Implode Spin`, `Shatter Burst`, `Vaporize`, `3D Tumble`, `Shockwave`, `Pixel Dissolve`, `None`
  - Unified `EffectDuration` (`300–1500 ms`, default `600 ms`) automatically scales speed across all four effects and auto-hides only when all four choosers are `None`.
- **Single-Source-of-Truth Shared Renderer (`lib/Widgets/PoofWindow.vala`):**
  - Extracted `public static void render_effect_frame (...)`, `compute_boosted_accent (...)`, and `get_poof_sprite (...)` supporting both forward removal (`reverse: false` in `PoofWindow`) and reversed constructive arrival (`reverse: true` in `DockRenderer`), with HiDPI `src_scale` tile scaling, zero-snap reversed `Pulse Converge` (Case 6), and smooth icon materialization through coalescing smoke in `Poof Appear` (Case 0).
- **Live 60 FPS In-Dock Zoom-Synchronized Rendering (`lib/DockRenderer.vala`, `FAT 1.14 [ko->ok]` on Linux KDE):**
  - Renders arrival animations directly inside `DockRenderer` (`pin_anims` `Gee.HashMap<DockItem, PinAnimState>`) at the target slot's **exact live zoomed `(draw_region, icon_size, window_scale_factor)`** inside `DockWindow`'s existing `main_buffer` — eliminating 100% of external overlay sizing/zoom jumps under `Icon Zoom` (`100–200%`), eliminating 1-frame pre-animation icon flashes, supporting simultaneous multi-file / multi-dock drops, and requiring zero extra Wayland/Mutter/Win32 surfaces or IPC.
- **Strict Trigger Scope & 5-Level Cascade Hardening (`lib/DragManager.vala`, `lib/Items/DefaultApplicationDockItemProvider.vala`, `lib/HideManager.vala`, `lib/DockController.vala`):**
  - Fires **exclusively** on explicit user pin actions — **never** on startup, transient running apps, or Smart Accordion expand/collapse transitions.
  - **Level-1 Gap Continuity:** Clears `AddTime = 0` and passes `skip_slot_expand: true` across external drops, folder-to-dock drags (`from_drag: true`), and cross-dock drags so already-open zoomed drop gaps never collapse and reopen.
  - **Level-2 Drag Preemption:** `DragManager.drag_begin ()` cancels any in-flight pin animation on `DragItem` (`clear_pin_animations (DragItem)`).
  - **Level-3/4 Multi-Drop & HideManager Lock:** Tracks `deferred_external_pin_items` for multi-file drops and wires `PinAnimationActive` into `HideManager.compute_disabled ()`, `schedule_auto_delete_if_empty ()`, and `is_interaction_active ()`.
  - **Level-5 Re-Entrancy Safety:** Defers `pin_animations_changed (false)` completion signaling out of `initialize_frame ()` via `GLib.Idle.add` + `GLib.WeakRef` (`schedule_pin_animations_done_notify ()`, cancelled cleanly in `cleanup ()`).

---

## 2. 🌍 Unified Physical-Political Atlas, Interactive Solar World Clock (`docklet://worldclock` — `FAT 6.22 [ok]` 7/7) & Synoptic Weather Map (`WeatherMapWindow.vala` — `FAT 6.11 [ok]` 7/7)

- **Closes the Symmetrical `8×2` = 16 Docklets Grid (`data/ui/preferences.ui`, `PreferencesWindow.vala`, `ItemFactory.vala`, `PreferencesDockItem.vala`):**
  - Placed `box_docklet_worldclock` at Row 8 Column 1 alongside `Applications Menu`, turning **Preferences → Docklets** into a balanced **`8×2` = 16 Docklets** grid (**`18` total built-in docklets** including Trash & Preferences, plus opt-in System Tray).
- **Embedded Offline Coarse Global Physical-Political Atlas (`data/docklets/` + `data/plank.gresource.xml`):**
  - Five compact gzipped datasets compiled directly into `GResource` (`0` runtime external files, works 100% offline up to `OFFLINE_MAX_ZOOM = 5.5×` with `• Offline` HUD indicator):
    1. `world-map-110m.dat` (`44.5 KB` — Natural Earth 110m vector coastlines & country boundaries)
    2. `world-cities.tsv` (`11.3 KB` — `491` world cities spanning `UTC-11` to `UTC+12` including half-hour & 45-min zones)
    3. `world-dem.bin` (`77.1 KB` — `1080×540` ridge-preserving delta-encoded NASA SRTM global DEM rendered into Light & Dark 3D NW-hillshaded Cairo surfaces)
    4. `world-hydro-110m.dat` (`8.0 KB` — `37` global major rivers & lakes)
    5. `world-roads.bin` (`168.6 KB` — `10,229` global motorways & secondary highways in 3 zoom-LOD tiers + `4,097` route shields `A1`, `A7`, `A14`, `E70`, `E80`, `SS*`, `I-95`, `G4`…)
- **`2×` Overzone Offscreen Cairo Cache & Aspect-Ratio Clamp (`WorldClockWindow.vala` & `WeatherMapWindow.vala`):**
  - Both maps render static/solar/synoptic base layers into a **`2×` pre-panning/pre-zooming offscreen `Cairo.ImageSurface`** (capped `3840×2160`) blitted in **`0.2 ms`** during interactive drag/zoom (`out_of_overzone` auto-rebuilds before any blank edge can appear) with latitude aspect-ratio clamping (`(LAT_MIN + LAT_MAX) * 0.5 = +11.0°`) guaranteeing **zero empty top/bottom bars** at any window aspect ratio.
  - Progressive HD upgrade (`50m` Natural Earth coastlines/lakes/rivers/glaciers/admin-1, `10m` cities, and `140k+` GeoNames towns via `cdn.jsdelivr.net → fastly.jsdelivr.net → raw.githubusercontent.com` multi-CDN failover) plus zoom-adaptive **`12×8` `90m` Copernicus/SRTM Local DEM (`LocalDemGrid`)** snapped to deterministic `1°/2°/4°` geographic cells and cached **permanently on disk** (`<user_cache>/wayplank/atlas_cache/dem90_*.bin`) with automatic **`Open-Meteo → OpenTopoData SRTM90m`** (`1.25 s` paced) failover.
- **Interactive Cairo Solar World Clock (`lib/Widgets/WorldClockWindow.vala`, `lib/Items/WorldClockDockItem.vala`, `data/docklets/worldclock.svg`):**
  - Pure Zone 1 Cairo globe dock icon (honoring `CustomIcon`), live multi-timezone hover tooltip, real-time solar Day/Night terminator + offline **NOAA sunrise/sunset** readout, **`Relief` & `A/SS` layer toggles** (with Timezones & Solar terminator always active), **multi-server online geocoding (`Open-Meteo → Photon → Nominatim`)**, **zero-`#ifdef` cross-OS DST** (`TimeZone.identifier(iana_id)` → `win_tz_id` → `std_offset_sec`), day/night `MiniAnalogClock` cards, `24h`/`Sec`/`Reset`, click-to-copy, and `~/.config/wayplank/world-clocks.ini` persistence.
- **Interactive Synoptic Weather Map & Zero-Ban Multi-Server Engine (`lib/Widgets/WeatherMapWindow.vala`, `lib/Widgets/WeatherWindow.vala`, `lib/Items/WeatherDockItem.vala`):**
  - Resizable/maximizable physical & synoptic atlas accessible via `"🌍 Weather Map..."` in `WeatherWindow` or docklet context menu:
    - **Mutually-exclusive overlay dropdown (`Radar` / `Temp` / `None`)**: **Multi-Agency Hybrid Satellite IR + Synoptic Model Cloud Engine** (`640 px` Option A fusion combining real-time `1024×512` `EPSG:4326` geostationary IR from **SSEC RealEarth `globalir`** ➔ **EUMETSAT `mumi:worldcloudmap_ir108`** failover ➔ validated `< 6 h` stale cache ➔ **100% pure `512 px` $C^2$ cubic B-spline + rotated fBm fallback**, governed by **Per-Opening 5-Gate Integrity + 3-Fold Planetary Round-Robin Cross-Validation** over `lat ∈ [-50°, +60°]` & persisted Last-Known-Good `sat_calibration.ini`, plus 3D NW sunlight & cellular Doppler rain) OR `144×84` bicubic thermal heatmap + Catmull-Rom isotherms + temperature badges. See [`Documentation/Architecture/WEATHER_ATLAS_ENGINE.md`](../Documentation/Architecture/WEATHER_ATLAS_ENGINE.md).
    - **Independent toolbar toggles**: `Relief` (global SRTM + `90m` DEM + elevation isoipses), `A/SS` (highways & shields), `H/L` (adaptive `2`/`4 hPa` Catmull-Rom isobars + viewport `H`/`L` centers), `Wind` (screen-aligned Beaufort arrows with halo, barbs & speed pills), optional `TZ` (timezone meridians + solar terminator), `−`/`+`/`⌂`/`°C`/`Auto`, and **`↻` manual Refresh button** (`_("Refresh Weather")`) protected by a **shared `60 s` anti-ban cooldown** across `WeatherMapWindow` and `WeatherWindow`.
    - **Zero-Ban `SynopticQuotaGuard` & Unified `36×15` (`10°`) Cloud Lattice**: Fetches **1 global snapshot (`9×5 = 45` pt, `[-180..+180] × [-60..+76]`, Windows-safe `< 550` char URL)** persisted on disk for **`45 minutes`** (`<user_cache>/wayplank/atlas_cache/synoptic_*.json`, `0` network calls on zoom/pan/reopen, calm `45-min` background poll while open, `6 h` offline stale-while-revalidate fallback), merging snapped phase-locked **`60°×40°` (`7×5 = 35` pt, exact `10°` integer coordinates, `30 s` minimum inter-fetch gap)** regional tiles into one unified `36×15` world cloud lattice (`fine` cells lock and never overwrite) — mathematically eliminating zoom-out squares, drag shifts, and API bursts.
    - **Automatic Multi-Server Failover**: Detects `HTTP 429` / `"error":true` / `"limit"` and puts Open-Meteo on a `10-min` cooldown, transparently failing over to **MET Norway (`api.met.no`, keyless, `4×3` paced at `180 ms/pt`)** for both the synoptic map and `WeatherDockItem` faceplate (`metno_symbol_to_wmo()`).

---

## 3. 📌 Pre-Drop Smart Pinned Accordion & Silent Upgrade Migration (`FAT 1.4`, `7.17` `[ko->ok]` on Linux KDE)

- **Pre-Drop Smart Pinned Accordion Auto-Unfold (`lib/DragManager.vala`, `FAT 1.4 [ko->ok]` on Linux KDE):** Hovering an external `.desktop`/app drag over the pinned zone automatically unfolds the collapsed Smart Pinned Accordion *before* drop so the user sees and targets the exact insertion slot.
- **Silent Backward-Compatible Upgrade Migration (`lib/DockPreferences.vala`, `FAT 7.17 [ko->ok]` on Linux KDE):** Silently initializes missing `PinAnimation` from existing `UnpinAnimation` when loading pre-`V0.7.5` `latch-state.ini` profiles with zero `"Load environment failed"` dialog.
- **Multi-Dock Screenshot Auto-Conceal (`lib/Factories/AbstractMain.vala`, `lib/Widgets/DockWindow.vala`, `lib/Items/ScreenshotDockItem.vala`):** Conceals all active docks (`dock1`–`dock4`) to `alpha = 0` (`Cairo.Operator.CLEAR`) and hides hover tooltips `200 ms` before triggering `Hal.Telemetry.Screenshot.*` (keeping surfaces mapped for zero Wayland/Mutter/Win32 strut or focus disruption), then restores `alpha = 1` automatically (`1000 ms` full/window, `3000 ms` interactive region) via static non-capturing timers (`0` Pitfall #14 UAF risk).

---

## 4. 🌍 Localization (`659/659` — 9 Languages) & Full 3-OS Gate 1 Build Matrix (`2026-12-04`)

- Added 53 new keys (`11` for `Add Effect` / `Remove Effect` + `42` for `World Clock` & `Weather Map` layers/tooltips) in [`po/generate_translations.py`](../po/generate_translations.py) across all 8 `.po` catalogs + English (**`659/659` strings**, zero edits to existing community translations).
- All 3 OS monoliths embed updated [`Documentation/USER_GUIDE.md`](../Documentation/USER_GUIDE.md) (`48` GSettings keys, `35` visual effects, `18` built-in docklets, `659/659` strings):

| Target Platform | Canonical Builder | Deliverable | Firewall / Gate Status |
| :--- | :--- | :--- | :--- |
| **Linux (`.deb` + ELF)** | `WAYPLANK_NO_PROMPT=1 ./builders/linux/BuildDeb.sh` | `build/linux/wayplank`, `build/linux/wayplank_0.7.5_amd64.deb` | ✅ **8/8 HAL Purity Firewall GREEN**, `0` warnings, `0` Pitfall #14 UAFs, `659/659` |
| **Linux (`.rpm`)** | `WAYPLANK_NO_PROMPT=1 ./builders/linux/BuildRpm.sh` | `build/linux/wayplank-0.7.5-1.x86_64.rpm` | ✅ **8/8 HAL Purity Firewall GREEN**, `0` warnings, `0` Pitfall #14 UAFs, `659/659` |
| **Windows (`7 ⟷ 11+`)** | `WAYPLANK_NO_PROMPT=1 ./builders/windows/BuildNsis.sh` | `build/windows/wayplank.exe` (`23 MB`), `build/windows/WayPlank-0.7.5-Setup.exe` (`7.7 MB`) | ✅ **Zero-DLL Gate GREEN** (`25` evergreen Windows OS DLLs only), `659/659` |
| **FreeBSD (`14.x`/`15.x`)** | `WAYPLANK_NO_PROMPT=1 ./builders/bsd/BuildPkg.sh` | `build/bsd/wayplank`, `build/bsd/wayplank-0.7.5.pkg` (`4.1 MB`) | ✅ **8/8 HAL Purity Firewall GREEN**, `0` warnings, `0` UAFs, `659/659` |
