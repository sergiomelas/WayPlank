#!/usr/bin/env bash
# ==============================================================================
# WayPlank — Automated FreeBSD / GhostBSD VMware Multi-Compositor & Dual-Monitor
#            Provisioning Script (Over SSH or Locally Inside the Guest)
#
# Copyright (C) 2026-2027 Sergio Melas <sergiomelas@gmail.com>
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Usage (from Linux host over SSH — installs EVERYTHING from a blank FreeBSD VM):
#   ./"BSD in vmware ssh config.sh" <user>@<VM_IP> [--vmx /path/to/FreeBSD.vmx]
#
# Usage (locally inside the FreeBSD / GhostBSD guest):
#   bash "./BSD in vmware ssh config.sh" --local
#
# What this script provisions from a completely fresh FreeBSD / GhostBSD VM
# (100% idempotent, zero hardcoded passwords):
#   1. Optional local VMware .vmx patching (--vmx, only when VM is powered off).
#   2. Bootstraps pkg (if fresh FreeBSD) & configures ZFS ARC cap, dbus, seatd,
#      sshd, lightdm, open-vm-tools, and video group.
#   3. Installs Xorg/XLibre + VMware SVGA II driver + LightDM + slick-greeter +
#      Xwayland + WayPlank build toolchain + ALL 3 Wayland Desktops by default:
#      Xfce 4.20/Labwc, KDE Plasma 6 (KWin), and GNOME Shell (Mutter).
#   4. Creates /etc/X11/xorg.conf for VMware SVGA II if not already present.
#   5. Compiles & installs /usr/local/bin/wlr-x11-fullscreen (Xinerama, --span, --hotplug).
#   6. Installs /usr/local/bin/vmware-wayland-hotplug (live 1 <-> 2 via kscreen-doctor & wlr-randr).
#   7. Installs /usr/local/bin/gnome-nested-session-shim (org.gnome.SessionManager D-Bus Log Out).
#   8. Installs /usr/local/bin/wlr-x11-clipbridge, /usr/local/bin/start-kde-nested,
#      /usr/local/bin/start-vmware-wayland, and /usr/local/bin/lightdm-vmware-user.
#   9. Configures LightDM (/usr/local/etc/lightdm/lightdm.conf, 50-vmware-user.conf,
#      slick-greeter.conf) & /usr/local/share/wayplank-xsessions/*.desktop.
#  10. Disables VMware idle black-screen (Xfce DPMS & screensaver).
# ==============================================================================

set -euo pipefail

TARGET=""
LOCAL_MODE=0
WITH_DESKTOPS=1
VMX_PATH=""
SKIP_PKG=0

usage() {
    cat <<EOF
Usage:
  $(basename "$0") <user>@<VM_IP> [OPTIONS]
  $(basename "$0") --local [OPTIONS]

Default behavior (assumes a completely fresh FreeBSD / GhostBSD VM):
  Installs Xorg/XLibre + VMware driver + LightDM + slick-greeter + Xwayland +
  WayPlank build toolchain + ALL 3 Desktops (Xfce/Labwc, KDE Plasma 6, GNOME)
  and deploys all dual-monitor hot-plug & session configurations.

Options:
  --local            Run directly inside the FreeBSD / GhostBSD VM (no SSH).
  --skip-desktops    Install only base X/Wayland/Labwc stack (skip KDE/GNOME/Xfce).
  --skip-pkg         Skip all 'pkg install' calls (only deploy/recompile helpers & configs).
  --vmx <path>       Patch VMware .vmx display settings (only when VM is powered off).
  -h, --help         Show this help message.

Examples:
  ./"$(basename "$0")" user@192.168.1.50
  ./"$(basename "$0")" user@192.168.1.50 --vmx ~/VMs/FreeBSD/FreeBSD.vmx
  ./"$(basename "$0")" user@192.168.1.50 --skip-pkg
  ./"$(basename "$0")" --local
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --local)
            LOCAL_MODE=1
            shift
            ;;
        --with-desktops)
            WITH_DESKTOPS=1
            shift
            ;;
        --skip-desktops)
            WITH_DESKTOPS=0
            shift
            ;;
        --skip-pkg)
            SKIP_PKG=1
            shift
            ;;
        --vmx)
            [ $# -ge 2 ] || { echo "ERROR: --vmx requires a file path" >&2; exit 1; }
            VMX_PATH="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "ERROR: Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
        *)
            if [ -z "$TARGET" ]; then
                TARGET="$1"
            else
                echo "ERROR: Unexpected argument: $1" >&2
                usage >&2
                exit 1
            fi
            shift
            ;;
    esac
done

if [ "$LOCAL_MODE" -eq 0 ] && [ -z "$TARGET" ]; then
    read -r -p "FreeBSD VM SSH target (e.g. user@172.16.80.129): " TARGET
    if [ -z "$TARGET" ]; then
        echo "ERROR: No target specified. Use --local or <user>@<VM_IP>." >&2
        exit 1
    fi
fi

# ------------------------------------------------------------------------------
# Optional local VMware .vmx patching (host side, VM must be powered off)
# ------------------------------------------------------------------------------
patch_vmx() {
    local vmx="$1"
    if [ ! -f "$vmx" ]; then
        echo "ERROR: VMX file not found: $vmx" >&2
        exit 1
    fi
    if [ -d "${vmx}.lck" ] || pgrep -f "$vmx" >/dev/null 2>&1; then
        echo "WARNING: VM appears to be powered on ($vmx). Skipping .vmx edits; power off VM first." >&2
        return 0
    fi
    cp -p "$vmx" "${vmx}.bak.$(date +%Y%m%d%H%M%S)"
    python3 - "$vmx" <<'PYEOF'
import sys, re
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    lines = f.readlines()

desired = {
    "svga.autodetect": "FALSE",
    "svga.numDisplays": "2",
    "svga.vramSize": "268435456",
    "svga.maxWidth": "5120",
    "svga.maxHeight": "3200",
}
found = set()
out = []
guest_os = None
for line in lines:
    m = re.match(r'^\s*([A-Za-z0-9_.-]+)\s*=\s*"([^"]*)"', line)
    if m:
        k, v = m.group(1), m.group(2)
        if k == "guestOS":
            guest_os = v
        if k in desired:
            out.append(f'{k} = "{desired[k]}"\n')
            found.add(k)
            continue
    out.append(line)

for k, v in desired.items():
    if k not in found:
        out.append(f'{k} = "{v}"\n')

with open(path, "w", encoding="utf-8") as f:
    f.writelines(out)

print(f"[VMX] Updated {path} with 2-display SVGA settings.")
if guest_os == "freebsd-64":
    print('[VMX] WARNING: guestOS = "freebsd-64" blocks VMware multi-monitor! Change to "other6xlinux-64" or "freebsd14-64".')
PYEOF
}

if [ -n "$VMX_PATH" ]; then
    patch_vmx "$VMX_PATH"
fi

