# 🛰️ WAYPLANK WEATHER ATLAS & TRIPLE-AGENCY FUZZY ENSEMBLE SATELLITE IR ENGINE (`WEATHER_ATLAS_ENGINE`)

> **Canonical Engineering & Mathematical Specification for the Unified Physical-Political Atlas, Triple-Agency Fuzzy Satellite IR Ensemble (`NOAA nowCOAST 2K` + `SSEC` + `EUMETSAT`), Byzantine Cross-Agency Consensus, 3-Fold Round-Robin Cross-Validation & Amortized Self-Healing Degradation**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-ATLAS-008` • **Revision `2.6`** (`2026-12-31` • **`MOC-0.8.0-RC1-SYNC-001` — `V0.8.0` RC1 CONCLUDED & FROZEN `984/984` `100.0%` 7-Platform Qualified:** Promoted `V0.8.0` RC1 hardening to Frozen As-Built — `private static` off-thread widget finalization guard across all 10 `WeatherMapWindow`/`WorldClockWindow` worker spawners (`GLib.WeakRef` only), `45 s` idle grace atlas RAM reclamation (`WorldMapData.schedule_idle_reclaim()` + `GlobalDemAtlas.release_cached()`), unidirectional per-session `LiveRadarJob` quality governor hysteresis, `global_retry_id` teardown cancellation + `WorldClockConfig.cities_mutex`, cross-OS atomic `http_get_file_sync` download hardening (Linux/BSD unique `.tmp.<pid>.<time>` + `curl -L` + `st_size > 0`; Windows `read_err` tracking), World Clock one-shot `📍 Pin on Map` + selected-only pins + `1-per-IANA` in-place replacement + universal `(DST)` tag, zoom-preserving `⌂` Home centering across both atlases, and 10-language (**`684/684`**) HUD localization)  
> **Companion Architecture Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) • [HAL_BUSES.md](HAL_BUSES.md) • [APPLICATION_IDENTITY_ENGINE.md](APPLICATION_IDENTITY_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)  
> **Governed Source Modules:** `lib/Widgets/WeatherMapWindow.vala` • `lib/Widgets/WorldClockWindow.vala` • `lib/Widgets/WeatherWindow.vala` • `lib/Items/WeatherDockItem.vala` • `hal/Interfaces/IPlatformRuntime.vala` (`http_get_file_sync`) • `hal/{Freedesktop,Linux,BSD,Windows}/`

---

## 📌 Table of Contents

1. [ISA-88 MOC Governance & Evolution (`Rev 1.1` ➔ `Rev 2.0` TMR Fuzzy Ensemble)](#1-isa-88-moc-governance--evolution-rev-11--rev-20-tmr-fuzzy-ensemble)
2. [Triple-Agency Reinforcing Ensemble & Multi-Domain Redundancy Architecture](#2-triple-agency-reinforcing-ensemble--multi-domain-redundancy-architecture)
   - [2.1 Master Triple-Agency Fuzzy Ensemble & Dual-Chain Architecture Diagram](#21-master-triple-agency-fuzzy-ensemble--dual-chain-architecture-diagram)
   - [2.2 Complete Cross-Domain Multi-Agency Redundancy & Candidate Audit Matrix](#22-complete-cross-domain-multi-agency-redundancy--candidate-audit-matrix)
   - [2.3 Graceful Fuzzy Degradation State Machine (`3/3 ➔ 2/3 ➔ 1/3 ➔ SWR ➔ Model ➔ Offline`)](#23-graceful-fuzzy-degradation-state-machine-33--23--13--swr--model--offline)
   - [2.4 Progressive Non-Blocking Startup & Ensemble Reinforcement Sequence](#24-progressive-non-blocking-startup--ensemble-reinforcement-sequence)
3. [Unified `36×15` World Lattice & Physical-Political Atlas Engine](#3-unified-3615-world-lattice--physical-political-atlas-engine)
   - [3.1 Embedded Offline Datasets & `2×` Overzone Offscreen Cairo Cache](#31-embedded-offline-datasets--2-overzone-offscreen-cairo-cache)
   - [3.2 Phase-Locked `10°` World Lattice & C² Uniform Cubic B-Spline Interpolation](#32-phase-locked-10-world-lattice--c2-uniform-cubic-b-spline-interpolation)
   - [3.3 Quintic `37°`-Rotated Domain-Warped fBm (Base Cloud Texture)](#33-quintic-37-rotated-domain-warped-fbm-base-cloud-texture)
4. [Per-Agency 5-Gate Integrity, Pooled `240°` 3-Fold Round-Robin CV & Byzantine Consensus](#4-per-agency-5-gate-integrity-pooled-240-3-fold-round-robin-cv--byzantine-consensus)
   - [4.1 Cross-Agency Validation & Quality Scoring Pipeline Diagram](#41-cross-agency-validation--quality-scoring-pipeline-diagram)
   - [4.2 Gates 1–3: Structural, Dynamic-Range & Grayscale Purity](#42-gates-13-structural-dynamic-range--grayscale-purity)
   - [4.3 Gate 4: Non-Polar Ridge-Regularized Weighted Clear-Sky OLS (`lat ∈ [-50°, +60°]`)](#43-gate-4-non-polar-ridge-regularized-weighted-clear-sky-ols-lat--50-60)
   - [4.4 Gate 5: Pooled `240°` 3-Fold Planetary Round-Robin CV (`0 → 1 → 2 → 0`)](#44-gate-5-pooled-240-3-fold-planetary-round-robin-cv-0--1--2--0)
   - [4.5 Gate 6 (New in `Rev 2.0`): Byzantine Cross-Agency Consensus Audit](#45-gate-6-new-in-rev-20-byzantine-cross-agency-consensus-audit)
5. [Fuzzy Quality Index (`Q_k`), *Noisy-OR* Global Reliability (`Q_global`) & Pre-Fused Optimized Cloud Map](#5-fuzzy-quality-index-q_k-noisy-or-global-reliability-q_textglobal--pre-fused-optimized-cloud-map)
   - [5.1 Per-Agency Fuzzy Quality Score `Q_k ∈ [0, 1]`](#51-per-agency-fuzzy-quality-score-q_k--0-1)
   - [5.2 Pre-Fused Optimized Aggregated Cloud Map (`2048×1024` Single-Lookup Buffer)](#52-pre-fused-optimized-aggregated-cloud-map-20481024-single-lookup-buffer)
   - [5.3 *Noisy-OR* Global Quality Index (`Q_global`) & Amortized Degradation Schedule](#53-noisy-or-global-quality-index-q_textglobal--amortized-degradation-schedule)
6. [Option A: Model-Primary + Optimized Ensemble Cloud Fusion & 3D Rendering](#6-option-a-model-primary--optimized-ensemble-cloud-fusion--3d-rendering)
   - [6.1 Pass 1: Hybrid Coverage Synthesis & Automatic Zero-Polar-Gap Continuity](#61-pass-1-hybrid-coverage-synthesis--automatic-zero-polar-gap-continuity)
   - [6.2 Pass 2: 3D NW Sunlight Relief, SE Drop Shadow & Cellular Doppler Rain](#62-pass-2-3d-nw-sunlight-relief-se-drop-shadow--cellular-doppler-rain)
7. [Per-Agency Last-Known-Good (`sat_calibration.ini`), Memory Budget & Catastrophic Outage Matrix](#7-per-agency-last-known-good-sat_calibrationini-memory-budget--catastrophic-outage-matrix)
   - [7.1 Multi-Agency `sat_calibration.ini` Disk Format](#71-multi-agency-sat_calibrationini-disk-format)
   - [7.2 Catastrophic & Partial Outage Escalation Table](#72-catastrophic--partial-outage-escalation-table)
   - [7.3 Circuit Breakers, Poison-Cache Prevention & RAM Budget (`~9 MB` Max)](#73-circuit-breakers-poison-cache-prevention--ram-budget-9-mb-max)
8. [HAL Boundary Contract: `IPlatformRuntime.http_get_file_sync`](#8-hal-boundary-contract-iplatformruntimehttp_get_file_sync)
9. [Empirical 4-Continent, Triple-Agency & Fault-Injection Validation Record (`2026-12-05`)](#9-empirical-4-continent-triple-agency--fault-injection-validation-record-2026-12-05)
10. [78-Hour (`-6h → Live → +72h`) Adaptive 3-Day Weather Timeline & Semi-Lagrangian RK2 Deformation Engine](#10-78-hour--6h--live--72h-adaptive-3-day-weather-timeline--semi-lagrangian-rk2-deformation-engine)
11. [Off-Thread Band-Parallel Concurrency Architecture, Cooperative Lifecycle & Bowtie Risk Model](#11-off-thread-band-parallel-concurrency-architecture-cooperative-lifecycle--bowtie-risk-model)

---

## 1. ISA-88 MOC Governance & Evolution (`Rev 1.0` ➔ `Rev 2.6` As-Built `V0.8.0` RC1 Frozen Weather Engine)

| MOC Control Attribute | Normative Engineering Specification |
| :--- | :--- |
| **Document & MOC ID** | **`DOC-ARCH-ATLAS-008`** (`Rev 2.6` — `2026-12-31`) • **`MOC-0.8.0-RC1-SYNC-001`** *(supersedes `MOC-0.7.5-SATIR-001..005`)* |
| **Approval Authority** | **Sergio Melas** (`sergiomelas@gmail.com`, Maintainer) |
| **Lifecycle Status** | **As-Built Production Baseline (`V0.8.0` RC1 — CONCLUDED & FROZEN `984/984` `100.0%` across all 7 Platforms)** *(Implemented, TMR-verified, and packaged across Linux, FreeBSD & Windows)* |
| **Architectural Paradigm** | **Industrial DCS Triple-Modular Redundancy (TMR) Fuzzy Sensor Fusion:** Instead of a binary switch (`S1 OR S2`), all three independent space/meteorological agencies (**NOAA/NWS `nowCOAST` 2K**, **UW-Madison SSEC `globalir`**, **EUMETSAT `worldcloudmap_ir108`**) are cross-validated, weighted by continuous fuzzy quality scores `Q_k`, and fused into a **single pre-computed `2048×1024` Optimized Aggregated Cloud Map** at full availability, degrading smoothly via the *Noisy-OR* Global Quality Index `Q_global = 1 - ∏ (1 - Q_k)` down to `100%` Pure Numerical Model (`36×15` B-spline) and Offline Physical Atlas. |

### Document Revision History (`DOC-ARCH-ATLAS-008`)

| Revision | Date | Author | Summary of Controlled Changes |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-12-05` | Sergio Melas | Initial Design-Before-Build (`MOC-0.7.5-SATIR-001`): Dual-agency SSEC ➔ EUMETSAT switch, 5-Gate Integrity, 3-Fold Round-Robin CV, Option A fusion, LKG `sat_calibration.ini`, `IPlatformRuntime.http_get_file_sync`. |
| **`1.1`** | `2026-12-05` | Sergio Melas | As-Built Promotion of `MOC-0.7.5-SATIR-001`: Non-polar OLS band (`lat ∈ [-50°, +60°]`), `5/5` compiled-Vala headless self-healing passes, and **4-Continent live verification** (`SAT24`, `NOAA GOES-19 USA & South America`, `IMD INSAT-3D`, `JMA Himawari-9`). |
| **`2.0`** | `2026-12-05` | Sergio Melas | Triple-Agency TMR Fuzzy Ensemble (`NOAA nowCOAST 2K` + `SSEC` + `EUMETSAT`), Gate 6 Byzantine Consensus, `2048×1024` pre-fused mipmap pyramid, `V5` Fluid Volumetric Storm Optics, Conformal Web Mercator (`EPSG:3857`), `6/6` TMR PASS. |
| **`2.1`** | `2026-12-05` | Sergio Melas | `MOC-0.7.5-SATIR-003` Design-Before-Build: 13-hour unified timeline (`past_hours=6&forecast_hours=7`), 3-layer separated rendering, `72×36` `500 hPa` RK2 back-trajectory warp mesh, Centripetal Catmull-Rom (`α = 0.5`) isobars, Ekman-Geostrophic surface wind. |
| **`2.2`** | `2026-12-05` | Sergio Melas | As-Built Promotion of `MOC-0.7.5-SATIR-003`: Live-certified `720 px` pixel-identical `V5` Live-to-Timeline delta anchoring (`C_live_lattice + ΔC`), `±2` ring prominence `H/L` (cap `7`), immutable `SatelliteEnsemble` + `BakeCancelToken` (`GLib.AtomicInt`, zero cross-thread UAF), multilingual bottom HUD legend (Rain Intensity / Temp / Elevation + 4 proportional Beaufort wind arrows + `H/L`), and chained single-instance `WeatherWindow ↔ WeatherMapWindow` multi-dock lifecycle. |
| **`2.3`** | `2026-12-05` | Sergio Melas | `MOC-0.7.5-SATIR-004` (`-6h → Live → +72h` 3-Day Adaptive Timeline): Single-shot `79h` (`221 KB`, `0.36 s`, `45-min` disk cache) Open-Meteo timeline, `47` piecewise-uniform keyframes (`30m` nowcast + `3h` 3-day forecast via `step_to_offset_h()`), 2-Stage On-Demand Cache-Ahead Baker, smooth `+6h → +15h → +72h` `V5` volumetric wind-drifted cloud handoff, Hybrid Ekman + Real `10m` surface wind, `20 FPS` `1×/2×/4×` circular playback, weekday-aware 3-day time pill. |
| **`2.4`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-005` Off-Thread Band-Parallel Concurrency Architecture & Bowtie Risk Governance:** Decoupled `terrain_overzone_cache` from meteo refreshes, added `60 ms` startup arrival coalescing, moved `LiveRadarJob` (`1440×900` `V5` volumetric clouds + Scharr 3D normals + Doppler rain) off the GTK Main Thread onto `N = clamp(cores, 1, 4)` disjoint row-band worker threads (`0` Cairo/Fontconfig/Win32-GDI calls off-thread, cooperative `< 2 ms` `BakeCancelToken` teardown), and added §11 Threading & Bowtie Risk Mermaid diagrams. |
| **`2.6`** | `2026-12-31` | Sergio Melas | **`MOC-0.8.0-RC1-SYNC-001` (`V0.8.0` RC1 As-Built Closure — `CONCLUDED & FROZEN` `984/984` `100.0%` across all 7 Platforms):** Promoted `private static` off-thread widget finalization guards (`GLib.WeakRef` across all 10 worker spawners), `45 s` idle grace atlas RAM reclamation, unidirectional `LiveRadarJob` quality governor hysteresis, `global_retry_id` teardown cancellation + `cities_mutex`, cross-OS atomic `http_get_file_sync` download hardening, World Clock `📍 Pin on Map` / `1-per-IANA` / `(DST)` / zoom-preserving `⌂` Home, and `684/684` 10-language HUD localization (`FAT 6.11`/`6.22` `[ok]` ×7). |

> [!IMPORTANT]
> **THREE ARCHITECTURAL GUARANTEES OF `Rev 2.0`:**
> 1. **Reinforcement at Full Availability (`3/3` Online):** All three agencies fuse into **one pre-computed `2048×1024` Optimized Aggregated Cloud Map** (`~14 km` NOAA sharpness + `100%` SSEC polar continuity + EUMETSAT European reinforcement), eliminating single-satellite stitch seams and dead scanlines while keeping rendering to **1 single fast bilinear lookup per pixel**.
> 2. **Byzantine Fault Tolerance (`Gate 6`):** If any single agency silently serves a frozen, shifted, or corrupted image while the other two agree with Open-Meteo and with each other, cross-agency consensus immediately drops the outlier's weight to `Q_k = 0` without interrupting the map.
> 3. **Amortized Fuzzy Degradation (Zero Cliff Drops):** Losing 1 of 3 agencies drops `Q_global` only from `~0.97` to `~0.88` (imperceptible to the user); losing 2 of 3 smoothly scales fusion toward the Open-Meteo model; losing all 3 falls back cleanly to `100%` Pure `36×15` Numerical Model (`Open-Meteo → MET Norway → Stale Cache → Offline Physical Atlas`).

---

## 2. Triple-Agency Reinforcing Ensemble & Multi-Domain Redundancy Architecture

### 2.1 Master Triple-Agency Fuzzy Ensemble & Dual-Chain Architecture Diagram

```mermaid
flowchart TD
    TRIG["Map Open / 45-min Poll / 60s Manual Refresh"] --> SAT_POOL & MOD_CHAIN_IN

    subgraph SAT_POOL ["🛰️ Independent Satellite IR Agencies (45-min Disk Cache, 0 Open-Meteo Quota)"]
        direction LR
        A1["🇺🇸 Agency 1 — NOAA/NWS nowCOAST\nglobal_longwave_imagery_mosaic\n2048x1024 • ~14 km • 1.85s • ±73°"]
        A2["🇺🇸 Agency 2 — UW-Madison SSEC\nglobalir (1h Composite)\n1024x512 • 100% Polar Coverage"]
        A3["🇪🇺 Agency 3 — EUMETSAT EUMETView\nmumi:worldcloudmap_ir108\n1024x512 • PT3H UTC • ±70°"]
    end

    subgraph VALID_GATE ["🔬 Per-Agency 6-Gate Validation & Fuzzy Quality Scoring (< 0.5 ms)"]
        G13["Gates 1–3: Pixbuf Decode, Dynamic Range, Grayscale Chroma (Unlink Poison Cache)"]
        G45["Gates 4–5: Non-Polar OLS ([-50°..+60°]) + Pooled 240° 3-Fold Round-Robin CV"]
        G6["Gate 6: Byzantine Cross-Agency Consensus (Pairwise Correlation r_kj)"]
        QK["Per-Agency Fuzzy Quality Score Q_k in [0..1] (Res × Age × CV × Consensus)"]
        G13 --> G45 --> G6 --> QK
    end

    subgraph MOD_CHAIN ["🌐 Synoptic Numerical Chain (Low Stratus, Pressure, Wind, Temp, Rain)"]
        MOD_CHAIN_IN["SynopticGrid.fetch_with_failover_sync()"] --> M1["M1: Open-Meteo (9x5 Global + 7x5 Reg3)"]
        M1 -->|"HTTP 429 / Err"| M2["M2: MET Norway api.met.no (4x3, 180ms/pt)"]
        M2 -->|"Offline"| M3["M3: Stale Disk Cache (< 6h SWR)"]
        M3 -->|"Empty"| M4["M4: Offline Physical Atlas (SRTM + Roads + 491 Cities)"]
        M1 & M2 & M3 --> LATTICE["Unified 36x15 Phase-Locked World Lattice (Cloud, Precip, Temp)"]
    end

    LKG["💾 Per-Agency Last-Known-Good Profile (sat_calibration.ini: a_k, b_k, Q_k, rr_index)"]

    A1 & A2 & A3 --> G13
    LATTICE --> G45
    QK -->|"Atomic Save"| LKG
    LKG -.->|"t = 0 ms Cold-Start / M4 Init"| AGG
    QK -->|"Active Agencies (Q_k > 0)"| AGG["⚡ Pre-Fused Optimized Aggregated Cloud Map (2048x1024: dI_ens, sIR_ens, mask_ens)"]
    QK -->|"Noisy-OR: Q_global = 1 - prod(1 - Q_k)"| FUZZY["🎛️ Amortized Fuzzy Weights: sat_w(Q_global), carve_w(Q_global)"]
    AGG --> FUSE["☁️ Option A Hybrid Renderer (768 px @ Q_global >= 0.75, 640 px mid, 512 px model)"]
    FUZZY --> FUSE
    LATTICE --> FUSE
    FUSE --> PASS2["🎨 Pass 2: 3D NW Sunlight + SE Drop Shadow + Cellular Doppler Rain"]
