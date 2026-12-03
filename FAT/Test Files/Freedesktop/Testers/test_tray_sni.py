#!/usr/bin/env python3
#
#  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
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
# ==============================================================================
# WayPlank ISA-88 FAT 6.21 — Freedesktop System Tray (SNI + DBusMenu) Tester
# ==============================================================================
# Registers 2 (or --count N) StatusNotifierItem tray icons with DBusMenu menus
# using icon names whose active themes typically ship only "*-symbolic" icons
# (e.g. "camera-disabled", "night-light"), verifying:
#   1. Symbolic icon fallback (<name> -> <name>-symbolic) in TrayDockItem.vala
#   2. Dedicated rightmost [Tray] zone, compact scaled slots & drag-to-reorder
#   3. Expanded tray persistence in Click-to-Expand mode across tray menus and
#      new windows until "«|" is clicked
#   4. Clean NeedsAttention promotion (--attention) and zero-CRITICAL teardown
# ==============================================================================

import argparse
import signal
import sys

import gi

gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib


SNI_XML = """<node>
  <interface name="org.kde.StatusNotifierItem">
    <property name="Category" type="s" access="read"/>
    <property name="Id" type="s" access="read"/>
    <property name="Title" type="s" access="read"/>
    <property name="Status" type="s" access="read"/>
    <property name="IconName" type="s" access="read"/>
    <property name="AttentionIconName" type="s" access="read"/>
    <property name="ItemIsMenu" type="b" access="read"/>
    <property name="Menu" type="o" access="read"/>
    <method name="Activate">
      <arg name="x" type="i" direction="in"/>
      <arg name="y" type="i" direction="in"/>
    </method>
    <method name="SecondaryActivate">
      <arg name="x" type="i" direction="in"/>
      <arg name="y" type="i" direction="in"/>
    </method>
    <method name="Scroll">
      <arg name="delta" type="i" direction="in"/>
      <arg name="orientation" type="s" direction="in"/>
    </method>
    <signal name="NewIcon"/>
    <signal name="NewStatus">
      <arg name="status" type="s"/>
    </signal>
  </interface>
</node>"""

MENU_XML = """<node>
  <interface name="com.canonical.dbusmenu">
    <method name="AboutToShow">
      <arg name="id" type="i" direction="in"/>
      <arg name="needUpdate" type="b" direction="out"/>
    </method>
    <method name="GetLayout">
      <arg name="parentId" type="i" direction="in"/>
      <arg name="recursionDepth" type="i" direction="in"/>
      <arg name="propertyNames" type="as" direction="in"/>
      <arg name="revision" type="u" direction="out"/>
      <arg name="layout" type="(ia{sv}av)" direction="out"/>
    </method>
    <method name="Event">
      <arg name="id" type="i" direction="in"/>
      <arg name="eventId" type="s" direction="in"/>
      <arg name="data" type="v" direction="in"/>
      <arg name="timestamp" type="u" direction="in"/>
    </method>
  </interface>
</node>"""

DEFAULT_ITEMS = [
    ("camera-disabled", "FAT Tray 1 (camera-disabled)"),
    ("night-light", "FAT Tray 2 (night-light)"),
    ("rotation-locked", "FAT Tray 3 (rotation-locked)"),
    ("touchpad-disabled", "FAT Tray 4 (touchpad-disabled)"),
]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="WayPlank FAT 6.21 StatusNotifierItem + DBusMenu tester"
    )
    parser.add_argument(
        "--count",
        type=int,
        default=2,
        choices=(1, 2, 3, 4),
        help="Number of SNI tray icons to register (default: 2)",
    )
    parser.add_argument(
        "--attention",
        action="store_true",
        help="Mark the last registered tray icon as NeedsAttention",
    )
    args = parser.parse_args()

    bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
    sni_iface = Gio.DBusNodeInfo.new_for_xml(SNI_XML).interfaces[0]
    menu_iface = Gio.DBusNodeInfo.new_for_xml(MENU_XML).interfaces[0]

    for idx in range(args.count):
        icon, title = DEFAULT_ITEMS[idx]
        sni_path = f"/WayPlankFatTray{idx + 1}"
        menu_path = f"/WayPlankFatMenu{idx + 1}"
        is_attention = args.attention and (idx == args.count - 1)
        status = "NeedsAttention" if is_attention else "Active"

        props = {
            "Category": GLib.Variant("s", "ApplicationStatus"),
            "Id": GLib.Variant("s", f"wayplank-fat-tray-{idx + 1}"),
            "Title": GLib.Variant("s", title),
            "Status": GLib.Variant("s", status),
            "IconName": GLib.Variant("s", icon),
            "AttentionIconName": GLib.Variant("s", icon),
            "ItemIsMenu": GLib.Variant("b", False),
            "Menu": GLib.Variant("o", menu_path),
        }

        def make_sni_handler(label: str):
            def on_sni_call(_c, _s, _p, _i, method, params, inv):
                print(f"[SNI] {label}: {method}{params.unpack()}")
                inv.return_value(None)

            return on_sni_call

        def make_prop_getter(prop_map: dict):
            def on_get_prop(_c, _s, _p, _i, prop_name):
                return prop_map.get(prop_name)

            return on_get_prop

        def make_menu_handler(label: str):
            def on_menu_call(_c, _s, _p, _i, method, params, inv):
                if method == "AboutToShow":
                    inv.return_value(GLib.Variant("(b)", (False,)))
                elif method == "GetLayout":
                    action = GLib.Variant(
                        "(ia{sv}av)",
                        (
                            1,
                            {
                                "label": GLib.Variant("s", f"Test Action ({label})"),
                                "enabled": GLib.Variant("b", True),
                                "visible": GLib.Variant("b", True),
                            },
                            [],
                        ),
                    )
                    root = GLib.Variant(
                        "(ia{sv}av)", (0, {}, [GLib.Variant("v", action)])
                    )
                    inv.return_value(GLib.Variant("(u(ia{sv}av))", (1, root)))
                else:
                    print(f"[DBusMenu] {label}: Event{params.unpack()}")
                    inv.return_value(None)

            return on_menu_call

        bus.register_object(
            sni_path,
            sni_iface,
            make_sni_handler(title),
            make_prop_getter(props),
            None,
        )
        bus.register_object(
            menu_path, menu_iface, make_menu_handler(title), None, None
        )
        bus.call_sync(
            "org.kde.StatusNotifierWatcher",
            "/StatusNotifierWatcher",
            "org.kde.StatusNotifierWatcher",
            "RegisterStatusNotifierItem",
            GLib.Variant("(s)", (sni_path,)),
            None,
            Gio.DBusCallFlags.NONE,
            2000,
            None,
        )
        print(f"  + Registered {title} (IconName='{icon}', Status='{status}')")

    loop = GLib.MainLoop()

    def on_signal(_sig, _frame):
        print("\nExiting and unregistering test SNI tray icons...")
        loop.quit()

    signal.signal(signal.SIGINT, on_signal)
    signal.signal(signal.SIGTERM, on_signal)

    print("\nFAT 6.21 Quick Checklist:")
    print("  1. Verify real symbolic icons render (not placeholders).")
    print("  2. Click '>|' to expand [Tray] (with Click to Expand = ON).")
    print("  3. Right-click -> Esc / click outside / Test Action: [Tray] stays open.")
    print("  4. Open a new window: [Tray] stays open until '<|' is clicked.")
    print("  5. Drag icons inside [Tray] to reorder; press Ctrl+C to remove cleanly.")
    loop.run()
    return 0


if __name__ == "__main__":
    sys.exit(main())
