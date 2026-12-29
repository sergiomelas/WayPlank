#!/usr/bin/env python3
#
#  Copyright (C) 2026-2027 Sergio Melas
#
#  This file is part of WayPlank.
#
#  WayPlank is free software: you can redistribute it and/or modify
#  it under the terms of the GNU General Public License as published by
#  the Free Software Foundation, either version 3 of the License, or
#  (at your option) any later version.
#
#  WayPlank is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#  GNU General Public License for more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
"""
WayPlank Virtual D-Bus Brightness Tester (Linux & FreeBSD — KDE / GNOME / Labwc)

Simulates a virtual hardware display backlight strictly on the user's session
D-Bus (zero kernel, VMware, or compositor modifications). Useful for testing
WayPlank's Brightness Docklet (FAT 6.10a / 6.10b) inside VMs or desktops
without physical backlight/DDC-CI hardware.

Usage:
    python3 test_brightness_dbus.py              # Auto: register KDE + GNOME mock services
    python3 test_brightness_dbus.py --kde        # KDE Solid.PowerManagement only
    python3 test_brightness_dbus.py --gnome      # GNOME SettingsDaemon.Power only
    python3 test_brightness_dbus.py --initial 75 # Start at 75% brightness
    python3 test_brightness_dbus.py --pulse      # Emit an external change every 5s

Then start/restart WayPlank (`wayplank -r`) to detect the virtual display.
Press Ctrl+C to unregister cleanly from the session bus.
"""

import argparse
import signal
import sys
import gi

gi.require_version("Gio", "2.0")
gi.require_version("GLib", "2.0")
from gi.repository import Gio, GLib

KDE_BUS_NAME = "org.kde.Solid.PowerManagement"
KDE_OBJ_PATH = "/org/kde/Solid/PowerManagement/Actions/BrightnessControl"
KDE_IFACE = "org.kde.Solid.PowerManagement.Actions.BrightnessControl"
KDE_MAX = 10000

KDE_XML = f"""
<node>
  <interface name="{KDE_IFACE}">
    <method name="brightnessMax">
      <arg type="i" direction="out"/>
    </method>
    <method name="brightness">
      <arg type="i" direction="out"/>
    </method>
    <method name="setBrightness">
      <arg type="i" direction="in"/>
    </method>
    <method name="setBrightnessSilent">
      <arg type="i" direction="in"/>
    </method>
    <signal name="brightnessChanged">
      <arg type="i"/>
    </signal>
  </interface>
</node>
"""

GNOME_BUS_NAME = "org.gnome.SettingsDaemon.Power"
GNOME_OBJ_PATH = "/org/gnome/SettingsDaemon/Power"
GNOME_SCREEN_IFACE = "org.gnome.SettingsDaemon.Power.Screen"

GNOME_XML = f"""
<node>
  <interface name="{GNOME_SCREEN_IFACE}">
    <property name="Brightness" type="i" access="readwrite"/>
  </interface>
</node>
"""