```

### 2.2 Complete Cross-Domain Multi-Agency Redundancy & Candidate Audit Matrix

#### A. Global Satellite IR Agencies Audited Live (`2026-12-05`)

| Agency / Endpoint | Resolution & Speed | Watermark / Chroma | Coverage | Verdict in `Rev 2.0` |
| :--- | :---: | :---: | :---: | :---: |
| **NOAA / NWS `nowCOAST`** (`global_longwave_imagery_mosaic`, US Gov) | **`2048×1024`** (`1.0 MB`, `1.85 s`) | `0` watermark · `chroma = 0.00` (`8-bit gray+alpha`) | `360° × [-73°..+73°]` (`80.8%` opaque) | ✅ **Agency 1 (Primary Anchor, `q_res = 1.00`)** |
| **UW-Madison SSEC `globalir`** (US Academic / NOAA) | `1024×512` (`535 KB`, `2.5 s`) | `0` watermark at `1K` · `chroma = 0.02` | **`360° × [-90°..+90°]` (`100%` polar!)** | ✅ **Agency 2 (Polar + Reinforcer, `q_res = 0.78`)** |
| **EUMETSAT `mumi:worldcloudmap_ir108`** (European Space Agency) | `1024×512` (`500 KB`, `2.5 s`, `PT3H` UTC) | `0` watermark · `chroma = 0.00` | `360° × [-70°..+70°]` (`87.6%` opaque) | ✅ **Agency 3 (EU Reinforcer & Failover, `q_res = 0.74`)** |
| **DWD GeoServer** (`Satellite_worldmosaic_3km_world_ir108_3h`) | `1024×512` (`243 KB`, `0.37 s`) | ❌ Colorized colormap (`chroma = 44.87`) | `±70°` | ❌ **Rejected by Gate 3** (non-radiometric false color) |
| **Iowa Mesonet (`IEM`) / NASA GIBS** | Regional / Optical daytime | N/A | US-only / Daytime only | ❌ **Excluded** (not 24h global IR) |

#### B. Companion Atlas Subsystems (Full Cross-Domain Redundancy)

| Domain | Tier 1 Primary | Tier 2 Live Failover | Tier 3–4 Offline / Catastrophic |
| :--- | :--- | :--- | :--- |
| **Synoptic Weather** | Open-Meteo (`9×5` global + `7×5` reg3) | MET Norway (`api.met.no`, `4×3` paced) | `< 6 h` SWR disk cache ➔ Offline Physical Atlas |
| **90m Local DEM** | Open-Meteo Elevation (Copernicus GLO-90) | OpenTopoData (`srtm90m`, `1.25 s` paced) | Permanent disk cache ➔ Embedded `1080×540` NASA SRTM |
| **HD Vectors** | `cdn.jsdelivr.net` (`50m`/`10m`) | `fastly.jsdelivr.net` ➔ `raw.githubusercontent.com` | Embedded `110m` coastlines, rivers, lakes, `10,229` roads |
| **Geocoding** | Open-Meteo Geocoding | Photon (Komoot) ➔ Nominatim (OSM) | Embedded `491` offline cities |

### 2.3 Graceful Fuzzy Degradation State Machine (`3/3 ➔ 2/3 ➔ 1/3 ➔ SWR ➔ Model ➔ Offline`)

```mermaid
stateDiagram-v2
    [*] --> ColdStart : Map Window Opened

    ColdStart --> LkgFastBoot : Cached PNG(s) + sat_calibration.ini Present
    ColdStart --> PureModelMode : No Cached Satellite PNGs (Async Fetch Running)

    LkgFastBoot --> ProgressiveEnsemble : Agency 1 (NOAA 2K) Ready (< 2s or 2ms Cache)
    PureModelMode --> ProgressiveEnsemble : First Valid Agency Arrives

    state ProgressiveEnsemble {
        [*] --> FullTMR : 3/3 Agencies Valid (Q_global ~ 0.96..0.99)
        FullTMR --> DualRedundant : 1 Agency Down or Byzantine Quarantined (Q_global ~ 0.85..0.94)
        DualRedundant --> SingleAgency : 2 Agencies Down (Q_global ~ 0.45..0.78)
        SingleAgency --> StaleSWR : All Live Agencies Down -> Validated < 6h Cache (Q_global ~ 0.25..0.45)
        DualRedundant --> FullTMR : Cooldown Expires & Agency Recovers
        SingleAgency --> DualRedundant : Cooldown Expires & Agency Recovers
    }

    ProgressiveEnsemble --> PureModelMode : Q_global == 0 (0/3 Agencies Valid -> Catastrophic Sat Outage)
    PureModelMode --> OfflinePhysicalAtlas : Open-Meteo & MET Norway Down & Cache > 6h
    OfflinePhysicalAtlas --> ColdStart : Manual Refresh (60s Cooldown)
