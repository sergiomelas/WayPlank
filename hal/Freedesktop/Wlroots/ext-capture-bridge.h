//
//  Copyright (C) 2026-2027 Sergio Melas
//  Copyright (C) 2026 sfs
//
//  This file is part of WayPlank.
//
//  WayPlank is free software: you can redistribute it and/or modify
//  it under the terms of the GNU General Public License as published by
//  the Free Software Foundation, either version 3 of the License, or
//  (at your option) any later version.
//
//  WayPlank is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program.  If not, see <http://www.gnu.org/licenses/>.
//

#ifndef EXT_CAPTURE_BRIDGE_H
#define EXT_CAPTURE_BRIDGE_H

#include <glib.h>
#include <gdk-pixbuf/gdk-pixbuf.h>

G_BEGIN_DECLS

/* Called once per request; pixbuf is NULL when the capture failed (caller does not own it). */
typedef void (*ExtCaptureReadyCallback) (guint request_id, GdkPixbuf *pixbuf);

/* Binds ext-foreign-toplevel-list + ext-image-copy-capture on the GDK Wayland connection. */
gboolean ext_capture_bridge_init (ExtCaptureReadyCallback callback);
/* TRUE when the compositor can capture single windows (e.g. labwc >= 0.20, niri-git). */
gboolean ext_capture_bridge_is_available (void);
/* Starts capturing the window with this wlr-toplevel-bridge uuid, scaled to fit max_w x max_h.
 * Returns a request id (> 0), or 0 when the window cannot be captured. */
guint ext_capture_bridge_request (const gchar *uuid, gint max_w, gint max_h);
void ext_capture_bridge_cleanup (void);

G_END_DECLS

#endif /* EXT_CAPTURE_BRIDGE_H */
