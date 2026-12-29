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
WayPlank Virtual Audio Sink Tester (FreeBSD & Linux — PulseAudio / PipeWire)

Creates an isolated virtual PulseAudio/PipeWire null sink (`wayplank_fat_sink`)
strictly in userspace (zero system/kernel modifications), optionally sets it as
default sink, monitors live Volume/Mute changes triggered from WayPlank's Volume
Docklet (FAT 6.16), and restores the original default sink + unloads the virtual
sink cleanly on Ctrl+C.

Usage:
    python3 test_audio_virtual.py              # Create virtual sink & monitor live
    python3 test_audio_virtual.py --pulse      # Also cycle volume/mute every 4s
    python3 test_audio_virtual.py --no-default # Keep current default sink, monitor only
"""

import argparse
import os
import re
import signal
import subprocess
import sys
import time

SINK_NAME = "wayplank_fat_sink"
C_ENV = dict(os.environ, LC_ALL="C")


def run_cmd(args):
    return subprocess.run(args, env=C_ENV, text=True, capture_output=True)


def get_default_sink():
    r = run_cmd(["pactl", "get-default-sink"])
    return r.stdout.strip() if r.returncode == 0 else ""


def get_sink_state(target):
    r_vol = run_cmd(["pactl", "get-sink-volume", target])
    r_mut = run_cmd(["pactl", "get-sink-mute", target])
    vol = -1
    if r_vol.returncode == 0:
        m = re.search(r"(\d+)%", r_vol.stdout)
        if m:
            vol = int(m.group(1))
    muted = False
    if r_mut.returncode == 0:
        muted = "yes" in r_mut.stdout.lower()
    return vol, muted


def main():
    parser = argparse.ArgumentParser(description="WayPlank Virtual Audio Sink Tester")
    parser.add_argument("--pulse", action="store_true", help="Cycle volume/mute every 4s to test live docklet updates")
    parser.add_argument("--no-default", action="store_true", help="Do not switch default sink to the virtual sink")
    args = parser.parse_args()

    check = run_cmd(["pactl", "info"])
    if check.returncode != 0:
        print(f"[VirtualAudio] ERROR: pactl could not reach PulseAudio/PipeWire: {check.stderr.strip()}", file=sys.stderr)
        return 1

    prev_default = get_default_sink()
    mod_id = None
    target_sink = "@DEFAULT_SINK@"

    def cleanup(*_):
        print("\n[VirtualAudio] Cleaning up virtual audio sink...", flush=True)
        if prev_default and not args.no_default:
            run_cmd(["pactl", "set-default-sink", prev_default])
            print(f"[VirtualAudio] Restored default sink: {prev_default}", flush=True)
        if mod_id:
            run_cmd(["pactl", "unload-module", mod_id])
            print(f"[VirtualAudio] Unloaded module-null-sink id={mod_id}", flush=True)
        sys.exit(0)

    signal.signal(signal.SIGINT, cleanup)
    signal.signal(signal.SIGTERM, cleanup)

    load = run_cmd([
        "pactl", "load-module", "module-null-sink",
        f"sink_name={SINK_NAME}",
        "sink_properties=device.description=WayPlank-Virtual-Audio",
    ])
    if load.returncode != 0:
        print(f"[VirtualAudio] ERROR: failed to load module-null-sink: {load.stderr.strip()}", file=sys.stderr)
        return 1
    mod_id = load.stdout.strip()
    print(f"[VirtualAudio] Loaded virtual sink '{SINK_NAME}' (module id={mod_id})", flush=True)

    if not args.no_default:
        run_cmd(["pactl", "set-default-sink", SINK_NAME])
        target_sink = SINK_NAME
        print(f"[VirtualAudio] Set default sink -> '{SINK_NAME}' (previous: '{prev_default}')", flush=True)
        run_cmd(["pactl", "set-sink-mute", SINK_NAME, "0"])
        run_cmd(["pactl", "set-sink-volume", SINK_NAME, "65%"])

    print("[VirtualAudio] Ready! Scroll/click WayPlank Volume docklet (or open pavucontrol-qt). Ctrl+C to restore.", flush=True)

    pulse_steps = [(30, False), (75, False), (100, False), (75, True), (55, False)]
    pulse_idx = 0
    last_pulse = time.monotonic()
    last_state = None

    while True:
        now = time.monotonic()
        if args.pulse and (now - last_pulse) >= 4.0:
            pct, mute = pulse_steps[pulse_idx % len(pulse_steps)]
            pulse_idx += 1
            last_pulse = now
            run_cmd(["pactl", "set-sink-mute", target_sink, "1" if mute else "0"])
            run_cmd(["pactl", "set-sink-volume", target_sink, f"{pct}%"])
            print(f"[VirtualAudio] --pulse applied -> {pct}% muted={mute}", flush=True)

        state = get_sink_state(target_sink)
        if state != last_state:
            vol, muted = state
            bar_len = max(0, min(20, vol // 5))
            bar = "#" * bar_len + "-" * (20 - bar_len)
            tag = "MUTED" if muted else "ACTIVE"
            print(f"[VirtualAudio] [{bar}] {vol:3d}%  [{tag}]", flush=True)
            last_state = state

        time.sleep(0.5)


if __name__ == "__main__":
    sys.exit(main())