```

### 2.4 Progressive Non-Blocking Startup & Ensemble Reinforcement Sequence

```mermaid
sequenceDiagram
    participant UI as WeatherSynopticMapArea (GTK Main Thread)
    participant Disk as Atlas Cache (~/.cache/wayplank or %LOCALAPPDATA%\wayplank)
    participant ModW as Worker: wayplank-meteo-global
    participant SatW as Worker: wayplank-sat-ensemble
    participant NOAA as NOAA nowCOAST (2048x1024, US Gov)
    participant SSEC as SSEC globalir (1024x512, US Acad)
    participant EUM as EUMETSAT worldcloud (1024x512, EU)

    UI->>Disk: Load sat_calibration.ini (Per-Agency LKG + rr_index) [t = 0 ms]
    par Non-Blocking Synoptic & Progressive Satellite Workers
        UI->>ModW: ensure_global_synoptic_async(false)
        ModW->>Disk: synoptic_global_v2.json (< 45 min) OR Open-Meteo -> MET Norway
        ModW-->>UI: GLib.Idle: merge_grid_into_lattice()
    and
        UI->>SatW: ensure_satellite_ensemble_async(false)
        SatW->>NOAA: Stage 1: Cache (<45m) or http_get_file_sync (1.85s) + Gates 1-3
        SatW-->>UI: GLib.Idle: Progressive Delivery #1 (NOAA 2K Ready!)
        SatW->>SSEC: Stage 2: Cache (<45m) or http_get_file_sync (2.5s) + Gates 1-3
        SatW->>EUM: Stage 3: Cache (<45m) or http_get_file_sync (2.5s) + Gates 1-3
        SatW-->>UI: GLib.Idle: Full Ensemble Delivery (Up to 3/3 Agencies!)
    end

    UI->>UI: Run Gates 4-5 (240° Pooled Round-Robin CV) + Gate 6 (Byzantine Consensus)
    UI->>UI: Build Pre-Fused 2048x1024 Optimized Aggregated Cloud Map + Compute Q_global
    UI->>Disk: Atomic Save sat_calibration.ini (rr_index = (rr + 1) % 3)
    UI->>UI: Single-Lookup 768px Option A Render (0.2ms Blit Cached)