# ------------------------------------------------------------------------------
# Build the self-contained POSIX /bin/sh provisioning payload for FreeBSD
# ------------------------------------------------------------------------------
emit_guest_payload() {
cat <<'GUEST_EOF'
#!/bin/sh
set -eu

WITH_DESKTOPS="${WP_WITH_DESKTOPS:-1}"
SKIP_PKG="${WP_SKIP_PKG:-0}"
TARGET_USER="$(id -un)"
TARGET_HOME="$HOME"

echo "======================================================================"
echo " WayPlank FreeBSD / GhostBSD VMware Multi-Compositor Provisioner"
echo " Host: $(hostname) | User: $TARGET_USER | Desktops: $WITH_DESKTOPS | SkipPkg: $SKIP_PKG"
echo "======================================================================"

if [ "$(uname -s)" != "FreeBSD" ]; then
    echo "ERROR: Guest payload must run on FreeBSD / GhostBSD (detected: $(uname -s))." >&2
    exit 1
fi

# Support running as root on a brand-new VM where sudo is not installed yet
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
else
    if ! command -v sudo >/dev/null 2>&1; then
        echo "ERROR: 'sudo' is not installed. Run as root once or install sudo first (pkg install -y sudo)." >&2
        exit 1
    fi
    SUDO="sudo"
    $SUDO -v
fi

# ------------------------------------------------------------------------------
# 1. Bootstrap pkg & Install Base Xorg/XLibre, VMware Driver, LightDM, Wayland & Desktops
# ------------------------------------------------------------------------------
if [ "$SKIP_PKG" -eq 0 ]; then
    echo "[1/7] Bootstrapping pkg and installing X/VMware/LightDM/Wayland/Build packages..."
    $SUDO env ASSUME_ALWAYS_YES=yes pkg bootstrap -f >/dev/null 2>&1 || true
    $SUDO pkg update

    # Auto-detect XLibre (GhostBSD / FreeBSD 15 XLibre) vs classic Xorg repos
    if pkg search -q '^xlibre-minimal' >/dev/null 2>&1; then
        X_PKGS="xlibre-minimal xlibre-xf86-video-vmware xlibre-xf86-input-vmmouse xlibre-xf86-input-libinput xlibre-xf86-input-evdev xlibre-xf86-input-keyboard xlibre-xf86-input-mouse"
    else
        X_PKGS="xorg-minimal xf86-video-vmware xf86-input-vmmouse xf86-input-libinput xf86-input-keyboard xf86-input-mouse"
    fi

    $SUDO pkg install -y \
        $X_PKGS \
        xwayland xrandr xset xsetroot libXinerama xorg-fonts-truetype \
        lightdm slick-greeter open-vm-tools \
        rsync git vala pkgconf gmake gettext-tools python3 \
        gtk3 gtk-layer-shell libgee json-glib wayland wayland-protocols \
        ImageMagick7-nox11 \
        labwc wlr-randr seatd dbus consolekit2 gvfs grim slurp swaylock dunst \
        wl-clipboard xclip adwaita-icon-theme sudo

    # Ensure PyGObject is present for gnome-nested-session-shim
    if ! /usr/local/bin/python3 -c 'import gi' 2>/dev/null; then
        PY_PKG="$(pkg search -q '^py3[0-9]*-gobject3' | tail -n 1 || true)"
        [ -n "$PY_PKG" ] && $SUDO pkg install -y "$PY_PKG"
    fi

    if [ "$WITH_DESKTOPS" -eq 1 ]; then
        echo "[1/7] Installing ALL 3 Desktops (Xfce 4.20, KDE Plasma 6, GNOME Shell)..."
        $SUDO pkg install -y \
            xfce4-session xfce4-panel xfce4-desktop xfce4-terminal \
            xfce4-power-manager xfce4-settings xfce4-screensaver \
            xfce4-appfinder xfce4-whiskermenu-plugin thunar || true
        $SUDO pkg install -y \
            plasma6-plasma-desktop plasma6-kwin plasma6-plasma-workspace \
            plasma6-kactivitymanagerd plasma6-plasma-integration-qt6 \
            plasma6-libkscreen plasma6-breeze plasma6-breeze-gtk \
            plasma6-systemsettings plasma6-xdg-desktop-portal-kde \
            kf6-kded kf6-kglobalaccel konsole dolphin || true
        $SUDO pkg install -y \
            gnome-shell gnome-control-center adwaita-icon-theme-legacy || true
    fi
else
    echo "[1/7] Skipping pkg install (--skip-pkg)."
fi

# ------------------------------------------------------------------------------
# 2. Base VM Tuning, System Services & VMware Xorg Config
# ------------------------------------------------------------------------------
echo "[2/7] Configuring VM services (ZFS ARC cap, dbus, seatd, sshd, lightdm, vmware-guestd)..."
if kldstat -q -m zfs 2>/dev/null || sysctl -n vfs.zfs.arc.max >/dev/null 2>&1; then
    $SUDO sysrc -f /boot/loader.conf vfs.zfs.arc_max="512M" >/dev/null
    $SUDO sysctl vfs.zfs.arc.max=536870912 >/dev/null 2>&1 || true
fi
$SUDO sysrc \
    sshd_enable="YES" \
    dbus_enable="YES" \
    seatd_enable="YES" \
    lightdm_enable="YES" \
    vmware_guestd_enable="YES" \
    vmware_guest_vmblock_enable="YES" \
    firewall_enable="NO" >/dev/null
$SUDO service ipfw onestop >/dev/null 2>&1 || true
$SUDO service dbus start >/dev/null 2>&1 || true
$SUDO service seatd start >/dev/null 2>&1 || true
$SUDO service vmware-guestd start >/dev/null 2>&1 || true
$SUDO pw groupmod video -m "$TARGET_USER" 2>/dev/null || true

# Create VMware SVGA II /etc/X11/xorg.conf if missing on a fresh FreeBSD install
if [ ! -f /etc/X11/xorg.conf ]; then
    echo "[2/7] Creating /etc/X11/xorg.conf for VMware SVGA II..."
    $SUDO mkdir -p /etc/X11
    $SUDO tee /etc/X11/xorg.conf >/dev/null <<'XORGEOF'
# VMware SVGA II xorg.conf for FreeBSD / GhostBSD nested Wayland
Section "ServerLayout"
    Identifier     "VMware Configured"
    Screen      0  "Screen0" 0 0
    InputDevice    "Mouse0" "CorePointer"
    InputDevice    "Keyboard0" "CoreKeyboard"
    Option         "AutoAddDevices" "Off"
EndSection

Section "InputDevice"
    Identifier  "Keyboard0"
    Driver      "kbd"
    Option      "Protocol" "standard"
    Option      "XkbRules" "xorg"
    Option      "XkbModel" "pc105"
    Option      "XkbLayout" "us"
EndSection

Section "InputDevice"
    Identifier  "Mouse0"
    Driver      "vmmouse"
    Option      "Protocol" "auto"
    Option      "Device" "/dev/sysmouse"
    Option      "ZAxisMapping" "4 5 6 7"
EndSection

Section "Monitor"
    Identifier   "Monitor0"
    VendorName   "VMware"
    ModelName    "VMware Virtual Monitor"
    HorizSync    1.0 - 10000.0
    VertRefresh  1.0 - 10000.0
EndSection

Section "Device"
    Identifier  "Card0"
    Driver      "vmware"
    Option      "HWcursor" "false"
    Option      "StaticXinerama" "false"
EndSection

Section "Screen"
    Identifier "Screen0"
    Device     "Card0"
    Monitor    "Monitor0"
    DefaultDepth 24
    SubSection "Display"
        Viewport   0 0
        Depth     24
        Modes    "1920x1080" "1680x1050" "1600x1200" "1400x1050" "1280x1024" "1024x768" "800x600"
    EndSubSection
EndSection
XORGEOF
fi

TMPDIR_WP="$(mktemp -d /tmp/wayplank-bsd-setup.XXXXXX)"
trap 'rm -rf "$TMPDIR_WP"' EXIT

# ------------------------------------------------------------------------------
# 3. Compile Xinerama-Aware Fullscreen & Hot-Plug Helper (/usr/local/bin/wlr-x11-fullscreen)
# ------------------------------------------------------------------------------
echo "[3/7] Compiling /usr/local/bin/wlr-x11-fullscreen (libX11 + libXinerama)..."
cat > "$TMPDIR_WP/wlr-x11-fullscreen.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <unistd.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/extensions/Xinerama.h>

typedef struct {
    int x, y, w, h;
} Rect;

static int g_span_single = 0;
static const char *g_hotplug_mode = NULL;
static int g_last_hotplug_heads = -1;

static int ignore_xerr(Display *d, XErrorEvent *e) {
    (void)d; (void)e;
    return 0;
}

static int cmp_rect_x(const void *a, const void *b) {
    const Rect *ra = (const Rect *)a;
    const Rect *rb = (const Rect *)b;
    if (ra->x != rb->x) return ra->x - rb->x;
    return ra->y - rb->y;
}

static int cmp_win_id(const void *a, const void *b) {
    Window wa = *(const Window *)a;
    Window wb = *(const Window *)b;
    if (wa < wb) return -1;
    if (wa > wb) return 1;
    return 0;
}

static void trigger_hotplug(int nheads, int head_w, int head_h) {
    if (!g_hotplug_mode) return;
    if (nheads == g_last_hotplug_heads) return;
    g_last_hotplug_heads = nheads;

    pid_t pid = fork();
    if (pid == 0) {
        char n_str[16], w_str[16], h_str[16];
        snprintf(n_str, sizeof(n_str), "%d", nheads);
        snprintf(w_str, sizeof(w_str), "%d", head_w);
        snprintf(h_str, sizeof(h_str), "%d", head_h);
        execl("/usr/local/bin/vmware-wayland-hotplug",
              "vmware-wayland-hotplug",
              g_hotplug_mode, n_str, w_str, h_str, (char *)NULL);
        _exit(127);
    }
}

static int get_heads(Display *dpy, Window root, Rect *out, int max_out, Rect *full_root) {
    int n = 0;
    XWindowAttributes ra;
    int rw = 1920, rh = 1080;
    if (XGetWindowAttributes(dpy, root, &ra)) {
        rw = ra.width;
        rh = ra.height;
    }
    if (full_root) {
        full_root->x = 0;
        full_root->y = 0;
        full_root->w = rw;
        full_root->h = rh;
    }

    int ev_base = 0, err_base = 0;
    if (XineramaQueryExtension(dpy, &ev_base, &err_base) && XineramaIsActive(dpy)) {
        int xn = 0;
        XineramaScreenInfo *xi = XineramaQueryScreens(dpy, &xn);
        if (xi != NULL && xn > 0) {
            for (int i = 0; i < xn && n < max_out; i++) {
                if (xi[i].width >= 320 && xi[i].height >= 200) {
                    out[n].x = xi[i].x_org;
                    out[n].y = xi[i].y_org;
                    out[n].w = xi[i].width;
                    out[n].h = xi[i].height;
                    n++;
                }
            }
            XFree(xi);
        }
    }

    if (n <= 1) {
        if (rw >= 3000 && max_out >= 2) {
            int half = rw / 2;
            out[0].x = 0;    out[0].y = 0; out[0].w = half;      out[0].h = rh;
            out[1].x = half; out[1].y = 0; out[1].w = rw - half; out[1].h = rh;
            return 2;
        }
        out[0].x = 0; out[0].y = 0; out[0].w = rw; out[0].h = rh;
        return 1;
    }

    qsort(out, (size_t)n, sizeof(Rect), cmp_rect_x);
    return n;
}

static void fit_all(Display *dpy, Window root, int focus_first) {
    Rect heads[8];
    Rect full_root = {0, 0, 1920, 1080};
    int nheads = get_heads(dpy, root, heads, 8, &full_root);

    Window r = 0, p = 0, *children = NULL;
    unsigned int nchildren = 0;
    if (!XQueryTree(dpy, root, &r, &p, &children, &nchildren) || !children)
        return;

    Window wins[8];
    int nwins = 0;
    for (unsigned int i = 0; i < nchildren && nwins < 8; i++) {
        XWindowAttributes wa;
        Window transient = None;
        if (!XGetWindowAttributes(dpy, children[i], &wa))
            continue;
        if (wa.map_state != IsViewable || wa.override_redirect)
            continue;
        if (wa.width < 200 || wa.height < 200)
            continue;
        if (XGetTransientForHint(dpy, children[i], &transient) && transient != None)
            continue;
        wins[nwins++] = children[i];
    }

    if (nwins > 1)
        qsort(wins, (size_t)nwins, sizeof(Window), cmp_win_id);

    if (nwins == 1) {
        XWindowAttributes wa;
        if (XGetWindowAttributes(dpy, wins[0], &wa)) {
            if (wa.border_width != 0)
                XSetWindowBorderWidth(dpy, wins[0], 0);
            if (g_span_single) {
                /* GNOME/Mutter nested owns its Cogl/XInput stage geometry; only pin to (0,0) */
                if (wa.x != 0 || wa.y != 0)
                    XMoveWindow(dpy, wins[0], 0, 0);
            } else {
                Rect target = (nheads == 1) ? full_root : heads[0];
                if (wa.x != target.x || wa.y != target.y || wa.width != target.w || wa.height != target.h)
                    XMoveResizeWindow(dpy, wins[0], target.x, target.y, (unsigned int)target.w, (unsigned int)target.h);
            }
            if (focus_first) {
                XRaiseWindow(dpy, wins[0]);
                XSetInputFocus(dpy, wins[0], RevertToPointerRoot, CurrentTime);
            }
        }
    } else if (nwins >= 2) {
        if (nheads == 1) {
            for (int i = 0; i < nwins; i++) {
                XWindowAttributes wa;
                if (!XGetWindowAttributes(dpy, wins[i], &wa))
                    continue;
                if (wa.border_width != 0)
                    XSetWindowBorderWidth(dpy, wins[i], 0);
                int tx = (i == 0) ? 0 : (full_root.w + 64);
                int ty = 0;
                int tw = full_root.w;
                int th = full_root.h;
                if (wa.x != tx || wa.y != ty || wa.width != tw || wa.height != th)
                    XMoveResizeWindow(dpy, wins[i], tx, ty, (unsigned int)tw, (unsigned int)th);
            }
            XRaiseWindow(dpy, wins[0]);
            if (focus_first)
                XSetInputFocus(dpy, wins[0], RevertToPointerRoot, CurrentTime);
        } else {
            for (int i = 0; i < nwins; i++) {
                Rect target = heads[i < nheads ? i : (nheads - 1)];
                XWindowAttributes wa;
                if (!XGetWindowAttributes(dpy, wins[i], &wa))
                    continue;
                if (wa.border_width != 0)
                    XSetWindowBorderWidth(dpy, wins[i], 0);
                if (wa.x != target.x || wa.y != target.y || wa.width != target.w || wa.height != target.h)
                    XMoveResizeWindow(dpy, wins[i], target.x, target.y, (unsigned int)target.w, (unsigned int)target.h);
            }
        }
    }

    if (nwins >= 1) {
        trigger_hotplug(nheads, heads[0].w, heads[0].h);
    }

    XFree(children);
    XFlush(dpy);
}

int main(int argc, char **argv) {
    signal(SIGCHLD, SIG_IGN);

    Display *dpy = XOpenDisplay(NULL);
    if (!dpy) return 1;
    XSetErrorHandler(ignore_xerr);
    Window root = DefaultRootWindow(dpy);

    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "--query") == 0) {
            Rect heads[8];
            Rect full_root = {0, 0, 1920, 1080};
            int n = get_heads(dpy, root, heads, 8, &full_root);
            printf("%d %d %d\n", n, heads[0].w, heads[0].h);
            XCloseDisplay(dpy);
            return 0;
        } else if (strcmp(argv[i], "--span") == 0) {
            g_span_single = 1;
        } else if (strcmp(argv[i], "--hotplug") == 0 && i + 1 < argc) {
            g_hotplug_mode = argv[++i];
        }
    }

    XSelectInput(dpy, root, SubstructureNotifyMask | StructureNotifyMask);
    fit_all(dpy, root, 1);

    XEvent ev;
    while (1) {
        XNextEvent(dpy, &ev);
        if (ev.type == MapNotify) {
            fit_all(dpy, root, 1);
        } else if (ev.type == ConfigureNotify) {
            fit_all(dpy, root, 0);
        } else if (ev.type == CreateNotify || ev.type == UnmapNotify || ev.type == DestroyNotify) {
            fit_all(dpy, root, 0);
        }
    }
    return 0;
}
EOF
cc -O2 -Wall -Wextra "$TMPDIR_WP/wlr-x11-fullscreen.c" -o "$TMPDIR_WP/wlr-x11-fullscreen" \
    -I/usr/local/include -L/usr/local/lib -lX11 -lXinerama

