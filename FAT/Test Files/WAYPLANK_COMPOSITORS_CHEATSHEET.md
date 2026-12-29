# 🖥️ WayPlank Compositors & Desktops Cheatsheet

> **Project:** WayPlank (Lightweight native Wayland dock based on Plank architecture)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026-2027  
> **Master HAL Specifications:** [Documentation/Architecture/README.md](../../Documentation/Architecture/README.md), [HAL_COMPOSITORS.md](../../Documentation/Architecture/HAL_COMPOSITORS.md) & [HAL_BUSES.md](../../Documentation/Architecture/HAL_BUSES.md)

---

## 1. Mutter 50+ (Minimal Compositor Only — Standalone 800×600 Window)

### Installation
```bash
sudo apt install --no-install-recommends mutter mutter-dev-bin
```

### Test Method A (Recommended: Two Terminals)
- **Terminal 1** — Start persistent nested Mutter 800×600 window:
  ```bash
  MUTTER_DEBUG_DUMMY_MODE_SPECS=800x600 env -u LD_PRELOAD GTK_CSD=1 mutter --wayland --devkit --no-x11 --virtual-monitor=800x600 --wayland-display=wayland-9
  ```
- **Terminal 2** — Launch WayPlank inside that Mutter window (loads standard `dock1`):
  ```bash
  WAYLAND_DISPLAY=wayland-9 env -u LD_PRELOAD GTK_CSD=1 ./build/linux/wayplank -r -d
  ```

### Test Method B (Single-Command One-Liner)
```bash
MUTTER_DEBUG_DUMMY_MODE_SPECS=800x600 env -u LD_PRELOAD GTK_CSD=1 mutter --wayland --devkit --no-x11 --virtual-monitor=800x600 --wayland-display=wayland-9 -- sh -c "env -u LD_PRELOAD GTK_CSD=1 ./build/linux/wayplank -r -d"
```

### Screenshot Capture
```bash
WAYLAND_DISPLAY=wayland-0 spectacle -b -f -o ./screenshot.png
```

### Purge
```bash
sudo apt purge mutter mutter-dev-bin
sudo apt autoremove --purge
```

---

## 2. GNOME Shell & Mutter (Full GNOME Desktop with Extensions Support)

### Option A — Full Session for SDDM / GDM Login Menu (Recommended)
Installs GNOME Shell and the session file (`/usr/share/wayland-sessions/gnome.desktop`):
```bash
sudo apt install --no-install-recommends \
    gnome-session \
    gnome-shell \
    gnome-shell-extension-prefs \
    gnome-terminal
```

### Option B — Minimal for Nested Window Testing Only (No SDDM Menu Entry)
```bash
sudo apt install --no-install-recommends gnome-shell gnome-shell-extension-prefs gnome-terminal
```

### Test Method (Runs GNOME Shell inside a 1280×720 Nested Window on Host Wayland)
- **Terminal 1** — Start nested GNOME Shell:
  ```bash
  MUTTER_DEBUG_DUMMY_MODE_SPECS=1280x720 dbus-run-session gnome-shell --wayland --no-x11 --virtual-monitor=1280x720 --wayland-display=wayland-9
  ```
- **Terminal 2** — Launch WayPlank inside that GNOME nested window:
  ```bash
  WAYLAND_DISPLAY=wayland-9 dbus-run-session ./build/linux/wayplank -d
  ```

### Managing WayPlank GNOME Shell Extension
- **Extensions directory**: `~/.local/share/gnome-shell/extensions/`
- **List installed extensions**:
  ```bash
  gnome-extensions list
  ```
- **Enable extension**:
  ```bash
  gnome-extensions enable wayplank-bridge@wayplank.org
  ```

### Purge
```bash
sudo apt purge \
    gnome-session \
    gnome-shell \
    gnome-shell-extension-prefs \
    gnome-terminal
sudo apt autoremove --purge
```

---

## 3. Labwc (wlroots Standalone Compositor)