```

> [!TIP]
> **Progressive Delivery = Zero Startup Penalty:** Because `wayplank-sat-ensemble` delivers **Agency 1 (NOAA `2048×1024`, `1.85 s`) immediately** via `Idle.add` before fetching `SSEC` and `EUMETSAT` (or in `2 ms` when all three hit the `45-min` disk cache), the user gets crisp `14 km` clouds in under 2 seconds and seamlessly upgrades to the full **3/3 Reinforced Ensemble** seconds later!

---

## 3. Unified `36×15` World Lattice & Physical-Political Atlas Engine

### 3.1 Embedded Offline Datasets & `2×` Overzone Offscreen Cairo Cache
Unchanged from `Rev 1.1`: 5 gzipped/binary datasets embedded in `GResource` (`world-map-110m.dat`, `world-cities.tsv` 491 cities, `world-dem.bin` `1080×540` SRTM, `world-hydro-110m.dat`, `world-roads.bin` `10,229` roads + `4,097` shields), rendered into a `2×` overzone offscreen Cairo cache (`3840×2160` cap, `0.2 ms` affine blit) with aspect-ratio latitude clamping centered at +11.0° (`[-62°, +84°]`).

### 3.2 Phase-Locked `10°` World Lattice & C² Uniform Cubic B-Spline Interpolation
All synoptic grids (global `9×5` + phase-locked `60°×40°` `7×5` regional tiles snapped to exact `10°` integer coordinates) merge into one persistent planetary lattice (`LCOLS = 36`, `LROWS = 15`, fine cells locked against overwrite for 100% drag/zoom invariance) storing `lattice_cloud[540]`, `lattice_precip[540]`, and `lattice_temp[540]`, interpolated via the overshoot-free C² uniform cubic B-spline kernel:
`B(p_0, p_1, p_2, p_3; t) = ((1-t)³ p_0 + (3t³ - 6t² + 4)p_1 + (-3t³ + 3t² + 3t + 1)p_2 + t³ p_3) / 6`

### 3.3 Quintic `37°`-Rotated Domain-Warped fBm (Base Cloud Texture)
`SynopticGrid.world_cloud_fbm(lon, lat)` evaluates 5 octaves with quintic fade 6f⁵ - 15f⁴ + 10f³ and `37°` per-octave rotation (`2.04×` lacunarity), centered at `0.50` scaled `1.65×` onto `[0, 1]`, serving both as the low-stratus texture carrier and the standalone fallback engine when `Q_global = 0`.

---

## 4. Per-Agency 5-Gate Integrity, Pooled `240°` 3-Fold Round-Robin CV & Byzantine Consensus

### 4.1 Cross-Agency Validation & Quality Scoring Pipeline Diagram

```mermaid
flowchart LR
    subgraph PER_SRC ["For Each Candidate Agency k in {NOAA, SSEC, EUMETSAT}"]
        RAW["PNG File"] --> G13["Gates 1–3:\nPixbuf Decode\nOpaque >= 65%\nstd >= 0.055, P95-P05 >= 0.22\nChroma < 12"]
        G13 -->|"FAIL"| UNL["Unlink Corrupt PNG\nTrip Agency Cooldown (600s)\nQ_k = 0"]
        G13 -->|"PASS"| G4["Gate 4 (Train Fold F_rr,\nlat in -50°..+60°):\nRidge OLS a_k, b_k\nCheck a in 0.28..0.66,\nb in -0.45..-0.04"]
        G4 -->|"FAIL"| QUAR["Quarantine Agency k\nTrip Cooldown (600s)\nQ_k = 0"]
        G4 -->|"PASS"| G5["Gate 5 (Unseen 240° Pool\nF_val U F_off, full lat):\ndE_pool > 0.015 AND\nmax(dE_val, dE_off) > 0.020"]
        G5 -->|"FAIL"| QUAR
        G5 -->|"PASS"| REFIT["Global Non-Polar Refit\n(a_clr,k, b_clr,k)\nCompute Base Q_k"]
    end

    REFIT --> G6["Gate 6: Byzantine Cross-Agency Consensus\n(Pairwise Pearson r_kj on Normalized dI_k over Shared Opaque Nodes)"]
    G6 -->|"r_kj >= 0.55 (or Only 1 Agency)"| KEEP["Keep / Reinforce Q_k"]
    G6 -->|"Outlier (r_kj < 0.35 vs >=2 Peers)"| BYZ["Byzantine Reject -> Q_k = 0"]
    KEEP --> ENS["Build 2048x1024 Optimized Aggregated Map\n& Compute Q_global = 1 - prod(1 - Q_k)"]