# ------------------------------------------------------------------------------
# 4. Generate Runtime Wrappers & D-Bus / Hot-Plug Shims
# ------------------------------------------------------------------------------
echo "[4/7] Generating session wrappers, hot-plug controller, clipboard bridge & GNOME shim..."

cat > "$TMPDIR_WP/vmware-wayland-hotplug" <<'EOF'
#!/usr/local/bin/python3
"""Dynamic 1 <-> 2 monitor hotplug controller for nested Wayland on FreeBSD VMware."""
import glob
import os
import re
import subprocess
import sys
import time

LOG_PATH = "/tmp/vmware-hotplug.log"

def log(msg):
    try:
        ts = time.strftime("%H:%M:%S")
        with open(LOG_PATH, "a") as f:
            f.write(f"[{ts}] {msg}\n")
    except Exception:
        pass

def find_wayland_display(runtime_dir):
    for name in ("wayland-0", "wayland-1"):
        p = os.path.join(runtime_dir, name)
        if os.path.exists(p):
            return name
    for p in sorted(glob.glob(os.path.join(runtime_dir, "wayland-*"))):
        if not p.endswith(".lock"):
            return os.path.basename(p)
    return None

def apply_kde(nheads, w, h, env):
    outputs = []
    for _ in range(48):
        r = subprocess.run(["/usr/local/bin/kscreen-doctor", "-o"],
                           env=env, capture_output=True, text=True, check=False)
        clean = re.sub(r"\x1b\[[0-9;]*m", "", r.stdout)
        found = re.findall(r"Output:\s+\d+\s+(\S+)", clean)
        if len(found) >= 2:
            outputs = found
            break
        time.sleep(0.25)
    if len(outputs) < 2:
        log(f"kde: fewer than 2 outputs found ({outputs})")
        return

    outputs_sorted = sorted(outputs)
    o0, o1 = outputs_sorted[0], outputs_sorted[1]
    if nheads <= 1:
        args = [
            "/usr/local/bin/kscreen-doctor",
            f"output.{o0}.enable",
            f"output.{o0}.position.0,0",
            f"output.{o0}.primary",
            f"output.{o1}.disable",
        ]
    else:
        args = [
            "/usr/local/bin/kscreen-doctor",
            f"output.{o0}.enable",
            f"output.{o0}.position.0,0",
            f"output.{o0}.primary",
            f"output.{o1}.enable",
            f"output.{o1}.position.{w},0",
        ]
    r = subprocess.run(args, env=env, capture_output=True, text=True, check=False)
    log(f"kde nheads={nheads} rc={r.returncode} outputs={outputs_sorted} err={r.stderr.strip()}")

