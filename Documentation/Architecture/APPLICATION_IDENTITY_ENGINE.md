# 🏛️ WAYPLANK APPLICATION IDENTIFICATION & DISCOVERY ENGINE SPECIFICATION

> **Formal Software Architecture Specification for the Agnostic Launcher/Process Boundary Translator (`IAppSystem`), Cross-OS Path/Argv Purity & 6-Layer Mathematical Window-to-Launcher Solver**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-ID-004` • **Revision `2.9`** (`2026-12-31` • **`MOC-0.8.0-RC1-SYNC-001` — `V0.8.0` RC1 CONCLUDED & FROZEN `984/984` `100.0%` (`0` Zone 2 Edits):** Added `Win32Backend.vala` `get_process_aumid(pid)` (`GetApplicationUserModelId`) UWP/MSIX focus fallback, `Win32AppSystem.vala` Squirrel `Update.exe --processStart` shortcut unwrapping (`app-*` target resolution), `win32-app-bridge.c` `trim_and_center_icon_rgba()` (`SHIL_JUMBO` 256px postage-stamp + UWP tile padding crop), `Type=Link`/`.url` folder web-shortcut resolution via `Hal.Apps.load_launcher()`, `DrawingService.ensure_icon_contrast()` + in-RAM Cairo `from_png_stream` decoding eliminating `gdk-pixbuf 2.44`/GVFS livelock stalls (`0. Crashes`, `1.8`), and `DragManager` unpinned→folders & pinned→docklets/tray clamp (`1.3`))  
> **Target Core Solver & Dock Consumers (`Zone 1 — 100% OS-Agnostic Core`):** [`lib/Services/ApplicationIdentity.vala`](../../lib/Services/ApplicationIdentity.vala), [`lib/Services/ApplicationDiscovery.vala`](../../lib/Services/ApplicationDiscovery.vala), [`lib/Services/WindowManager.vala`](../../lib/Services/WindowManager.vala), [`lib/Services/RecentFilesService.vala`](../../lib/Services/RecentFilesService.vala), [`lib/Services/CustomIconService.vala`](../../lib/Services/CustomIconService.vala), [`lib/Items/ApplicationDockItemProvider.vala`](../../lib/Items/ApplicationDockItemProvider.vala), [`lib/DragManager.vala`](../../lib/DragManager.vala)  
> **Companion Architecture Specifications:** [Master Architecture Overview (`README.md`)](README.md) • [Repository `README.md`](../../README.md) • [HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) • [HAL_BUSES.md](HAL_BUSES.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md) • [USER_GUIDE.md](../USER_GUIDE.md)  
> **Compliance & Verification Baseline:** [CONTRIBUTING.md](../../CONTRIBUTING.md) • [FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md](../../FAT/WAYPLANK_LIFETIME_BUG_REGISTER.md) • [Changelogs/CHANGELOG_v0.1.0.md](../../Changelogs/CHANGELOG_v0.1.0.md) → [Changelogs/CHANGELOG_v0.8.0.md](../../Changelogs/CHANGELOG_v0.8.0.md) • Verified via 10-Iteration Top-Down / Bottom-Up / Tera Logical Simulator (65,025 pairwise cross-product evaluations, 0 failures)

---

## 📌 Table of Contents

- [1. ISA-88 MOC Governance, `IAppSystem` Boundary Translator & Dual-Entity Model](#1-isa-88-moc-governance-iappsystem-boundary-translator--dual-entity-model)
  - [1.0 Document Revision History (`MOC-0.7.2-HAL-001`)](#10-document-revision-history-moc-072-hal-001)
  - [1.1 System Purpose, Scope & Single-Pass Immutable Identity Lock](#11-system-purpose-scope--single-pass-immutable-identity-lock)
  - [1.2 The Agnostic Launcher, Process & Recent-Files Boundary Translator (`IAppSystem`: `.desktop` & `/proc` ⟷ `.lnk`, `AUMID` & `Win32`)](#12-the-agnostic-launcher-process--recent-files-boundary-translator-iappsystem-desktop--proc--lnk-aumid--win32)
  - [1.3 The Dual-Entity Model: Static Identity (I) vs. Live Window Descriptor (W)](#13-the-dual-entity-model-static-identity-i-vs-live-window-descriptor-w)
  - [1.4 4-Compositor Telemetry Contract & End-to-End Pipeline](#14-4-compositor-telemetry-contract--end-to-end-pipeline)
- [2. The Standard Identification Engine (Normal `.desktop` / `.lnk` ↔ `Exec` & Process Matching)](#2-the-standard-identification-engine-normal-desktop--lnk--exec--process-matching)
  - [2.1 Launcher Discovery, Cross-OS Path/URI Purity (`Path.is_absolute` & `aumid://`) & Visibility Dispositions](#21-launcher-discovery-cross-os-pathuri-purity-pathis_absolute--aumid--visibility-dispositions)
  - [2.2 `Exec=` / `.lnk` Command Grammar, Cross-OS `\`-Safe `parse_command_argv`, Wrapper Unwrapping & Binary Tokenization](#22-exec--lnk-command-grammar-cross-os--safe-parse_command_argv-wrapper-unwrapping--binary-tokenization)
  - [2.3 Live Process & Recent-Document Introspection (`ProcessSnapshot` & `RecentDocInfo`)](#23-live-process--recent-document-introspection-processsnapshot--recentdocinfo)
  - [2.4 The 5-Stage Standard Matching Algorithm (`Exec` ↔ Process & Window)](#24-the-5-stage-standard-matching-algorithm-exec--process--window)
  - [2.5 Runtime Identity Equivalence (`shares_application_with` / `matches_web_app_identity`) & Pinning Deduplication](#25-runtime-identity-equivalence-shares_application_with--matches_web_app_identity--pinning-deduplication)
  - [2.6 Unmatched Process Fallback Synthesis (`.desktop` / `.lnk`) & Garbage Collection](#26-unmatched-process-fallback-synthesis-desktop--lnk--garbage-collection)
- [3. The Specialized & Multiplexed Runtime Engine (Advanced Isolation, Scoring & Selection)](#3-the-specialized--multiplexed-runtime-engine-advanced-isolation-scoring--selection)
  - [3.1 Specialization Model (`is_specialized`) & The `>= 115` Canonical Override Rule](#31-specialization-model-is_specialized--the--115-canonical-override-rule)
  - [3.2 Single-Process Browser, PWA & Event-Driven Multi-Profile Isolation (`Chrome:<Profile>`)](#32-single-process-browser-pwa--event-driven-multi-profile-isolation-chromeprofile)
  - [3.3 Terminal-Hosted Command Execution Specification (`-e`, `--`, `-x`, `Terminal=true`)](#33-terminal-hosted-command-execution-specification--e-----x-terminaltrue)
  - [3.4 Generic Runtime & Container Specification (Interpreters, VMs, Wine/Win32)](#34-generic-runtime--container-specification-interpreters-vms-winewin32)
  - [3.5 Master Scoring Function S(I, W), Effective Score `S_eff(I, W)` & Selection Criteria](#35-master-scoring-function-si-w-effective-score-s_texteffi-w--selection-criteria)
  - [3.6 Normative Compliance & 10-Iteration Invariant Verification Matrix](#36-normative-compliance--10-iteration-invariant-verification-matrix)

---

## 1. ISA-88 MOC Governance, `IAppSystem` Boundary Translator & Dual-Entity Model

### 1.0 Document Revision History (`MOC-0.7.2-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes (`MOC-0.7.2-HAL-001`) |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-14` | Sergio Melas | Initial multi-OS `IAppSystem` & 6-Layer mathematical identity specification (`v0.7.1.2` baseline). |
| **`2.0`** | `2026-11-14` | Sergio Melas | **`MOC-0.7.2-HAL-001`:** Routed all static launcher files and live `/proc`/PEB/bus signals in `§1.2`–`§1.3` schemes strictly through the **`IAppSystem` + `IAppMenuBus` + `IWindowBackend` Agnostic Boundary Translators**; replaced POSIX `GLib.Shell.parse_argv` (`\`-stripping trap) with `Hal.Runtime.parse_command_argv()`; replaced Unix `has_prefix("/")` checks across 11 Core files with `GLib.Path.is_absolute()` + `IAppSystem.launcher_exists(uri)` (supporting UWP `aumid://`); added `IAppSystem.find_installed_browser_binary()` (replacing hardcoded `/opt/google/chrome`) and `IAppSystem.get_recent_documents()` (`RecentDocInfo`: `RecentManager` vs Windows `Recent\*.lnk`). Preserved 100% of S(I,W) ∈ [0..124] math and all 11 normative invariants. |
| **`2.1`** | `2026-11-17` | Sergio Melas | **`MOC-0.7.2-HAL-001` (`FAT 0.7.2` General Launcher, Wrapper & Web-App Identity Closure):** (1) Specified in `§1.2` that `IAppSystem.is_launcher_uri(uri)` returns `true` **iff** the target is an executable application launcher (`!is_non_app_launcher`), returning `false` on XDG `Type=Link` / `Type=Directory` `.desktop` files and Windows `.url` shortcuts so dropped link files route to browser/default-URI opening instead of dock pinning; (2) specified in `§2.2 Step 2.5` southbound `IAppSystem.launch_app(launcher_uri, uris)` URI/file argument forwarding across field-code-less launchers (omitting `%u/%U/%f/%F`) and user `.sh`/`.bat`/`.cmd` wrapper scripts lacking positional argument forwarding (`"$@"` / `%*`); (3) generalized `§2.5` with the **Deduplicate-to-Last-Pinned** dock pinning law across indistinguishable runtime identities (`I_1 ≡_rt I_2`); and (4) made Class B2 (`--app-id=`) ↔ Class B3 (`--app=URL`) co-matching **strictly bidirectional** in `§3.2` & `§3.5.2` so windows launched via `--app=URL` bind to pinned `--app-id=` PWAs (and vice versa) with zero duplicate transient icons. |
| **`2.2`** | `2026-11-17` | Sergio Melas | **`MOC-0.7.2-HAL-001` (`FAT 2.15` Dichotomic Fallback Icon & Portable Bundle Persistence):** Specified in `§2.6` that Zone 1 fallback synthesis resolves icons across `W.ResourceClass`, `W.ResourceName`, `norm_id`, `W.Executable`, and unwrapped `exec_cmd` clean binary stems via `Hal.Apps.has_native_icon()` (maintaining Wayland `ResourceName == ""` parity across KWin, Mutter, and Labwc with zero OS pollution in Zone 1), while southbound Zone 3 (`XdgAppSystem` on Freedesktop, `Win32AppSystem` on Windows) extracts and caches embedded portable-bundle icons (live AppImage/`.run` `.DirIcon` & embedded hicolor assets → `~/.local/share/wayplank/synthetic-icons/wayplank-app-<slug>.<ext>`, or PE icon resources on Windows) when no theme icon exists and garbage-collects them atomically in `delete_synthetic_launcher()`. |
| **`2.3`** | `2026-11-22` | Sergio Melas | **`v0.7.3.2` Public Beta 4 Hotfix Closure (`529/529` `100.0%` Qualified):** Added per-family Chromium `Local State` profile formatting (`ApplicationIdentity.format_browser_profile_identity_name()`: `Edge:`, `Brave:`, `Vivaldi:`, `Chromium:`, `Opera:`, `Chrome:` with per-family 10 s caches); extended `ApplicationDockItemProvider.has_local_pinned_item_for_window()` with `FileDockItem.has_launcher_for_window()` so folder-pinned apps suppress duplicate unpinned running icons across all docks (`dock1`–`dock4`); added Zone 1 non-destructive `CustomNameService` (`launcher-names.ini`) decoupled from canonical launcher matching; encapsulated folder metadata filtering (`.directory*`/`.wayplank-folder`/`desktop.ini*`/`thumbs.db`) inside Zone 3 `Hal.Apps.is_folder_metadata_file()` paired with `120 ms` debounced `FileDockItem.handle_dir_changed()` (`GLib.WeakRef`), `ApplicationDiscovery.schedule_refresh()`, and non-destructive `XdgAppSystem.invalidate_cache()` pruning (instant Linux `FAT 1.10` `Change Icon...`); upgraded `Win32AppSystem.get_recent_documents()` to query official Windows COM **`IApplicationDocumentLists`** (`ADLT_RECENT`/`ADLT_FREQUENT`) first for UWP and Win32 apps with strict default-handler (`match_level >= 2`) `.lnk` fallback (`FAT 12.2`); and hardened `Win32AppSystem` with persistent `lnk-index-cache.ini`, `O(1)` `apps_by_id` lookup, `DRIVE_FIXED` guards, and immediate eviction of deleted local `.lnk` entries. |
| **`2.7`** | `2026-12-05` | Sergio Melas | **`MOC-0.7.5-HAL-PARITY-001` (Full-HAL Zero-Stub Convergence):** Added target-less AUMID-only `.lnk` normalization (`§1.2 Table 1.2.A`), concurrent per-`BrowserFamily` session watching including Firefox `profiles.ini` across Unix and Windows (`§1.2 Table 1.2.B`), Windows `.bat`/`.cmd`/`.ps1`/`.vbs`/`.wsf`/`.js` nested `read_wrapper_script()` unwrapping (`≤ 16 KB`, UTF-16/UTF-8, depth `≤ 4`) + 3-tier icon priority (`§2.2`), and `.ps1`/`.vbs`/`.wsf` in `strip_script_ext`. |
| **`2.9`** | `2026-12-31` | Sergio Melas | **`MOC-0.8.0-RC1-SYNC-001` (`V0.8.0` RC1 As-Built Closure — `984/984` `100.0%` Frozen):** Added `Win32Backend.vala` `get_process_aumid(pid)` UWP/MSIX window-to-launcher fallback (`FAT 2.3`), `Win32AppSystem.vala` Squirrel `Update.exe --processStart` shortcut unwrapping (`app-*` target + icon resolution, `FAT 15.6`), `win32-app-bridge.c` `trim_and_center_icon_rgba()` eliminating `SHIL_JUMBO` top-left postage stamps and over-padded UWP tile icons (`FAT 6.21`/`15.6`), `FolderMenuWindow` `Type=Link`/`.url` web-shortcut resolution via `Hal.Apps.load_launcher()` + in-RAM dot updates + Cairo `from_png_stream` eliminating `gdk-pixbuf 2.44`/GVFS livelock stalls (`FAT 0. Crashes`, `1.8`), `DrawingService.ensure_icon_contrast()` monochrome folder auto-inversion, and `DragManager` unpinned→folders & pinned→docklets/tray clamp (`FAT 1.3`). |

### 1.1 System Purpose, Scope & Single-Pass Immutable Identity Lock

In modern Wayland and Windows desktop environments, there is no legacy X11 property tree linking a surface directly to the dock launcher file that started it. When a window appears on screen, the dock must deterministically answer three questions:
1. **Window-to-Launcher Binding (`best_desktop_file_for_window`):** Which installed launcher (`.desktop` on Linux/BSD or `.lnk` / UWP `AUMID` on Windows) owns this window so the dock can display the right icon, title, and running indicator?
2. **Dock Item Ownership & Co-Illumination (`is_best_launcher_for_window`):** For each pinned icon on the dock or inside a Folder Drawer, does this window belong to that icon?
3. **Unmatched CLI Synthesis (`synthesize_fallback_desktop_file`):** If the window was launched directly from a command-line shell without any installed launcher file, how does the dock construct a temporary launcher that can also be pinned (`Keep in Dock`) and cold-relaunched?

> [!IMPORTANT]
> **Single-Pass Window Identification & Immutable Lock (`v0.7.1+` Invariant):**  
> Every window is identified **exactly once** upon creation (`on_window_opened` / `scan_initial_windows`) inside `ApplicationIdentity`, locked immutably for the entire lifetime of `window.Id` (`window_locked_launcher_uris[window.Id]`, `window_locked_display_names[window.Id]`, `window_browser_profiles[window.Id]`), and purged strictly upon window destruction (`on_window_closed`). All downstream consumers query the locked result in `O(1)`.

---

### 1.2 The Agnostic Launcher, Process & Recent-Files Boundary Translator (`IAppSystem`: `.desktop` & `/proc` ⟷ `.lnk`, `AUMID` & `Win32`)

To keep the mathematical scoring engine (`ApplicationIdentity`, `ApplicationDiscovery`, `WindowManager`, and `RecentFilesService` in `lib/Services/`) **100% OS-agnostic across Linux, BSD, and Windows**, zero `DesktopAppInfo`, `/proc/<pid>`, `Gtk.RecentManager`, `Posix.realpath`, or `IShellLinkW` calls exist in Zone 1 (`lib/`). All launcher, process, and recent-document I/O passes through the **Zone 2 Agnostic Boundary Translator (`hal/Interfaces/IAppSystem.vala`)**:

```mermaid
flowchart TD
    subgraph ZONE3_STATIC ["💾 ZONE 3: Southbound Launcher & Recent-File Drivers (hal/)"]
        direction LR
        FDO_DESK["🐧😈 Shared Linux / BSD Driver (hal/Freedesktop/Xdg/XdgAppSystem.vala — v0.7.2): Parses XDG .desktop, ~/Desktop & Gtk.RecentManager"];
        WIN_LNK["🪟 Windows Driver (hal/Windows/AppSystem/Win32AppSystem.vala — v0.7.3+): Parses .lnk via IShellLinkW, UWP AUMID (aumid://), SHIL_JUMBO & COM IApplicationDocumentLists"];
    end

    subgraph ZONE3_LIVE ["⚡ ZONE 3: Southbound Live Window, Kernel & Bus Drivers (hal/)"]
        direction LR
        LIN_LIVE["🐧😈 Shared Freedesktop (KWin / Mutter / Labwc + dbusmenu id=61) + Kernel Inspector (🐧 Linux /proc | 😈 BSD sysctl v0.7.4)"];
        WIN_LIVE["🪟 Windows Live Drivers (v0.7.3+): HWND / Class / AUMID + QueryFullProcessImageNameW & PEB + Local State Profiles"];
    end

    subgraph ZONE2_TRANS ["🔀 ZONE 2: Agnostic Boundary Translators & Domain DTOs (hal/Interfaces/ — Frozen v0.7.2)"]
        direction LR
        APP_DESC["IAppSystem Static & Recent DTOs: struct AppDescriptor + struct RecentDocInfo"];
        PROC_SNAP["IAppSystem + IWindowBackend + IAppMenuBus Live DTOs: struct WindowInfo + struct ProcessSnapshot + Hal.Runtime.parse_command_argv"];
    end

    subgraph ZONE1_ENGINE ["🎯 ZONE 1: 100% OS-Agnostic Mathematical Identity Engine (lib/Services/)"]
        ID_CORE["ApplicationIdentity (I) • ApplicationDiscovery • RecentFilesService: 6-Layer Unwrapper + Pairwise Score S(I, W) in [0..124] + Fallback CLI Synthesis"];
    end

    FDO_DESK ==>|"Linux / BSD Shared Userland"| APP_DESC;
    WIN_LNK ==>|"Windows Plug-In (Qualified)"| APP_DESC;
    LIN_LIVE ==>|"Linux / BSD Shared + Kernel"| PROC_SNAP;
    WIN_LIVE ==>|"Windows Plug-In (Qualified)"| PROC_SNAP;
    APP_DESC ==>|"100% Normalized Pure Vala Structs"| ID_CORE;
    PROC_SNAP ==>|"100% Normalized Pure Vala Structs"| ID_CORE;
```

#### Table 1.2.A — Static Launcher Normalization (`AppDescriptor`: `.desktop` ⟷ `.lnk` & UWP `AUMID`)

| Normalized `AppDescriptor` Field (`IAppSystem`) | Linux / BSD Source (`hal/Freedesktop/Xdg/XdgAppSystem.vala`) | Windows `7 ⟷ 11+` Source (`hal/Windows/AppSystem/Win32AppSystem.vala`) | Role in `ApplicationIdentity` (I) |
| :--- | :--- | :--- | :--- |
| **`uri` & `base_id`** | `file:///.../org.kde.dolphin.desktop` → stem `org.kde.dolphin` | `file:///C:/.../Visual Studio Code.lnk` or `aumid://Microsoft.WindowsCalculator...` | Primary identity key & `launcher_exists(uri)` validation |
| **`display_name`** | Localized `Name[lang]=` / `Name=` key | Shortcut filename stem or `IShellFolder::GetDisplayNameOf` (`SHGDN_NORMAL`) | Populates `T_words` & Stage 5 title matching |
| **`exec_command`** | `Exec=` command string (with `%U`/`%f`/`@@` field codes) | `IShellLinkW::GetPath()` + `" "` + `IShellLinkW::GetArguments()` (or `AUMID` for target-less UWP/Store `.lnk` shortcuts) | Feeds the 6-Layer command/script/wrapper unwrapper (`T_exec, T_args, T_mod`) |
| **`working_dir`** | `Path=` key in `.desktop` | `IShellLinkW::GetWorkingDirectory()` | Leaf folder name added to `T_args` for Wine/runtime games |
| **`startup_wm_class_or_aumid`** | `StartupWMClass=` key in `.desktop` | COM `IPropertyStore::GetValue(PKEY_AppUserModel_ID)` (`AUMID`) on `.lnk` (including target-less AUMID-only `.lnk` with `icon_token = "aumidico:" + aumid`) / UWP package | Populates `T_wmclass` and `T_primary` (Stage 1 `100`-pt & Tier 1 `120`-pt match) |
| **`sandbox_ids`** | `X-Flatpak=`, `X-Flatpak-RenamedFrom=`, `X-SnapInstanceName=` | UWP `PackageFamilyName` (`Microsoft.WindowsCalculator_8wekyb3d8bbwe!App`) | Added directly to `T_primary` for sandboxed/Store apps |
| **`url_target` & `is_non_app_launcher`** | `Type=Link` / `Type=Directory` / `URL=` / `URL[$e]=` | Internet shortcut `.url` (`[InternetShortcut] URL=`) | Classified as Class B1 (`is_browser_url_bookmark`, S(I,W)=0); **`is_launcher_uri(uri)` MUST return `false`** |
| **`icon_token`** | `Icon=` theme name or image path (`list_native_icon_tokens()` returns empty — uses disk `Gtk.IconTheme`) | `IShellLinkW::GetIconLocation`, `SHGetImageList(SHIL_JUMBO)` `256×256` & `list_native_icon_tokens()` (`GetSystemDirectoryW` + `EnumResourceNamesW` on `imageres.dll`/`ddores.dll`/`shell32.dll`) | High-DPI dock, folder drawer & `IconChooserDialog` rendering |
| **`is_terminal` & `is_terminal_emulator`** | `Terminal=true` & `Categories=` containing `TerminalEmulator` (`#30`) | Console subsystem flag / known Windows terminal stems (`wt`, `cmd`, `powershell`) | Distinguishes hosted CLI apps (`Terminal=true`) from interactive terminal emulators (`is_terminal_emulator`) |

> [!IMPORTANT]
> **Normative `IAppSystem.is_launcher_uri(uri)` Executable-Only Contract (`Revision 2.1`):**  
> On Freedesktop, the `.desktop` extension is shared by executable applications (`Type=Application`) and non-application bookmarks/directories (`Type=Link`, `Type=Directory`), whereas Windows separates executable shortcuts (`.lnk`, `aumid://`) from internet shortcuts (`.url`). Across **all** southbound `IAppSystem` drivers (`XdgAppSystem` and `Win32AppSystem`), **`is_launcher_uri(uri)` MUST return `true` if and only if `uri` resolves to an executable application launcher (`!desc.is_non_app_launcher`)**. Any `Type=Link`, `Type=Directory`, or `.url` shortcut MUST return `false` from `is_launcher_uri(uri)` and expose its destination URL via `extract_link_shortcut_url(uri)`, so Zone 1 `DragManager` routes dropped link shortcuts to browser/default-URI opening instead of pinning non-executable bookmarks onto the dock.

#### Table 1.2.B — Live Window, Process & Recent-Document Normalization (`WindowInfo` + `ProcessSnapshot` + `RecentDocInfo`)

| Normalized Field | Linux (`KWin`/`Mutter`/`Labwc` + `/proc` + `D-Bus`) | BSD (`Wayland` + `sysctl` + `D-Bus`) | Windows (`Windows Compositor` + `Win32` + `Windows Bus`) |
| :--- | :--- | :--- | :--- |
| **`DesktopFileName` / `ApplicationId`** | Wayland `app_id` / KWin `desktopFileName` / Mutter `WindowTracker` | Same as Linux Wayland | Window `PKEY_AppUserModel_ID` (`SHGetPropertyStoreForWindow`) or executable stem |
| **`ResourceClass` / `ResourceName`** | XWayland `WM_CLASS` or Wayland `app_id` | Same as Linux Wayland | `GetClassNameW(hwnd)` & module base name (`.exe` stripped by `strip_script_ext`) |
| **`Caption` & `Pid`** | Compositor window title & `pid` | Compositor window title & `pid` | `GetWindowTextW(hwnd)` & `GetWindowThreadProcessId(hwnd, &pid)` |
| **`Executable` (`comm`)** | `/proc/<pid>/comm` (15-byte kernel comm) | `sysctl KERN_PROC_PATHNAME` basename | `QueryFullProcessImageNameW(hProcess)` basename |
| **`Cmdline` (`argv[0..k]`)** | `/proc/<pid>/cmdline` (NUL-separated vector) | `sysctl KERN_PROC_ARGS` | Process PEB `RTL_USER_PROCESS_PARAMETERS.CommandLine` / WMI `Win32_Process` |
| **`Environ` (`APPIMAGE`, `WINEPREFIX`)** | `/proc/<pid>/environ` | `sysctl KERN_PROC_ENV` | Process environment block (`NtQueryInformationProcess`) |
| **`Locked Browser Profile`** | `IAppMenuBus` (`com.canonical.dbusmenu` `id=61`) + concurrent per-`BrowserFamily` `IAppSystem.set_browser_session_watch` / `browser_sessions_changed` (`inotify` `GFileMonitor` on `<Profile>/Sessions/Session_*`, `Local State`, and Firefox `profiles.ini`) + `note_launcher_invocation` | `IAppMenuBus` (`com.canonical.dbusmenu` `id=61`) + per-`BrowserFamily` `GFileMonitor` (`kqueue`) + `Local State` + Firefox `profiles.ini` | `IAppMenuBus` (`UIAutomation` / `HWND` property) + concurrent per-`BrowserFamily` 3-level `GFileMonitor` (`Chrome`/`Edge`/`Brave`/`Chromium`/`Opera`/`Firefox` `Local State`, `Default`/`Profile *`/`Sessions`, `profiles.ini`) |
| **`RecentDocInfo` Jump-List Items** | `Gtk.RecentManager.get_default().get_items()` (`recently-used.xbel`) | `Gtk.RecentManager` (`recently-used.xbel`) | `%APPDATA%\Microsoft\Windows\Recent\*.lnk` parsed via `IShellLinkW` |
| **`Synthesized CLI Launcher`** | `~/.local/share/applications/wayplank-app-<slug>.desktop` | `~/.local/share/applications/wayplank-app-<slug>.desktop` | `%APPDATA%\WayPlank\launchers\wayplank-app-<slug>.lnk` (`IShellLinkW::Save`) |

---

### 1.3 The Dual-Entity Model: Static Identity (I) vs. Live Window Descriptor (W)

The Identification Engine models application matching as a deterministic mathematical evaluation between two **pre-translated, OS-neutral structures**:

1. **The Static Launcher Identity (I ∈ I — `ApplicationIdentity` built from `AppDescriptor`):**
   Extracted once when `Hal.Apps` indexes a launcher on disk (and refreshed only when `Hal.Apps.apps_changed` fires). It represents **what the launcher declares it will start**:
   `I = ⟨ uri, base_id, normalized_id, T_primary, T_wmclass, T_exec, T_dedicated, T_words, T_args, T_mod, Φ_spec ⟩`
   where:
   - `T_primary`: Structural identifiers (launcher filename stem, `startup_wm_class_or_aumid`, `sandbox_ids`, `steam_app_<id>`, and dedicated binary stems).
   - `T_wmclass`: Explicit `startup_wm_class_or_aumid` values (plus synthesized component classes such as `libreoffice-writer` for `libreoffice --writer`).
   - `T_exec`: All executable binary names extracted from `exec_command` (including unwrapped inner binaries, `-bin` variants, and canonical vendor aliases).
   - `T_dedicated ⊆ T_exec`: Non-generic, non-browser application binaries that uniquely identify an application family.
   - `T_words`: Non-generic Unicode word-boundary tokens (≥ 5 characters) extracted from `display_name`, `exec_command`, and `startup_wm_class_or_aumid`.
   - `T_args, T_mod, Φ_spec`: Instance-isolating target arguments (`argument_tokens`), engine mod flags (`required_mod_tokens`, e.g. `+set game rogue`), browser profile/flag requirements (`required_browser_args`, `pwa_id`, `web_app_host`), or container prefixes (`wine_prefix`).

2. **The Live Window & Process Descriptor (W — `WindowInfo` + `ProcessSnapshot`):**
   Assembled at runtime solely from `Hal.Windows` (`WindowInfo`), `Hal.Apps.inspect_process(pid)` (`ProcessSnapshot`), and `Hal.Bus.AppMenu` (`locked_browser_profile`). It represents **what is actually running in memory**:
   `W = ⟨ id, desktop_file, app_id, res_class, res_name, caption, is_dialog, pid, comm, cmdline, children, environ ⟩`

```mermaid
flowchart LR
    subgraph ZONE3_IN ["⚙️ ZONE 3: Native OS Sources (hal/)"]
        OS_DISK["Launcher Files on Disk: .desktop • .lnk • .url • AUMID"];
        OS_LIVE["Live Compositor, Kernel & Bus: KWin / Mutter / Labwc / Win32 + /proc/PID / sysctl / PEB + dbusmenu id=61"];
    end

    subgraph ZONE2_TR ["🔀 ZONE 2: Boundary Translators (hal/Interfaces/)"]
        TR_APP["Hal.Apps (IAppSystem) -> struct AppDescriptor + Hal.Runtime.parse_command_argv"];
        TR_WIN["Hal.Windows + Hal.Apps + Hal.Bus.AppMenu -> WindowInfo + ProcessSnapshot + Locked Browser Profile"];
    end

    subgraph ZONE1_SOLVER ["🎯 ZONE 1: 100% OS-Agnostic Identity Engine (lib/Services/)"]
        UNWRAP["6-Layer Command Unwrapper -> Static Signature I"];
        ENGINE{"Pairwise Score S(I, W) & S_eff(I, W) in [0..124]"};
        MATCH["Score >= 50: Lock Window W -> Winner I*"];
        SYNTH["Score < 50 & !suppressed: Hal.Apps.synthesize_fallback_launcher()"];
        UNWRAP --> ENGINE;
        ENGINE --> MATCH;
        ENGINE --> SYNTH;
    end

    OS_DISK ==> TR_APP;
    TR_APP ==> UNWRAP;
    OS_LIVE ==> TR_WIN;
    TR_WIN ==> ENGINE;
```

---

### 1.4 4-Compositor Telemetry Contract & End-to-End Pipeline

#### 4-Compositor & 3-OS Signal Availability, Kernel Limitations & Universal Message Compatibility Matrix:
Per the HAL Prime Directive ([HAL_COMPOSITORS.md](HAL_COMPOSITORS.md) & [HAL_BUSES.md](HAL_BUSES.md)), the engine **never assumes** that a field populated on KWin or Linux `/proc` exists identically on Mutter, Labwc, BSD, or Windows. All messages crossing the translator boundary (`WindowInfo`, `ProcessSnapshot`, `AppDescriptor`) use **opaque string IDs (`Id`)** and **nullable/empty-safe fields (`""` / `0`)** with deterministic multi-level fallback:

| Message Field (`WindowInfo` / `ProcessSnapshot`) | KDE Plasma 6 (`KWinBridge`) | GNOME Shell (`MutterBackend`) | Labwc / wlroots (`LabwcBackend`) | `Windows Compositor` (`Win32 / UWP`) | Universal Compatibility & Degradation Rule |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`Id` (Opaque Surface Key)** | UUID string (`"{...}"`) | Mutter sequence string (`"mutter:123"`) | Pointer handle string (`"wlr:0x..."`) | Hex `HWND` string (`"hwnd:0x00010A20"`) | Always an **opaque `string`**—never cast to `uint32` or `ulong` in Core/UI! |
| **`DesktopFileName`** | Populated (`client.desktopFileName`) | Populated via `Shell.WindowTracker` (may be `""` on scripts/Wine) | Always `""` (not in `wlr-foreign-toplevel`) | Populated with `AUMID` if UWP/Store app, else `""` | Strictly optional (`""` = unknown); falls back to `ApplicationId` / `ResourceClass` / `ProcessSnapshot`. |
| **`ApplicationId`** | Wayland `app_id` / `resourceClass` | `gtk_application_id` / `wm_class` | `zwlr_foreign_toplevel_handle_v1.app_id` | `SHGetPropertyStoreForWindow(PKEY_AppUserModel_ID)` or exe stem | Normalized with `.desktop` & `.exe` stripping and `_` ↔ `-` canonicalization. |
| **`ResourceClass` / `ResourceName`** | `resourceClass` / `resourceName` | `get_wm_class` / `get_wm_class_instance` | Mirrors `app_id` | `GetClassNameW(hwnd)` (resolving child `CoreWindow` inside `ApplicationFrameHost.exe`) | Checked alongside `ApplicationId` in `W_ids`. |
| **`Pid` & `Executable` (`comm`)** | Direct compositor `pid` → `/proc/<pid>/comm` (15-byte limit) | Direct `get_pid()` → `/proc/<pid>/comm` | Heuristic `/proc` scan (`resolve_toplevel_process`); **`0` if unmatched** | `GetWindowThreadProcessId` (unwrapping `ApplicationFrameHost.exe`) → `QueryFullProcessImageNameW` | `QueryFullProcessImageNameW` uses `PROCESS_QUERY_LIMITED_INFORMATION` (succeeds even on elevated Admin processes!). If `Pid == 0`, falls back to `W_ids` + `Caption`. |
| **`Cmdline` & `Environ`** | `/proc/<pid>/cmdline` & `environ` (same UID; **`""` if `hidepid=2` or root**) | Same as KWin | **`""` when `Pid == 0`** or different UID | PEB `CommandLine` & Env (**`""` on elevated Admin / protected processes where `PROCESS_VM_READ` is denied**) | **Never required for standard matching!** When `Cmdline == ""`, Stages 1, 2, 4 (`Executable`), and 5 (`Caption`) still identify the window cleanly. |
| **`BrowserProfile` (`IAppMenuBus`)** | `com.canonical.dbusmenu` (`id=61`) + `/proc/<pid>/fd` + `Local State` | `/proc/<pid>/fd` + `Local State` (or `dbusmenu` if active) | `/proc/<pid>/fd` + `Local State` when `Pid > 0` | `UIAutomation` / `HWND` property + `%LOCALAPPDATA%\...\Local State` | If bus/FD introspection is unavailable, degrades gracefully to profile-neutral score (`100` / `120`). |

#### The Four Sequential Pipeline Phases:
1. **Phase 0 (Surface Gatekeeping):** Rejects internal dock surfaces (`is_ignored_app`: `wayplank`, `plank`, `xwaylandvideobridge`) and modal dialogs (`W.IsDialog`).
   - *Note:* `suppressed_nodisplay_tokens` is **never** evaluated in Phase 0, because system packages (such as Debian's `com.google.Chrome.desktop` or `org.kde.gwenview_importer.desktop`) often ship `NoDisplay=true` alias files carrying `StartupWMClass=google-chrome` or `StartupWMClass=gwenview` alongside the visible `google-chrome.desktop` / `org.kde.gwenview.desktop`.
2. **Phase 1 (Pairwise Scoring S(I, W)):** Computes the intrinsic match score S(I, W) ∈ [0, 124] between W and candidate identities I ∈ I, then applies cross-candidate normalization to obtain the effective score `S_eff(I, W)`.
3. **Phase 2 (Selection & Co-Illumination):** Selects the winning launcher I^* (via Canonical Fast-Path when no candidate achieves ≥ 115, or via full maximization with priority tie-breaking) and illuminates running dots on all pinned/drawer launchers I satisfying `is_best_launcher_for_window(I, W)`.
4. **Phase 3 (Fallback Synthesis Gate & GC):** If `max_I ∈ I_exec S_eff(I, W) < 50` **and** `¬is_suppressed_nodisplay_window(W)`, synthesizes a fallback launcher (`wayplank-app-*.desktop` on Linux/BSD or `wayplank-app-*.lnk` on Windows) via `Hal.Apps.synthesize_fallback_launcher()` and garbage-collects unpinned synthetic files when their windows close.

---

## 2. The Standard Identification Engine (Normal `.desktop` / `.lnk` ↔ `Exec` & Process Matching)

### 2.1 Launcher Discovery, Cross-OS Path/URI Purity (`Path.is_absolute` & `aumid://`) & Visibility Dispositions

`ApplicationDiscovery` (together with `IconChooserDialog`, `ItemFactory`, and `DockItem`) discovers launchers exclusively via `Hal.Apps.get_launcher_search_dirs()` and `Hal.Apps.discover_installed_apps()`, where earlier directories take precedence on duplicate IDs:
1. **Directly Pinned Dock Launchers:** Every `.desktop`, `.lnk`, or `aumid://` URI explicitly referenced by `<config>/wayplank/dock*/launchers/*.dockitem` (indexed first so pinned launchers always win tie-breaks).
2. **User Desktop (`GLib.Environment.get_user_special_dir(UserDirectory.DESKTOP)` — Added in `v0.7.1`):** User desktop shortcuts (`.desktop` on Linux/BSD, `%USERPROFILE%\Desktop\*.lnk` / `*.url` on Windows).
3. **User Applications Directory:** `~/.local/share/applications` on Freedesktop; `%APPDATA%\Microsoft\Windows\Start Menu\Programs\` + `%APPDATA%\WayPlank\launchers\` on Windows.
4. **Sandbox / Package Exports:** `~/.local/share/flatpak/exports/share/applications`, `/var/lib/flatpak/exports/share/applications`, `/var/lib/snapd/desktop/applications` on Freedesktop; UWP `PackageManager` `AUMID` catalog on Windows.
5. **System Applications Directories:** `/usr/local/share/applications` and `/usr/share/applications` on Freedesktop; `%PROGRAMDATA%\Microsoft\Windows\Start Menu\Programs\` on Windows.
6. **Pinned Folder Drawer Directories:** Every directory pointed to by a `FileDockItem` drawer in `<config>/wayplank/dock*/launchers/*.dockitem` (and its 1st-level non-hidden subdirectories).

> [!WARNING]
> **Cross-OS Path & Launcher URI Invariants (`MOC-0.7.2-HAL-001` — Enforced by `builders/linux/BuildBin.sh` & `builders/bsd/BuildBsd.sh` Firewalls):**
> 1. **Never Check `path.has_prefix("/")` in Zone 1 Core:** Windows absolute paths (`C:\Program Files\...` or `\\server\share\...`) do not start with `'/'`. All 11 Core path checks (`ApplicationIdentity`, `ApplicationDiscovery`, `AppUsageService`, `DockItemPreferences`, `FileDockItem`, `DockItemProvider`, `ApplicationDockItemProvider`, `DragManager`, `IconChooserDialog`, `DrawingService`, `FolderMenuWindow`) MUST use **`GLib.Path.is_absolute(path)`** (plus `Hal.Runtime.expand_tilde(path)` before `File.new_for_path`).
> 2. **Virtual Launcher URIs (`aumid://` & `docklet://`):** `DockItem.is_valid()` and `DockItem.reset_fmonitor()` MUST delegate to `Hal.Apps.launcher_exists(Launcher)` and `Hal.Apps.monitor_launcher(Launcher)` rather than calling `File.new_for_uri(Launcher).query_exists()` directly, so UWP Store apps (`aumid://Microsoft.WindowsCalculator_8wekyb3d8bbwe!App`) validate cleanly alongside `file://` `.desktop` and `.lnk` items.

#### Indexing & `NoDisplay` Partitioning Dispositions:
Each discovered `AppDescriptor` is classified into one of four dispositions:
- **Disposition A (Standard Visible Application):** `!is_hidden`, `!is_nodisplay`, and non-empty `exec_command` (or `url_target != ""`). Indexed with `has_exec = true`, `is_nodisplay = false`.
- **Disposition B (Indexed `NoDisplay=true` WebApp):** `is_nodisplay == true` with `--app-id=`, `--app=`, or `startup_wm_class_or_aumid` starting with `crx_`/`chrome-`/`brave-`/`msedge-`. Indexed with `has_exec = true`, `is_nodisplay = true`.
- **Disposition C (Indexed Exec-Less Template):** `is_nodisplay == true` and empty `exec_command` (e.g. `/usr/share/applications/qemu.desktop`). Indexed with `has_exec = false` so CLI processes matching its ID inherit its icon while triggering Phase 3 fallback synthesis.
- **Disposition D (Suppressed Helper Utility):** `is_nodisplay == true` **with** a non-empty `exec_command` (e.g. `org.gnome.Zenity.desktop`, `org.kde.kdialog.desktop`). Excluded from `identities`, and inserts into `suppressed_nodisplay_tokens`:
  1. `norm_base = normalize(basename)` and `normalize(startup_wm_class_or_aumid)`;
  2. The `exec_command` binary name `bin_name`, **strictly guarded by**:
     `norm_base == bin_name ∨ norm_base.has_suffix("." + bin_name)`
     *(This guard prevents `NoDisplay=true` sub-helpers such as `libreoffice-xsltfilter.desktop`, `okularApplication_pdf.desktop`, `vlc-openbd.desktop`, `kcm_*.desktop`, `gnome-*-panel.desktop`, and `com.microsoft.VSCode.UrlHandler.desktop` from adding shared parent binaries `libreoffice`, `okular`, `vlc`, `systemsettings`, `gnome-control-center`, or `code` to `suppressed_nodisplay_tokens`.)*
  3. **Post-Index Pruning:** After all visible Disposition A identities are indexed, every token present in any visible identity's `T_primary` is removed from `suppressed_nodisplay_tokens` (`suppressed_nodisplay_tokens -= visible_primary_tokens`).

---

### 2.2 `Exec=` / `.lnk` Command Grammar, Cross-OS `\`-Safe `parse_command_argv`, Wrapper Unwrapping & Binary Tokenization

#### Step 1: Cross-OS Backslash-Safe Lexical Tokenization & Field Code Removal
1. Reads normalized fields from `AppDescriptor` (`display_name`, `startup_wm_class_or_aumid`, `exec_command`, `working_dir`, `url_target`, `is_terminal`, `sandbox_ids`).
2. For Snap desktop files named `<snap>_<app>.desktop` where `<snap> == <app>` (e.g. `firefox_firefox.desktop`), inserts `<snap>` into `T_primary`.
3. **Cross-OS Command-Line Tokenizer (`Hal.Runtime.parse_command_argv` — Fixes the POSIX `Shell.parse_argv` Backslash Trap):**
   - **Why Raw `GLib.Shell.parse_argv` Is Forbidden in Zone 1:** `GLib.Shell.parse_argv` implements POSIX `/bin/sh` escape rules where an unquoted or double-quoted single backslash `\` is consumed as an escape character — corrupting Windows command lines such as `"C:\Program Files\App\app.exe" --flag` into `"C:Program FilesAppapp.exe"` before `basename_any_slash()` can even inspect it!
   - **Translator Solution:** All command-line tokenization in `ApplicationIdentity`, `ApplicationDiscovery`, `Matcher`, and `RecentFilesService` routes through **`Hal.Runtime.parse_command_argv(cmd)`**: on `Freedesktop`, it applies standard XDG/POSIX quoting (preserving escaped Wine paths inside `.desktop` files); on `Windows`, it applies Win32 `CommandLineToArgvW` quoting rules where `\` is preserved literally as a path separator unless immediately preceding `"`!
   - Strips Freedesktop field codes (`%f`, `%F`, `%u`, `%U`, `%i`, `%c`, `%k`, `%d`, `%D`, `%n`, `%N`, `%v`, `%m`) and Flatpak forwarding markers (`@@`, `@@u`).

#### Step 2: Recursive Wrapper Unwrapping (`unwrap_command_string`)
The engine recursively unwraps up to 6 layers of command prefixes:

```mermaid
flowchart LR
    RAW["Raw exec_command: sh -c 'TMPDIR=/tmp firejail /usr/bin/blender %f'"] --> P1["Layer 1: Shell Unwrap — Strip sh -c, split ; / && / ||, skip cd/mkdir/killall/cat"];
    P1 --> P2["Layer 2: Env & Wrapper Prefix Unwrap — Strip KEY=VAL, firejail, sudo, pkexec, gamemoderun"];
    P2 --> P3["Layer 3: Sandbox Unwrap — flatpak run --command=bin AppId / snap run"];
    P3 --> TARGET["Resolved Target Binary: /usr/bin/blender -> T_exec = blender, blender-bin"];
```

1. **Leading `KEY=VALUE` Assignment Stripping (With or Without `env`):** Any leading token containing `'='` that does not start with `'-'` (e.g. `TMPDIR=$HOME/.cache/matlab-tmp`, `BAMF_DESKTOP_FILE_HINT=...`, `WINEPREFIX=...`) is stripped at every unwrapping layer (capturing `WINEPREFIX` into `I.wine_prefix`).
2. **Shell Wrappers (`sh`, `bash`, `zsh`, `dash` with `-c`):** Splits the inner command string on `;`, `&&`, and `||`, strips trailing shell control characters (`;`, `&`, `|`, fixing `xinput_calibrator; cat`), skips leading `KEY=VALUE` assignments and preparatory utility commands (`cd`, `mkdir`, `export`, `sleep`, `pidof`, `pgrep`, `killall`, `pkill`, `rm`, `touch`, `true`, `false`, `test`, `[`, `echo`, `exit`, `cat`), and promotes the primary execution statement.
3. **Execution & Sandbox Wrappers (`env`, `exec`, `sudo`, `pkexec`, `gksu`, `kdesu`, `nohup`, `setsid`, `nice`, `ionice`, `chrt`, `systemd-inhibit`, `firejail`, `bwrap`, `prime-run`, `gamemoderun`, `mangohud`, `optirun`, `primusrun`, `snap`, `flatpak-spawn`, `distrobox-enter`, `toolbox`, `gtk-launch`):** Strips the wrapper binary and its leading option flags.
4. **Flatpak (`flatpak run`):** Extracts `--command=<cmd>` via `add_executable_token(<cmd>)` and promotes the Flatpak application ID as the unwrapped command token.
5. **User `.sh` / `.bat` / `.cmd` / `.ps1` Wrapper Inspection (`inspect_script_file`) & Southbound `launch_app(launcher_uri, uris)` URI-Drop Forwarding (`Revision 2.7`):**
   - **Strict Script Extension Gate (`v0.6.2.1` + `MOC-0.7.5-HAL-PARITY-001` Invariant):** On Freedesktop, `read_wrapper_script()` inspects only scripts ending with **`.sh`** (or `#!` shebang, `< 16 KB`); extensionless system startup scripts (`/opt/google/chrome/google-chrome`, `/usr/bin/firefox`, `/usr/local/SCILAB/.../bin/scilab`, `/usr/games/quake2`) are **never** opened as user wrapper scripts. On Windows, `Win32AppSystem.read_wrapper_script()` inspects `.bat`, `.cmd`, `.ps1`, `.vbs`, `.wsf`, and `.js` scripts (`≤ 16 KB`, UTF-16LE/BE BOM or UTF-8/ANSI, zero-NUL binary guard), recursively unwrapping nested script invocations (depth `≤ 4` with cycle guard) and normalizing lines for Zone 1 `inspect_script_content()`.
   - **Southbound `IAppSystem.launch_app(launcher_uri, uris)` Payload Forwarding Contract:** Whenever Zone 1 Core invokes `Hal.Apps.launch_app(launcher_uri, uris)` with |uris| > 0 (local files or remote `http://` / `https://` / `ftp://` URIs dropped onto a dock icon), the southbound driver (`XdgAppSystem` on Freedesktop, `Win32AppSystem` on Windows) MUST guarantee that `uris` are delivered to the underlying executable even when:
     1. The launcher's `Exec=` / argument template omits explicit `%u`/`%U`/`%f`/`%F` field codes (where raw `GLib.DesktopAppInfo.launch_uris()` would otherwise silently discard `uris`); or
     2. `Exec=` targets a user wrapper script (`raw_exe.has_suffix(".sh")` and < 16 KB on Freedesktop; `.bat`/`.cmd`/`.ps1` on Windows) whose script body invokes an inner browser/application binary **without** positional argument forwarding (`"$@"`, `$@`, `"$*"`, `$*`, `$1` on POSIX; `%*`, `%1` on Windows). In that case, `launch_app()` extracts the primary execution command from the wrapper script (preserving all wrapper flags such as `--incognito`, `--profile-directory=...`, `--user-data-dir=...`, `--user-agent=...`, leading `KEY=VALUE` exports, and `Path=` / script `cd` working directory) and appends the properly escaped `uris`.

#### Step 3: Binary Stem Normalization & Alias Expansion (`add_executable_token`)
1. **Universal Slash & Backslash Basename Extraction (`basename_any_slash`):** Normalizes Windows backslashes (`\` → `/`) and strips trailing `;`, `&`, `|` before extracting the lowercase filename after the last `/`.
2. **Extension, Architecture & Version Stripping (`strip_script_ext`):**
   - Strips `.sh`, `.py`, `.pl`, `.rb`, `.lua`, `.js`, `.mjs`, `.cjs`, `.jar`, `.asar`, `.appimage`, `.flatpak`, `.snap`, `.desktop`, `.lnk`, `.url`, `.exe`, `.msi`, `.bat`, `.cmd`, `.ps1`, `.vbs`, `.wsf`, `.run`, `.bin`, `.vmx`, `.vbox`, `.ova`, `.ovf`, `.iso`.
   - Strips architecture suffixes (`-x86_64`, `-amd64`, `-arm64`, `-aarch64`, `-i386`, `-linux`, `-appimage`) and version suffixes (`[-_vV]+[0-9]+(\.[0-9]+)*.*$`).
3. **`-bin` Bidirectional Pairing & Underscore/Hyphen Canonicalization (`canon_sep`):**
   - Pairs `<stem>` ↔ `<stem>-bin`.
   - Treats `_` and `-` as equivalent separators (`canon_sep(s) = s.replace("_", "-")`) when comparing reverse-DNS Wayland `app_id`s against binary/desktop stems (resolving e.g. `com.calibre_ebook.calibre.ebook_viewer` ↔ `ebook-viewer`).
4. **Canonical Vendor Alias Table & Multi-Component Suite Flags:**
   - `code` ↔ `com.microsoft.vscode`, `vscode`
   - `codium` ↔ `vscodium`, `com.vscodium.codium`
   - `soffice.bin` / `soffice` ↔ `libreoffice` (and when `exec_command` passes `--writer`, `--calc`, `--impress`, `--draw`, `--math`, or `--base`, synthesizes `libreoffice-<component>` into `T_wmclass` and `T_primary`)
   - `steam://rungameid/<id>` → inserts `steam_app_<id>` into `T_primary` and `T_args`.
   - `+set <var> <mod>` (idTech / Quake engine mod selector, where `<mod> != "base"`) → inserts `<mod>` into `required_mod_tokens` (`T_mod`), while skipping `-datadir <path>` and Java `-cp` / `-classpath <path>` values so shared data paths never pollute `T_args`.
   - Generic desktop category dispatchers (`exo-open --launch FileManager|WebBrowser|TerminalEmulator|MailReader`) are ignored as specialization arguments.

---

### 2.3 Live Process & Recent-Document Introspection (`ProcessSnapshot` & `RecentDocInfo`)

1. **Per-PID Cached `ProcessSnapshot` (`Hal.Apps.inspect_process(pid)`):** Queries `/proc/<pid>/{cmdline,comm,environ,children}` via `LinuxProcessInspector` on Linux (`sysctl` on BSD, `QueryFullProcessImageNameW` + PEB `CommandLine` on Windows) once per PID (`pid_snapshot_cache`). Because the Linux kernel truncates `comm` to 15 bytes (`TASK_COMM_LEN - 1`), any `executable_comm` of length ≥ 15 is compared as a 15-character prefix against `T_exec`.
2. **Cross-OS Recent Documents (`Hal.Apps.get_recent_documents()` → `RecentDocInfo`):** `RecentFilesService` queries `Hal.Apps.get_recent_documents()` (backed by `Gtk.RecentManager` on Freedesktop and `%APPDATA%\Microsoft\Windows\Recent\*.lnk` on Windows) and matches `RecentDocInfo.app_exec` using `Hal.Runtime.parse_command_argv()`.

---

### 2.4 The 5-Stage Standard Matching Algorithm (`Exec` ↔ Process & Window)

For a standard unspecialized launcher I (`!I.is_specialized()` and `!I.has_browser_executable`), `match_score(W)` first applies the **Multi-Component Suite Disjointness Guard** and then evaluates five stages:

- **Pre-Stage Multi-Component Suite Disjointness Guard (`LibreOffice`):**
  If I is a component of a multi-component suite (`"libreoffice"` or `"soffice.bin"` `∈ I.T_exec`) and declares `StartupWMClass` (`I.T_wmclass ≠ ∅`), and W reports a non-generic component ID `w ∈ W_ids ∖ {"soffice", "soffice.bin", "libreoffice"}` that does not intersect `I.T_wmclass`, then **`S(I, W) = 0`** immediately (preventing `libreoffice-calc.desktop` from scoring `90` via shared `soffice.bin` on a `libreoffice-writer` window, while never penalizing single-app binaries like `code` or `MATLAB` whose X11/Java `WM_CLASS` differs from `StartupWMClass`).
- **Stage 1 — Structural Surface Identity (`Score 95–100`):**
  If any `w ∈ W_ids` (with `.exe` stripped and `_` ↔ `-` canonicalized) or reverse-DNS base segment matches `I.normalized_id`, `I.base_id`, or any `p ∈ I.T_primary`: **`S(I, W) = 100`** (or **`95`** on ≥ 4-char hyphen/dot prefix match).
- **Stage 2 — `Exec=` Binary vs. Window Class (`Score 90`):**
  If any `w ∈ W_ids` (or its `-bin` stripped / `_` ↔ `-` canonicalized stem) is in `I.T_exec`: **`best = max(best, 90)`**.
- **Stage 3 — `Exec=` Binary vs. Process `full_cmdline` (`Score 85–90`):**
  Unwraps W.Cmdline via `unwrap_command_string()`. If the unwrapped primary binary basename `b_0 ∈ I.T_exec`: **`best = max(best, 90)`** (or **`85`** for a non-generic secondary token `b_i ∈ I.T_exec`).
- **Stage 4 — `Exec=` Binary vs. Process `executable_comm` (`Score 80`):**
  If `normalize(W.Executable) ∈ I.T_exec` (or matches by 15-character kernel truncation prefix): **`best = max(best, 80)`**.
- **Stage 5 — Unicode Word-Boundary Title Match (`Score 60–90`):**
  - Requires that I.Name is not in the generic desktop noun stopword set:
    `G_stop = { application, app, desktop, window, viewer, player, client, editor, manager, settings, preferences, configuration, system, utility, tool, terminal, console, browser, web, internet, network, file, files, folder, document, documents, media, video, audio, music, image, photo, camera, disks, game, games, launcher, server, service, helper, daemon }`
  - Exact `normalize(W.Caption) == normalize(I.Name)` (≥ 4 chars, `∉ G_stop`) → **`90`**.
  - Multi-word `I.Name` matched at non-alphanumeric boundaries (`contains_word`) → **`75`**.
  - Distinctive word token `w ∈ I.T_words` (≥ 5 chars, `∉ G_stop`) matched via `contains_word` → **`60`**.

---

### 2.5 Runtime Identity Equivalence (`shares_application_with` / `matches_web_app_identity`) & Pinning Deduplication

#### 2.5.1 Unspecialized Multi-Launcher Equivalence (`shares_application_with`)
Two unspecialized identities `I_1, I_2` represent the same underlying application (`shares_application_with(I_1, I_2) = true`) if and only if **all three** conditions hold:

1. **Unspecialized Invariant:**
   `¬ I_1.is_specialized() ∧ ¬ I_2.is_specialized()`
2. **`StartupWMClass` Cross-Primary Compatibility Guard:**
   If both `I_1` and `I_2` explicitly declare `StartupWMClass` (`I_1.T_wmclass ≠ ∅ ∧ I_2.T_wmclass ≠ ∅`), at least one's `StartupWMClass` must intersect the other's `StartupWMClass` **or `primary_tokens`**:
   `(I_1.T_wmclass ∩ (I_2.T_wmclass ∪ I_2.T_primary) ≠ ∅) ∨ (I_2.T_wmclass ∩ (I_1.T_wmclass ∪ I_1.T_primary) ≠ ∅)`
3. **Shared Dedicated Binary, Class, or Plain Browser Witness:**
   `(I_1.T_dedicated ∩ I_2.T_dedicated ≠ ∅) ∨ (I_1.T_wmclass ∩ I_2.T_wmclass ≠ ∅) ∨ (both are plain unspecialized browsers sharing b ∈ I_1.T_exec ∩ I_2.T_exec)`

#### 2.5.2 Indistinguishable Runtime Identity (`I_1 ≡_rt I_2`) & Dock Pinning Deduplication ("Deduplicate to Last Pinned" — `Revision 2.1`)
Two executable application launchers `I_1, I_2` belong to the **same indistinguishable runtime identity class** (`I_1 ≡_rt I_2`) if and only if:
`I_1 ≡_rt I_2 ⟺ launcher_uris_match(I_1.uri, I_2.uri) ∨ shares_application_with(I_1, I_2) ∨ matches_web_app_identity(I_1, I_2)`
*(For example, a Class B3 `--app=https://www.youtube.com` launcher using compositor window decorations and a Class B2 `--app-id=<id>` PWA launcher using browser-drawn decorations on the **same browser family, same profile, and same canonical URL** share the exact same live browser PID, profile, and web origin at runtime, so live windows cannot be partitioned between two separate pinned icons on the same dock.)*

- **Normative Pinning Law ("Deduplicate to Last Pinned"):** Whenever a launcher `I_new` is pinned or dropped onto a dock (`ApplicationDockItemProvider` / `DragManager`) that already contains a pinned `ApplicationDockItem` `I_old` satisfying `I_new ≡_rt I_old` (excluding `docklet://` items and `FileDockItem` folder drawers), Zone 1 Core **replaces `I_old` in place with `I_new`** (moving it to the explicit drop anchor if dragged to a new slot). The **last pinned launcher always wins**.
- **Strict Non-Deduplication Invariant:** Any pair with `I_1 ¬≡_rt I_2`—including isolated browser profiles (`Default` vs `Profile N` vs `--incognito` vs `-P` / `--user-data-dir` / `--class`), plain browser vs web-app (`google-chrome` vs `YouTube`), web-apps with distinct origins or distinct profiles, multi-component suite apps (`LibreOffice Writer` vs `Calc`), and distinct Wine/VM/Terminal specializations—MUST **never** deduplicate and always coexist as independent pinned icons.

---

### 2.6 Unmatched Process Fallback Synthesis (`.desktop` / `.lnk`) & Garbage Collection

When `max_I ∈ I_exec S_eff(I, W) < 50` and `¬is_suppressed_nodisplay_window(W)`:
1. Resolves FUSE AppImage mounts (`/tmp/.mount_*`) to the permanent host path via cached `env_appimage` in `ProcessSnapshot`.
2. **Dichotomic Fallback Icon Resolution (`Revision 2.2`):**
   - **Zone 1 (OS-Blind Stem Probe):** Queries `Hal.Apps.has_native_icon()` across W.ResourceClass, W.ResourceName, `norm_id`, W.Executable, and the unwrapped primary binary stem of `exec_cmd` (`clean_executable_stem()`, stripping portable wrapper/bundle extensions, architecture tags, and version suffixes) in both original and lowercase forms—guaranteeing identical icon resolution on Wayland compositors where W.ResourceName = "" (**Mutter**, **Labwc**, and native Wayland **KWin**).
   - **Zone 3 (Southbound Portable Bundle Extraction & Persistence):** When Zone 1 falls back to `"application-x-executable"` (e.g. under a minimal icon theme such as `Adwaita` or a self-contained `.AppImage`/`.run` bundle lacking system theme icons), `XdgAppSystem.synthesize_fallback_launcher()` inspects the live FUSE mount (`/tmp/.mount_*/.DirIcon` or embedded `.desktop` / `usr/share/icons/hicolor` assets) or adjacent bundle directory, persists a local copy under `~/.local/share/wayplank/synthetic-icons/wayplank-app-<slug>.<ext>` so pinned items retain their icon after unmount (mirroring `SHGetFileInfoW` / `SHIL_JUMBO` PE icon extraction in `Win32AppSystem`), and self-heals existing synthetic `.desktop` entries that previously recorded `Icon=application-x-executable`.
3. Synthesizes `~/.local/share/applications/wayplank-app-<slug>.desktop` on Linux/BSD (or `%APPDATA%\WayPlank\launchers\wayplank-app-<slug>.lnk` via `IShellLinkW::Save` on Windows) through `Hal.Apps.synthesize_fallback_launcher()`, with `per_instance = true` when W matched an Exec-less template like `qemu.desktop` or carries `-name <instance>`, and `per_instance = false` with `StartupWMClass=<W.ResourceClass>` otherwise.
4. Automatically garbage-collects unpinned synthetic launchers (together with any cached `wayplank-app-<slug>.*` icon file in `synthetic-icons/`) via `Hal.Apps.delete_synthetic_launcher()` when their window count drops to `0`.

---

## 3. The Specialized & Multiplexed Runtime Engine (Advanced Isolation, Scoring & Selection)

### 3.1 Specialization Model (`is_specialized`) & The `>= 115` Canonical Override Rule

#### Static Specialization (`I.is_specialized()`):
`is_specialized(I) ⟺ (I.pwa_id ≠ "") ∨ (I.web_app_host ≠ "") ∨ I.is_browser_url_bookmark ∨ I.is_non_app_desktop ∨ (|I.T_args| > 0) ∨ (|I.T_mod| > 0) ∨ (|I.required_browser_args| > 0) ∨ I.requires_incognito ∨ (I.wine_prefix ≠ "")`

#### Dynamic Terminal-Hosted Override (`window_has_terminal_command(W)`):
When a terminal emulator window is invoked with a command payload (e.g. `konsole ... -e /bin/bash /usr/share/updatesys/UpdateSys.sh`), even an **unspecialized** launcher I (`updatesys.desktop` with `Exec=updatesys`, `T_args = ∅`) dynamically scores **`118` (`>= 115`)** when its dedicated binary or stem matches the terminal's hosted payload. Therefore, whenever `window_has_terminal_command(W)` is `true`, `ApplicationDiscovery` scans **all** non-terminal identities (not only static `specialized_exec_identities`) for scores ≥ 115.

---

### 3.2 Single-Process Browser, PWA & Event-Driven Multi-Profile Isolation (`Chrome:<Profile>`)

```mermaid
flowchart LR
    WIN_BR["New Browser Window W — Shared Master PID on Wayland / Windows"] --> TRANS["Hal.Bus.AppMenu (IAppMenuBus Translator): dbusmenu id=61 + /proc/PID/fd + Local State vs UIAutomation / HWND"];
    TRANS -->|"Normalized Profile Name"| LOCK["Zone 1 ApplicationIdentity: window_browser_profiles[W.Id] = Profile & Chrome:ProfileName Tooltip"];
```

1. **Installed Browser Binary Resolution (`Hal.Apps.find_installed_browser_binary`):** Replaces hardcoded `/opt/google/chrome/google-chrome` filesystem checks when resolving wrapper executables across Linux/BSD (`/opt/google/chrome`, `/usr/bin/chromium`, etc.) and Windows (`%ProgramFiles%\Google\Chrome\Application\chrome.exe`, `msedge.exe`, `brave.exe`).
2. **Five Disjoint Browser Launcher Classes:**
   - **Class B1 (URL Bookmark):** `Type=Link` / `URL=` or positional URL without `--app=`/`--app-id=`/profile flags → **S(I, W) = 0 always**.
   - **Class B2 (Standalone PWA / Extension):** `--app-id=<id>`, `StartupWMClass=crx_<id>` / `chrome-<id>-*`, or **`--app=chrome-extension://<id>/...`** (`extension://`, `moz-extension://`, extracting `<id>` into `pwa_id` and clearing `required_browser_args`) → matches chromeless windows (`¬is_plain_browser_window(W)`) directly with **`124`** (exact profile match on W's window ID), **`119`** (shared-PID profile mismatch fallback, resolved in `S_eff` to `0` if a `124` launcher exists on disk or promoted to `120` otherwise), or **`120`** (profile-neutral), **and symmetrically inherits `direct_owner_score` (`120` or `124`) in `S_eff(I, W)` whenever W was opened via a co-matching Class B3 `--app=URL` sibling (`matches_web_app_identity`, same browser family + same profile + same resolved URL via `chrome_pwa_url_map`)**.
   - **Class B3 (`--app=URL` Web-App):** `--app=http(s)://<host>/...` → matches chromeless windows directly by host (`120`) or brand/title (`118`), **and symmetrically inherits `direct_owner_score` (`120` or `124`) in `S_eff(I, W)` whenever W was opened via a co-matching Class B2 `--app-id=` sibling (`matches_web_app_identity`)**.
   - **Class B4 (Specialized Browser Wrapper & Multi-Profile Isolation):** `!is_web_app()` with `required_browser_args` (`--profile-directory=`, `--user-data-dir=`, `-P`, `--profile=`, `--user-agent=`, `--class=`), `requires_incognito`, or `.dockitem` `BrowserProfile` → requires `is_plain_browser_window(W) = true` **AND** every required browser flag (`Score = 118` / `120`, else `0`). When multiple Chrome/Chromium/Brave windows share a single browser PID across different profiles (`Default`, `Profile 1`, etc.), `Hal.Bus.AppMenu` resolves each window's profile, and `ApplicationIdentity` locks `window_id -> profile` and formats hover tooltips as `Chrome:<ProfileName>`.
   - **Class B5 (Standard Plain Browser):** `!is_web_app()` with zero isolating flags → requires `is_plain_browser_window(W) = true` (`Score = 100`, else `0`).

---

### 3.3 Terminal-Hosted Command Execution Specification (`-e`, `--`, `-x`, `Terminal=true`)

1. **Canonical Terminal Emulator Binary Set `B_term`:**
   `konsole`, `gnome-terminal`, `gnome-terminal-server`, `xfce4-terminal`, `ptyxis`, `kgx`, `foot`, `footclient`, `ghostty`, `alacritty`, `kitty`, `tilix`, `terminator`, `xterm`, `uxterm`, `koi8rxterm`, `urxvt`, `rxvt`, `wezterm`, `wezterm-gui`, `mate-terminal`, `lxterminal`, `qterminal`, `sakura`, `guake`, `yakuake`, `terminology`, `deepin-terminal`, `st`, `x-terminal-emulator`, `tilda`, `contour`, `rio`, `warp-terminal`, `wt`, `cmd`, `powershell`, `pwsh`.
2. **Multi-Terminal Payload Extraction (`extract_terminal_command_payload`):**
   - Inspects W.Cmdline after `-e`, `--command`, `--command=*`, `-e=*`, `-x`, `--`, `/c`, `/k`, or positional command arguments in `foot`/`kitty`.
   - For single-instance terminal servers (`gnome-terminal-server` or `WindowsTerminal.exe`), inspects `ProcessSnapshot.child_cmdlines` when the server hosts a non-interactive script command.
   - Peels intermediate `sh`, `bash`, `zsh`, `dash`, `fish`, `env`, `sudo`, `pkexec`, `nohup`, `-c` tokens to extract `(payload_base, payload_stem)`.
3. **Scoring Rule:**
   - **Interactive Terminal (`payload_stem == ""`):** Non-terminal launchers score **`0`**; Pure Terminal Launcher (`org.kde.konsole.desktop` / `wt`) scores **`100`**.
   - **Hosted Command Terminal (`payload_stem != ""`):** Any non-terminal launcher I (`!I.is_terminal_launcher()`) whose `T_dedicated ∪ T_args ∪ {I.base_id, I.normalized_id}` contains `payload_stem` or `payload_base` scores **`118` (`>= 115`)**, overriding the terminal emulator (`100`).

---

### 3.4 Generic Runtime & Container Specification (Interpreters, VMs, Wine/Win32)

For any specialized runtime/container launcher I invoking `b ∈ B_runtime` (`wine`, `wine-stable`, `wine-staging`, `wine-devel`, `wine32`, `wine64`, `start.exe`, `explorer.exe`, `playonlinux`, `bottles`, `bottles-cli`, `umu-run`, `proton`, `python*`, `java*`, `vmware`, `vmplayer`, `virtualboxvm`, `qemu-system-*`):
1. **Guard 1 (`base_app_matches`):** W must match I's runtime/binary family (including 15-char `wine64-preloade` prefix).
2. **Guard 2 (`required_mod_tokens` Conjunction):** If `I.T_mod ≠ ∅` (e.g. `+set game rogue`), **all** `m ∈ I.T_mod` must appear in W.Cmdline (`Score = 118`, else `0`).
3. **Tier 1 — Explicit `StartupWMClass` Match (`Score = 120`):** Any `w ∈ W_ids` (with `.exe` stripped) matches `I.T_wmclass` (`alliance.exe`, `pinball.exe`, `rayman3.exe`, `burracoepinelle.exe`).
4. **Tier 2 — Disjunctive Target Stem / `Path=` Leaf Match (`Score = 116..118`):** Any `a ∈ I.T_args` (either the `\`-normalized `.exe`/`.lnk`/`.vmx` stem **or** the `working_dir` leaf directory name, e.g. `"burracoepinelle"`) matches W.Cmdline or `W_ids` (**`118`**) or word-bounded W.Caption (**`116`**).
5. **Tier 3 — Per-PID Cached `WINEPREFIX` Match (`Score = 116`):** `I.wine_prefix` equals `env_wineprefix` in `ProcessSnapshot`.
6. **Rejection (`Score = 0`):** If none of Tiers 1–3 hold, returns **`0`**.

---

### 3.5 Master Scoring Function S(I, W), Effective Score `S_eff(I, W)` & Selection Criteria

#### 3.5.1 Complete Hierarchy of Scores S(I, W) ∈ [0, 124]

| Score S(I, W) | Category | Triggering Condition |
| :---: | :--- | :--- |
| **`124`** | **PWA + Exact Window Profile** | `I.pwa_id` matches W, and `eff_profile(I)` matches W's compositor window ID profile suffix |
| **`120`** | **Exact Specialized Match** | • PWA match with no profile conflict (or promoted from `119` when sole launcher)<br>• `--app=URL` host match in `W_ids` / W.Cmdline<br>• Specialized runtime/Wine `StartupWMClass` match (`explicit_wm_class_matched`) |
| **`119`** | **PWA Shared-PID Profile Fallback** | `I.pwa_id` matches W with different window profile suffix (resolved in `S_eff` to `0` if a `124` launcher exists, else `120`) |
| **`118`** | **Verified Wrapper / Payload / Arg** | • Specialized browser wrapper (B4) matching **ALL (`AND`)** `required_browser_args` on a plain browser window<br>• Terminal `-e` / `--` / `-x` / child-PID `<payload>` match on a non-terminal launcher<br>• `--app=URL` chromeless title/brand match<br>• Specialized runtime/Wine/VM target stem or `working_dir` leaf match in W.Cmdline / `W_ids` |
| **`116`** | **Specialized Title / `WINEPREFIX`** | • Specialized runtime target stem match in word-bounded W.Caption<br>• Wine launcher `I.wine_prefix` match against `ProcessSnapshot.env_wineprefix` |
| **`100`** | **Stage 1 Canonical Primary Match** | Unspecialized launcher matching `W_ids` on `normalized_id`, `base_id`, `primary_tokens`, or `startup_wm_classes` |
| **`90`–`95`** | **Stage 1b / Stage 2 / Stage 3** | Prefix/suffix match on `W_ids` (`95`), `W_ids ∩ I.T_exec ≠ ∅` (`90`), or unwrapped `argv[0]` basename in `I.T_exec` (`90`) |
| **`80`–`85`** | **Stage 3b / Stage 4 Process Match** | Secondary `Cmdline` token in `I.T_exec` (`85`) or `executable_comm` (including 15-char prefix) in `I.T_exec` (`80`) |
| **`60`–`90`** | **Stage 5 Title Word-Boundary Match** | Non-generic `Caption == Name` (`90`), multi-word `Name` via `contains_word` (`75`), or ≥ 5-char word token via `contains_word` (`60`) |
| **`0`** | **Rejected (`< 50` or Guard Failure)** | Unmet specialization constraint, multi-component `StartupWMClass` conflict, URL bookmark (B1), or score < 50 |

#### 3.5.2 Effective Score `S_eff(I, W)` & Priority Tie-Break Rank Rank(I)
1. **Cross-Candidate Effective Score `S_eff(I, W)`:**
   - Resolves `119` → `0` (if ∃ J with S(J, W) ≥ 124) or `120` (if no `124` launcher exists).
   - **Bidirectional Web-App Co-Matching (`Revision 2.1`):** Whenever any web-app candidate J ∈ B2 ∪ B3 directly matches chromeless window W (S(J, W) ≥ 118, normalized to `direct_owner_score` `∈ {120, 124}`), **every** web-app identity I ∈ B2 ∪ B3 (whether Class B2 `--app-id=` or Class B3 `--app=URL`, even when raw S(I, W) = 0 because W carries no `crx_<id>` window class) is evaluated against `I.matches_web_app_identity(J)`: co-matching siblings receive `S_eff(I, W) = max(S(I, W), direct_owner_score)`, while non-matching web-apps receive `S_eff(I, W) = 0`.
2. **Priority Tie-Break Rank `Rank(I) ∈ {0, 1, 2, 3, 4}`:**
   `Rank(I) = { 4 if I.uri ∈ pinned_launcher_uris (Directly Pinned on Main Dock); 3 if I.uri ∈ dock_drawer_file_uris (Top-Level Inside a Pinned Folder Drawer); 2 if I.uri ∈ drawer_file_uris (Subdirectory Inside a Pinned Folder Drawer); 1 if ¬ I.is_nodisplay (Standard Visible Launcher); 0 if I.is_nodisplay (Hidden NoDisplay=true Launcher) }`
3. **Universal Override Probe in `best_desktop_file_for_window(W)`, `active_launcher_ids()`, and `is_best_launcher_for_window(I_my, W)`:**
   - Checks `specialized_exec_identities` (plus all non-terminal identities when `window_has_terminal_command(W)` is `true`) for `S_eff(J, W) ≥ 115`. When `true`, preempts the `O(1)` `100`-point Canonical Fast-Path.

---

### 3.6 Normative Compliance & 10-Iteration Invariant Verification Matrix

| # | Invariant / Community Reference | Formal Mechanism in This Specification | 10-Iteration Simulator Status |
| :-: | :--- | :--- | :---: |
| **1** | **[Issue #6](https://github.com/sergiomelas/WayPlank/issues/6)** — Word-boundary title matching (*Gram* vs *Instagram*) & generic noun stopword filter (*Find in Files* vs *GNOME Files*) | Stage 5 `contains_word()` non-alphanumeric boundary + expanded `G_stop` (`files`, `settings`, `terminal`, `disks`, `camera`). | ✅ **Verified (`0` errors)** |
| **2** | **[Issue #9](https://github.com/sergiomelas/WayPlank/issues/9) & [#20](https://github.com/sergiomelas/WayPlank/issues/20)** — Browser profiles (`--profile-directory`, `--user-data-dir`, `-P`, `--profile`, `--class`, `--user-agent`) & URL bookmarks | Class B1 (`0` score) + Class B4 strict `AND` conjunction across all `required_browser_args` + `.dockitem` `BrowserProfile`. | ✅ **Verified (`0` errors)** |
| **3** | **[Issue #14](https://github.com/sergiomelas/WayPlank/issues/14)** — CLI QEMU Multi-VM discovery, instance isolation & garbage collection | Disposition C Exec-less template (`qemu.desktop`) + Section 2.6 `per_instance = true` synthesis + `gc_synthetic_launchers()`. | ✅ **Verified (`0` errors)** |
| **4** | **[PR #15](https://github.com/sergiomelas/WayPlank/pull/15)** — Flatpak `@@` delimiters, `--command=` unwrapping, `X-Flatpak` & `-bin` pairing | Section 2.2 Step 1–3 Flatpak unwrapper + `X-Flatpak` primary token + bidirectional `-bin` registration. | ✅ **Verified (`0` errors)** |
| **5** | **[Issue #16](https://github.com/sergiomelas/WayPlank/issues/16)** — CLI GUI (`Obsidian`), AppImage `APPIMAGE=` FUSE resolution & Phase 3 `NoDisplay=true` helper suppression | Phase 3 `is_suppressed_nodisplay_window(W)` gate + Disposition D `norm_base == bin_name` guard & visible pruning + per-PID cached `env_appimage`. | ✅ **Verified (`0` errors)** |
| **6** | **`v0.6.2.1` Invariant** — System startup scripts (`/opt/google/chrome/google-chrome`, `firefox`, `scilab`, `quake2`) never opened as user `.sh` wrappers | Section 2.2 Step 2 strict `.sh` suffix gate (`raw_exe.has_suffix(".sh")`) preserved 100% intact. | ✅ **Verified (`0` errors)** |
| **7** | **`FAT 1.11` Sibling Co-Illumination & Multi-Component Isolation** — `code.desktop` ↔ `com.microsoft.VSCode.desktop`, `MATLAB` ↔ `MATLAB R2024a`, `LibreOffice Writer` ≠ `Calc`, `Quake 2` mods | Section 2.2 leading `KEY=VAL` unwrap + Section 2.4 Pre-Stage suite guard + Section 2.5 Cross-Primary `StartupWMClass` compatibility guard + `required_mod_tokens`. | ✅ **Verified (`0` errors)** |
| **8** | **Shared-PID Browser Wrapper vs. PWA (`winchrome-work.sh` vs `YouTube` / `Gmail`)** | Section 3.2 `is_plain_browser_window` gate (`0` for B4/B5 on chromeless windows) + `119` → `120` shared-PID fallback + `direct_owner_score = 124` co-match symmetry + `Rank(Drawer) = 2 > Rank(NoDisplay) = 0`. | ✅ **Verified (`0` errors)** |
| **9** | **Browser Extension Popups (`--app=chrome-extension://<id>/...` — `ExpressVpn`, `Norton`, `SurfShark`)** | Section 3.2 Class B2 extraction of `<id>` from `chrome-extension://` into `pwa_id` and clearing of `required_browser_args`. | ✅ **Verified (`0` errors)** |
| **10** | **Terminal-Hosted Scripts (`updatesys.desktop` / `konsole -e`, `gnome-terminal --`, `xfce4-terminal -x`, `foot`, `Terminal=true`) vs. Interactive `Konsole`** | Section 3.3 multi-terminal & child-PID payload extraction scoring `118 >= 115` with universal override probe vs `0` on interactive terminals. | ✅ **Verified (`0` errors)** |
| **11** | **Wine, PlayOnLinux, Bottles & VMware Containers (`Burraco`, `Rayman 3`, `X-Wing`, `3DPinball`, `NFS III`)** | Section 3.4 `B_runtime` expansion + Tier 1 `StartupWMClass` (`120`) + Tier 2 disjunctive `\`-normalized stem / `working_dir` leaf (`118`) + Tier 3 cached `env_wineprefix` (`116`). | ✅ **Verified (`0` errors)** |
| **12** | **`FAT 11.1 / 11.7 / 2.14` (`Revision 2.1`) — Link Shortcut Drops, Wrapper URI Drops, Bidirectional `--app=` ↔ `--app-id=` Identity & Deduplicate-to-Last-Pinned** | Section 1.2 executable-only `is_launcher_uri()` (`false` for `Type=Link`/`.url`) + Section 2.2 Step 2.5 `launch_app()` URI forwarding into `%U`-less & `.sh`/`.bat` wrappers + Section 2.5.2 `I_1 ≡_rt I_2` **Deduplicate-to-Last-Pinned** replacement + Section 3.5.2 bidirectional Class B2 ↔ B3 `direct_owner_score` symmetry. | ✅ **Verified (`0` errors — `FAT 0.7.2` ➔ `V0.8.0` RC1)** |
