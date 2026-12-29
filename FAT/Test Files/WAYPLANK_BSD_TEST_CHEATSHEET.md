# 😈 WayPlank FreeBSD / GhostBSD Build & Testing Cheatsheet (`FreeBSD 14.x / 15.x`)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **Target Assets:** `build/bsd/wayplank` (Native FreeBSD ELF Monolith) • `build/bsd/wayplank-<ver>.pkg` (Native FreeBSD Package)  
> **Key Architectural Fact:** Unlike Windows (`builders/windows/BuildWin.sh` cross-compiled on Linux via MinGW-w64), **FreeBSD builds are 100% NATIVE on FreeBSD** — they link native FreeBSD base libraries (`libprocstat`, `libkvm`, `libdevstat`) and package via official FreeBSD `pkg create`.

---

## 1. For Native FreeBSD / GhostBSD Users (Bare Metal)

If you are already running **FreeBSD 14.x / 15.x** or **GhostBSD** on physical hardware (Intel/AMD GPU with `drm-kmod` providing `/dev/dri/card0` and a Wayland session such as `Labwc`, `KDE Plasma Wayland`, or `XFCE 4.20 Wayland`), **you do NOT need a VM**:

```sh
# 1. Install build prerequisites:
sudo pkg install -y \
    git vala pkgconf gmake gettext-tools python3 \
    gtk3 gtk-layer-shell libgee json-glib wayland wayland-protocols \
    ImageMagick7-nox11

# 2. Build standalone binary (enforces all 8 HAL Purity Firewall gates):
./builders/bsd/BuildBsd.sh

# 3. Or build + create & install the native FreeBSD .pkg under /usr/local:
./builders/bsd/BuildPkg.sh
sudo pkg add -f ./build/bsd/wayplank-<ver>.pkg
```

*(See repository root [`README.md §5`](../../README.md) for full bare-metal installation and manual step-by-step compilation instructions.)*

### FreeBSD Runtime Paths
- **Installed Binary & Symlink:** `/usr/local/bin/wayplank` (`plank -> wayplank`)
- **Desktop Entry, Icons & GSettings Schemas:** `/usr/local/share/{applications,icons/hicolor,glib-2.0/schemas}`
- **User Dock Config & Unified Registry:** `~/.config/wayplank/latch-state.ini`
- **Custom Non-Destructive Shortcut Names:** `~/.config/wayplank/launcher-names.ini`
- **Dock Launchers (`dock1`–`dock4`):** `~/.config/wayplank/dock1/launchers/*.dockitem`
- **Custom User Themes:** `~/.local/share/wayplank/themes/`
- **Run from Build Tree (Without Installing `.pkg`):**
  ```sh
  GSETTINGS_SCHEMA_DIR="$PWD/data/glib-2.0/schemas" ./build/bsd/wayplank -v
  ```
- **Live Debug & FAT Console + File Logging (Any Shell):**
  ```sh
  env G_MESSAGES_DEBUG=all stdbuf -oL -eL wayplank -r -d 2>&1 | tee /tmp/wayplank-fat-bsd.txt
  # Filter warnings/criticals:
  grep -iE 'WARN|CRITICAL|ERROR|FATAL' /tmp/wayplank-fat-bsd.txt
  ```

---

## 2. For Linux Maintainers — Why a FreeBSD Test VM Is Required

Because FreeBSD binaries link native FreeBSD kernel/userland shared libraries (`libprocstat.so.1`, `libkvm.so.7`, `libdevstat.so.7`, `libgtk-layer-shell.so.0`, `libwayland-client.so.0`) and `.pkg` archives require FreeBSD's official `pkg create` (ABI `FreeBSD:15:amd64`, SHA-256 manifests), **a Linux workstation cannot cross-compile `build/bsd/wayplank-<ver>.pkg`**.

To compile, package, and execute ISA-88 FAT testing from a Linux workstation, set up a lightweight FreeBSD/GhostBSD VM (works on **VMware**, **QEMU/KVM**, **VirtualBox**, **Proxmox**, etc.):