def apply_labwc(nheads, w, h, env):
    outputs = []
    for _ in range(48):
        r = subprocess.run(["/usr/local/bin/wlr-randr"],
                           env=env, capture_output=True, text=True, check=False)
        if r.returncode == 0:
            found = [line.split()[0] for line in r.stdout.splitlines() if line and not line[0].isspace()]
            if len(found) >= 2:
                outputs = found
                break
        time.sleep(0.25)
    if len(outputs) < 2:
        log(f"labwc: fewer than 2 outputs found ({outputs})")
        return

    o0, o1 = outputs[0], outputs[1]
    if nheads <= 1:
        args = [
            "/usr/local/bin/wlr-randr",
            "--output", o0, "--on", "--pos", "0,0",
            "--output", o1, "--off",
        ]
    else:
        args = [
            "/usr/local/bin/wlr-randr",
            "--output", o0, "--on", "--pos", "0,0",
            "--output", o1, "--on", "--pos", f"{w},0",
        ]
    r = subprocess.run(args, env=env, capture_output=True, text=True, check=False)
    log(f"labwc nheads={nheads} rc={r.returncode} outputs={outputs} err={r.stderr.strip()}")

def main():
    if len(sys.argv) < 3:
        sys.exit(1)
    mode = sys.argv[1]
    nheads = int(sys.argv[2])
    w = int(sys.argv[3]) if len(sys.argv) > 3 else 1920
    h = int(sys.argv[4]) if len(sys.argv) > 4 else 1080

    runtime_dir = os.environ.get("XDG_RUNTIME_DIR", "/var/run/xdg/" + os.environ.get("USER", "root"))
    wdisp = None
    for _ in range(48):
        wdisp = find_wayland_display(runtime_dir)
        if wdisp:
            break
        time.sleep(0.25)
    if not wdisp:
        log(f"mode={mode} nheads={nheads}: no wayland socket in {runtime_dir}")
        return

    env = os.environ.copy()
    env["XDG_RUNTIME_DIR"] = runtime_dir
    env["WAYLAND_DISPLAY"] = wdisp
    env["QT_QPA_PLATFORM"] = "wayland"

    if mode == "kde":
        apply_kde(nheads, w, h, env)
    elif mode != "gnome":
        apply_labwc(nheads, w, h, env)