class VirtualBrightnessService:
    def __init__(self, initial_percent: int, enable_kde: bool, enable_gnome: bool):
        self.percent = max(0, min(100, initial_percent))
        self.enable_kde = enable_kde
        self.enable_gnome = enable_gnome
        self.bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
        self.owner_ids = []
        self.reg_ids = []
        self.kde_owned = False
        self.gnome_owned = False

    def _pct_to_kde(self, pct: int) -> int:
        return int(round((max(0, min(100, pct)) / 100.0) * KDE_MAX))

    def _kde_to_pct(self, val: int) -> int:
        return max(0, min(100, int(round((val / float(KDE_MAX)) * 100.0))))

    def set_percent(self, new_pct: int, source: str, emit_signals: bool = True):
        clamped = max(0, min(100, int(new_pct)))
        changed = clamped != self.percent
        self.percent = clamped
        bar_len = clamped // 5
        bar = "#" * bar_len + "-" * (20 - bar_len)
        print(f"[VirtualBrightness] [{bar}] {self.percent:3d}%  (via {source})", flush=True)
        if emit_signals and changed:
            self.emit_all_signals()

    def emit_all_signals(self):
        if self.kde_owned:
            try:
                self.bus.emit_signal(
                    None,
                    KDE_OBJ_PATH,
                    KDE_IFACE,
                    "brightnessChanged",
                    GLib.Variant("(i)", (self._pct_to_kde(self.percent),)),
                )
            except GLib.Error as err:
                print(f"[VirtualBrightness] KDE signal warning: {err}", flush=True)
        if self.gnome_owned:
            try:
                changed_props = {"Brightness": GLib.Variant("i", self.percent)}
                self.bus.emit_signal(
                    None,
                    GNOME_OBJ_PATH,
                    "org.freedesktop.DBus.Properties",
                    "PropertiesChanged",
                    GLib.Variant("(sa{sv}as)", (GNOME_SCREEN_IFACE, changed_props, [])),
                )
            except GLib.Error as err:
                print(f"[VirtualBrightness] GNOME signal warning: {err}", flush=True)

    def _on_kde_method(self, conn, sender, path, iface, method, params, invocation):
        if method == "brightnessMax":
            invocation.return_value(GLib.Variant("(i)", (KDE_MAX,)))
        elif method == "brightness":
            invocation.return_value(GLib.Variant("(i)", (self._pct_to_kde(self.percent),)))
        elif method in ("setBrightness", "setBrightnessSilent"):
            raw = params.unpack()[0]
            self.set_percent(
                self._kde_to_pct(raw),
                f"KDE {method}",
                emit_signals=(method == "setBrightness"),
            )
            invocation.return_value(None)
        else:
            invocation.return_dbus_error(
                "org.freedesktop.DBus.Error.UnknownMethod",
                f"Unknown method: {method}",
            )

    def _on_gnome_get_prop(self, conn, sender, path, iface, prop):
        if iface == GNOME_SCREEN_IFACE and prop == "Brightness":
            return GLib.Variant("i", self.percent)
        return None

    def _on_gnome_set_prop(self, conn, sender, path, iface, prop, value):
        if iface == GNOME_SCREEN_IFACE and prop == "Brightness":
            self.set_percent(value.get_int32(), "GNOME Properties.Set", emit_signals=True)
            return True
        return False

    def start(self):
        if self.enable_kde:
            node = Gio.DBusNodeInfo.new_for_xml(KDE_XML)
            reg_id = self.bus.register_object(
                KDE_OBJ_PATH,
                node.interfaces[0],
                self._on_kde_method,
                None,
                None,
            )
            self.reg_ids.append(reg_id)
            oid = Gio.bus_own_name_on_connection(
                self.bus,
                KDE_BUS_NAME,
                Gio.BusNameOwnerFlags.NONE,
                self._on_kde_acquired,
                self._on_kde_lost,
            )
            self.owner_ids.append(oid)

        if self.enable_gnome:
            node = Gio.DBusNodeInfo.new_for_xml(GNOME_XML)
            reg_id = self.bus.register_object(
                GNOME_OBJ_PATH,
                node.interfaces[0],
                None,
                self._on_gnome_get_prop,
                self._on_gnome_set_prop,
            )
            self.reg_ids.append(reg_id)
            oid = Gio.bus_own_name_on_connection(
                self.bus,
                GNOME_BUS_NAME,
                Gio.BusNameOwnerFlags.NONE,
                self._on_gnome_acquired,
                self._on_gnome_lost,
            )
            self.owner_ids.append(oid)

    def _on_kde_acquired(self, conn, name):
        self.kde_owned = True
        print(f"[VirtualBrightness] Acquired {name} (initial={self.percent}%)", flush=True)

    def _on_kde_lost(self, conn, name):
        self.kde_owned = False
        print(
            f"[VirtualBrightness] Could not acquire {name} (already owned by active desktop service).",
            flush=True,
        )

    def _on_gnome_acquired(self, conn, name):
        self.gnome_owned = True
        print(f"[VirtualBrightness] Acquired {name} (initial={self.percent}%)", flush=True)

    def _on_gnome_lost(self, conn, name):
        self.gnome_owned = False
        print(
            f"[VirtualBrightness] Could not acquire {name} (already owned by active desktop service).",
            flush=True,
        )

    def stop(self):
        for oid in self.owner_ids:
            Gio.bus_unown_name(oid)
        self.owner_ids.clear()
        for rid in self.reg_ids:
            self.bus.unregister_object(rid)
        self.reg_ids.clear()


def main():
    parser = argparse.ArgumentParser(description="WayPlank Virtual D-Bus Brightness Tester")
    parser.add_argument("--kde", action="store_true", help="Register KDE Solid.PowerManagement only")
    parser.add_argument("--gnome", action="store_true", help="Register GNOME SettingsDaemon.Power only")
    parser.add_argument("--initial", type=int, default=80, help="Initial brightness percentage (0..100)")
    parser.add_argument("--pulse", action="store_true", help="Simulate external brightness key changes every 5s")
    args = parser.parse_args()

    enable_kde = args.kde or (not args.kde and not args.gnome)
    enable_gnome = args.gnome or (not args.kde and not args.gnome)

    svc = VirtualBrightnessService(args.initial, enable_kde, enable_gnome)
    svc.start()

    loop = GLib.MainLoop()

    if args.pulse:
        steps = [30, 60, 90, 50]
        idx = [0]

        def _pulse_tick():
            val = steps[idx[0] % len(steps)]
            idx[0] += 1
            svc.set_percent(val, "external --pulse", emit_signals=True)
            return True

        GLib.timeout_add_seconds(5, _pulse_tick)

    def _handle_sig(*_):
        print("\n[VirtualBrightness] Unregistering from session D-Bus...", flush=True)
        svc.stop()
        loop.quit()

    signal.signal(signal.SIGINT, _handle_sig)
    signal.signal(signal.SIGTERM, _handle_sig)

    print("[VirtualBrightness] Ready. Restart WayPlank (`wayplank -r`) to detect virtual display. Ctrl+C to exit.", flush=True)
    loop.run()


if __name__ == "__main__":
    main()