### 2.1 VM Sizing & Base Services
1. **VM Sizing:** FreeBSD 64-bit (`x86_64`), **GhostBSD** or stock **FreeBSD 15.x-RELEASE** ISO; `2–4` vCPUs, `4 GB` RAM, `30–40 GB` disk, **Bridged** or **NAT** NIC.
2. **Cap ZFS ARC Memory (Prevents VM RAM Ballooning):**
   ```sh
   sudo sysrc -f /boot/loader.conf vfs.zfs.arc_max="512M"
   # Reboot once, or apply live: sudo sysctl vfs.zfs.arc.max=536870912
   ```
3. **Enable SSH & Disable Guest Firewall (Isolated Local Test VM Only):**
   ```sh
   sudo sysrc sshd_enable="YES"
   sudo service sshd start
   sudo sysrc firewall_enable="NO"
   sudo service ipfw onestop
   ```
4. **Passwordless SSH & Fast `rsync` Workflow (Linux Host ↔ FreeBSD VM):**
   ```bash
   # Inside VM (find guest IP):
   ifconfig | grep "inet "

   # From Linux host (one-time key install):
   ssh-copy-id -i ~/.ssh/id_ed25519.pub <user>@<VM_IP>

   # Sync Linux repo -> FreeBSD VM (always edit sources on Linux host!):
   rsync -avz --delete --exclude='.git/' --exclude='build/' --exclude='deps/' \
       /path/to/WayPlank/ <user>@<VM_IP>:~/WayPlank/

   # Trigger remote native FreeBSD build & .pkg packaging:
   ssh <user>@<VM_IP> "cd ~/WayPlank && WAYPLANK_NO_PROMPT=1 ./builders/bsd/BuildPkg.sh"

   # Retrieve compiled deliverables back into Linux repo build/bsd/:
   scp <user>@<VM_IP>:'~/WayPlank/build/bsd/wayplank*' /path/to/WayPlank/build/bsd/
   ```