if __name__ == "__main__":
    main()
EOF

cat > "$TMPDIR_WP/gnome-nested-session-shim" <<'EOF'
#!/usr/local/bin/python3
"""Minimal org.gnome.SessionManager D-Bus shim for gnome-shell --nested on FreeBSD."""
import os
import signal
import subprocess
import gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

IFACE_XML = """
<node>
  <interface name="org.gnome.SessionManager">
    <method name="Setenv">
      <arg type="s" name="variable" direction="in"/>
      <arg type="s" name="value" direction="in"/>
    </method>
    <method name="RegisterClient">
      <arg type="s" name="app_id" direction="in"/>
      <arg type="s" name="client_startup_id" direction="in"/>
      <arg type="o" name="object_path" direction="out"/>
    </method>
    <method name="UnregisterClient">
      <arg type="o" name="client_id" direction="in"/>
    </method>
    <method name="Inhibit">
      <arg type="s" name="app_id" direction="in"/>
      <arg type="u" name="toplevel_xid" direction="in"/>
      <arg type="s" name="reason" direction="in"/>
      <arg type="u" name="flags" direction="in"/>
      <arg type="u" name="inhibit_cookie" direction="out"/>
    </method>
    <method name="Uninhibit">
      <arg type="u" name="inhibit_cookie" direction="in"/>
    </method>
    <method name="IsInhibited">
      <arg type="u" name="flags" direction="in"/>
      <arg type="b" name="is_inhibited" direction="out"/>
    </method>
    <method name="GetInhibitors">
      <arg type="ao" name="inhibitors" direction="out"/>
    </method>
    <method name="IsSessionRunning">
      <arg type="b" name="running" direction="out"/>
    </method>
    <method name="CanShutdown">
      <arg type="b" name="is_available" direction="out"/>
    </method>
    <method name="CanRebootToFirmwareSetup">
      <arg type="b" name="is_available" direction="out"/>
    </method>
    <method name="Logout">
      <arg type="u" name="mode" direction="in"/>
    </method>
    <method name="Shutdown"/>
    <method name="Reboot"/>
    <property type="s" name="SessionName" access="read"/>
    <property type="b" name="SessionIsActive" access="read"/>
    <property type="u" name="InhibitedActions" access="read"/>
  </interface>
</node>
"""

loop = GLib.MainLoop()
cookie_seq = 0
client_seq = 0

def _gnome_shell_pids():
    uid = str(os.getuid())
    pids = set()
    # -a includes ancestors (FreeBSD pgrep/pkill skips PPID by default)
    r = subprocess.run(["/bin/pgrep", "-a", "-u", uid, "-x", "gnome-shell"],
                       capture_output=True, text=True, check=False)
    for tok in r.stdout.split():
        if tok.isdigit():
            pids.add(int(tok))
    return sorted(pids)

def force_kill_gnome_shell():
    for pid in _gnome_shell_pids():
        try:
            os.kill(pid, signal.SIGKILL)
        except OSError:
            pass
    return False

def terminate_gnome_shell():
    for pid in _gnome_shell_pids():
        try:
            os.kill(pid, signal.SIGTERM)
        except OSError:
            pass
    GLib.timeout_add(800, force_kill_gnome_shell)
    return False

def call_consolekit(method):
    try:
        sys_bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
        sys_bus.call_sync(
            "org.freedesktop.ConsoleKit",
            "/org/freedesktop/ConsoleKit/Manager",
            "org.freedesktop.ConsoleKit.Manager",
            method,
            None, None, Gio.DBusCallFlags.NONE, 5000, None,
        )
    except Exception:
        terminate_gnome_shell()
    return False

def on_method_call(conn, sender, path, iface, method, params, inv):
    global cookie_seq, client_seq
    if method == "Setenv":
        inv.return_value(None)
    elif method == "RegisterClient":
        client_seq += 1
        inv.return_value(GLib.Variant("(o)", (f"/org/gnome/SessionManager/Client{client_seq}",)))
    elif method == "UnregisterClient":
        inv.return_value(None)
    elif method == "Inhibit":
        cookie_seq += 1
        inv.return_value(GLib.Variant("(u)", (cookie_seq,)))
    elif method == "Uninhibit":
        inv.return_value(None)
    elif method == "IsInhibited":
        inv.return_value(GLib.Variant("(b)", (False,)))
    elif method == "GetInhibitors":
        inv.return_value(GLib.Variant("(ao)", ([],)))
    elif method == "IsSessionRunning":
        inv.return_value(GLib.Variant("(b)", (True,)))
    elif method == "CanShutdown":
        inv.return_value(GLib.Variant("(b)", (True,)))
    elif method == "CanRebootToFirmwareSetup":
        inv.return_value(GLib.Variant("(b)", (False,)))
    elif method == "Logout":
        inv.return_value(None)
        GLib.idle_add(terminate_gnome_shell)
    elif method == "Shutdown":
        inv.return_value(None)
        GLib.idle_add(call_consolekit, "Stop")
    elif method == "Reboot":
        inv.return_value(None)
        GLib.idle_add(call_consolekit, "Restart")
    else:
        inv.return_dbus_error("org.freedesktop.DBus.Error.UnknownMethod", f"Unknown: {method}")

def on_get_property(conn, sender, path, iface, prop):
    if prop == "SessionName":
        return GLib.Variant("s", "gnome")
    if prop == "SessionIsActive":
        return GLib.Variant("b", True)
    if prop == "InhibitedActions":
        return GLib.Variant("u", 0)
    return None

def on_bus_acquired(conn, name):
    info = Gio.DBusNodeInfo.new_for_xml(IFACE_XML)
    conn.register_object(
        "/org/gnome/SessionManager",
        info.interfaces[0],
        on_method_call,
        on_get_property,
        None,
    )

def on_name_lost(conn, name):
    loop.quit()

signal.signal(signal.SIGTERM, lambda *_: loop.quit())
signal.signal(signal.SIGINT, lambda *_: loop.quit())

Gio.bus_own_name(
    Gio.BusType.SESSION,
    "org.gnome.SessionManager",
    Gio.BusNameOwnerFlags.NONE,
    on_bus_acquired,
    None,
    on_name_lost,
)
loop.run()
EOF

