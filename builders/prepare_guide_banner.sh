#!/bin/sh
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
# Converts the single-source high-resolution GitHub banner PNG into a lightweight
# temporary JPEG for embedding in the HTML User Guide GResource (Issue #42),
# saving ~1.7 MB in Linux, FreeBSD, and Windows monolithic binaries.
#

set -e

SRC="$1"
DST="$2"
QUAL="${3:-20}"

if [ -z "$SRC" ] || [ -z "$DST" ] || [ ! -f "$SRC" ]; then
    exit 1
fi

rm -f "$DST"

# 1. ImageMagick 7 (magick)
if command -v magick >/dev/null 2>&1; then
    if magick "$SRC" -strip -resize '960x>' -quality "$QUAL" -sampling-factor 4:2:0 "$DST" 2>/dev/null && [ -s "$DST" ]; then
        exit 0
    fi
    rm -f "$DST"
fi

# 2. ImageMagick 6 (convert)
if command -v convert >/dev/null 2>&1; then
    if convert "$SRC" -strip -resize '960x>' -quality "$QUAL" -sampling-factor 4:2:0 "$DST" 2>/dev/null && [ -s "$DST" ]; then
        exit 0
    fi
    rm -f "$DST"
fi

# 3. Zero-extra-dependency fallback via GdkPixbuf (always installed on Linux/FreeBSD build hosts)
if command -v python3 >/dev/null 2>&1; then
    if python3 - "$SRC" "$DST" "$QUAL" <<'PY' 2>/dev/null
import ctypes, sys

src = sys.argv[1].encode("utf-8")
dst = sys.argv[2].encode("utf-8")
qual = sys.argv[3].encode("utf-8")

lib = None
for name in ("libgdk_pixbuf-2.0.so.0", "libgdk_pixbuf-2.0.so"):
    try:
        lib = ctypes.CDLL(name)
        break
    except OSError:
        continue
if lib is None:
    sys.exit(1)

gobj = None
for name in ("libgobject-2.0.so.0", "libgobject-2.0.so"):
    try:
        gobj = ctypes.CDLL(name)
        break
    except OSError:
        continue

lib.gdk_pixbuf_new_from_file_at_scale.argtypes = [ctypes.c_char_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_void_p]
lib.gdk_pixbuf_new_from_file_at_scale.restype = ctypes.c_void_p
lib.gdk_pixbuf_savev.argtypes = [
    ctypes.c_void_p,
    ctypes.c_char_p,
    ctypes.c_char_p,
    ctypes.POINTER(ctypes.c_char_p),
    ctypes.POINTER(ctypes.c_char_p),
    ctypes.c_void_p,
]
lib.gdk_pixbuf_savev.restype = ctypes.c_int

pb = lib.gdk_pixbuf_new_from_file_at_scale(src, 960, 960, 1, None)
if not pb:
    sys.exit(1)

keys = (ctypes.c_char_p * 2)(b"quality", None)
vals = (ctypes.c_char_p * 2)(qual, None)
ok = lib.gdk_pixbuf_savev(pb, dst, b"jpeg", keys, vals, None)
if gobj is not None:
    gobj.g_object_unref.argtypes = [ctypes.c_void_p]
    gobj.g_object_unref(pb)
sys.exit(0 if ok else 1)
PY
    then
        if [ -s "$DST" ]; then
            exit 0
        fi
    fi
    rm -f "$DST"
fi

exit 1