### Installation (Includes `grim` & `slurp` for Native WayPlank Screenshot Docklet)
```bash
sudo apt install --no-install-recommends labwc grim slurp
```

### Test Command (Nested Window with WayPlank and Terminal)
```bash
dbus-run-session labwc -s "sh -c './build/linux/wayplank -d & konsole'"
```

### Purge
```bash
sudo apt purge labwc grim slurp
sudo apt autoremove --purge
```

---

## 4. Desktops on Labwc

### 4.1 LXQt (Wayland Session on Labwc)

#### Installation
*(Note: `lxqt-wayland-session` provides `/usr/share/wayland-sessions/lxqt-wayland.desktop` for SDDM)*
```bash
sudo apt install --no-install-recommends \
    lxqt-core \
    lxqt-wayland-session \
    pcmanfm-qt \
    lxqt-panel \
    qterminal \
    grim \
    slurp
```

#### Test Command (Runs LXQt Session Inside a Nested Labwc Window with WayPlank)
```bash
dbus-run-session labwc -s "sh -c './build/linux/wayplank -d & startlxqt'"
```

#### Purge
```bash
sudo apt purge \
    lxqt-core \
    lxqt-wayland-session \
    pcmanfm-qt \
    lxqt-panel \
    qterminal \
    grim \
    slurp
sudo apt autoremove --purge
```

---

### 4.2 XFCE (Desktop Session on Labwc)

#### Installation
```bash
sudo apt install --no-install-recommends \
    xfce4-session \
    xfce4-panel \
    xfdesktop4 \
    thunar \
    xfce4-terminal \
    grim \
    slurp
```

#### Test Command (Runs XFCE Desktop Inside a Nested Labwc Window with WayPlank)
```bash
dbus-run-session labwc -s "sh -c './build/linux/wayplank -d & xfce4-session'"
```

#### Purge
```bash
sudo apt purge \
    xfce4-session \
    xfce4-panel \
    xfdesktop4 \
    thunar \
    xfce4-terminal \
    grim \
    slurp
sudo apt autoremove --purge
```

---

## 5. Cinnamon & Muffin (Wayland — RC2 Issue `#50`)