cat > "$TMPDIR_WP/wlr-x11-clipbridge" <<'EOF'
#!/bin/sh
# Bidirectional clipboard bridge between outer VMware X11 (:0) and inner Wayland compositor
X11_DISP="${1:-:0}"

i=0
while [ $i -lt 50 ]; do
    if [ -n "${WAYLAND_DISPLAY:-}" ] && [ -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]; then
        break
    fi
    for sock in "${XDG_RUNTIME_DIR}"/wayland-[0-9]*; do
        if [ -S "$sock" ]; then
            WAYLAND_DISPLAY="$(basename "$sock")"
            export WAYLAND_DISPLAY
            break 2
        fi
    done
    sleep 0.2
    i=$((i + 1))
done

[ -z "${WAYLAND_DISPLAY:-}" ] && exit 1

LAST_X=""
LAST_W=""

while true; do
    CUR_X="$(DISPLAY="$X11_DISP" timeout 1 xclip -selection clipboard -out 2>/dev/null || true)"
    if [ -n "$CUR_X" ] && [ "$CUR_X" != "$LAST_X" ]; then
        LAST_X="$CUR_X"
        if [ "$CUR_X" != "$LAST_W" ]; then
            LAST_W="$CUR_X"
            printf "%s" "$CUR_X" | wl-copy --type text/plain 2>/dev/null || true
        fi
    fi

    CUR_W="$(timeout 1 wl-paste --no-newline --type text/plain 2>/dev/null || true)"
    if [ -n "$CUR_W" ] && [ "$CUR_W" != "$LAST_W" ]; then
        LAST_W="$CUR_W"
        if [ "$CUR_W" != "$LAST_X" ]; then
            LAST_X="$CUR_W"
            printf "%s" "$CUR_W" | DISPLAY="$X11_DISP" xclip -selection clipboard -in 2>/dev/null || true
        fi
    fi

    sleep 0.4
done
EOF

cat > "$TMPDIR_WP/lightdm-vmware-user" <<'EOF'
#!/bin/sh
if [ -x /usr/local/bin/vmware-user-suid-wrapper ]; then
    nohup /usr/local/bin/vmware-user-suid-wrapper </dev/null >/dev/null 2>&1 &
elif [ -x /usr/local/bin/vmware-user ]; then
    nohup /usr/local/bin/vmware-user </dev/null >/dev/null 2>&1 &
fi
exit 0
EOF

cat > "$TMPDIR_WP/start-kde-nested" <<'EOF'
#!/bin/sh
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=KDE
export KDE_FULL_SESSION=true
export KDE_SESSION_VERSION=6
export QT_QPA_PLATFORM=wayland
export QT_QPA_PLATFORMTHEME=kde
export GDK_BACKEND=wayland
export XCURSOR_PATH=/usr/local/share/icons:/usr/share/icons
export XCURSOR_THEME=breeze_cursors
export XCURSOR_SIZE=24
export LIBGL_ALWAYS_SOFTWARE=1

dbus-update-activation-environment --all 2>/dev/null || true

if [ -x /usr/local/libexec/kactivitymanagerd ]; then
    /usr/local/libexec/kactivitymanagerd &
elif [ -x /usr/local/bin/kactivitymanagerd ]; then
    /usr/local/bin/kactivitymanagerd &
fi
if [ -x /usr/local/bin/kded6 ]; then
    /usr/local/bin/kded6 &
fi
if [ -x /usr/local/libexec/kglobalacceld ]; then
    /usr/local/libexec/kglobalacceld &
fi
if [ -x /usr/local/libexec/org_kde_powerdevil ]; then
    /usr/local/libexec/org_kde_powerdevil &
fi

sleep 1
exec /usr/local/bin/plasmashell
EOF

cat > "$TMPDIR_WP/start-vmware-wayland" <<'EOF'
#!/bin/sh
MODE="${1:-xfce}"
OUTER_DISPLAY="${DISPLAY:-:0}"

if [ -z "${XDG_RUNTIME_DIR:-}" ]; then
    XDG_RUNTIME_DIR="/var/run/xdg/$(id -un)"
    if [ ! -d "$XDG_RUNTIME_DIR" ]; then
        XDG_RUNTIME_DIR="/tmp/xdg-runtime-$(id -u)"
    fi
    export XDG_RUNTIME_DIR
fi
mkdir -p -m 0700 "$XDG_RUNTIME_DIR"

pkill -u "$(id -u)" -f wlr-x11-clipbridge 2>/dev/null || true
pkill -u "$(id -u)" -f wlr-x11-fullscreen 2>/dev/null || true

case "$OUTER_DISPLAY" in
    :0|:0.*)
        if command -v vmware-user-suid-wrapper >/dev/null 2>&1; then
            vmware-user-suid-wrapper &
        elif command -v vmware-user >/dev/null 2>&1; then
            vmware-user &
        fi
        ;;
esac

Q_OUT="$(/usr/local/bin/wlr-x11-fullscreen --query 2>/dev/null || true)"
set -- $Q_OUT
SCREEN_W="${2:-}"
SCREEN_H="${3:-}"
if [ -z "$SCREEN_W" ] || [ -z "$SCREEN_H" ]; then
    SCREEN_DIM="$(xrandr 2>/dev/null | awk "/\*/ {print \$1; exit}")"
    SCREEN_W="${SCREEN_DIM%x*}"
    SCREEN_H="${SCREEN_DIM#*x}"
fi
case "$SCREEN_W" in ""|*[!0-9]*) SCREEN_W=1920 ;; esac
case "$SCREEN_H" in ""|*[!0-9]*) SCREEN_H=1080 ;; esac

# Always allocate 2 virtual outputs so VMware Cycle Multiple Monitors works live
# after login across all 3 compositors.
VIRTUAL_OUT=2

rm -f /tmp/vmware-hotplug.log
if [ "$MODE" = "gnome" ]; then
    /usr/local/bin/wlr-x11-fullscreen --span &
else
    /usr/local/bin/wlr-x11-fullscreen --hotplug "$MODE" &
fi
HELPER_PID=$!

CLIP_PID=""
case "$MODE" in
    gnome|kde) ;;
    *)
        /usr/local/bin/wlr-x11-clipbridge "$OUTER_DISPLAY" &
        CLIP_PID=$!
        ;;
esac

cleanup() {
    kill $HELPER_PID $CLIP_PID 2>/dev/null || true
    pkill -u "$(id -u)" -f wlr-x11-clipbridge 2>/dev/null || true
    pkill -u "$(id -u)" -f gnome-nested-session-shim 2>/dev/null || true
}
trap cleanup EXIT INT TERM

xset s off s noblank 2>/dev/null || true
export XDG_SESSION_TYPE=wayland
export GDK_BACKEND=wayland
export XCURSOR_PATH=/usr/local/share/icons:/usr/share/icons