```

### 4.2 Gates 1–3: Structural, Dynamic-Range & Grayscale Purity
Identical per agency on the background worker via official `Gdk.Pixbuf.from_file()` (Zero-Hack Mandate):
- **Gate 1:** `pw >= 256`, `ph >= 128`, aspect `1.6..2.4`, opaque coverage (`alpha >= 128`) ≥ 65%.
- **Gate 2:** Over valid opaque pixels, luminance σ ≥ 0.055 and `P_95 - P_5 ≥ 0.22`.
- **Gate 3:** Mean RGB chroma `χ̄ < 12.0 / 255` (automatically rejects DWD false-color colormaps and colored error banners).
- **Poison-Cache Rule:** Newly downloaded files failing Gates 1–3 are immediately `unlink()`ed.
- **Resolution-Adaptive Valid-Weighted Local Mean Blur:** Separable box-blur radius `R = max(6, ⌊ pw / 128 ⌋)` (`R = 16 px` on `2048×1024` NOAA, `R = 8 px` on `1024×512` SSEC/EUMETSAT — exact identical `~2.8°` physical angular scale across all resolutions!) ignoring transparent polar pixels.

### 4.3 Gate 4: Non-Polar Ridge-Regularized Weighted Clear-Sky OLS (`lat ∈ [-50°, +60°]`)
For each agency k, fit its own individual radiometric baseline `I_(clear,k)(T) = a_k + b_k · (T / 30°C)` on the non-polar nodes of `Train Fold` `F_rr` (φ ∈ [-50°, +60°], excluding Antarctic/High-Arctic ice caps so polar snow never biases subtropical/North African baselines upward):

`min_(a_k, b_k) ∑_i ∈ F_rr^(non-polar) w_i (a_k + b_k T̃_i - I_(k,i))² + 0.05[(a_k - 0.48)² + (b_k + 0.20)²], w_i = (1 - c_i)³ + 10⁻³`

**Gate 4 Physical Acceptance:**
`a_k ∈ [0.28, 0.66] ∧ b_k ∈ [-0.45, -0.04]`
*(Rejects 100% of inverted LUTs where `b_k > 0` or broken flat imagery.)*

### 4.4 Gate 5: Pooled `240°` 3-Fold Planetary Round-Robin CV (`0 → 1 → 2 → 0`)
The 3 planetary `120°` longitude folds (`0: EU/AF [-40..+80]`, `1: AMER [-160..-40]`, `2: ASIA/PAC [+80..+180 / -180..-160]`) rotate strictly `0 → 1 → 2 → 0` on every map opening:
- Evaluate `Val Fold` `F_val = F_((rr+1)mod 3)`, `3rd Off-Loop Holdout` `F_off = F_((rr+2)mod 3)`, **and** the **Pooled `240°` Out-of-Sample Union** `F_pool = F_val ∪ F_off` across full latitudes `[-60°..+70°]` via top- vs bottom-tertile excess Δ e(·).
- **Hardened `Rev 2.0` Gate 5 Acceptance (Zero Winter False Quarantines + `100%` Fault Rejection):**
  `Δ e(F_pool) > 0.015 ∧ max(Δ e(F_val), Δ e(F_off)) > 0.020`
  *(Why pooled `240°`: empirically proven on `2026-12-05 01:46 CET` that a single winter low-stratus `120°` continent can momentarily dip to `-0.03`, whereas the unseen `240°` planetary union stays strictly positive across all 3 rotations for every healthy agency while dropping below `-0.03` on inverted/stale faults!)*

### 4.5 Gate 6 (New in `Rev 2.0`): Byzantine Cross-Agency Consensus Audit
When M ≥ 2 agencies pass Gates 1–5, compute the pairwise Pearson correlation `r_kj` of their **calibrated radiometric excess** `Δ I_k` vs `Δ I_j` over the `432` non-polar lattice nodes where both are opaque (`~0.05 ms`):
- **Case M = 3 (Full TMR Consensus):** For each agency k, compute its mean agreement `r̄_k = 1 / 2∑_(j ≠ k) r_kj`.
  - If two peers agree tightly (`r_ab ≥ 0.65`) while the third agency disagrees strongly (`r̄_c < 0.35` — e.g., frozen 24h-old frame or shifted projection), agency c is flagged as a **Byzantine outlier** (`q_(cons, c) = 0 ⇒ Q_c = 0`) and quarantined!
  - Otherwise, consensus factor ramps smoothly: `q_(cons, k) = smoothstep(0.30, 0.70, r̄_k) ∈ [0.45, 1.0]`.
- **Case M = 2 (Dual Redundancy):** If `r_12 ≥ 0.45`, both agencies receive `q_cons = 1.0`; if `r_12 < 0.45` (one of the two is stale), the agency with the higher out-of-sample CV score `Δ e(F_pool)` retains `q_cons = 1.0` while the weaker one is penalized to `q_cons = 0.35` (amortized trust!).
- **Case M = 1 (Single Agency):** `q_cons = 1.0` (governed strictly by Gates 1–5).

---

## 5. Fuzzy Quality Index (`Q_k`), *Noisy-OR* Global Reliability (`Q_global`) & Pre-Fused Optimized Cloud Map

### 5.1 Per-Agency Fuzzy Quality Score `Q_k ∈ [0, 1]`
Each validated agency k receives a composite fuzzy quality score:

`Q_k = q_(res, k) · q_(age, k) · q_(cv, k) · q_(cons, k)`

where:
- **Spatial Resolution Factor (`q_(res, k)`):** `1.00` for `2048×1024` (`NOAA nowCOAST`), `0.78` for `1024×512` `1h` (`SSEC`), `0.74` for `1024×512` `PT3H` (`EUMETSAT`).
- **Freshness Factor (`q_(age, k)`):** `1.00` when file age ≤ 45 min, smoothly decaying linearly to `0.35` at `6 h` (`SWR` cache age limit).
- **Out-of-Sample CV Factor (`q_(cv, k)`):** `0.55 + 0.45 * smoothstep(0.015, 0.065, dE_pool_k)`.
- **Byzantine Consensus Factor (`q_(cons, k)`):** From Gate 6 (`0.0` if rejected outlier, `0.35..1.00` otherwise).

### 5.2 Pre-Fused Optimized Aggregated Cloud Map (`2048×1024` Single-Lookup Buffer)
Whenever the active agency set or synoptic lattice updates, `SatelliteEnsemble` builds **one pre-computed Optimized Aggregated Cloud Map** (`ENS_W = 2048`, `ENS_H = 1024` when NOAA `2K` is active, else `1024×512`, built once on the worker/recalibration pass in `~12 ms` and cached in RAM):
- Stores two compact `uint8[]` grids + `uint8[]` validity mask (`~6 MB` max at `2K`, `~1.5 MB` at `1K`, freed on window close):
  1. **`agg_exc[px]`** — Quality-weighted normalized radiometric cloud-top excess (scaled `[0..1] -> [0..255]`):
     `Δ I_ens(φ,λ) = (∑_(k: α_k(φ,λ) ≥ 0.5) Q_k · max(0, I_k(φ,λ) - I_(clear,k)(T_mod(φ,λ)))) / (∑_(k: α_k(φ,λ) ≥ 0.5) Q_k)`
  2. **`agg_steer[px]`** — Quality-weighted local IR filament steering signal (`[-0.35..+0.35] -> [0..255]`):
     `s_(IR, ens)(φ,λ) = (∑_(k: α_k(φ,λ) ≥ 0.5) Q_k · clamp(2.8 (I_k - I_(loc,k)), -0.35, +0.35)) / (∑_(k: α_k(φ,λ) ≥ 0.5) Q_k)`
  3. **`agg_valid[px]`** — `1` if `∑_(k: α_k ≥ 0.5) Q_k > 0`, else `0` (automatically `1` **everywhere on Earth `[-90°..+90°]`** whenever SSEC is active, because SSEC takes `100%` of the denominator weight above `±73°` where NOAA & EUMETSAT are transparent!).

> [!NOTE]
> **Why Pre-Fusing Into One Optimized Cloud Map Is Both Sharper AND Faster:**
> 1. **Different Agency LUTs Align Mathematically:** Because each agency subtracts its *own* OLS-calibrated `I_(clear,k)(T)` *before* weighted averaging, `NOAA` (`mean = 0.426`), `SSEC` (`mean = 0.477`), and `EUMETSAT` (`mean = 0.454`) blend with **zero brightness shift or seam**.
> 2. **Noise & Stitch-Seam Cancellation:** Independent geostationary stitch boundaries differ across NOAA, SSEC, and EUMETSAT — averaging their excesses cancels single-agency artifacts while NOAA's higher `Q_1` preserves `~14 km` frontal crispness!
> 3. **`O(1)` Render Cost:** `paint_world_radar_overlay()` performs **1 single bilinear lookup** into the pre-fused map instead of sampling 3 separate images per pixel!

### 5.3 *Noisy-OR* Global Quality Index (`Q_global`) & Amortized Degradation Schedule
The ensemble computes the probabilistic **Global Quality Index** (*Noisy-OR* reliability law):

`Q_global = 1 - ∏_(k ∈ active) (1 - Q_k) ∈ [0, 1]`

Every fusion parameter scales continuously with `Q_global` — eliminating abrupt fallback cliffs:

| Availability Regime | Typical Active `Q_k` | `Q_global` | `sat_weight` (`0.40 + 0.60 Q_global`) | `carve_weight` (`0.25 + 0.40 Q_global`) | Radar Render Width (`quality_tier == 0`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **3/3 Full TMR Ensemble** (`NOAA 2K + SSEC + EUMETSAT`) | `0.90, 0.72, 0.55` | **`0.987`** | **`0.99`** | **`0.64`** | **`768 px`** (Max 2K Crispness) |
| **2/3 Degraded Redundancy** (1 agency down / Byzantine rejected) | `0.90, 0.72` or `0.72, 0.55` | **`0.87–0.97`** | **`0.92–0.98`** | **`0.60–0.64`** | **`768 px` / `640 px`** *(loss amortized!)* |
| **1/3 Single Live Agency** (e.g. only SSEC or only EUMETSAT) | `0.50–0.75` | **`0.50–0.75`** | **`0.70–0.85`** | **`0.45–0.55`** | **`640 px`** |
| **Stale SWR Cache Only** (`< 6 h`, all live agencies offline) | `0.25–0.40` | **`0.25–0.40`** | **`0.55–0.64`** | **`0.35–0.41`** | **`576 px`** |
| **0/3 Catastrophic Sat Outage** (all quarantined or offline) | `none` | **`0.000`** | **`0.00`** *(Pure Model)* | **`0.00`** | **`512 px`** (`100%` Pure `36×15` B-Spline) |

---

## 6. Option A: Model-Primary + Optimized Ensemble Cloud Fusion & 3D Rendering

### 6.1 Pass 1: Hybrid Coverage Synthesis & Automatic Zero-Polar-Gap Continuity
For each pixel (φ, λ) in `paint_world_radar_overlay()`:
1. Sample `C_mod, P_mod, T_mod` from the `36×15` C² cubic B-spline lattice and `n_fbm = world_cloud_fbm(λ, φ)` (only when `C_mod > 0.18 ∨ P_mod > 0.03`).
2. If `ensemble_ready && Q_global > 0.0`:
   - Perform **1 bilinear lookup** into the pre-fused Optimized Aggregated Cloud Map (`agg_exc`, `agg_steer`, `agg_valid`).
   - If `agg_valid < 0.5` (only possible when BOTH SSEC is down AND pixel is beyond `±73°` polar cap): fall back cleanly for that pixel to pure `model_ca` (`zero polar edge`).
   - **Model-Primary Low-Stratus Base Steered by Aggregated IR Filaments:**
     `n_shaped = clamp(n_fbm + w_carve(Q_global) · s_(IR, ens), 0, 1)`
     `C_model = { 0 if C_mod ≤ 0.18; smoothstep(τ, τ + 0.24, n_shaped) · (0.58 + 0.42 γ) otherwise }`
   - **Aggregated Cold Cloud Tops (Fronts, Cyclone Spirals & Narrow Storms):**
     `C_sat = w_sat(Q_global) · smoothstep(0.07, 0.26, Δ I_ens) · max(smoothstep(0.14, 0.36, C_mod), smoothstep(0.11, 0.19, Δ I_ens))`
   - **Final Pixel Coverage:** `C_final = clamp(max(C_model, C_sat), 0, 1)`.
3. If `Q_global == 0.0` (Catastrophic Satellite Outage): exact untouched `36×15` C² B-spline + quintic rotated fBm model.

### 6.2 Pass 2: 3D NW Sunlight Relief, SE Drop Shadow & Cellular Doppler Rain
Unchanged from `Rev 1.1`: directional NW sunlight shading `L = clamp(0.92 - 1.45(g_x + g_y), 0.62, 1.08)`, SE `(-2, -2)` px drop shadow (`sh_max_a = 0.22` Light / `0.18` Dark) behind `top_max_a = 0.78` Light / `0.68` Dark, and 6-stop cellular Doppler rain (`max alpha 0.62`).

---

## 7. Per-Agency Last-Known-Good (`sat_calibration.ini`), Memory Budget & Catastrophic Outage Matrix

### 7.1 Multi-Agency `sat_calibration.ini` Disk Format
Persisted atomically (`GLib.FileUtils.set_contents`) under `<user_cache>/wayplank/atlas_cache/sat_calibration.ini` after every successful ensemble validation, storing **independent per-agency LKG parameters** plus the shared round-robin counter:

```ini
[Ensemble]
EpochS=1796433100
RoundRobinIndex=2
GlobalQuality=0.985
ActiveAgencies=NOAA-nowCOAST;SSEC-globalir;EUMETSAT-worldcloud

[NOAA-nowCOAST]
ClearIntercept=0.4782
ClearSlope=-0.2410
Quality=0.92

[SSEC-globalir]
ClearIntercept=0.5015
ClearSlope=-0.2140
Quality=0.74