*(Note: Muffin `6.6+` / `6.8+` is derived from Mutter and uses `--nested` rather than Mutter `50+`'s `--devkit`.)*

### 5.1 Muffin Standalone (Minimal Compositor Only — Nested 1280×720 Window)

#### Installation
```bash
sudo apt install --no-install-recommends muffin
```

#### Test Method A (Recommended: Two Terminals)
- **Terminal 1** — Start persistent nested Muffin 1280×720 window *(Muffin reads `MUFFIN_DEBUG_DUMMY_MODE_SPECS` and auto-assigns the next free socket via `wl_display_add_socket_auto()`, typically `wayland-1`)*:
  ```bash
  MUFFIN_DEBUG_DUMMY_MODE_SPECS=1280x720 env -u LD_PRELOAD GTK_CSD=1 muffin --wayland --nested --no-x11
  ```
- **Terminal 2** — Check the new socket (`ls "$XDG_RUNTIME_DIR"/wayland-*`, typically `wayland-1`) and launch WayPlank inside that Muffin window (`env -u DISPLAY` prevents XWayland/host fallback):
  ```bash
  WAYLAND_DISPLAY=wayland-1 env -u DISPLAY -u LD_PRELOAD GTK_CSD=1 ./build/linux/wayplank -r -d
  ```

#### Purge
```bash
sudo apt purge muffin
sudo apt autoremove --purge
```

---

### 5.2 Cinnamon & Muffin (Full Wayland Desktop with Extensions Support)

#### Option A — Full Session for SDDM / GDM / LightDM Login Menu (Recommended)
Installs Cinnamon and the Wayland session file (`/usr/share/wayland-sessions/cinnamon-wayland.desktop`):
```bash
sudo apt install --no-install-recommends \
    cinnamon \
    cinnamon-session \
    cinnamon-control-center \
    muffin \
    gnome-terminal
```

#### Option B — Minimal Package Set (Also Registers `Cinnamon (Wayland)` in SDDM via `cinnamon-common`)
```bash
sudo apt install --no-install-recommends cinnamon muffin
```

#### Test Method A — Single-Command Nested 1600×900 Session + WayPlank (Shared D-Bus — Recommended for RC2 Bridge)
Shares the exact same nested `dbus-run-session` (`org.Cinnamon`) and auto-detects Muffin's Wayland socket:
```bash
MUFFIN_DEBUG_DUMMY_MODE_SPECS=1600x900 dbus-run-session sh -c '
  cinnamon --wayland --nested --no-x11 &
  sleep 2
  WD="$(ls -t "$XDG_RUNTIME_DIR"/wayland-[0-9]* 2>/dev/null | grep -v "\.lock$" | head -n1 | xargs basename)"
  WAYLAND_DISPLAY="${WD:-wayland-1}" XDG_CURRENT_DESKTOP=X-Cinnamon env -u DISPLAY ./build/linux/wayplank -d
'
```

#### Test Method B — Two Terminals (1600×900 Nested Window on Host Wayland)
- **Terminal 1** — Start nested Cinnamon Wayland session *(Muffin reads `MUFFIN_DEBUG_DUMMY_MODE_SPECS` and auto-assigns the next free Wayland socket, typically `wayland-1`)*:
  ```bash
  MUFFIN_DEBUG_DUMMY_MODE_SPECS=1600x900 dbus-run-session cinnamon --wayland --nested --no-x11
  ```
- **Terminal 2** — Check the new socket (`ls "$XDG_RUNTIME_DIR"/wayland-*`, typically `wayland-1`) and launch WayPlank inside that Cinnamon nested window (`env -u DISPLAY` prevents XWayland/host fallback):
  ```bash
  WAYLAND_DISPLAY=wayland-1 XDG_CURRENT_DESKTOP=X-Cinnamon env -u DISPLAY ./build/linux/wayplank -d
  ```

#### Test Method C — Full SDDM / GDM Login Session (`Cinnamon (Wayland)`)
After logging into **Cinnamon (Wayland)** from SDDM/GDM, launch WayPlank directly from any terminal:
```bash
./build/linux/wayplank -d   # or installed binary: wayplank -r -d
```

#### Managing WayPlank Cinnamon Extension (`RC2` `#50` Bridge)
- **Extensions directory**: `~/.local/share/cinnamon/extensions/`
- **List enabled extensions**:
  ```bash
  gsettings get org.cinnamon enabled-extensions
  ```
- **Enable extension** *(via System Settings → Extensions, or GSettings once RC2 bridge is deployed)*:
  ```bash
  gsettings set org.cinnamon enabled-extensions "['wayplank-bridge@wayplank.org']"
  ```
- **Hot-reload extension via D-Bus (`org.Cinnamon.ReloadXlet`):**
  ```bash
  gdbus call --session --dest org.Cinnamon --object-path /org/Cinnamon \
      --method org.Cinnamon.ReloadXlet "wayplank-bridge@wayplank.org" "EXTENSION"
  ```
- **Live JS / Muffin logs**:
  ```bash
  journalctl --user -f | grep -iE "cinnamon|muffin|wayplank"
  ```

#### Purge
```bash
sudo apt purge \
    cinnamon \
    cinnamon-session \
    cinnamon-control-center \
    muffin \
    gnome-terminal
sudo apt autoremove --purge
```

---

## 6. Multi-Desktop FAT Utilities & `org.freedesktop.Notifications` Hygiene

For developers testing WayPlank across **KDE Plasma 6**, **GNOME Shell**, and **XFCE / Labwc** on a single Linux workstation, install only the leaf GUI utilities missing from your primary desktop before running secondary-desktop FAT sessions, then purge them afterwards so your primary desktop stays clean.

### 6.1 Primary Desktop: KDE Plasma 6 (Default Linux Maintainer Host)
KDE Plasma 6 already provides `kcmshell6` (`kcm_networkmanagement`, `kcm_pulseaudio`, `kcm_kscreen`, `kcm_powerdevilprofilesconfig`, `kcm_clock`, `kcm_notifications`), `plasma-systemmonitor`, and `plasmashell` notifications.
- **Install temporary secondary-session leaf utilities (for GNOME & Labwc/XFCE FAT):**
  ```bash
  sudo apt install --no-install-recommends \
      wdisplays swaylock xfce4-taskmanager nm-connection-editor
  ```
- **Post-FAT purge (restore clean KDE Plasma 6 host):**
  ```bash
  sudo apt purge wdisplays swaylock xfce4-taskmanager nm-connection-editor
  sudo apt autoremove --purge
  ```

### 6.2 Primary Desktop: GNOME Shell
GNOME Shell already provides `gnome-control-center` (`network`, `sound`, `display`, `power`, `datetime`, `notifications`), `gnome-calendar`, `gnome-system-monitor`, and `gnome-shell` notifications.
- **Install temporary secondary-session leaf utilities (for KDE & Labwc/XFCE FAT):**
  ```bash
  sudo apt install --no-install-recommends \
      wdisplays swaylock pavucontrol nm-connection-editor xfce4-taskmanager
  ```
- **Post-FAT purge (restore clean GNOME host):**
  ```bash
  sudo apt purge wdisplays swaylock pavucontrol nm-connection-editor xfce4-taskmanager
  sudo apt autoremove --purge
  ```

### 6.3 Primary Desktop: XFCE / Labwc (`wlroots`)
- **Install standalone utilities (for Labwc/XFCE FAT):**
  ```bash
  sudo apt install --no-install-recommends \
      wdisplays swaylock pavucontrol nm-connection-editor xfce4-taskmanager xfce4-notifyd
  ```
- **Post-FAT purge (if testing temporary KDE/GNOME utilities on an XFCE host):**
  ```bash
  sudo apt purge wdisplays swaylock nm-connection-editor
  sudo apt autoremove --purge
  ```

### 6.4 Multi-Desktop `org.freedesktop.Notifications` D-Bus Hygiene
Because D-Bus `.service` files have no `OnlyShowIn=` filter, installing extra notification daemons (`dunst`, `mako`, `xfce4-notifyd`) alongside KDE Plasma or GNOME can cause `dbus-daemon` to auto-activate the wrong daemon at login before `plasmashell` or `gnome-shell` claims `org.freedesktop.Notifications`:
```bash
# Audit which services claim org.freedesktop.Notifications:
grep -rl "org.freedesktop.Notifications" /usr/share/dbus-1/services/

# Avoid installing extra daemons (e.g. dunst) on a KDE/GNOME multi-desktop host.
# If xfce4-notifyd accidentally grabbed notifications during a KDE session:
pkill xfce4-notifyd
systemctl --user restart plasma-plasmashell.service
```

---

## 7. Freeze / Deadlock Forensics & `gvfsd-metadata` Recovery (Linux)

If WayPlank appears unresponsive during a Linux FAT session (**do NOT kill it first** — capture the live backtrace while frozen!):

```bash
# 1. Check whether the GTK main loop is blocked and inspect system daemons
pgrep -af wayplank
busctl --user --timeout=3 call net.launchpad.plank /net/launchpad/plank org.gtk.Actions List

# 2. Capture full all-thread stack trace from the live frozen process
sudo gdb -batch -ex "set pagination off" -ex "thread apply all bt" -p "$(pgrep -n -x wayplank)"

# 3. Check if Ubuntu/Fedora gvfsd-metadata is wedged at ~100% CPU (blocks gdk-pixbuf 2.44+ SVG loads 25s each)
systemctl --user status gvfs-metadata.service --no-pager

# 4. Safe recovery (restarts hung gvfs-metadata without disabling any OS protection)
systemctl --user restart gvfs-metadata.service
killall -9 wayplank && wayplank -d
```