case "$MODE" in
    kde)
        export LIBGL_ALWAYS_SOFTWARE=1
        export KWIN_COMPOSE=Q
        export XDG_CURRENT_DESKTOP=KDE
        export KDE_FULL_SESSION=true
        export KDE_SESSION_VERSION=6
        export XCURSOR_THEME=breeze_cursors
        export XCURSOR_SIZE=24
        # FreeBSD Qt 6.11.2 workaround: QKdeTheme crashes during KWin::Application::init()
        dbus-run-session -- env -u QT_QPA_PLATFORM QT_QPA_PLATFORMTHEME=generic \
            /usr/local/bin/kwin_wayland \
            --x11-display "$OUTER_DISPLAY" \
            --xwayland \
            --no-lockscreen \
            --output-count "$VIRTUAL_OUT" \
            --width "$SCREEN_W" \
            --height "$SCREEN_H" \
            --exit-with-session /usr/local/bin/start-kde-nested
        ;;
    gnome)
        export LIBGL_ALWAYS_SOFTWARE=1
        export XDG_CURRENT_DESKTOP=GNOME
        export QT_QPA_PLATFORM=wayland
        export XCURSOR_THEME=Adwaita
        export XCURSOR_SIZE=24
        export MUTTER_DEBUG_NUM_DUMMY_MONITORS="$VIRTUAL_OUT"
        export MUTTER_DEBUG_DUMMY_MODE_SPECS="${SCREEN_W}x${SCREEN_H}"
        rm -f "$XDG_RUNTIME_DIR/gnome-shell-disable-extensions"
        dbus-run-session -- /bin/sh -c "
            /usr/local/bin/gnome-nested-session-shim &
            gsettings set org.gnome.shell disable-user-extensions false 2>/dev/null || true
            gsettings set org.gnome.desktop.interface cursor-theme Adwaita 2>/dev/null || true
            gsettings set org.gnome.desktop.session idle-delay 0 2>/dev/null || true
            gsettings set org.gnome.shell always-show-log-out true 2>/dev/null || true
            (
                i=0
                while [ \$i -lt 40 ]; do
                    if [ -S \"\$XDG_RUNTIME_DIR/wayland-0\" ]; then
                        WAYLAND_DISPLAY=wayland-0 dbus-update-activation-environment --all 2>/dev/null || true
                        break
                    fi
                    sleep 0.25
                    i=\$((i + 1))
                done
            ) &
            exec /usr/local/bin/gnome-shell --nested --wayland --wayland-display wayland-0
        "
        ;;
    xfce)
        export QT_QPA_PLATFORM=wayland
        export WLR_BACKENDS=x11
        export WLR_RENDERER=pixman
        export WLR_X11_OUTPUTS="$VIRTUAL_OUT"
        export XDG_CURRENT_DESKTOP=XFCE
        dbus-run-session -- startxfce4 --wayland
        ;;
    *)
        export QT_QPA_PLATFORM=wayland
        export WLR_BACKENDS=x11
        export WLR_RENDERER=pixman
        export WLR_X11_OUTPUTS="$VIRTUAL_OUT"
        export XDG_CURRENT_DESKTOP=labwc:wlroots
        dbus-run-session -- labwc
        ;;
esac
EOF

# Syntax-check all generated scripts before installing
/usr/local/bin/python3 -m py_compile "$TMPDIR_WP/vmware-wayland-hotplug"
/usr/local/bin/python3 -m py_compile "$TMPDIR_WP/gnome-nested-session-shim"
sh -n "$TMPDIR_WP/wlr-x11-clipbridge"
sh -n "$TMPDIR_WP/lightdm-vmware-user"
sh -n "$TMPDIR_WP/start-kde-nested"
sh -n "$TMPDIR_WP/start-vmware-wayland"

# ------------------------------------------------------------------------------
# 5. Install Helpers, LightDM Hooks & Clean Multi-Compositor Session Entries
# ------------------------------------------------------------------------------
echo "[5/7] Installing binaries, LightDM greeter hook & session entries..."
$SUDO install -m 0755 "$TMPDIR_WP/wlr-x11-fullscreen"        /usr/local/bin/wlr-x11-fullscreen
$SUDO install -m 0755 "$TMPDIR_WP/vmware-wayland-hotplug"   /usr/local/bin/vmware-wayland-hotplug
$SUDO install -m 0755 "$TMPDIR_WP/gnome-nested-session-shim" /usr/local/bin/gnome-nested-session-shim
$SUDO install -m 0755 "$TMPDIR_WP/wlr-x11-clipbridge"       /usr/local/bin/wlr-x11-clipbridge
$SUDO install -m 0755 "$TMPDIR_WP/lightdm-vmware-user"      /usr/local/bin/lightdm-vmware-user
$SUDO install -m 0755 "$TMPDIR_WP/start-kde-nested"         /usr/local/bin/start-kde-nested
$SUDO install -m 0755 "$TMPDIR_WP/start-vmware-wayland"     /usr/local/bin/start-vmware-wayland

$SUDO mkdir -p /usr/local/etc/lightdm/lightdm.conf.d /usr/local/share/wayplank-xsessions /usr/local/share/xsessions

cat > "$TMPDIR_WP/50-vmware-user.conf" <<'EOF'
[Seat:*]
display-setup-script=/usr/local/bin/lightdm-vmware-user
EOF
$SUDO install -m 0644 "$TMPDIR_WP/50-vmware-user.conf" /usr/local/etc/lightdm/lightdm.conf.d/50-vmware-user.conf

cat > "$TMPDIR_WP/xfce-vmware-wayland.desktop" <<'EOF'
[Desktop Entry]
Name=Xfce Wayland (VMware Fullscreen)
Comment=Native Wayland Xfce 4.20 + Labwc fullscreen over VMware SVGA II
Exec=/usr/local/bin/start-vmware-wayland xfce
Type=Application
EOF

cat > "$TMPDIR_WP/kde-vmware-wayland.desktop" <<'EOF'
[Desktop Entry]
Name=KDE Plasma 6 Wayland (VMware Fullscreen)
Comment=KDE Plasma 6 (KWin Wayland nested fullscreen on VMware SVGA II)
Exec=/usr/local/bin/start-vmware-wayland kde
Type=Application
EOF

cat > "$TMPDIR_WP/gnome-vmware-wayland.desktop" <<'EOF'
[Desktop Entry]
Name=GNOME Shell Wayland (VMware Fullscreen)
Comment=GNOME Shell (Mutter 47 Wayland nested fullscreen on VMware SVGA II)
Exec=/usr/local/bin/start-vmware-wayland gnome
Type=Application
EOF

for f in xfce-vmware-wayland.desktop kde-vmware-wayland.desktop gnome-vmware-wayland.desktop; do
    $SUDO install -m 0644 "$TMPDIR_WP/$f" "/usr/local/share/wayplank-xsessions/$f"
    $SUDO install -m 0644 "$TMPDIR_WP/$f" "/usr/local/share/xsessions/$f"
done

# Preserve standard Xfce X11 fallback inside wayplank-xsessions if available
if [ -f /usr/local/share/xsessions/xfce.desktop ] && [ ! -f /usr/local/share/wayplank-xsessions/xfce.desktop ]; then
    $SUDO install -m 0644 /usr/local/share/xsessions/xfce.desktop /usr/local/share/wayplank-xsessions/xfce.desktop