[EUMETSAT-worldcloud]
ClearIntercept=0.4680
ClearSlope=-0.1820
Quality=0.58
```

- Enables **instant `t = 0 ms` cold-start pre-fusion** from disk-cached PNGs before live Open-Meteo finishes downloading, **and** serves as the **Catastrophic Model-Outage fallback** if both Open-Meteo and MET Norway are unreachable during initialization!

### 7.2 Catastrophic & Partial Outage Escalation Table

| Failure Scenario | Ensemble State | `Q_global` | User Experience (Zero Crash / Zero Cliff) |
| :--- | :--- | :---: | :--- |
| **3/3 Full Availability** | Pre-fused `2048×1024` (`NOAA + SSEC + EUMETSAT`) | `~0.98` | Maximum `14 km` detail, `100%` polar continuity, seam cancellation, `768 px` render |
| **1 Agency Down (e.g. SSEC Maintenance)** | Pre-fused `2048×1024` (`NOAA + EUMETSAT`) | `~0.94` | Virtually indistinguishable from 3/3 (amortized loss); `±73°` polar fallback to model |
| **1 Agency Byzantine Corrupted (Frozen / Inverted LUT)** | Outlier quarantined by Gate 4/5/6 (`Q_k = 0`); remaining 2 fuse cleanly | `~0.88–0.95` | **Zero visual corruption**, outlier auto-isolated for `10 min` |
| **2 Agencies Down (Only EUMETSAT `PT3H` Live)** | `1024×512` single-agency `EUMETSAT` | `~0.55` | Smoothly amortized weights lean slightly more on Open-Meteo model |
| **Open-Meteo HTTP 429** | Validated against **MET Norway** (`M2`) OR **LKG `sat_calibration.ini`** | `~0.75–0.95` | Seamless hybrid clouds + MET Norway synoptic fields |
| **All 3 Live Agencies Down (`< 6 h` Cache Present)** | Validated SWR stale disk cache(s) with decayed `q_age` | `~0.30–0.45` | Softly amortized stale satellite + live Open-Meteo model |
| **0/3 Catastrophic Satellite Outage** | `ensemble_ready = false` | **`0.00`** | **100% Pure `36×15` C² B-Spline Numerical Model** (`512 px`) |
| **Total Catastrophic Outage (Airplane Mode + Empty Cache)** | `OFF` + Synoptic `M4` | `0.00` | Instant `< 50 ms` **Embedded Offline Physical-Political Atlas** (`• Offline` HUD) |

### 7.3 Circuit Breakers, Poison-Cache Prevention & RAM Budget (`~9 MB` Max)
- **Independent Mutex-Guarded Circuit Breakers in `SynopticQuotaGuard`:** `noaa_cooldown_until_us` (`600 s`), `ssec_cooldown_until_us` (`600 s`), `eumetsat_cooldown_until_us` (`600 s`), `om_cooldown_until_us` (`600 s`), `metno_cooldown_until_us` (`300 s`), `ot_cooldown_until_us` (`300 s`), plus shared `60 s` manual Refresh debounce.
- **Transient Agency Release After Pre-Fusion:** Once the `2048×1024` Optimized Aggregated Cloud Map (`~6 MB`: `agg_exc`, `agg_steer`, `agg_valid`) is built, raw per-agency `Gdk.Pixbuf` allocations are immediately released; total steady-state RAM while `WeatherMapWindow` is open stays **`<= 12 MB`** and drops to **`0 B`** on `cleanup_signals ()` when closed.

---

## 8. HAL Boundary Contract: `IPlatformRuntime.http_get_file_sync`

Unchanged from `Rev 1.1` (already implemented across all 3 OS backends):
```vala
public virtual bool http_get_file_sync (string url, int timeout_sec, string dest_path) { return false; }
```
- **Linux (Zone 3B):** `curl -sS -f -L --max-time <t> -o <dest>.tmp.<pid>.<time>` + `st_size > 0` guard + atomic `FileUtils.rename` (`8/8` Firewall `GREEN`).
- **FreeBSD (Zone 3C):** Stock base `/usr/bin/fetch -q -T <t> -o <dest>.tmp.<pid>.<time>` (+ `curl -L` fallback) + `st_size > 0` guard + atomic rename (`8/8` Firewall `GREEN`).
- **Windows `7 ⟷ 11+` (Zone 3D):** `win32_sys_http_get_file_sync()` reusing existing `WinHTTP.dll` binary reader with explicit `read_err` error tracking on `WinHttpQueryDataAvailable`/`WinHttpReadData` + HTTP `200–299` header check + `g_file_set_contents` (**`25` stock OS DLLs only — `0` new DLLs**).

---

## 9. Empirical 4-Continent, Triple-Agency & Fault-Injection Validation Record (`2026-12-05`)

1. **Cross-Agency Correlation Verified Live:**
   - **NOAA `nowCOAST` (`2048×1024`, `1.85 s`, `1.0 MB`, `0` watermark, `chroma = 0.00`)** vs **SSEC `globalir` (`1024×512`)**: direct pixel Pearson correlation **`r = 0.9681`** over shared opaque globe!
   - **DWD GeoServer** empirically tested and **rejected by Gate 3** (`chroma = 44.87` false-color colormap).
2. **4-Continent Independent Ground-Truth Smoke Verification (`Rev 1.1` Live Certified by Maintainer):**
   - **Europe & North Africa:** Live 1:1 visual match against **SAT24 `IR`** (Atlantic front, Ireland/Scotland, Carpathians–Black Sea–Levant, Morocco/Atlas diagonal ribbon, clear Italy/Spain/Alps/Greece/Sahara).
   - **North America:** Live visual match against **NOAA GOES-19 CONUS Band 13** (Great Lakes/New England cyclone, Rockies front, isolated West Florida Gulf & offshore Georgia convective storms, clear Texas/Mexico/Cuba).
   - **South America (Southern Hemisphere Summer):** Live visual match against **NOAA GOES-19 NSA & SSA Band 13** (Equatorial ITCZ, Amazon/Andes convection, São Paulo SACZ Atlantic comma around `1025 hPa` High, clear Uruguay/Argentina, Tierra del Fuego `984 hPa` cyclone).
   - **Asia, Indian Ocean, Pacific & Australia:** Live visual match against **IMD INSAT-3D Asia IR1** + **JMA Himawari-9 Band 13 Full Disk** (Sri Lanka/Bay of Bengal `1010 hPa` storm cluster, Iran–Himalaya–Tibet front, clear Arabia/India/Japan/Australia, North Pacific `993 hPa` cyclone cleanly wrapping `±180°` Date Line).
3. **As-Built Verification Gate for `Rev 2.0` / `V5` / Web Mercator (`PASSED 2026-12-05`):**
   - Compiled-Vala isolated-cache headless test suite (`-O2`): **`6/6` PASS** — **(1)** `3/3` Full TMR (`Q_global = 0.9906 / 0.9896 / 0.9904`, 3× Round-Robin `0 → 1 → 2 → 0`, `102 ms` incl. 3-level mipmap pyramid), **(2)** `2/3` Degraded (`Q_global = 0.9674`), **(3)** Gate 6 Byzantine Outlier Rejection (`quarantined = true`, `q_cons = 0.00`, surviving `Q_global = 0.9824`), **(4)** `1/3` Single-Agency (`Q_global = 0.5919`) + `+78°N` polar zero-gap, **(5)** Poison-Cache HTML + Rainbow Gate 1–3 unlink, **(6)** `0/3` Catastrophic Outage (`Q_global = 0.000` → `100%` Pure Model + LKG intact).
   - Live Maintainer Desktop Qualification: `sat_calibration.ini` verified `3/3` agencies online (`Q_global = 0.9907`, `NOAA 0.92`, `SSEC 0.75`, `EUMETSAT 0.53`), `V5` fluid volumetric storm optics + Conformal Web Mercator (`EPSG:3857`) live certified (`0` warnings, `8/8` HAL Firewall `GREEN`, `0` UAF).

---

## 10. 78-Hour (`-6h → Live → +72h`) Adaptive 3-Day Weather Timeline & Semi-Lagrangian RK2 Deformation Engine

### 10.1 Verified Historical & 3-Day Forecast Multi-Server Time Depths (`GetCapabilities` Live Audit)

| Source | Historical Depth | Forecast Depth | Time Cadence | Query Parameter |
| :--- | :---: | :---: | :---: | :--- |
| **Open-Meteo Synoptic (`9×5` Global)** | `92 days` (`past_hours=6`) | `16 days` (`forecast_hours=73`) | **`1 h` full hourly** (`79` hrs in **`1` HTTP call, `221 KB`, `0.36 s`, `0` nulls**, `45-min` disk cache) | `&hourly=pressure_msl,precipitation,cloud_cover,wind_speed_10m,wind_direction_10m,wind_speed_500hPa,wind_direction_500hPa,temperature_2m&past_hours=6&forecast_hours=73&timezone=GMT` |
| **NOAA / NWS `nowCOAST`** (`1K`/`2K`) | **`6 h`** (`7` hourly frames) | N/A (observed) | `1 h` exact | `&TIME=YYYY-MM-DDTHH:00:00.000Z` |
| **UW-Madison SSEC `globalir`** (`100%` polar) | **`30 days`** (`~720` frames) | N/A (observed) | `1 h` exact | `layers=globalir_YYYYMMDD_HH0000` |
| **EUMETSAT `worldcloudmap_ir108`** | **`~5 years`** (`2021-06 ➔ now`) | N/A (observed) | `3 h` (`PT3H`) | `&TIME=YYYY-MM-DDTHH:00:00.000Z` |

### 10.2 Piecewise-Uniform 47-Keyframe Mapping, 2-Stage Cache-Ahead Baker & 3-Layer Rendering

- **Single Source of Truth Time Mapping (`SynopticTimeline.step_to_offset_h(pos)`):**
  - **Nowcast Band (`pos ∈ [0, 24]` — `25` keyframes, `30 min` exact):** `Δ t(pos) = (pos - 12.0) × 0.5 h` (`-6h → Live → +6h`). Identical to `Rev 2.2` with zero resolution loss!
  - **3-Day Synoptic Forecast Band (`pos ∈ (24, 46]` — `22` keyframes, `3 h` exact):** `Δ t(pos) = 6.0 + (pos - 24.0) × 3.0 h` (`+6h → +1d [30] → +2d [38] → +3d [46]`).
  - All vector meteorology (isobars, `H/L`, hybrid Ekman + `10m` wind, isotherms, solar terminator) interpolates continuously against the **full `79`-hour (`1 h` resolution) Open-Meteo dataset**!

```mermaid
flowchart LR
    L1["Layer 1: static_base_surface (100% Immobile, Cached ONCE)\nOcean + Coastlines + 64-Band Mercator SRTM DEM + Rivers + Roads"] --> COMP["Final Viewport (~2.5 ms/tick)"]
    L2["Layer 2: 2-Stage On-Demand Cache-Ahead Cloud Bitmaps (47 Keyframes)\nStage 1: s=0..24 (-6h..+6h, 30m, 2K Sat + RK2)\nStage 2 (on Play or >+6h): s=25..46 (+6h..+72h, 3h, V5 Volumetric)\nLinear Morph SOURCE(1-k) + ADD(k)"] --> COMP
    L3["Layer 3: Geometrically Interpolated Crisp Vectors (79h Full Hourly)\nCatmull-Rom Isobars + H/L + Hybrid Ekman/10m Wind + Solar Terminator + Cities"] --> COMP
