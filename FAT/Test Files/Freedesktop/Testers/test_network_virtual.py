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
WayPlank Virtual Network & Multi-Interface Tester (FreeBSD & Linux)

Verifies WayPlank's Network Docklet (FAT 6.13 / [P3-06]):
  - Default mode (no sudo): prints live OS network interface table & RX/TX rates
    every 1s alongside WayPlank's Network tooltip.
  - `--fake-nic` (sudo): creates a temporary kernel virtual Ethernet interface
    (`epair` pair on FreeBSD, `dummy` NIC on Linux) with RFC 5737 test IP
    `198.51.100.10/24`, generates live packet traffic across it, and destroys
    it 100% cleanly on Ctrl+C (zero persistent VM changes).
  - `--toggle-link` (with `--fake-nic`): cycles the virtual NIC UP/DOWN every 6s
    to verify live interface add/remove/priority switching in WayPlank.

Usage:
    python3 test_network_virtual.py                 # Live telemetry monitor (no sudo)
    sudo python3 test_network_virtual.py --fake-nic # Virtual NIC + live traffic
    sudo python3 test_network_virtual.py --fake-nic --toggle-link
"""

import argparse
import os
import platform
import re
import signal
import socket
import subprocess
import sys
import time

IS_FREEBSD = platform.system() == "FreeBSD"
C_ENV = dict(os.environ, LC_ALL="C")


def run_cmd(args):
    return subprocess.run(args, env=C_ENV, text=True, capture_output=True)


def list_interfaces_summary():
    if IS_FREEBSD:
        r = run_cmd(["ifconfig", "-a"])
        if r.returncode != 0:
            return []
        out = []
        cur = None
        state = "DOWN"
        ipv4 = "-"
        for line in r.stdout.splitlines():
            m = re.match(r"^([a-zA-Z0-9_.-]+): flags=\d+<([^>]*)>", line)
            if m:
                if cur and cur != "lo0":
                    out.append((cur, state, ipv4))
                cur = m.group(1)
                flags = m.group(2)
                state = "UP" if ("UP" in flags and "RUNNING" in flags) else "DOWN"
                ipv4 = "-"
            elif cur:
                mi = re.search(r"^\s+inet\s+(\d+\.\d+\.\d+\.\d+)", line)
                if mi and ipv4 == "-":
                    ipv4 = mi.group(1)
        if cur and cur != "lo0":
            out.append((cur, state, ipv4))
        return out
    else:
        r = run_cmd(["ip", "-o", "-4", "addr", "show"])
        out = []
        if r.returncode == 0:
            for line in r.stdout.splitlines():
                parts = line.split()
                if len(parts) >= 4 and parts[1] != "lo":
                    out.append((parts[1], "UP", parts[3].split("/")[0]))
        return out


def main():
    parser = argparse.ArgumentParser(description="WayPlank Virtual Network Tester (FreeBSD & Linux)")
    parser.add_argument("--fake-nic", action="store_true", help="Create a temporary virtual NIC (requires root/sudo)")
    parser.add_argument("--toggle-link", action="store_true", help="Cycle virtual NIC UP/DOWN every 6s (requires --fake-nic)")
    args = parser.parse_args()

    created_ifaces = []
    primary_fake = None
    peer_ip = None

    def cleanup(*_):
        print("\n[VirtualNet] Cleaning up temporary virtual interfaces...", flush=True)
        for iface in created_ifaces:
            if IS_FREEBSD:
                run_cmd(["ifconfig", iface, "destroy"])
            else:
                run_cmd(["ip", "link", "del", iface])
            print(f"[VirtualNet] Destroyed virtual NIC '{iface}'", flush=True)
        sys.exit(0)

    signal.signal(signal.SIGINT, cleanup)
    signal.signal(signal.SIGTERM, cleanup)

    if args.fake_nic:
        if os.geteuid() != 0:
            print("[VirtualNet] ERROR: --fake-nic requires root (run with sudo).", file=sys.stderr)
            return 1
        if IS_FREEBSD:
            r = run_cmd(["ifconfig", "epair", "create"])
            if r.returncode != 0:
                print(f"[VirtualNet] ERROR: ifconfig epair create failed: {r.stderr.strip()}", file=sys.stderr)
                return 1
            ep_a = r.stdout.strip()
            ep_b = ep_a[:-1] + "b" if ep_a.endswith("a") else ep_a
            created_ifaces.append(ep_a)  # destroying epairXa destroys epairXb automatically
            run_cmd(["ifconfig", ep_a, "inet", "198.51.100.10/24", "up"])
            run_cmd(["ifconfig", ep_b, "inet", "198.51.100.11/24", "up"])
            primary_fake = ep_a
            peer_ip = "198.51.100.11"
            print(f"[VirtualNet] Created FreeBSD virtual NIC pair {ep_a} (198.51.100.10) <-> {ep_b} (198.51.100.11)", flush=True)
        else:
            nic = "wayplank0"
            r = run_cmd(["ip", "link", "add", nic, "type", "dummy"])
            if r.returncode != 0:
                print(f"[VirtualNet] ERROR: ip link add dummy failed: {r.stderr.strip()}", file=sys.stderr)
                return 1
            created_ifaces.append(nic)
            run_cmd(["ip", "addr", "add", "198.51.100.10/24", "dev", nic])
            run_cmd(["ip", "link", "set", nic, "up"])
            primary_fake = nic
            peer_ip = "198.51.100.10"
            print(f"[VirtualNet] Created Linux dummy NIC {nic} (198.51.100.10/24)", flush=True)

    print("[VirtualNet] Monitoring active interfaces (Ctrl+C to stop & clean up)...", flush=True)
    link_up = True
    last_toggle = time.monotonic()
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)

    while True:
        now = time.monotonic()
        if primary_fake and args.toggle_link and (now - last_toggle) >= 6.0:
            link_up = not link_up
            last_toggle = now
            if IS_FREEBSD:
                run_cmd(["ifconfig", primary_fake, "up" if link_up else "down"])
            else:
                run_cmd(["ip", "link", "set", primary_fake, "up" if link_up else "down"])
            print(f"[VirtualNet] Toggled {primary_fake} -> {'UP' if link_up else 'DOWN'}", flush=True)

        if peer_ip and link_up:
            try:
                sock.sendto(b"wayplank-fat-net-probe" * 32, (peer_ip, 59999))
            except OSError:
                pass

        ifaces = list_interfaces_summary()
        summary = " | ".join(f"{n}:{st}({ip})" for n, st, ip in ifaces) or "(no active non-loopback NIC)"
        print(f"[VirtualNet] {summary}", flush=True)
        time.sleep(1.5)


if __name__ == "__main__":
    sys.exit(main())