fi

# Ensure LightDM config exists (on fresh FreeBSD install) and set greeter + sessions
if [ ! -f /usr/local/etc/lightdm/lightdm.conf ]; then
    $SUDO tee /usr/local/etc/lightdm/lightdm.conf >/dev/null <<'LDMEOF'
[LightDM]
minimum-vt=9
lock-memory=false
sessions-directory=/usr/local/share/wayplank-xsessions
[Seat:*]
greeter-session=slick-greeter
user-session=xfce-vmware-wayland
LDMEOF
else
    $SUDO /usr/local/bin/python3 - /usr/local/etc/lightdm/lightdm.conf <<'PYEOF'
import sys
path = sys.argv[1]
with open(path, "r") as f:
    lines = f.readlines()

def set_ini(lines, section, key, val):
    out = []
    in_sec = False
    replaced = False
    sec_header = f"[{section}]"
    for line in lines:
        s = line.strip()
        if s.startswith("[") and s.endswith("]"):
            if in_sec and not replaced:
                out.append(f"{key}={val}\n")
                replaced = True
            in_sec = (s == sec_header)
            out.append(line)
            continue
        if in_sec and (s.startswith(f"{key}=") or s.startswith(f"#{key}=")):
            if not replaced:
                out.append(f"{key}={val}\n")
                replaced = True
            continue
        out.append(line)
    if not replaced:
        if not any(l.strip() == sec_header for l in out):
            out.append(f"\n{sec_header}\n")
        out.append(f"{key}={val}\n")
    return out

lines = set_ini(lines, "LightDM", "sessions-directory", "/usr/local/share/wayplank-xsessions")
lines = set_ini(lines, "Seat:*", "greeter-session", "slick-greeter")
lines = set_ini(lines, "Seat:*", "user-session", "xfce-vmware-wayland")
with open(path, "w") as f:
    f.writelines(lines)
PYEOF
fi

if [ ! -f /usr/local/etc/lightdm/slick-greeter.conf ]; then
    $SUDO tee /usr/local/etc/lightdm/slick-greeter.conf >/dev/null <<'SGEOF'
[Greeter]
draw-grid=false
only-on-monitor=0
SGEOF
elif ! grep -q '^only-on-monitor=' /usr/local/etc/lightdm/slick-greeter.conf; then
    printf '\nonly-on-monitor=0\n' | $SUDO tee -a /usr/local/etc/lightdm/slick-greeter.conf >/dev/null
fi

# ------------------------------------------------------------------------------
# 6. Prevent VMware Idle Black Screen (Disable Xfce DPMS & Screensaver)
# ------------------------------------------------------------------------------
echo "[6/7] Disabling Xfce DPMS & screensaver to prevent VMware idle black screen..."
mkdir -p "$TARGET_HOME/.config/autostart"
cat > "$TARGET_HOME/.config/autostart/xfce4-screensaver.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Screensaver
Hidden=true
EOF

if command -v xfconf-query >/dev/null 2>&1; then
    dbus-run-session -- sh -c '
        xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled -n -t bool -s false 2>/dev/null || true
        xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/blank-on-ac -n -t int -s 0 2>/dev/null || true
    ' || true
fi

# ------------------------------------------------------------------------------
# 7. Final Self-Verification
# ------------------------------------------------------------------------------
echo "[7/7] Verifying installed files..."
for bin in \
    /usr/local/bin/wlr-x11-fullscreen \
    /usr/local/bin/vmware-wayland-hotplug \
    /usr/local/bin/gnome-nested-session-shim \
    /usr/local/bin/wlr-x11-clipbridge \
    /usr/local/bin/lightdm-vmware-user \
    /usr/local/bin/start-kde-nested \
    /usr/local/bin/start-vmware-wayland; do
    [ -x "$bin" ] || { echo "ERROR: Missing executable $bin" >&2; exit 1; }
done

echo ""
echo "======================================================================"
echo " ALL DONE! FreeBSD VMware Multi-Compositor & Dual-Monitor Setup Ready"
echo "======================================================================"
echo " Next steps:"
echo "   1. Reboot the VM (or restart LightDM: sudo service lightdm restart)."
echo "   2. Move the VMware Workstation window to your LEFT primary host monitor (0,0)."
echo "   3. Enter Full Screen (Ctrl+Alt+Enter) and choose any Wayland session:"
echo "      - Xfce Wayland (VMware Fullscreen)"
echo "      - KDE Plasma 6 Wayland (VMware Fullscreen)"
echo "      - GNOME Shell Wayland (VMware Fullscreen)"
echo "   4. Click 'Cycle Multiple Monitors' before OR after login for 1 <-> 2 displays!"
GUEST_EOF
}

# ------------------------------------------------------------------------------
# Execute locally or stream securely over SSH
# ------------------------------------------------------------------------------
if [ "$LOCAL_MODE" -eq 1 ]; then
    TMP_LOCAL="$(mktemp /tmp/wayplank-bsd-provision.XXXXXX.sh)"
    trap 'rm -f "$TMP_LOCAL"' EXIT
    emit_guest_payload > "$TMP_LOCAL"
    chmod +x "$TMP_LOCAL"
    WP_WITH_DESKTOPS="$WITH_DESKTOPS" WP_SKIP_PKG="$SKIP_PKG" /bin/sh "$TMP_LOCAL"
else
    # Offer one-time SSH key install if passwordless SSH is not yet configured
    if ! ssh -o BatchMode=yes -o ConnectTimeout=5 "$TARGET" true 2>/dev/null; then
        echo "[SSH] Passwordless SSH not yet active for $TARGET."
        if [ -f "$HOME/.ssh/id_ed25519.pub" ]; then
            echo "[SSH] Installing ~/.ssh/id_ed25519.pub via ssh-copy-id (enter VM password once)..."
            ssh-copy-id -i "$HOME/.ssh/id_ed25519.pub" "$TARGET" || true
        elif [ -f "$HOME/.ssh/id_rsa.pub" ]; then
            echo "[SSH] Installing ~/.ssh/id_rsa.pub via ssh-copy-id (enter VM password once)..."
            ssh-copy-id -i "$HOME/.ssh/id_rsa.pub" "$TARGET" || true
        fi
    fi

    REMOTE_SCRIPT="/tmp/wayplank-bsd-provision.$$.sh"
    echo "[SSH] Uploading provisioning script to ${TARGET}:${REMOTE_SCRIPT}..."
    emit_guest_payload | ssh "$TARGET" "cat > '$REMOTE_SCRIPT' && chmod 700 '$REMOTE_SCRIPT'"

    echo "[SSH] Executing provisioner on ${TARGET} (sudo may prompt for your VM password)..."
    ssh -t "$TARGET" "WP_WITH_DESKTOPS='$WITH_DESKTOPS' WP_SKIP_PKG='$SKIP_PKG' /bin/sh '$REMOTE_SCRIPT'; RC=\$?; rm -f '$REMOTE_SCRIPT'; exit \$RC"
fi