```

- **Strict 3-Layer Offline-Cached Separation (60 FPS Slider Scrub, `20 FPS` `1×/2×/4×` Circular Play, Zero UAF):**
  1. **Layer 1 (`static_base_surface`):** Opaque `iw×ih` terrain cache built once per zoom/pan/theme (`0.15 ms` blit) — land, relief, and roads **never morph or blur**.
  2. **Layer 2 (`cloud_frames[0..46]` — 2-Stage On-Demand Cache-Ahead Transparent Cloud/Temp Bitmaps, `0 B` on close):**
     - **Stage 1 (Startup — `s = 0..24`, `-6h..+6h`, `~22 MB` RAM):** Pre-baked immediately in `wayplank-timeline-baker` using **exact `V5` Live optics** (`high_q = true`, `fluid_warp = true`, `3×3` Scharr normals, `C_live_lattice + ΔC` delta anchoring → **zero visual jump leaving Live**). If the user only views Live or picks a city, **`0` CPU and `0` MB are spent on `+6h..+72h`**!
     - **Stage 2 (On-Demand Cache-Ahead — `s = 25..46`, `+6h..+72h`, `+16 MB` RAM, `~0.8 s` total):** Triggered automatically the moment the user clicks **Play** or scrubs past `+6h` (`pos > 23.0`). Between `+6h` and `+15h`, advected satellite weight decays smoothly 0.50 → 0.0, handing off seamlessly into **wind-drifted `V5` volumetric 3D Open-Meteo clouds** (NW sunlight relief + SE shadow + cellular Doppler rain).
     - Circular playback cycles **`▶` (Paused) → `▶ 1×` (`30 min/s` nowcast / `3 h/s` 3-day) → `▶ 2×` → `▶ 4×` → `▶` (Paused)** at smooth `20 FPS` (`50 ms × 0.05 × speed`) with automatic pause on map click, scroll, slider scrub, or non-modifier keypress, and a weekday-aware local-time clock (`Forecast  Sun 14:00 (+1d 2h)` when Δ t > 18 h).
     - **Immutable Publication & Atomic Cancellation (Zero UAF):** Every published `SatelliteEnsemble` (`sat_ensemble` and `hist_sat[0..6]`) is **strictly immutable** — Phase 1/Phase 2 upgrades always allocate and fuse a brand-new `SatelliteEnsemble` before pointer swap, and `cleanup_signals()` / `force_refresh_weather()` only drop strong references (`= null`) without ever mutating in-place. A heap-allocated ref-counted `BakeCancelToken` (`GLib.AtomicInt`) is checked every `16` scanlines so stale or closing baker threads abort in `< 2 ms` and GLib frees `100%` (`0 B`) deterministically.
  3. **Layer 3 (Geometrically Interpolated Crisp Vectors from 47 Pre-Cached `48×32` Pressure & Temp Surfaces):** `SynopticTimeline` precomputes all `47` `48×32` bicubic pressure and temperature surfaces once in RAM (`~1.15 MB`, `~4 ms`). Every tick blends `P(t) = (1-k)P_s + kP_(s+1)` in `0.004 ms` and extracts **zero-knot Centripetal Catmull-Rom (`α = 0.5`) Isobars & Isotherms** (`eps2 = 1e-8` nearest-endpoint stitching + Asymptotic Decider saddles), **2D Parabolic Sub-Grid `H/L` Local Extrema** with **`±2` ring topological prominence** (`>= 1.8 hPa` for `H >= 1016`, `>= 2.0 hPa` for `L <= 1010`, cap `7`), **Hybrid Ekman-Geostrophic (`45%–75%`) + Real Hourly `10m` Open-Meteo Wind (`55%–25%`) Surface Wind Arrows** (`~20°` outward cross-isobar deflection from `H → L` with NH/SH Coriolis rotation + real hourly frontal/coastal shifts across all `79` hours), Solar Terminator, and Cities (`~1.5 ms`). Doppler rain uses monotonic bilinear sampling gated physically inside thick clouds (`smoothstep(0.30, 0.72, ca)`).

### 10.4 Multilingual Adaptive Bottom HUD Legend & Multi-Dock Single-Instance Window Chaining
- **Adaptive Frosted-Glass Bottom HUD Legend (`draw_legend_pill`, `38 px` height, 10 languages):** Dynamically measured with `Cairo.text_extents` so localized labels never clip or collide with the bottom-left scale bar or bottom-right zoom HUD. Displays up to 3 synchronized sections:
  1. **Active Raster Scale:** Localized title + unit + gradient bar + intermediate numeric ticks (`Rain Intensity (mm/h)`: `0.1 / 1 / 3 / 7 / 12+`; `Temperature (°C/°F)`: `-15° / 0° / +20° / +40°` or `5° / 32° / 68° / 104°`; `Elevation (m)`: `0 / 1000 / 2000 / 3000+`).
  2. **Proportional Beaufort Wind Vector Key (`Wind (km/h | mph)`):** Draws 4 live vector glyphs matching `draw_dense_wind_field` exact shaft lengths (`12 / 16 / 20 / 24 px`), colors, filled arrowheads, and `0 / 0 / 1 / 2` tail barbs (`<12`, `20`, `35`, `50+ km/h` or `<7`, `12`, `22`, `31+ mph`).
  3. **Pressure Centers Key (`H / L (hPa)`):** Blue **`H`** (`High`) + red **`L`** (`Low`) badges when isobars are enabled.
- **Strict Single-Instance Window Chaining Across Multi-Dock:**
  - Opening **`WeatherMapWindow`** from **`WeatherWindow`** (`🌍 City Chooser / Weather Map`) shows `WeatherMapWindow` first (`reopen_forecast_on_close = true`) and immediately destroys `WeatherWindow`. As an independent resizable/maximizable desktop window (Pitfall #15), `WeatherMapWindow` is intentionally excluded from `DockController.is_interaction_active()` so dock accordions remain 100% live (`FAT 6.14`).
  - Closing **`WeatherMapWindow`** automatically reopens **`WeatherWindow`** (unless the docklet was deleted via `detach_item()`, which clears `reopen_forecast_on_close = false`).
  - Clicking a Weather docklet on **any** dock while `WeatherMapWindow` or `WeatherWindow` is already open strictly raises and focuses the single active instance (`WeatherWindow`, `WeatherMapWindow`, `CalendarWindow`, `WorldClockWindow`, and `SessionWindow` all enforce identical multi-dock singleton focus arbitration).

### 10.3 `72×36` Spherical `500 hPa` RK2 Back-Trajectory Warp Mesh Equations
To deform the `Live` (`2048×1024`) satellite pixmap organically along real mid-tropospheric jet streams and cyclones without CPU main-thread stalls, `SynopticTimeline.build_rk2_warp_mesh()` integrates backward in `N = max(2, ⌈ 2|t_target - t_start|⌉)` sub-steps of `Δτ = (t_target - t_start) / N` through the real **`500 hPa` steering wind field** `(u_500(λ,φ,τ), v_500(λ,φ,τ))` on a global **`72×36` (`5°`, 2,592-node)** displacement mesh (`~0.15 ms` per keyframe — **`100×` faster** than per-pixel RK2 with zero curling loss!):

`λ_mid = λ + (u_500(λ,φ,τ)) / 111.32cosφΔτ / 2, φ_mid = φ + (v_500(λ,φ,τ)) / 111.32Δτ / 2`
`λ_next = λ + (u_500(λ_mid,φ_mid,τ + Δτ/2)) / 111.32cosφ_midΔτ, φ_next = φ + (v_500(λ_mid,φ_mid,τ + Δτ/2)) / 111.32Δτ`

- **Future Nowcast (`t > 0`, `t_target = 0`, `Δτ < 0`) + `50/50` Open-Meteo Forecast Cross-Morph:** Each cloud pixel performs an `O(1)` bilinear displacement lookup into the `72×36` warp mesh (`~4 ns`), sampling the `Live` `2048×1024` pixmap at the upwind origin `(λ_0, φ_0)`, cross-gating dissipation against Open-Meteo's future forecast grid `C_mod(λ,φ,t)`, and morphing along `w_adv(t) = 0.50 + 0.50 e^(-t/2.2)` (`100%` real satellite at `0h` ➔ **`50/50` cross-morphed fusion** of RK2-deformed fronts and `+6h` Open-Meteo forecast at `+6h`).
- **Past Half-Hours (`t ∈ (-6h, 0h)`, `t = h + 0.5`):** Builds two `72×36` warp meshes (`-0.5h` into `hist_sat[h]` and `+0.5h` into `hist_sat[h+1]`, `0.3 ms` total), blending `50/50` for ghost-free 30-minute fluid motion.
- **Zero-Waste On-Demand History & RAM Cleanup:** Historical satellite PNGs (`-1h..-6h`, `1024×512`) download ONLY when the user interacts with Play/Slider, use selective invalidation (only refreshing affected morph slots), auto-prune cached history PNGs older than `12 h`, and free `100%` (`0 B`) on `cleanup_signals ()`.

---

## 11. Off-Thread Band-Parallel Concurrency Architecture, Cooperative Lifecycle & Bowtie Risk Model

### 11.1 Threading Topology & Zero-Main-Thread-Stall Pipeline (`MOC-0.7.5-SATIR-005`)

Because GTK3 shares a single main loop between all active `DockWindow` instances (`60 FPS` parabolic zoom & animations) and `WeatherMapWindow`, heavy CPU pixel loops (`1440×900` = `1.3M` pixels of `V5` volumetric clouds + `world_cloud_fbm` + `3×3` Scharr normals) MUST NEVER block the GTK Main Thread.

`WeatherSynopticMapArea` enforces a strict **Zero-Cairo-Font-Off-Thread** partition across four isolated concurrency domains:

1. **GTK Main Thread (UI & Compositing — `< 10 ms` per rebuild, `< 0.5 ms` during pan/zoom):**
   - Owns all GTK widgets, `Cairo.Context` vector/text passes (`Isobars`, `H/L`, `Wind`, `Cities`, `HUD`), `terrain_overzone_cache` (rebuilt strictly on zoom/pan/relief/roads/DEM/HD changes — **never** on satellite/meteo arrivals), and `schedule_coalesced_redraw()` (`60 ms` startup burst coalescing).
   - While the background radar pool computes a new frame, `paint_live_radar_cached_or_async()` blits the previous `live_radar_surface` via an exact affine Mercator transform (`0.3 ms`, zero blank flash, dock locked at `60 FPS`).
2. **Band-Parallel Live Radar Pool (`wayplank-radar-coord` + `N = clamp(cores, 1, 4)` workers):**
   - Receives a ref-counted `LiveRadarJob` holding an **immutable `SatelliteEnsemble`**, deep-copied `36×15` (`17 KB`) lattice snapshots, and a heap-allocated `BakeCancelToken` (`GLib.AtomicInt`).
   - Splits both **Pass 1** (`V5` optics + fluid fBm) and **Pass 2** (`3×3` Scharr normals + Beer-Lambert LUT + storm palette + Doppler rain) into `N` strictly disjoint horizontal row bands `[y0, y1)` writing exclusively into raw `uint8[]` memory (`0` GTK, `0` Cairo, `0` Fontconfig/Win32-GDI calls).
   - Coordinator joins all `N - 1` workers via `Thread<int>.join()`, verifies `!cancel_token.is_cancelled()`, and delivers the finished `uint8[]` buffer back to the GTK Main Thread via `Idle.add` + `GLib.WeakRef` + monotonic `live_radar_gen`.
3. **Timeline Keyframe Baker (`wayplank-timeline-baker`):**
   - Single background worker pre-baking Stage 1 (`s = 0..24`) and On-Demand Stage 2 (`s = 25..46`) transparent `720 px` cloud/temp bitmaps with identical `BakeCancelToken` + immutable `SatelliteEnsemble` isolation.
4. **Async Network & Geo I/O Workers (`6` named threads) + `V0.8.0` RC1 Hardening (`MOC-0.8.0-RC1-SYNC-001`):**
   - `wayplank-sat-ensemble`, `wayplank-sat-history`, `wayplank-meteo-global`, `wayplank-meteo-regional`, `wayplank-local-dem`, and `wayplank-wmap-geo` perform all HTTP/disk I/O off-thread and deliver normalized results through `Idle.add` + `GLib.WeakRef` + generation counters into the `60 ms` coalescer.
   - All 10 worker spawners across `WeatherMapWindow` (×8) and `WorldClockWindow` (×2) are extracted into `private static` helpers capturing strictly `GLib.WeakRef` (zero strong `self` refs in off-thread closures, eliminating off-thread `gtk_widget_finalize()`). `LiveRadarJob`'s quality governor uses unidirectional per-session downgrade hysteresis (zero `0 ↔ 1` CPU oscillation on slower PCs/VMs), `global_retry_id` cancels cleanly on teardown (`torn_down` guard), `WorldClockConfig.all_cities` is guarded by `GLib.Mutex`, and a `45 s` idle grace timer (`WorldMapData.schedule_idle_reclaim()` + `GlobalDemAtlas.release_cached()`) reclaims decompressed atlas RAM once both maps are closed.

```mermaid
flowchart TD
    subgraph MAIN ["🖥️ GTK MAIN THREAD (Shared with DockRenderer 60 FPS)"]
        direction TB
        EV["Window Open / Pan / Zoom / Toggle / Close"] --> COAL["60ms Startup Coalescer\n(refresh_coalesce_id)"]
        COAL --> DRAW["on_draw() / rebuild_base_cache() (~8-15 ms)"]
        DRAW --> T_CACHE["Layer 1: terrain_overzone_cache\n(Rebuilt ONLY on zoom/pan/relief/roads/DEM)"]
        DRAW --> R_BLIT["Layer 2: live_radar_surface\n(0.3ms exact or affine preview blit)"]
        DRAW --> VEC["Layer 3: Crisp Vectors & Text\n(Isobars, H/L, Wind, Cities, HUD — Main Thread ONLY)"]
        CLOSE["cleanup_signals() on Window Close"] --> CANCEL["Atomic Cancel All Tokens\n(active_live_radar_token + active_bake_token)\nBump ALL *_gen & Drop Strong Refs (= null)"]
    end

    subgraph RADAR_POOL ["⚡ BAND-PARALLEL LIVE RADAR V5 POOL (0 GTK / 0 Cairo / 0 Fonts)"]
        direction TB
        COORD["wayplank-radar-coord\nLiveRadarJob (Immutable Sat + Copied 36x15 Lattice)"]
        COORD --> P1["Pass 1: N = clamp(cores, 1, 4) Disjoint Row Bands\nwayplank-radar-p1 [y0..y1) — Check Token Every 16 Rows"]
        P1 --> J1["t.join() + Pass 1b Binomial Smooth"]
        J1 --> P2["Pass 2: N Disjoint Row Bands\nwayplank-radar-p2 [y0..y1) — 3x3 Scharr + LUT -> uint8[]"]
        P2 --> J2["t.join() -> Idle.add (GLib.WeakRef + live_radar_gen)"]
    end

    subgraph BG_IO ["🌐 ASYNC I/O & TIMELINE WORKERS"]
        direction LR
        IO["6 Network/Geo Threads\n(sat-ensemble, sat-history, meteo-global,\nmeteo-regional, local-dem, wmap-geo)"]
        BAKER["wayplank-timeline-baker\n(Stage 1: s=0..24 | Stage 2: s=25..46)\nCheck BakeCancelToken Every 16 Rows"]
    end

    R_BLIT -- "Cache Miss -> Snapshot & Spawn" --> COORD
    J2 -- "0.8ms ARGB32 Copy -> queue_draw()" --> DRAW
    IO -- "Idle.add + WeakRef + *_gen" --> COAL
    BAKER -- "Idle.add + WeakRef + cloud_bake_gen" --> DRAW
    CANCEL -. "GLib.AtomicInt -> < 2 ms Cooperative Exit (0 B Leak)" .-> COORD
    CANCEL -. "GLib.AtomicInt -> < 2 ms Cooperative Exit (0 B Leak)" .-> BAKER
