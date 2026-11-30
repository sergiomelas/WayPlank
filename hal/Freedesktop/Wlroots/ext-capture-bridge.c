//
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

/*
 * Single-window screenshots for the window preview cards through
 * ext-foreign-toplevel-list-v1 + ext-image-capture-source-v1 + ext-image-copy-capture-v1
 * (labwc >= 0.20, niri-git, ...). Everything runs on the GDK Wayland connection and
 * main loop, like wlr-toplevel-bridge.c.
 */

#define _GNU_SOURCE
#include "ext-capture-bridge.h"
#include "wlr-toplevel-bridge.h"
#include "ext-foreign-toplevel-list-v1-client-protocol.h"
#include "ext-image-capture-source-v1-client-protocol.h"
#include "ext-image-copy-capture-v1-client-protocol.h"

#include <gdk/gdk.h>
#ifdef GDK_WINDOWING_WAYLAND
#include <gdk/gdkwayland.h>
#endif
#include <cairo.h>
#include <wayland-client.h>
#include <sys/mman.h>
#include <unistd.h>
#include <string.h>

#define CAPTURE_TIMEOUT_SECONDS 3

typedef struct {
    struct ext_foreign_toplevel_handle_v1 *handle;
    char *title;
    char *app_id;
} ExtToplevel;

typedef struct {
    guint id;
    gint max_w;
    gint max_h;
    struct ext_image_capture_source_v1 *source;
    struct ext_image_copy_capture_session_v1 *session;
    struct ext_image_copy_capture_frame_v1 *frame;
    struct wl_buffer *buffer;
    void *data;
    size_t size;
    uint32_t width;
    uint32_t height;
    gboolean have_argb;
    gboolean have_xrgb;
    gboolean have_abgr;
    gboolean have_xbgr;
    uint32_t format;
    guint timeout_id;
} CaptureRequest;

static struct wl_display *display = NULL;
static struct wl_registry *registry = NULL;
static struct ext_foreign_toplevel_list_v1 *toplevel_list = NULL;
static struct ext_image_copy_capture_manager_v1 *copy_manager = NULL;
static struct ext_foreign_toplevel_image_capture_source_manager_v1 *source_manager = NULL;
static struct wl_shm *shm = NULL;
static GList *toplevels = NULL; /* ExtToplevel, in creation order */
static GList *requests = NULL;  /* CaptureRequest */
static ExtCaptureReadyCallback ready_cb = NULL;
static guint next_request_id = 0;
static gboolean initialized = FALSE;

/* ---- ext-foreign-toplevel-list ---- */

static void
toplevel_handle_closed (void *data, struct ext_foreign_toplevel_handle_v1 *handle)
{
    ExtToplevel *t = data;
    toplevels = g_list_remove (toplevels, t);
    g_free (t->title);
    g_free (t->app_id);
    g_free (t);
    ext_foreign_toplevel_handle_v1_destroy (handle);
}

static void
toplevel_handle_done (void *data, struct ext_foreign_toplevel_handle_v1 *handle)
{
    (void)data; (void)handle;
}

static void
toplevel_handle_title (void *data, struct ext_foreign_toplevel_handle_v1 *handle, const char *title)
{
    (void)handle;
    ExtToplevel *t = data;
    g_free (t->title);
    t->title = g_strdup (title ? title : "");
}

static void
toplevel_handle_app_id (void *data, struct ext_foreign_toplevel_handle_v1 *handle, const char *app_id)
{
    (void)handle;
    ExtToplevel *t = data;
    g_free (t->app_id);
    t->app_id = g_strdup (app_id ? app_id : "");
}

static void
toplevel_handle_identifier (void *data, struct ext_foreign_toplevel_handle_v1 *handle, const char *identifier)
{
    (void)data; (void)handle; (void)identifier;
}

static const struct ext_foreign_toplevel_handle_v1_listener toplevel_handle_listener = {
    .closed = toplevel_handle_closed,
    .done = toplevel_handle_done,
    .title = toplevel_handle_title,
    .app_id = toplevel_handle_app_id,
    .identifier = toplevel_handle_identifier,
};