5. **Install Build, Wayland, Desktop-Utility & Clipboard-Bridge Packages Inside the VM:**
   ```sh
   sudo pkg update
   sudo pkg install -y \
       rsync git vala pkgconf gmake gettext-tools python3 \
       gtk3 gtk-layer-shell libgee json-glib wayland wayland-protocols \
       ImageMagick7-nox11 \
       labwc seatd dbus gvfs grim slurp swaylock dunst wl-clipboard xclip \
       wlr-randr wdisplays pavucontrol pavucontrol-qt dsbmixer wifimgr \
       gnome-calendar gnome-system-monitor xfce4-taskmanager xfce4-notifyd
   ```
   *(Note: FreeBSD does not ship Linux NetworkManager / `plasma-nm` (`kcm_networkmanagement`), and FreeBSD's `gnome-control-center` is built without the `network`/`wifi` panels. WayPlank probes both `QT_QPA_PLATFORM=offscreen kcmshell6 --list` and `gnome-control-center --list` once and always launches dedicated **standalone applets outside `systemsettings`** first: `pavucontrol-qt` / `pavucontrol` / FreeBSD `dsbmixer` for Sound, `wifimgr` on Wi-Fi hosts or standalone `kcmshell6 kcm_netpref` on Ethernet/KDE hosts for Network, `wdisplays` for Display, `kcmshell6 kcm_clock` / `kcmshell6 kcm_notifications` on KDE, valid `gnome-control-center` panels under GNOME, and `systemsettings` only as an absolute last resort.)*
6. **Enable `dbus` + `seatd` + `video` Group:**
   ```sh
   sudo sysrc dbus_enable="YES"
   sudo sysrc seatd_enable="YES"
   sudo service dbus start
   sudo service seatd start
   sudo pw groupmod video -m "$USER"
   ```

### 2.2 Fullscreen Wayland on Hypervisors Without FreeBSD Kernel DRM (`VMware SVGA II` / `VirtualBox`)

FreeBSD's `drm-kmod` ships bare-metal GPU drivers only (`amdgpu`, `i915kms`, `radeonkms`); virtual GPU DRM modules (`vmwgfx`, `vboxvideo`) were removed, so `/dev/dri/card0` does not exist inside VMware or VirtualBox guests.

You can configure a **completely fresh FreeBSD / GhostBSD VM** (no desktop pre-installed) to boot **100% native fullscreen Wayland** across all 3 desktops (**Xfce/Labwc**, **KDE Plasma 6/KWin**, **GNOME Shell/Mutter**) with live `1 ↔ 2` dual-monitor hot-plug either **automatically** (Option A) or **manually** (Option B).

#### Option A — Automated One-Command Provisioning (Recommended)

Run [`bsd_bootstrap/BSD in vmware ssh config.sh`](bsd_bootstrap/BSD%20in%20vmware%20ssh%20config.sh) from this folder. It is 100% self-contained (embeds the C source of `wlr-x11-fullscreen`, all Python/POSIX wrappers, LightDM configs, and `/etc/X11/xorg.conf` via `cat <<'EOF'`), idempotent, and contains zero hardcoded passwords:

```bash
# 1. Full install from Linux host over SSH (fresh FreeBSD/GhostBSD VM -> all 3 desktops + configs):
./bsd_bootstrap/"BSD in vmware ssh config.sh" <user>@<VM_IP>

# 2. Same as above, also patching VMware .vmx display settings (when VM is powered off):
./bsd_bootstrap/"BSD in vmware ssh config.sh" <user>@<VM_IP> --vmx /path/to/FreeBSD.vmx

# 3. Re-deploy/recompile helpers & configs only (skip pkg install):
./bsd_bootstrap/"BSD in vmware ssh config.sh" <user>@<VM_IP> --skip-pkg

# 4. Install base Wayland/Labwc stack only (skip KDE/GNOME/Xfce desktops):
./bsd_bootstrap/"BSD in vmware ssh config.sh" <user>@<VM_IP> --skip-desktops

# 5. Or run directly inside the FreeBSD / GhostBSD VM without SSH:
bash "./bsd_bootstrap/BSD in vmware ssh config.sh" --local
```

#### Option B — Complete Step-by-Step Manual Setup

1. **Install Base Xorg/XLibre, VMware SVGA II Driver, LightDM, Wayland & All 3 Desktops:**
   ```sh
   sudo pkg update

   # On GhostBSD / FreeBSD 15 XLibre (use xorg-minimal + xf86-video-vmware + xf86-input-* on classic Xorg):
   sudo pkg install -y \
       xlibre-minimal xlibre-xf86-video-vmware xlibre-xf86-input-vmmouse \
       xlibre-xf86-input-libinput xlibre-xf86-input-evdev xlibre-xf86-input-keyboard xlibre-xf86-input-mouse \
       xwayland xrandr xset xsetroot libXinerama xorg-fonts-truetype \
       lightdm slick-greeter open-vm-tools consolekit2 adwaita-icon-theme

   # Xfce 4.20 + Labwc (wlroots):
   sudo pkg install -y \
       xfce4-session xfce4-panel xfce4-desktop xfce4-terminal \
       xfce4-power-manager xfce4-settings xfce4-screensaver \
       xfce4-appfinder xfce4-whiskermenu-plugin xfce4-taskmanager \
       xfce4-notifyd thunar labwc wlr-randr wdisplays pavucontrol dsbmixer wifimgr

   # KDE Plasma 6 (KWin):
   sudo pkg install -y \
       plasma6-plasma-desktop plasma6-kwin plasma6-plasma-workspace \
       plasma6-kactivitymanagerd plasma6-plasma-integration-qt6 \
       plasma6-libkscreen plasma6-breeze plasma6-breeze-gtk \
       plasma6-systemsettings plasma6-xdg-desktop-portal-kde \
       kf6-kded kf6-kglobalaccel konsole dolphin pavucontrol-qt pavucontrol dsbmixer wdisplays

   # GNOME Shell (Mutter):
   sudo pkg install -y \
       gnome-shell gnome-control-center gnome-calendar gnome-system-monitor \
       adwaita-icon-theme-legacy py312-gobject3
   ```
2. **Enable VMware & LightDM Services and Create `/etc/X11/xorg.conf` (if missing):**
   ```sh
   sudo sysrc lightdm_enable="YES" vmware_guestd_enable="YES" vmware_guest_vmblock_enable="YES"
   sudo service vmware-guestd start
   ```
   Ensure `/etc/X11/xorg.conf` uses `Driver "vmware"` with `Option "HWcursor" "false"` and `Option "StaticXinerama" "false"` (exact template embedded in [`BSD in vmware ssh config.sh`](bsd_bootstrap/BSD%20in%20vmware%20ssh%20config.sh)).
3. **Compile & Install the Xinerama-Aware Helper (`/usr/local/bin/wlr-x11-fullscreen`):**
   Compile with `cc -O2 -Wall -Wextra wlr-x11-fullscreen.c -o /usr/local/bin/wlr-x11-fullscreen -I/usr/local/include -L/usr/local/lib -lX11 -lXinerama` (full C source embedded in [`BSD in vmware ssh config.sh`](bsd_bootstrap/BSD%20in%20vmware%20ssh%20config.sh)):
   - `--query`: prints `<NUM_OUT> <SCREEN_W> <SCREEN_H>` from `XineramaQueryScreens()` (falling back to splitting `root_w / 2` when `root_w >= 3000`).
   - `--span`: for **GNOME Shell / Mutter nested**, pins its single `3840×1080` X11 stage window to `(0, 0)` borderlessly via `XMoveWindow` without fighting Mutter's own Cogl/XInput stage geometry.
   - `--hotplug <mode>`: for **KWin** and **Labwc/Xfce**, parks output #2 off-screen when `nheads == 1`, tiles outputs deterministically by XID onto `(0,0)` and `(1920,0)` when `nheads == 2`, and invokes `/usr/local/bin/vmware-wayland-hotplug <mode> <1|2>` on every `1 ↔ 2` transition.
4. **Install the Runtime Wrappers & Shims under `/usr/local/bin/` (`chmod 0755`):**
   *(Exact sources for all 6 files are embedded in [`BSD in vmware ssh config.sh`](bsd_bootstrap/BSD%20in%20vmware%20ssh%20config.sh).)*
   - `/usr/local/bin/vmware-wayland-hotplug`: Python 3 controller driving `kscreen-doctor` (KDE Plasma 6) and `wlr-randr` (Labwc/Xfce) to dynamically toggle output #2 live when VMware switches `1920×1080 ↔ 3840×1080`.
   - `/usr/local/bin/gnome-nested-session-shim`: Python 3 D-Bus shim exporting `org.gnome.SessionManager` (using `pgrep -a` + `os.kill()`) so GNOME's **Log Out / Power Off / Restart** menu works cleanly without `gnome-session`.
   - `/usr/local/bin/wlr-x11-clipbridge`: bidirectional clipboard bridge syncing outer `:0` (`xclip`) ↔ inner `$WAYLAND_DISPLAY` (`wl-copy`/`wl-paste`) — launched **only for wlroots/Labwc** (Mutter does not implement `zwlr_data_control`).
   - `/usr/local/bin/start-kde-nested`: starts `kactivitymanagerd`, `kded6`, `kglobalacceld`, `org_kde_powerdevil`, and `plasmashell` inside nested `kwin_wayland`.
   - `/usr/local/bin/lightdm-vmware-user` + `/usr/local/etc/lightdm/lightdm.conf.d/50-vmware-user.conf` (`display-setup-script=/usr/local/bin/lightdm-vmware-user`): starts `vmware-user-suid-wrapper` already at the LightDM greeter.
   - `/usr/local/bin/start-vmware-wayland <xfce|kde|gnome>`: always provisions `VIRTUAL_OUT=2` virtual outputs, sets `XCURSOR_PATH=/usr/local/share/icons:/usr/share/icons` and `xset s off s noblank`, and launches the chosen compositor.
5. **Prevent VMware Black Screen on Idle (Disable Screensaver & Wayland DPMS):**
   ```sh
   xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled -n -t bool -s false
   xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/blank-on-ac -n -t int -s 0
   mkdir -p ~/.config/autostart
   printf "[Desktop Entry]\nType=Application\nName=Screensaver\nHidden=true\n" > ~/.config/autostart/xfce4-screensaver.desktop
   ```
6. **Register the 3 Clean LightDM Session Entries & Greeter Config:**
   Create `xfce-vmware-wayland.desktop`, `kde-vmware-wayland.desktop`, and `gnome-vmware-wayland.desktop` under `/usr/local/share/wayplank-xsessions/` pointing to `/usr/local/bin/start-vmware-wayland {xfce,kde,gnome}`, add `only-on-monitor=0` to `/usr/local/etc/lightdm/slick-greeter.conf`, and configure `/usr/local/etc/lightdm/lightdm.conf`:
   ```ini
   [LightDM]
   sessions-directory=/usr/local/share/wayplank-xsessions
   [Seat:*]
   greeter-session=slick-greeter
   user-session=xfce-vmware-wayland
   ```
7. **Reboot & Snapshot:** Reboot the VM, verify fullscreen Wayland + live `1 ↔ 2` dual-monitor hot-plug across all 3 compositors, and take a clean VM snapshot.

### 2.3 Multi-Compositor & Dual-Monitor (`2× 1920×1080`) Setup on FreeBSD VMware

On FreeBSD inside VMware, Xorg's `vmware_drv.so` runs without KMS/RandR12+ (`Disabling RandR12+ support`), so VMware exposes 2 monitors to outer `:0` as a single wide virtual screen (`3840×1080`) partitioned into 2 heads via **Xinerama** rather than separate `Virtual1`/`Virtual2` RandR outputs.

#### 1. Host & VMware `.vmx` Prerequisites (VM Powered Off)
- Ensure **`guestOS`** in `FreeBSD.vmx` is **`other6xlinux-64`** or **`freebsd14-64`** (**never** legacy `freebsd-64`, which VMware treats as FreeBSD 10 and refuses multi-monitor).
- Add/verify in `FreeBSD.vmx`:
  ```ini
  svga.autodetect = "FALSE"
  svga.numDisplays = "2"
  svga.vramSize = "268435456"
  svga.maxWidth = "5120"
  svga.maxHeight = "3200"
  ```
- **Host Monitor Alignment (Critical):** On the Linux host, align both monitors horizontally at **`y = 0`** (e.g. primary `(0, 0)` `1920×1080`, secondary `(1920, 0)` `1920×1080`). A vertical offset (e.g. `y = 100` → `3840×1180`) causes VMware's non-KMS SVGA driver to clip or fall back to mirroring.

#### 2. Per-Compositor Dual-Monitor & Live `1 ↔ 2` Hot-Plug Flags Inside `/usr/local/bin/start-vmware-wayland`
Per-head `SCREEN_W`×`SCREEN_H` is auto-detected from `/usr/local/bin/wlr-x11-fullscreen --query`, and **`VIRTUAL_OUT=2`** is always provisioned so switching between 1 and 2 displays works **live even after login**:

| Compositor Session | LightDM Menu Entry | Launch & Live `1 ↔ 2` Hot-Plug Mechanism | Key FreeBSD / VMware Pitfalls |
| :--- | :--- | :--- | :--- |
| **Labwc / Xfce** (`wlroots`) | `Xfce Wayland (VMware Fullscreen)` | `wlr-x11-fullscreen --hotplug xfce` + `WLR_BACKENDS=x11` `WLR_RENDERER=pixman` **`WLR_X11_OUTPUTS=2`** → `dbus-run-session -- startxfce4 --wayland`; `vmware-wayland-hotplug` toggles output #2 via **`wlr-randr`** (`--off` ↔ `--on --pos 1920,0`) | Uses `wlr-x11-clipbridge` for host ↔ guest clipboard. |
| **KDE Plasma 6** (`KWin`) | `KDE Plasma 6 Wayland (VMware Fullscreen)` | `wlr-x11-fullscreen --hotplug kde` + `LIBGL_ALWAYS_SOFTWARE=1` `KWIN_COMPOSE=Q` `env -u QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME=generic` `/usr/local/bin/kwin_wayland --x11-display "$OUTER_DISPLAY" --xwayland --no-lockscreen` **`--output-count 2 --width "$SCREEN_W" --height "$SCREEN_H"`** `--exit-with-session /usr/local/bin/start-kde-nested`; `vmware-wayland-hotplug` toggles `X11-1` via **`kscreen-doctor`** (`disable` ↔ `enable position.1920,0`) | **FreeBSD Qt 6.11.2 workaround:** `QT_QPA_PLATFORMTHEME=generic` + `-u QT_QPA_PLATFORM` on `kwin_wayland` prevents `QKdeTheme` `SIGSEGV` at init; `/usr/local/bin/start-kde-nested` restores `QT_QPA_PLATFORM=wayland` & `QT_QPA_PLATFORMTHEME=kde` and starts `kactivitymanagerd`, `kded6`, `kglobalacceld`, `org_kde_powerdevil`, `plasmashell`. |
| **GNOME Shell** (`Mutter`) | `GNOME Shell Wayland (VMware Fullscreen)` | `wlr-x11-fullscreen --span` (no `--hotplug`) + `gnome-nested-session-shim` + `XCURSOR_PATH=/usr/local/share/icons:/usr/share/icons` + `LIBGL_ALWAYS_SOFTWARE=1` **`MUTTER_DEBUG_NUM_DUMMY_MONITORS=2`** **`MUTTER_DEBUG_DUMMY_MODE_SPECS="${SCREEN_W}x${SCREEN_H}"`** → `rm -f "$XDG_RUNTIME_DIR/gnome-shell-disable-extensions"` → `gnome-shell --nested --wayland --wayland-display wayland-0` | Mutter nested renders both dummy monitors inside **one** `3840×1080` X11 stage window (`--span` pins origin to `(0,0)` via `XMoveWindow` without resizing externally; do **not** call `ApplyMonitorsConfig` on `MetaBackendX11Nested`, which breaks nested X11 clicks). `XCURSOR_PATH` fixes the white-square cursor fallback. `/usr/local/bin/gnome-nested-session-shim` exposes `org.gnome.SessionManager` (using `pgrep -a` + `os.kill()` because FreeBSD `pkill` skips its own `PPID`) so GNOME's **Log Out / Power Off / Restart** menu works cleanly without `gnome-session`. Do **not** run `wlr-x11-clipbridge` (Mutter lacks `zwlr_data_control`). |

#### 3. Operational Procedure (Switching Compositors & Live `1 ↔ 2` Dual Monitors)
1. Boot the FreeBSD VM to the LightDM greeter.
2. **CRITICAL — Start Full Screen from the LEFT primary monitor `(0, 0)`:** Always drag the VMware Workstation window onto your **left/primary host monitor `(0, 0)`** *before* pressing **`Ctrl+Alt+Enter`** (Full Screen) and clicking **Cycle Multiple Monitors**. If you enter Full Screen from the right monitor `(1920, 0)`, VMware sends `DisplayTopology_Set 2` with `Screen 1` at `(1920, 0)` and `Screen 2` at `(0, 0)`, which makes FreeBSD's legacy non-KMS `vmware_drv` mirror both displays!
3. Select any session from LightDM (`Xfce Wayland`, `KDE Plasma 6 Wayland`, or `GNOME Shell Wayland`) and log in — whether you start with **1 monitor or 2 monitors**:
   - Click **Cycle Multiple Monitors** at any time (before or after login!) to toggle smoothly between **1 monitor (`1920×1080`)** and **2 extended monitors (`3840×1080`)** across all 3 compositors.
4. **Switching Compositor:** Log out cleanly back to LightDM (including via GNOME's top-right **Log Out…** menu) and choose the next compositor.
5. **Quick Troubleshooting:** If VMware mirrors both displays, exit Full Screen (`Ctrl+Alt+Enter`), move the VMware window to the **left/primary host monitor `(0, 0)`**, re-enter Full Screen (`Ctrl+Alt+Enter`), and click **Cycle Multiple Monitors** once.

---

## 3. Shared OS-Agnostic FAT Assets
- **Sample Drag & Drop Files:** `Files\` (`Test.txt`, `WayPlank_FAT_BugSquash.png`, `Sergio Melas CV.pdf`)
- **Sample Custom Theme Archives:** `Themes\` (`Glassier Cool Edition.zip`, `.tar.gz`, `Multi_Theme_Pack.zip`)
- **Linux/Freedesktop FAT Testers:** `Freedesktop/Testers/` (reused identically on FreeBSD Wayland sessions):
  - **Virtual Brightness Display (`FAT 6.10a/b` inside VMs without hardware backlight):**
    ```sh
    python3 "FAT/Test Files/Freedesktop/Testers/test_brightness_dbus.py"          # Auto KDE + GNOME mock on session D-Bus
    python3 "FAT/Test Files/Freedesktop/Testers/test_brightness_dbus.py" --pulse  # Also emits external changes every 5s
    ```
    Then restart WayPlank (`wayplank -r`) to detect the virtual display; press `Ctrl+C` to unregister cleanly.
  - **Virtual Audio Sink (`FAT 6.16` — PulseAudio/PipeWire `module-null-sink`):**
    ```sh
    python3 "FAT/Test Files/Freedesktop/Testers/test_audio_virtual.py"            # Creates virtual sink & monitors WayPlank live
    python3 "FAT/Test Files/Freedesktop/Testers/test_audio_virtual.py" --pulse    # Also cycles volume/mute every 4s
    ```
  - **Virtual Network NIC & Telemetry (`FAT 6.13` / `[P3-06]` — FreeBSD `epair` / Linux `dummy`):**
    ```sh
    python3 "FAT/Test Files/Freedesktop/Testers/test_network_virtual.py"                   # Live interface monitor (no sudo)
    sudo python3 "FAT/Test Files/Freedesktop/Testers/test_network_virtual.py" --fake-nic   # Temporary epair/dummy NIC + traffic
    ```
  - **System Tray SNI Tester (`FAT 6.21`):**
    ```sh
    python3 "FAT/Test Files/Freedesktop/Testers/test_tray_sni.py"
    ```

---

## 4. Multi-Desktop FAT Cleanup & `org.freedesktop.Notifications` Hygiene

All standalone GUI utilities (`wdisplays`, `pavucontrol`, `pavucontrol-qt`, `dsbmixer`, `wifimgr`, `gnome-calendar`, `gnome-system-monitor`, `xfce4-taskmanager`) are non-resident apps and never conflict across **KDE Plasma 6**, **GNOME Shell**, and **XFCE / Labwc**.

- **Primary Desktop: KDE Plasma 6** — install secondary test utilities (`wdisplays`, `pavucontrol-qt`, `dsbmixer`, `wifimgr`, `gnome-calendar`, `gnome-system-monitor`, `xfce4-taskmanager`) for full FAT, then optionally purge non-KDE tools afterwards:
  ```sh
  sudo pkg delete -y gnome-calendar gnome-system-monitor xfce4-taskmanager wifimgr
  sudo pkg autoremove -y
  ```
- **Primary Desktop: GNOME Shell** — keep `gnome-control-center`, `gnome-calendar`, `gnome-system-monitor`; optionally purge KDE/Labwc tools post-FAT:
  ```sh
  sudo pkg delete -y wdisplays pavucontrol-qt dsbmixer xfce4-taskmanager wifimgr
  sudo pkg autoremove -y
  ```
- **Primary Desktop: XFCE / Labwc (`wlroots`)** — keep `wdisplays`, `pavucontrol`, `dsbmixer`, `wifimgr`, `xfce4-taskmanager`, `xfce4-notifyd`; optionally purge GNOME tools post-FAT:
  ```sh
  sudo pkg delete -y gnome-calendar gnome-system-monitor pavucontrol-qt
  sudo pkg autoremove -y
  ```
- **Notification Daemon Hygiene:** Because D-Bus `.service` activation has no `OnlyShowIn=` guard, avoid running `dunst` or `xfce4-notifyd` concurrently inside a KDE Plasma or GNOME session. Audit with:
  ```sh
  grep -rl "org.freedesktop.Notifications" /usr/local/share/dbus-1/services/
  ```
  If a secondary daemon grabbed `org.freedesktop.Notifications` inside KDE, kill it (`pkill xfce4-notifyd` / `pkill dunst`) and restart `plasmashell`.

---

## 5. Freeze / Deadlock Forensics (FreeBSD)

If WayPlank appears unresponsive during a FreeBSD FAT session (**do NOT kill it first** — capture the live stack trace while frozen!):

```sh
# 1. Check PID, threads, and kernel wait channels
pgrep -af wayplank
procstat -t "$(pgrep -n -x wayplank)"
procstat -kk "$(pgrep -n -x wayplank)"

# 2. Optional full user-space backtrace (if lldb or gdb is installed)
sudo lldb --batch -p "$(pgrep -n -x wayplank)" -o "thread backtrace all" -o "detach"

# 3. Check if gvfsd-metadata is wedged at ~100% CPU and recover cleanly
ps -aux | grep gvfsd-metadata
pkill -f gvfsd-metadata
killall -9 wayplank && wayplank -d
```