```

### 11.2 Bowtie Concurrency Risk Analysis & Safety Barriers

Hard-killing worker threads (`pthread_cancel` / `TerminateThread`) is **strictly forbidden** because interrupting a thread inside allocator (`malloc`) or library locks corrupts the shared `wayplank` process. Every worker uses cooperative atomic cancellation (`BakeCancelToken`), guaranteeing `< 2 ms` exit and `0 B` leaked on window close or rapid zoom/pan.

```mermaid
flowchart LR
    subgraph THREATS ["⚠️ THREATS (Hazards)"]
        T1["T1: 1.3M px Radar V5\non GTK Main Thread"]
        T2["T2: Concurrent Cairo/Fontconfig/\nWin32-GDI Text Races"]
        T3["T3: Cross-Thread UAF on\nClose or Phase 2 Refresh"]
        T4["T4: Hard-Kill Thread\n(Heap / Mutex Corruption)"]
        T5["T5: 5x Startup Download\nRebuild Storm"]
    end

    subgraph PREV ["🛡️ PREVENTIVE BARRIERS"]
        PB1["PB1: Band-Parallel uint8[] Pool\n(N<=4 Disjoint Slices, 0 GTK)"]
        PB2["PB2: Zero-Font-Off-Thread Law\n(All Text/Vectors on Main Thread)"]
        PB3["PB3: Immutable SatelliteEnsemble\n+ Copied Lattice + WeakRef"]
        PB4["PB4: Cooperative BakeCancelToken\n(AtomicInt / 16 Rows, 0 Kill)"]
        PB5["PB5: Separated terrain_overzone_cache\n+ 60ms Arrival Coalescer"]
    end

    TOP(("🔴 TOP EVENT\nDock Freeze /\nSIGSEGV UAF /\nRAM Leak"))

    subgraph MIT ["🧯 MITIGATIVE & RECOVERY BARRIERS"]
        MB1["MB1: < 2ms Cooperative Abort\nin cleanup_signals() (0 B Leak)"]
        MB2["MB2: Monotonic live_radar_gen\n(Drops Stale Frames Atomically)"]
        MB3["MB3: 0.3ms Affine Preview Blit\n(0 Blank Flash, 60 FPS Dock)"]
        MB4["MB4: Pure GLib.Thread + AtomicInt\n(0 HAL Edits, 0 Extra Win DLLs)"]
    end

    subgraph CONS ["💥 CONSEQUENCES (Mitigated)"]
        C1["Dock Stall During\nAll-Layer Map Load"]
        C2["WayPlank Process\nCrash on Close"]
        C3["Cross-OS Divergence\n(Linux / BSD / Win)"]
    end

    T1 --> PB1 --> TOP
    T2 --> PB2 --> TOP
    T3 --> PB3 --> TOP
    T4 --> PB4 --> TOP
    T5 --> PB5 --> TOP

    TOP --> MB1 --> C2
    TOP --> MB2 --> C2
    TOP --> MB3 --> C1
    TOP --> MB4 --> C3
```

---

*Copyright (C) 2026-2027 Sergio Melas (`sergiomelas@gmail.com`). Licensed under GNU GPLv3+.*