static void
toplevel_list_toplevel (void *data, struct ext_foreign_toplevel_list_v1 *list,
                        struct ext_foreign_toplevel_handle_v1 *handle)
{
    (void)data; (void)list;
    ExtToplevel *t = g_new0 (ExtToplevel, 1);
    t->handle = handle;
    t->title = g_strdup ("");
    t->app_id = g_strdup ("");
    toplevels = g_list_append (toplevels, t);
    ext_foreign_toplevel_handle_v1_add_listener (handle, &toplevel_handle_listener, t);
}

static void
toplevel_list_finished (void *data, struct ext_foreign_toplevel_list_v1 *list)
{
    (void)data;
    ext_foreign_toplevel_list_v1_destroy (list);
    if (toplevel_list == list)
        toplevel_list = NULL;
}

static const struct ext_foreign_toplevel_list_v1_listener toplevel_list_listener = {
    .toplevel = toplevel_list_toplevel,
    .finished = toplevel_list_finished,
};

/* ---- capture requests ---- */

static void
finish_request (CaptureRequest *req, GdkPixbuf *pixbuf)
{
    requests = g_list_remove (requests, req);
    if (req->timeout_id)
        g_source_remove (req->timeout_id);
    if (req->frame)
        ext_image_copy_capture_frame_v1_destroy (req->frame);
    if (req->session)
        ext_image_copy_capture_session_v1_destroy (req->session);
    if (req->source)
        ext_image_capture_source_v1_destroy (req->source);
    if (req->buffer)
        wl_buffer_destroy (req->buffer);
    if (req->data)
        munmap (req->data, req->size);
    if (display)
        wl_display_flush (display);

    if (ready_cb)
        ready_cb (req->id, pixbuf);
    g_free (req);
}

static gboolean
request_timeout (gpointer data)
{
    CaptureRequest *req = data;
    req->timeout_id = 0;
    finish_request (req, NULL);
    return G_SOURCE_REMOVE;
}

static GdkPixbuf *
pixbuf_from_buffer (CaptureRequest *req)
{
    int stride = (int) req->width * 4;
    GdkPixbuf *full = NULL;
    if (req->format == WL_SHM_FORMAT_ARGB8888 || req->format == WL_SHM_FORMAT_XRGB8888) {
        /* little-endian ARGB/XRGB is exactly cairo's ARGB32/RGB24 */
        cairo_format_t fmt = (req->format == WL_SHM_FORMAT_ARGB8888) ? CAIRO_FORMAT_ARGB32 : CAIRO_FORMAT_RGB24;
        cairo_surface_t *surface = cairo_image_surface_create_for_data (req->data, fmt,
            (int) req->width, (int) req->height, stride);
        full = gdk_pixbuf_get_from_surface (surface, 0, 0, (int) req->width, (int) req->height);
        cairo_surface_destroy (surface);
    } else {
        /* little-endian ABGR/XBGR is R,G,B,A in memory, i.e. the pixbuf byte order */
        full = gdk_pixbuf_new (GDK_COLORSPACE_RGB, TRUE, 8, (int) req->width, (int) req->height);
        if (full) {
            guchar *dst = gdk_pixbuf_get_pixels (full);
            int dst_stride = gdk_pixbuf_get_rowstride (full);
            gboolean opaque = (req->format == WL_SHM_FORMAT_XBGR8888);
            for (uint32_t y = 0; y < req->height; y++) {
                const guchar *s = (const guchar *) req->data + (size_t) y * stride;
                guchar *d = dst + (size_t) y * dst_stride;
                memcpy (d, s, (size_t) req->width * 4);
                if (opaque)
                    for (uint32_t x = 0; x < req->width; x++)
                        d[x * 4 + 3] = 0xff;
            }
        }
    }
    if (!full)
        return NULL;

    double scale = MIN ((double) req->max_w / req->width, (double) req->max_h / req->height);
    if (scale >= 1.0 || req->max_w <= 0 || req->max_h <= 0)
        return full;
    int w = MAX (1, (int) (req->width * scale));
    int h = MAX (1, (int) (req->height * scale));
    GdkPixbuf *scaled = gdk_pixbuf_scale_simple (full, w, h, GDK_INTERP_BILINEAR);
    g_object_unref (full);
    return scaled;
}

