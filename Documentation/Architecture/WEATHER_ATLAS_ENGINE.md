# 🛰️ WAYPLANK WEATHER ATLAS & TRIPLE-AGENCY FUZZY ENSEMBLE SATELLITE IR ENGINE (`WEATHER_ATLAS_ENGINE`)

> **Canonical Engineering & Mathematical Specification for the Unified Physical-Political Atlas, Triple-Agency Fuzzy Satellite IR Ensemble (`NOAA nowCOAST 2K` + `SSEC` + `EUMETSAT`), Byzantine Cross-Agency Consensus, 3-Fold Round-Robin Cross-Validation & Amortized Self-Healing Degradation**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-ATLAS-008` • **Revision `2.0`** (`2026-12-05` • **`MOC-0.7.5-SATIR-002` — Design-Before-Build Blueprint for `V0.7.5` Public Beta 6**: Upgrades the `Rev 1.1` Dual-Agency Switch into a **Triple-Agency Reinforcing Fuzzy Ensemble** [`NOAA/NWS nowCOAST 2048×1024` + `UW-Madison SSEC globalir 1024×512` + `EUMETSAT mumi:worldcloudmap_ir108 1024×512`], Byzantine Cross-Agency Consensus Verification, Pooled `240°` 3-Fold Planetary Round-Robin CV, Pre-Fused **Optimized Aggregated Cloud Map (`2048×1024`)**, *Noisy-OR* **Global Quality Index ($Q_{\text{global}}$)** with Amortized Fuzzy Degradation, Per-Agency Last-Known-Good `sat_calibration.ini`, and Catastrophic Fallback to `100%` Pure Numerical Model & Offline Physical Atlas)  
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
   - [3.2 Phase-Locked `10°` World Lattice & $C^2$ Uniform Cubic B-Spline Interpolation](#32-phase-locked-10-world-lattice--c2-uniform-cubic-b-spline-interpolation)
   - [3.3 Quintic `37°`-Rotated Domain-Warped fBm (Base Cloud Texture)](#33-quintic-37-rotated-domain-warped-fbm-base-cloud-texture)
4. [Per-Agency 5-Gate Integrity, Pooled `240°` 3-Fold Round-Robin CV & Byzantine Consensus](#4-per-agency-5-gate-integrity-pooled-240-3-fold-round-robin-cv--byzantine-consensus)
   - [4.1 Cross-Agency Validation & Quality Scoring Pipeline Diagram](#41-cross-agency-validation--quality-scoring-pipeline-diagram)
   - [4.2 Gates 1–3: Structural, Dynamic-Range & Grayscale Purity](#42-gates-13-structural-dynamic-range--grayscale-purity)
   - [4.3 Gate 4: Non-Polar Ridge-Regularized Weighted Clear-Sky OLS (`lat ∈ [-50°, +60°]`)](#43-gate-4-non-polar-ridge-regularized-weighted-clear-sky-ols-lat--50-60)
   - [4.4 Gate 5: Pooled `240°` 3-Fold Planetary Round-Robin CV (`0 → 1 → 2 → 0`)](#44-gate-5-pooled-240-3-fold-planetary-round-robin-cv-0--1--2--0)
   - [4.5 Gate 6 (New in `Rev 2.0`): Byzantine Cross-Agency Consensus Audit](#45-gate-6-new-in-rev-20-byzantine-cross-agency-consensus-audit)
5. [Fuzzy Quality Index ($Q_k$), *Noisy-OR* Global Reliability ($Q_{\text{global}}$) & Pre-Fused Optimized Cloud Map](#5-fuzzy-quality-index-q_k-noisy-or-global-reliability-q_textglobal--pre-fused-optimized-cloud-map)
   - [5.1 Per-Agency Fuzzy Quality Score $Q_k \in [0, 1]$](#51-per-agency-fuzzy-quality-score-q_k--0-1)
   - [5.2 Pre-Fused Optimized Aggregated Cloud Map (`2048×1024` Single-Lookup Buffer)](#52-pre-fused-optimized-aggregated-cloud-map-20481024-single-lookup-buffer)
   - [5.3 *Noisy-OR* Global Quality Index ($Q_{\text{global}}$) & Amortized Degradation Schedule](#53-noisy-or-global-quality-index-q_textglobal--amortized-degradation-schedule)
6. [Option A: Model-Primary + Optimized Ensemble Cloud Fusion & 3D Rendering](#6-option-a-model-primary--optimized-ensemble-cloud-fusion--3d-rendering)
   - [6.1 Pass 1: Hybrid Coverage Synthesis & Automatic Zero-Polar-Gap Continuity](#61-pass-1-hybrid-coverage-synthesis--automatic-zero-polar-gap-continuity)
   - [6.2 Pass 2: 3D NW Sunlight Relief, SE Drop Shadow & Cellular Doppler Rain](#62-pass-2-3d-nw-sunlight-relief-se-drop-shadow--cellular-doppler-rain)
7. [Per-Agency Last-Known-Good (`sat_calibration.ini`), Memory Budget & Catastrophic Outage Matrix](#7-per-agency-last-known-good-sat_calibrationini-memory-budget--catastrophic-outage-matrix)
   - [7.1 Multi-Agency `sat_calibration.ini` Disk Format](#71-multi-agency-sat_calibrationini-disk-format)
   - [7.2 Catastrophic & Partial Outage Escalation Table](#72-catastrophic--partial-outage-escalation-table)
   - [7.3 Circuit Breakers, Poison-Cache Prevention & RAM Budget (`~9 MB` Max)](#73-circuit-breakers-poison-cache-prevention--ram-budget-9-mb-max)
8. [HAL Boundary Contract: `IPlatformRuntime.http_get_file_sync`](#8-hal-boundary-contract-iplatformruntimehttp_get_file_sync)
9. [Empirical 4-Continent, Triple-Agency & Fault-Injection Validation Record (`2026-12-05`)](#9-empirical-4-continent-triple-agency--fault-injection-validation-record-2026-12-05)

---

## 1. ISA-88 MOC Governance & Evolution (`Rev 1.1` ➔ `Rev 2.0` TMR Fuzzy Ensemble)

| MOC Control Attribute | Normative Engineering Specification |
| :--- | :--- |
| **Document & MOC ID** | **`DOC-ARCH-ATLAS-008`** (`Rev 2.0` — `2026-12-05`) • **`MOC-0.7.5-SATIR-002`** *(supersedes `MOC-0.7.5-SATIR-001` Rev 1.1)* |
| **Approval Authority** | **Sergio Melas** (`sergiomelas@gmail.com`, Maintainer) |
| **Lifecycle Status** | **Design-Before-Build Blueprint** *(Pending Maintainer validation prior to implementation, compiled-Vala headless TMR verification, live smoke check, and 4-OS packaging)* |
| **Architectural Paradigm** | **Industrial DCS Triple-Modular Redundancy (TMR) Fuzzy Sensor Fusion:** Instead of a binary switch (`S1 OR S2`), all three independent space/meteorological agencies (**NOAA/NWS `nowCOAST` 2K**, **UW-Madison SSEC `globalir`**, **EUMETSAT `worldcloudmap_ir108`**) are cross-validated, weighted by continuous fuzzy quality scores $Q_k$, and fused into a **single pre-computed `2048×1024` Optimized Aggregated Cloud Map** at full availability, degrading smoothly via the *Noisy-OR* Global Quality Index $Q_{\text{global}} = 1 - \prod (1 - Q_k)$ down to `100%` Pure Numerical Model (`36×15` B-spline) and Offline Physical Atlas. |

### Document Revision History (`DOC-ARCH-ATLAS-008`)

| Revision | Date | Author | Summary of Controlled Changes |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-12-05` | Sergio Melas | Initial Design-Before-Build (`MOC-0.7.5-SATIR-001`): Dual-agency SSEC ➔ EUMETSAT switch, 5-Gate Integrity, 3-Fold Round-Robin CV, Option A fusion, LKG `sat_calibration.ini`, `IPlatformRuntime.http_get_file_sync`. |
| **`1.1`** | `2026-12-05` | Sergio Melas | As-Built Promotion of `MOC-0.7.5-SATIR-001`: Non-polar OLS band (`lat ∈ [-50°, +60°]`), `5/5` compiled-Vala headless self-healing passes, and **4-Continent live verification** (`SAT24`, `NOAA GOES-19 USA & South America`, `IMD INSAT-3D`, `JMA Himawari-9`). |
| **`2.0`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-SATIR-002` Triple-Agency Fuzzy Ensemble Upgrade:** Added **NOAA/NWS `nowCOAST` `global_longwave_imagery_mosaic`** (`2048×1024`, `~14 km`, `1.85 s`, `0` watermark, US Federal Gov) alongside SSEC (`100%` polar coverage) & EUMETSAT (`PT3H` EU); added **Gate 6 Byzantine Cross-Agency Consensus**; hardened **Gate 5 to Pooled `240°` Out-of-Sample CV** (eliminating winter low-stratus false quarantines); introduced **Pre-Fused `2048×1024` Optimized Aggregated Cloud Map**, **Per-Agency Fuzzy Quality $Q_k$**, and ***Noisy-OR* Global Quality Index $Q_{\text{global}}$** for amortized fuzzy degradation. |

> [!IMPORTANT]
> **THREE ARCHITECTURAL GUARANTEES OF `Rev 2.0`:**
> 1. **Reinforcement at Full Availability (`3/3` Online):** All three agencies fuse into **one pre-computed `2048×1024` Optimized Aggregated Cloud Map** (`~14 km` NOAA sharpness + `100%` SSEC polar continuity + EUMETSAT European reinforcement), eliminating single-satellite stitch seams and dead scanlines while keeping rendering to **1 single fast bilinear lookup per pixel**.
> 2. **Byzantine Fault Tolerance (`Gate 6`):** If any single agency silently serves a frozen, shifted, or corrupted image while the other two agree with Open-Meteo and with each other, cross-agency consensus immediately drops the outlier's weight to $Q_k = 0$ without interrupting the map.
> 3. **Amortized Fuzzy Degradation (Zero Cliff Drops):** Losing 1 of 3 agencies drops $Q_{\text{global}}$ only from `~0.97` to `~0.88` (imperceptible to the user); losing 2 of 3 smoothly scales fusion toward the Open-Meteo model; losing all 3 falls back cleanly to `100%` Pure `36×15` Numerical Model (`Open-Meteo → MET Norway → Stale Cache → Offline Physical Atlas`).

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
| **NOAA / NWS `nowCOAST`** (`global_longwave_imagery_mosaic`, US Gov) | **`2048×1024`** (`1.0 MB`, `1.85 s`) | `0` watermark · `chroma = 0.00` (`8-bit gray+alpha`) | `360° × [-73°..+73°]` (`80.8%` opaque) | ✅ **Agency 1 (Primary Anchor, $q_{\text{res}} = 1.00$)** |
| **UW-Madison SSEC `globalir`** (US Academic / NOAA) | `1024×512` (`535 KB`, `2.5 s`) | `0` watermark at `1K` · `chroma = 0.02` | **`360° × [-90°..+90°]` (`100%` polar!)** | ✅ **Agency 2 (Polar + Reinforcer, $q_{\text{res}} = 0.78$)** |
| **EUMETSAT `mumi:worldcloudmap_ir108`** (European Space Agency) | `1024×512` (`500 KB`, `2.5 s`, `PT3H` UTC) | `0` watermark · `chroma = 0.00` | `360° × [-70°..+70°]` (`87.6%` opaque) | ✅ **Agency 3 (EU Reinforcer & Failover, $q_{\text{res}} = 0.74$)** |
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
    participant Disk as Atlas Cache (~/.cache/wayplank/atlas_cache/)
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
Unchanged from `Rev 1.1`: 5 gzipped/binary datasets embedded in `GResource` (`world-map-110m.dat`, `world-cities.tsv` 491 cities, `world-dem.bin` `1080×540` SRTM, `world-hydro-110m.dat`, `world-roads.bin` `10,229` roads + `4,097` shields), rendered into a `2×` overzone offscreen Cairo cache (`3840×2160` cap, `0.2 ms` affine blit) with aspect-ratio latitude clamping centered at $+11.0^\circ$ (`[-62°, +84°]`).

### 3.2 Phase-Locked `10°` World Lattice & $C^2$ Uniform Cubic B-Spline Interpolation
All synoptic grids (global `9×5` + phase-locked `60°×40°` `7×5` regional tiles snapped to exact `10°` integer coordinates) merge into one persistent planetary lattice (`LCOLS = 36`, `LROWS = 15`, fine cells locked against overwrite for 100% drag/zoom invariance) storing `lattice_cloud[540]`, `lattice_precip[540]`, and `lattice_temp[540]`, interpolated via the overshoot-free $C^2$ uniform cubic B-spline kernel:
$$B(p_0, p_1, p_2, p_3; t) = \frac{(1-t)^3 p_0 + (3t^3 - 6t^2 + 4)p_1 + (-3t^3 + 3t^2 + 3t + 1)p_2 + t^3 p_3}{6}$$

### 3.3 Quintic `37°`-Rotated Domain-Warped fBm (Base Cloud Texture)
`SynopticGrid.world_cloud_fbm(lon, lat)` evaluates 5 octaves with quintic fade $6f^5 - 15f^4 + 10f^3$ and `37°` per-octave rotation (`2.04×` lacunarity), centered at `0.50` scaled `1.65×` onto `[0, 1]`, serving both as the low-stratus texture carrier and the standalone fallback engine when $Q_{\text{global}} = 0$.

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
- **Gate 1:** `pw >= 256`, `ph >= 128`, aspect `1.6..2.4`, opaque coverage (`alpha >= 128`) $\ge 65\%$.
- **Gate 2:** Over valid opaque pixels, luminance $\sigma \ge 0.055$ and $P_{95} - P_5 \ge 0.22$.
- **Gate 3:** Mean RGB chroma $\bar{\chi} < 12.0 / 255$ (automatically rejects DWD false-color colormaps and colored error banners).
- **Poison-Cache Rule:** Newly downloaded files failing Gates 1–3 are immediately `unlink()`ed.
- **Resolution-Adaptive Valid-Weighted Local Mean Blur:** Separable box-blur radius $R = \max(6, \lfloor pw / 128 \rfloor)$ (`R = 16 px` on `2048×1024` NOAA, `R = 8 px` on `1024×512` SSEC/EUMETSAT — exact identical `~2.8°` physical angular scale across all resolutions!) ignoring transparent polar pixels.

### 4.3 Gate 4: Non-Polar Ridge-Regularized Weighted Clear-Sky OLS (`lat ∈ [-50°, +60°]`)
For each agency $k$, fit its own individual radiometric baseline $I_{\text{clear},k}(T) = a_k + b_k \cdot (T / 30^\circ\text{C})$ on the non-polar nodes of `Train Fold` $F_{\text{rr}}$ ($\varphi \in [-50^\circ, +60^\circ]$, excluding Antarctic/High-Arctic ice caps so polar snow never biases subtropical/North African baselines upward):

$$\min_{a_k,\,b_k}\;\sum_{i \in F_{\text{rr}}^{\text{non-polar}}} w_i \left(a_k + b_k\,\tilde{T}_i - I_{k,i}\right)^2 + 0.05\bigl[(a_k - 0.48)^2 + (b_k + 0.20)^2\bigr],\qquad w_i = (1 - c_i)^3 + 10^{-3}$$

**Gate 4 Physical Acceptance:**
$$a_k \in [0.28,\; 0.66] \quad \wedge \quad b_k \in [-0.45,\; -0.04]$$
*(Rejects 100% of inverted LUTs where $b_k > 0$ or broken flat imagery.)*

### 4.4 Gate 5: Pooled `240°` 3-Fold Planetary Round-Robin CV (`0 → 1 → 2 → 0`)
The 3 planetary `120°` longitude folds (`0: EU/AF [-40..+80]`, `1: AMER [-160..-40]`, `2: ASIA/PAC [+80..+180 / -180..-160]`) rotate strictly `0 → 1 → 2 → 0` on every map opening:
- Evaluate `Val Fold` $F_{\text{val}} = F_{(\text{rr}+1)\bmod 3}$, `3rd Off-Loop Holdout` $F_{\text{off}} = F_{(\text{rr}+2)\bmod 3}$, **and** the **Pooled `240°` Out-of-Sample Union** $F_{\text{pool}} = F_{\text{val}} \cup F_{\text{off}}$ across full latitudes `[-60°..+70°]` via top- vs bottom-tertile excess $\Delta e(\cdot)$.
- **Hardened `Rev 2.0` Gate 5 Acceptance (Zero Winter False Quarantines + `100%` Fault Rejection):**
  $$\Delta e(F_{\text{pool}}) > 0.015 \quad \wedge \quad \max\bigl(\Delta e(F_{\text{val}}),\; \Delta e(F_{\text{off}})\bigr) > 0.020$$
  *(Why pooled `240°`: empirically proven on `2026-12-05 01:46 CET` that a single winter low-stratus `120°` continent can momentarily dip to `-0.03`, whereas the unseen `240°` planetary union stays strictly positive across all 3 rotations for every healthy agency while dropping below `-0.03` on inverted/stale faults!)*

### 4.5 Gate 6 (New in `Rev 2.0`): Byzantine Cross-Agency Consensus Audit
When $M \ge 2$ agencies pass Gates 1–5, compute the pairwise Pearson correlation $r_{kj}$ of their **calibrated radiometric excess** $\Delta I_k$ vs $\Delta I_j$ over the `432` non-polar lattice nodes where both are opaque (`~0.05 ms`):
- **Case $M = 3$ (Full TMR Consensus):** For each agency $k$, compute its mean agreement $\bar{r}_k = \frac{1}{2}\sum_{j \ne k} r_{kj}$.
  - If two peers agree tightly ($r_{ab} \ge 0.65$) while the third agency disagrees strongly ($\bar{r}_c < 0.35$ — e.g., frozen 24h-old frame or shifted projection), agency $c$ is flagged as a **Byzantine outlier** ($q_{\text{cons}, c} = 0 \Rightarrow Q_c = 0$) and quarantined!
  - Otherwise, consensus factor ramps smoothly: $q_{\text{cons}, k} = \text{smoothstep}(0.30,\; 0.70,\; \bar{r}_k) \in [0.45, 1.0]$.
- **Case $M = 2$ (Dual Redundancy):** If $r_{12} \ge 0.45$, both agencies receive $q_{\text{cons}} = 1.0$; if $r_{12} < 0.45$ (one of the two is stale), the agency with the higher out-of-sample CV score $\Delta e(F_{\text{pool}})$ retains $q_{\text{cons}} = 1.0$ while the weaker one is penalized to $q_{\text{cons}} = 0.35$ (amortized trust!).
- **Case $M = 1$ (Single Agency):** $q_{\text{cons}} = 1.0$ (governed strictly by Gates 1–5).

---

## 5. Fuzzy Quality Index ($Q_k$), *Noisy-OR* Global Reliability ($Q_{\text{global}}$) & Pre-Fused Optimized Cloud Map

### 5.1 Per-Agency Fuzzy Quality Score $Q_k \in [0, 1]$
Each validated agency $k$ receives a composite fuzzy quality score:

$$Q_k = q_{\text{res}, k} \cdot q_{\text{age}, k} \cdot q_{\text{cv}, k} \cdot q_{\text{cons}, k}$$

where:
- **Spatial Resolution Factor ($q_{\text{res}, k}$):** `1.00` for `2048×1024` (`NOAA nowCOAST`), `0.78` for `1024×512` `1h` (`SSEC`), `0.74` for `1024×512` `PT3H` (`EUMETSAT`).
- **Freshness Factor ($q_{\text{age}, k}$):** `1.00` when file age $\le 45\text{ min}$, smoothly decaying linearly to `0.35` at `6 h` (`SWR` cache age limit).
- **Out-of-Sample CV Factor ($q_{\text{cv}, k}$):** `0.55 + 0.45 * smoothstep(0.015, 0.065, dE_pool_k)`.
- **Byzantine Consensus Factor ($q_{\text{cons}, k}$):** From Gate 6 (`0.0` if rejected outlier, `0.35..1.00` otherwise).

### 5.2 Pre-Fused Optimized Aggregated Cloud Map (`2048×1024` Single-Lookup Buffer)
Whenever the active agency set or synoptic lattice updates, `SatelliteEnsemble` builds **one pre-computed Optimized Aggregated Cloud Map** (`ENS_W = 2048`, `ENS_H = 1024` when NOAA `2K` is active, else `1024×512`, built once on the worker/recalibration pass in `~12 ms` and cached in RAM):
- Stores two compact `uint8[]` grids + `uint8[]` validity mask (`~6 MB` max at `2K`, `~1.5 MB` at `1K`, freed on window close):
  1. **`agg_exc[px]`** — Quality-weighted normalized radiometric cloud-top excess (scaled `[0..1] -> [0..255]`):
     $$\Delta I_{\text{ens}}(\varphi,\lambda) = \frac{\sum_{k:\,\alpha_k(\varphi,\lambda) \ge 0.5} Q_k \cdot \max\bigl(0,\; I_k(\varphi,\lambda) - I_{\text{clear},k}(T_{\text{mod}}(\varphi,\lambda))\bigr)}{\sum_{k:\,\alpha_k(\varphi,\lambda) \ge 0.5} Q_k}$$
  2. **`agg_steer[px]`** — Quality-weighted local IR filament steering signal (`[-0.35..+0.35] -> [0..255]`):
     $$s_{\text{IR, ens}}(\varphi,\lambda) = \frac{\sum_{k:\,\alpha_k(\varphi,\lambda) \ge 0.5} Q_k \cdot \text{clamp}\bigl(2.8\,(I_k - I_{\text{loc},k}),\; -0.35,\; +0.35\bigr)}{\sum_{k:\,\alpha_k(\varphi,\lambda) \ge 0.5} Q_k}$$
  3. **`agg_valid[px]`** — `1` if $\sum_{k:\,\alpha_k \ge 0.5} Q_k > 0$, else `0` (automatically `1` **everywhere on Earth `[-90°..+90°]`** whenever SSEC is active, because SSEC takes `100%` of the denominator weight above `±73°` where NOAA & EUMETSAT are transparent!).

> [!NOTE]
> **Why Pre-Fusing Into One Optimized Cloud Map Is Both Sharper AND Faster:**
> 1. **Different Agency LUTs Align Mathematically:** Because each agency subtracts its *own* OLS-calibrated $I_{\text{clear},k}(T)$ *before* weighted averaging, `NOAA` (`mean = 0.426`), `SSEC` (`mean = 0.477`), and `EUMETSAT` (`mean = 0.454`) blend with **zero brightness shift or seam**.
> 2. **Noise & Stitch-Seam Cancellation:** Independent geostationary stitch boundaries differ across NOAA, SSEC, and EUMETSAT — averaging their excesses cancels single-agency artifacts while NOAA's higher $Q_1$ preserves `~14 km` frontal crispness!
> 3. **$O(1)$ Render Cost:** `paint_world_radar_overlay()` performs **1 single bilinear lookup** into the pre-fused map instead of sampling 3 separate images per pixel!

### 5.3 *Noisy-OR* Global Quality Index ($Q_{\text{global}}$) & Amortized Degradation Schedule
The ensemble computes the probabilistic **Global Quality Index** (*Noisy-OR* reliability law):

$$Q_{\text{global}} = 1 - \prod_{k \in \text{active}} \bigl(1 - Q_k\bigr) \;\in\; [0,\; 1]$$

Every fusion parameter scales continuously with $Q_{\text{global}}$ — eliminating abrupt fallback cliffs:

| Availability Regime | Typical Active $Q_k$ | $Q_{\text{global}}$ | `sat_weight` ($0.40 + 0.60\,Q_{\text{global}}$) | `carve_weight` ($0.25 + 0.40\,Q_{\text{global}}$) | Radar Render Width (`quality_tier == 0`) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **3/3 Full TMR Ensemble** (`NOAA 2K + SSEC + EUMETSAT`) | `0.90, 0.72, 0.55` | **`0.987`** | **`0.99`** | **`0.64`** | **`768 px`** (Max 2K Crispness) |
| **2/3 Degraded Redundancy** (1 agency down / Byzantine rejected) | `0.90, 0.72` or `0.72, 0.55` | **`0.87–0.97`** | **`0.92–0.98`** | **`0.60–0.64`** | **`768 px` / `640 px`** *(loss amortized!)* |
| **1/3 Single Live Agency** (e.g. only SSEC or only EUMETSAT) | `0.50–0.75` | **`0.50–0.75`** | **`0.70–0.85`** | **`0.45–0.55`** | **`640 px`** |
| **Stale SWR Cache Only** (`< 6 h`, all live agencies offline) | `0.25–0.40` | **`0.25–0.40`** | **`0.55–0.64`** | **`0.35–0.41`** | **`576 px`** |
| **0/3 Catastrophic Sat Outage** (all quarantined or offline) | `none` | **`0.000`** | **`0.00`** *(Pure Model)* | **`0.00`** | **`512 px`** (`100%` Pure `36×15` B-Spline) |

---

## 6. Option A: Model-Primary + Optimized Ensemble Cloud Fusion & 3D Rendering

### 6.1 Pass 1: Hybrid Coverage Synthesis & Automatic Zero-Polar-Gap Continuity
For each pixel $(\varphi, \lambda)$ in `paint_world_radar_overlay()`:
1. Sample $C_{\text{mod}}, P_{\text{mod}}, T_{\text{mod}}$ from the `36×15` $C^2$ cubic B-spline lattice and $n_{\text{fbm}} = \text{world\_cloud\_fbm}(\lambda, \varphi)$ (only when $C_{\text{mod}} > 0.18 \vee P_{\text{mod}} > 0.03$).
2. If `ensemble_ready && Q_global > 0.0`:
   - Perform **1 bilinear lookup** into the pre-fused Optimized Aggregated Cloud Map (`agg_exc`, `agg_steer`, `agg_valid`).
   - If `agg_valid < 0.5` (only possible when BOTH SSEC is down AND pixel is beyond `±73°` polar cap): fall back cleanly for that pixel to pure `model_ca` (`zero polar edge`).
   - **Model-Primary Low-Stratus Base Steered by Aggregated IR Filaments:**
     $$n_{\text{shaped}} = \text{clamp}\bigl(n_{\text{fbm}} + w_{\text{carve}}(Q_{\text{global}}) \cdot s_{\text{IR, ens}},\; 0,\; 1\bigr)$$
     $$C_{\text{model}} = \begin{cases} 0 & \text{if } C_{\text{mod}} \le 0.18 \\ \text{smoothstep}(\tau,\; \tau + 0.24,\; n_{\text{shaped}}) \cdot (0.58 + 0.42\,\gamma) & \text{otherwise} \end{cases}$$
   - **Aggregated Cold Cloud Tops (Fronts, Cyclone Spirals & Narrow Storms):**
     $$C_{\text{sat}} = w_{\text{sat}}(Q_{\text{global}}) \cdot \text{smoothstep}(0.07,\; 0.26,\; \Delta I_{\text{ens}}) \cdot \max\Bigl(\text{smoothstep}(0.14,\; 0.36,\; C_{\text{mod}}),\; \text{smoothstep}(0.11,\; 0.19,\; \Delta I_{\text{ens}})\Bigr)$$
   - **Final Pixel Coverage:** $C_{\text{final}} = \text{clamp}(\max(C_{\text{model}},\, C_{\text{sat}}),\, 0,\, 1)$.
3. If `Q_global == 0.0` (Catastrophic Satellite Outage): exact untouched `36×15` $C^2$ B-spline + quintic rotated fBm model.

### 6.2 Pass 2: 3D NW Sunlight Relief, SE Drop Shadow & Cellular Doppler Rain
Unchanged from `Rev 1.1`: directional NW sunlight shading $L = \text{clamp}(0.92 - 1.45(g_x + g_y), 0.62, 1.08)$, SE `(-2, -2)` px drop shadow (`sh_max_a = 0.22` Light / `0.18` Dark) behind `top_max_a = 0.78` Light / `0.68` Dark, and 6-stop cellular Doppler rain (`max alpha 0.62`).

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

| Failure Scenario | Ensemble State | $Q_{\text{global}}$ | User Experience (Zero Crash / Zero Cliff) |
| :--- | :--- | :---: | :--- |
| **3/3 Full Availability** | Pre-fused `2048×1024` (`NOAA + SSEC + EUMETSAT`) | `~0.98` | Maximum `14 km` detail, `100%` polar continuity, seam cancellation, `768 px` render |
| **1 Agency Down (e.g. SSEC Maintenance)** | Pre-fused `2048×1024` (`NOAA + EUMETSAT`) | `~0.94` | Virtually indistinguishable from 3/3 (amortized loss); `±73°` polar fallback to model |
| **1 Agency Byzantine Corrupted (Frozen / Inverted LUT)** | Outlier quarantined by Gate 4/5/6 ($Q_k = 0$); remaining 2 fuse cleanly | `~0.88–0.95` | **Zero visual corruption**, outlier auto-isolated for `10 min` |
| **2 Agencies Down (Only EUMETSAT `PT3H` Live)** | `1024×512` single-agency `EUMETSAT` | `~0.55` | Smoothly amortized weights lean slightly more on Open-Meteo model |
| **Open-Meteo HTTP 429** | Validated against **MET Norway** (`M2`) OR **LKG `sat_calibration.ini`** | `~0.75–0.95` | Seamless hybrid clouds + MET Norway synoptic fields |
| **All 3 Live Agencies Down (`< 6 h` Cache Present)** | Validated SWR stale disk cache(s) with decayed $q_{\text{age}}$ | `~0.30–0.45` | Softly amortized stale satellite + live Open-Meteo model |
| **0/3 Catastrophic Satellite Outage** | `ensemble_ready = false` | **`0.00`** | **100% Pure `36×15` $C^2$ B-Spline Numerical Model** (`512 px`) |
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
- **Linux (Zone 3B):** `curl -sS -f --max-time <t> -o <dest>.tmp` + atomic `FileUtils.rename` (`8/8` Firewall `GREEN`).
- **FreeBSD (Zone 3C):** Stock base `/usr/bin/fetch -q -T <t> -o <dest>.tmp` (+ `curl` fallback) + atomic rename (`8/8` Firewall `GREEN`).
- **Windows `7 ⟷ 11+` (Zone 3D):** `win32_sys_http_get_file_sync()` reusing existing `WinHTTP.dll` binary reader + HTTP `200–299` header check + `g_file_set_contents` (**`25` stock OS DLLs only — `0` new DLLs**).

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
3. **Required Pre-Merge Verification Gate for `Rev 2.0` Implementation:**
   - Compiled-Vala isolated-cache headless test suite verifying: **(1)** `3/3` Full TMR Ensemble (`NOAA 2K + SSEC + EUMETSAT`, `Q_global > 0.95`, 3× Round-Robin `0 → 1 → 2 → 0`), **(2)** `2/3` Degraded Ensemble (1 agency offline, `Q_global > 0.85`), **(3)** Gate 6 Byzantine Outlier Rejection (1 inverted/corrupted agency rejected while 2 peers keep `Q_global > 0.85`), **(4)** `1/3` Single-Agency Amortized Degradation + `+78°N` polar zero-gap, **(5)** Poison-Cache HTML + Rainbow Gate 1–3 unlink, and **(6)** `0/3` Catastrophic Outage (`Q_global = 0` → `100%` Pure Model + LKG intact).

---

*Copyright (C) 2026 Sergio Melas (`sergiomelas@gmail.com`). Licensed under GNU GPLv3+.*