static void
frame_transform (void *data, struct ext_image_copy_capture_frame_v1 *frame, uint32_t transform)
{
    (void)data; (void)frame; (void)transform;
}

static void
frame_damage (void *data, struct ext_image_copy_capture_frame_v1 *frame,
              int32_t x, int32_t y, int32_t width, int32_t height)
{
    (void)data; (void)frame; (void)x; (void)y; (void)width; (void)height;
}

static void
frame_presentation_time (void *data, struct ext_image_copy_capture_frame_v1 *frame,
                         uint32_t tv_sec_hi, uint32_t tv_sec_lo, uint32_t tv_nsec)
{
    (void)data; (void)frame; (void)tv_sec_hi; (void)tv_sec_lo; (void)tv_nsec;
}

static void
frame_ready (void *data, struct ext_image_copy_capture_frame_v1 *frame)
{
    (void)frame;
    CaptureRequest *req = data;
    GdkPixbuf *pixbuf = pixbuf_from_buffer (req);
    finish_request (req, pixbuf);
    if (pixbuf)
        g_object_unref (pixbuf);
}

static void
frame_failed (void *data, struct ext_image_copy_capture_frame_v1 *frame, uint32_t reason)
{
    (void)frame;
    g_debug ("ext-capture: frame failed (reason %u)", reason);
    finish_request ((CaptureRequest *) data, NULL);
}

static const struct ext_image_copy_capture_frame_v1_listener frame_listener = {
    .transform = frame_transform,
    .damage = frame_damage,
    .presentation_time = frame_presentation_time,
    .ready = frame_ready,
    .failed = frame_failed,
};

static gboolean
start_frame (CaptureRequest *req)
{
    if (req->width == 0 || req->height == 0)
        return FALSE;
    if (req->have_xrgb)
        req->format = WL_SHM_FORMAT_XRGB8888;
    else if (req->have_argb)
        req->format = WL_SHM_FORMAT_ARGB8888;
    else if (req->have_xbgr)
        req->format = WL_SHM_FORMAT_XBGR8888;
    else if (req->have_abgr)
        req->format = WL_SHM_FORMAT_ABGR8888;
    else
        return FALSE;
    int stride = (int) req->width * 4;
    req->size = (size_t) stride * req->height;

    int fd = memfd_create ("wayplank-window-capture", MFD_CLOEXEC);
    if (fd < 0)
        return FALSE;
    if (ftruncate (fd, (off_t) req->size) < 0) {
        close (fd);
        return FALSE;
    }
    req->data = mmap (NULL, req->size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (req->data == MAP_FAILED) {
        req->data = NULL;
        close (fd);
        return FALSE;
    }
    struct wl_shm_pool *pool = wl_shm_create_pool (shm, fd, (int32_t) req->size);
    req->buffer = wl_shm_pool_create_buffer (pool, 0, (int32_t) req->width, (int32_t) req->height,
        stride, req->format);
    wl_shm_pool_destroy (pool);
    close (fd);

    req->frame = ext_image_copy_capture_session_v1_create_frame (req->session);
    ext_image_copy_capture_frame_v1_add_listener (req->frame, &frame_listener, req);
    ext_image_copy_capture_frame_v1_attach_buffer (req->frame, req->buffer);
    ext_image_copy_capture_frame_v1_damage_buffer (req->frame, 0, 0, (int32_t) req->width, (int32_t) req->height);
    ext_image_copy_capture_frame_v1_capture (req->frame);
    wl_display_flush (display);
    return TRUE;
}

static void
session_buffer_size (void *data, struct ext_image_copy_capture_session_v1 *session, uint32_t width, uint32_t height)
{
    (void)session;
    CaptureRequest *req = data;
    req->width = width;
    req->height = height;
}

static void
session_shm_format (void *data, struct ext_image_copy_capture_session_v1 *session, uint32_t format)
{
    (void)session;
    CaptureRequest *req = data;
    if (format == WL_SHM_FORMAT_ARGB8888)
        req->have_argb = TRUE;
    else if (format == WL_SHM_FORMAT_XRGB8888)
        req->have_xrgb = TRUE;
    else if (format == WL_SHM_FORMAT_ABGR8888)
        req->have_abgr = TRUE;
    else if (format == WL_SHM_FORMAT_XBGR8888)
        req->have_xbgr = TRUE;
}

static void
session_dmabuf_device (void *data, struct ext_image_copy_capture_session_v1 *session, struct wl_array *device)
{
    (void)data; (void)session; (void)device;
}

static void
session_dmabuf_format (void *data, struct ext_image_copy_capture_session_v1 *session,
                       uint32_t format, struct wl_array *modifiers)
{
    (void)data; (void)session; (void)format; (void)modifiers;
}

static void
session_done (void *data, struct ext_image_copy_capture_session_v1 *session)
{
    (void)session;
    CaptureRequest *req = data;
    /* done is sent again when the constraints change; one frame is all a thumbnail needs */
    if (req->frame)
        return;
    if (!start_frame (req))
        finish_request (req, NULL);
}

static void
session_stopped (void *data, struct ext_image_copy_capture_session_v1 *session)
{
    (void)session;
    finish_request ((CaptureRequest *) data, NULL);
}

static const struct ext_image_copy_capture_session_v1_listener session_listener = {
    .buffer_size = session_buffer_size,
    .shm_format = session_shm_format,
    .dmabuf_device = session_dmabuf_device,
    .dmabuf_format = session_dmabuf_format,
    .done = session_done,
    .stopped = session_stopped,
};

/* Both toplevel lists are filled in the same creation order, so the n-th window with the
 * same app_id and title in the wlr list is the n-th such window in the ext list. */
static ExtToplevel *
find_toplevel (const gchar *app_id, const gchar *title, gint dup_index)
{
    gint seen = 0;
    ExtToplevel *only_app_match = NULL;
    gint app_matches = 0;
    for (GList *l = toplevels; l != NULL; l = l->next) {
        ExtToplevel *t = l->data;
        if (g_strcmp0 (t->app_id, app_id) != 0)
            continue;
        app_matches++;
        only_app_match = t;
        if (g_strcmp0 (t->title, title) == 0 && seen++ == dup_index)
            return t;
    }
    /* The title may be mid-update in one of the lists; a unique app_id is still unambiguous */
    return (app_matches == 1) ? only_app_match : NULL;
}

/* ---- registry ---- */

static void
registry_global (void *data, struct wl_registry *reg, uint32_t name, const char *interface, uint32_t version)
{
    (void)data; (void)version;
    if (strcmp (interface, ext_foreign_toplevel_list_v1_interface.name) == 0 && !toplevel_list) {
        toplevel_list = wl_registry_bind (reg, name, &ext_foreign_toplevel_list_v1_interface, 1);
        ext_foreign_toplevel_list_v1_add_listener (toplevel_list, &toplevel_list_listener, NULL);
    } else if (strcmp (interface, ext_image_copy_capture_manager_v1_interface.name) == 0 && !copy_manager) {
        copy_manager = wl_registry_bind (reg, name, &ext_image_copy_capture_manager_v1_interface, 1);
    } else if (strcmp (interface, ext_foreign_toplevel_image_capture_source_manager_v1_interface.name) == 0 && !source_manager) {
        source_manager = wl_registry_bind (reg, name, &ext_foreign_toplevel_image_capture_source_manager_v1_interface, 1);
    } else if (strcmp (interface, wl_shm_interface.name) == 0 && !shm) {
        shm = wl_registry_bind (reg, name, &wl_shm_interface, 1);
    }
}

static void
registry_global_remove (void *data, struct wl_registry *reg, uint32_t name)
{
    (void)data; (void)reg; (void)name;
}

static const struct wl_registry_listener registry_listener = {
    .global = registry_global,
    .global_remove = registry_global_remove,
};

/* ---- public API ---- */

gboolean
ext_capture_bridge_init (ExtCaptureReadyCallback callback)
{
    ready_cb = callback;
    if (initialized)
        return ext_capture_bridge_is_available ();
    initialized = TRUE;

#ifdef GDK_WINDOWING_WAYLAND
    GdkDisplay *gdk_display = gdk_display_get_default ();
    if (!gdk_display || !GDK_IS_WAYLAND_DISPLAY (gdk_display))
        return FALSE;
    display = gdk_wayland_display_get_wl_display (gdk_display);
    if (!display)
        return FALSE;
    registry = wl_display_get_registry (display);
    wl_registry_add_listener (registry, &registry_listener, NULL);
    /* First roundtrip binds the globals, the second delivers the initial toplevels */
    wl_display_roundtrip (display);
    wl_display_roundtrip (display);
    return ext_capture_bridge_is_available ();
#else
    return FALSE;
#endif
}

gboolean
ext_capture_bridge_is_available (void)
{
    return toplevel_list && copy_manager && source_manager && shm;
}

guint
ext_capture_bridge_request (const gchar *uuid, gint max_w, gint max_h)
{
    if (!ext_capture_bridge_is_available () || !uuid)
        return 0;

    gchar *app_id = NULL;
    gchar *title = NULL;
    gint dup_index = 0;
    if (!wlr_toplevel_bridge_get_match_info (uuid, &app_id, &title, &dup_index))
        return 0;
    ExtToplevel *t = find_toplevel (app_id, title, dup_index);
    g_free (app_id);
    g_free (title);
    if (!t)
        return 0;

    CaptureRequest *req = g_new0 (CaptureRequest, 1);
    req->id = ++next_request_id;
    if (req->id == 0)
        req->id = ++next_request_id;
    req->max_w = max_w;
    req->max_h = max_h;
    req->source = ext_foreign_toplevel_image_capture_source_manager_v1_create_source (source_manager, t->handle);
    req->session = ext_image_copy_capture_manager_v1_create_session (copy_manager, req->source, 0);
    ext_image_copy_capture_session_v1_add_listener (req->session, &session_listener, req);
    req->timeout_id = g_timeout_add_seconds (CAPTURE_TIMEOUT_SECONDS, request_timeout, req);
    requests = g_list_append (requests, req);
    wl_display_flush (display);
    return req->id;
}

void
ext_capture_bridge_cleanup (void)
{
    ready_cb = NULL;
    while (requests)
        finish_request (requests->data, NULL);
    for (GList *l = toplevels; l != NULL; l = l->next) {
        ExtToplevel *t = l->data;
        ext_foreign_toplevel_handle_v1_destroy (t->handle);
        g_free (t->title);
        g_free (t->app_id);
        g_free (t);
    }
    g_list_free (toplevels);
    toplevels = NULL;
    if (toplevel_list) {
        ext_foreign_toplevel_list_v1_destroy (toplevel_list);
        toplevel_list = NULL;
    }
    if (copy_manager) {
        ext_image_copy_capture_manager_v1_destroy (copy_manager);
        copy_manager = NULL;
    }
    if (source_manager) {
        ext_foreign_toplevel_image_capture_source_manager_v1_destroy (source_manager);
        source_manager = NULL;
    }
    if (shm) {
        wl_shm_destroy (shm);
        shm = NULL;
    }
    if (registry) {
        wl_registry_destroy (registry);
        registry = NULL;
    }
    display = NULL;
    initialized = FALSE;
}
