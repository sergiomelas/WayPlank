//
//  Copyright (C) 2026-2027 Sergio Melas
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

#include "wlr-toplevel-bridge.h"
#include "wlr-foreign-toplevel-management-client-protocol.h"

#include <gdk/gdk.h>
#ifdef GDK_WINDOWING_WAYLAND
#include <gdk/gdkwayland.h>
#endif
#include <wayland-client.h>
#include <string.h>
#include <stdlib.h>

typedef struct {
    uint32_t id;
    char uuid[32];
    struct zwlr_foreign_toplevel_handle_v1 *handle;
    char *title;
    char *app_id;
    gboolean minimized;
    gboolean active;
    gboolean maximized;
    gboolean fullscreen;
    gboolean has_parent;
    gboolean dirty_state;
    gboolean dirty_title;
    int minimized_sequence;
    GPtrArray *outputs; /* struct wl_output * entered (output_enter/leave) */
} WlrToplevel;

static struct wl_display *wl_display_conn = NULL;
static struct wl_registry *wl_registry_obj = NULL;
static struct zwlr_foreign_toplevel_manager_v1 *toplevel_manager = NULL;
static struct wl_seat *default_seat = NULL;
static uint32_t default_seat_name = 0;
static WlrStateChangedCallback state_changed_cb = NULL;
static guint state_debounce_timer_id = 0;
static guint title_debounce_timer_id = 0;

static GList *toplevel_list = NULL;
static GList *desktop_hidden_list = NULL;
static gboolean showing_desktop = FALSE;
static uint32_t next_toplevel_id = 0;
static int global_min_seq = 0;
static gboolean bridge_initialized = FALSE;

static gboolean
is_wayplank_toplevel (WlrToplevel *t)
{
    if (!t || !t->app_id) return FALSE;
    if (g_ascii_strcasecmp (t->app_id, "wayplank") == 0 ||
        g_ascii_strcasecmp (t->app_id, "plank") == 0 ||
        g_ascii_strcasecmp (t->app_id, "net.launchpad.plank") == 0)
        return TRUE;
    return FALSE;
}

/* Forward declarations */
static void handle_toplevel_title (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, const char *title);
static void handle_toplevel_app_id (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, const char *app_id);
static void handle_toplevel_output_enter (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_output *output);
static void handle_toplevel_output_leave (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_output *output);
static void handle_toplevel_state (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_array *state);
static void handle_toplevel_done (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle);
static void handle_toplevel_closed (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle);
static void handle_toplevel_parent (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct zwlr_foreign_toplevel_handle_v1 *parent);

static const struct zwlr_foreign_toplevel_handle_v1_listener handle_listener = {
    .title = handle_toplevel_title,
    .app_id = handle_toplevel_app_id,
    .output_enter = handle_toplevel_output_enter,
    .output_leave = handle_toplevel_output_leave,
    .state = handle_toplevel_state,
    .done = handle_toplevel_done,
    .closed = handle_toplevel_closed,
    .parent = handle_toplevel_parent,
};

static gboolean
dispatch_state_changed_cb (gpointer user_data)
{
    (void)user_data;
    state_debounce_timer_id = 0;
    if (title_debounce_timer_id > 0) {
        g_source_remove (title_debounce_timer_id);
        title_debounce_timer_id = 0;
    }
    if (state_changed_cb)
        state_changed_cb ();
    return G_SOURCE_REMOVE;
}

static gboolean
dispatch_title_changed_cb (gpointer user_data)
{
    (void)user_data;
    title_debounce_timer_id = 0;
    if (state_changed_cb)
        state_changed_cb ();
    return G_SOURCE_REMOVE;
}

static void
schedule_wlr_state_changed (gboolean structural_change)
{
    if (!state_changed_cb || !bridge_initialized)
        return;

    if (structural_change) {
        if (title_debounce_timer_id > 0) {
            g_source_remove (title_debounce_timer_id);
            title_debounce_timer_id = 0;
        }
        if (state_debounce_timer_id == 0)
            state_debounce_timer_id = g_timeout_add (50, dispatch_state_changed_cb, NULL);
    } else {
        if (state_debounce_timer_id > 0 || title_debounce_timer_id > 0)
            return;
        title_debounce_timer_id = g_timeout_add (400, dispatch_title_changed_cb, NULL);
    }
}

static void
handle_toplevel_title (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, const char *title)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t) return;
    const char *next = title ? title : "";
    if (g_strcmp0 (t->title, next) == 0)
        return;
    g_free (t->title);
    t->title = g_strdup (next);
    t->dirty_title = TRUE;
}

static void
handle_toplevel_app_id (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, const char *app_id)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t) return;
    const char *next = app_id ? app_id : "";
    if (g_strcmp0 (t->app_id, next) == 0)
        return;
    g_free (t->app_id);
    t->app_id = g_strdup (next);
    t->dirty_state = TRUE;
}

static void
handle_toplevel_output_enter (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_output *output)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t || !output) return;
    if (!t->outputs)
        t->outputs = g_ptr_array_new ();
    for (guint i = 0; i < t->outputs->len; i++) {
        if (g_ptr_array_index (t->outputs, i) == output)
            return;
    }
    g_ptr_array_add (t->outputs, output);
    t->dirty_state = TRUE;
}

static void
handle_toplevel_output_leave (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_output *output)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t || !output || !t->outputs) return;
    if (g_ptr_array_remove (t->outputs, output))
        t->dirty_state = TRUE;
}

static void
free_toplevel (WlrToplevel *t)
{
    if (!t) return;
    g_free (t->title);
    g_free (t->app_id);
    if (t->outputs)
        g_ptr_array_free (t->outputs, TRUE);
    g_free (t);
}

static void
handle_toplevel_state (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct wl_array *state)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t) return;

    uint32_t *entry;
    gboolean is_max = FALSE;
    gboolean is_min = FALSE;
    gboolean is_act = FALSE;
    gboolean is_full = FALSE;

    wl_array_for_each (entry, state) {
        if (*entry == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_MAXIMIZED)
            is_max = TRUE;
        else if (*entry == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_MINIMIZED)
            is_min = TRUE;
        else if (*entry == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_ACTIVATED)
            is_act = TRUE;
        else if (*entry == ZWLR_FOREIGN_TOPLEVEL_HANDLE_V1_STATE_FULLSCREEN)
            is_full = TRUE;
    }

    if (!t->minimized && is_min) {
        t->minimized_sequence = ++global_min_seq;
    }

    if (t->maximized != is_max || t->minimized != is_min || t->active != is_act || t->fullscreen != is_full)
        t->dirty_state = TRUE;

    t->maximized = is_max;
    t->minimized = is_min;
    t->active = is_act;
    t->fullscreen = is_full;
    if (!is_min && is_act && !is_wayplank_toplevel (t))
        showing_desktop = FALSE;
}

static void
handle_toplevel_done (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t)
        return;
    gboolean structural = t->dirty_state;
    gboolean title_only = t->dirty_title;
    t->dirty_state = FALSE;
    t->dirty_title = FALSE;
    if (is_wayplank_toplevel (t))
        return;
    if (structural) {
        schedule_wlr_state_changed (TRUE);
    } else if (title_only) {
        schedule_wlr_state_changed (FALSE);
    }
}

static void
handle_toplevel_closed (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle)
{
    WlrToplevel *t = (WlrToplevel *)data;
    gboolean was_wayplank = is_wayplank_toplevel (t);
    if (t) {
        for (GList *h = desktop_hidden_list; h != NULL; h = h->next) {
            if (g_strcmp0 ((const gchar *)h->data, t->uuid) == 0) {
                g_free (h->data);
                desktop_hidden_list = g_list_delete_link (desktop_hidden_list, h);
                break;
            }
        }
        toplevel_list = g_list_remove (toplevel_list, t);
        free_toplevel (t);
    }
    if (handle) {
        zwlr_foreign_toplevel_handle_v1_destroy (handle);
    }
    if (!was_wayplank) {
        schedule_wlr_state_changed (TRUE);
    }
}

static void
handle_toplevel_parent (void *data, struct zwlr_foreign_toplevel_handle_v1 *handle, struct zwlr_foreign_toplevel_handle_v1 *parent)
{
    (void)handle;
    WlrToplevel *t = (WlrToplevel *)data;
    if (!t) return;
    gboolean next_has_parent = (parent != NULL);
    if (t->has_parent != next_has_parent) {
        t->has_parent = next_has_parent;
        t->dirty_state = TRUE;
    }
}

/* Manager listener */
static void
manager_handle_toplevel (void *data, struct zwlr_foreign_toplevel_manager_v1 *manager,
                         struct zwlr_foreign_toplevel_handle_v1 *handle)
{
    (void)data; (void)manager;
    WlrToplevel *t = g_new0 (WlrToplevel, 1);
    t->id = ++next_toplevel_id;
    g_snprintf (t->uuid, sizeof (t->uuid), "wlr-%u", t->id);
    t->handle = handle;
    t->title = g_strdup ("");
    t->app_id = g_strdup ("");
    t->dirty_state = TRUE;
    toplevel_list = g_list_append (toplevel_list, t);

    zwlr_foreign_toplevel_handle_v1_add_listener (handle, &handle_listener, t);
}

static void
manager_handle_finished (void *data, struct zwlr_foreign_toplevel_manager_v1 *manager)
{
    (void)data;
    if (manager) {
        zwlr_foreign_toplevel_manager_v1_destroy (manager);
    }
    if (toplevel_manager == manager) {
        toplevel_manager = NULL;
    }
}

static const struct zwlr_foreign_toplevel_manager_v1_listener manager_listener = {
    .toplevel = manager_handle_toplevel,
    .finished = manager_handle_finished,
};

/* Registry listener */
static void
registry_handle_global (void *data, struct wl_registry *registry, uint32_t name,
                        const char *interface, uint32_t version)
{
    (void)data;
    if (strcmp (interface, zwlr_foreign_toplevel_manager_v1_interface.name) == 0 && !toplevel_manager) {
        uint32_t bind_ver = (version < 3) ? version : 3;
        toplevel_manager = wl_registry_bind (registry, name,
            &zwlr_foreign_toplevel_manager_v1_interface, bind_ver);
        zwlr_foreign_toplevel_manager_v1_add_listener (toplevel_manager, &manager_listener, NULL);
    } else if (strcmp (interface, wl_seat_interface.name) == 0 && !default_seat) {
        uint32_t seat_ver = (version < 5) ? version : 5;
        default_seat = wl_registry_bind (registry, name, &wl_seat_interface, seat_ver);
        default_seat_name = name;
    }
}

static void
registry_handle_global_remove (void *data, struct wl_registry *registry, uint32_t name)
{
    (void)data; (void)registry;
    if (default_seat && name == default_seat_name) {
        wl_seat_destroy (default_seat);
        default_seat = NULL;
        default_seat_name = 0;
    }
}

static const struct wl_registry_listener registry_listener = {
    .global = registry_handle_global,
    .global_remove = registry_handle_global_remove,
};

gboolean
wlr_toplevel_bridge_init (WlrStateChangedCallback callback)
{
    if (bridge_initialized)
        return (toplevel_manager != NULL);

    state_changed_cb = callback;

#ifdef GDK_WINDOWING_WAYLAND
    GdkDisplay *gdk_display = gdk_display_get_default ();
    if (!gdk_display || !GDK_IS_WAYLAND_DISPLAY (gdk_display)) {
        return FALSE;
    }
    wl_display_conn = gdk_wayland_display_get_wl_display (gdk_display);
    if (!wl_display_conn) {
        return FALSE;
    }

    wl_registry_obj = wl_display_get_registry (wl_display_conn);
    if (!wl_registry_obj) {
        return FALSE;
    }

    wl_registry_add_listener (wl_registry_obj, &registry_listener, NULL);

    /* Roundtrip to bind globals and register listeners */
    wl_display_roundtrip (wl_display_conn);
    if (!toplevel_manager) {
        wlr_toplevel_bridge_cleanup ();
        bridge_initialized = TRUE;
        return FALSE;
    }

    /* Second roundtrip to receive initial toplevel list */
    wl_display_roundtrip (wl_display_conn);
    bridge_initialized = TRUE;
    return TRUE;
#else
    return FALSE;
#endif
}

void
wlr_toplevel_bridge_cleanup (void)
{
    if (state_debounce_timer_id > 0) {
        g_source_remove (state_debounce_timer_id);
        state_debounce_timer_id = 0;
    }
    if (title_debounce_timer_id > 0) {
        g_source_remove (title_debounce_timer_id);
        title_debounce_timer_id = 0;
    }

    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (t->handle) {
            zwlr_foreign_toplevel_handle_v1_destroy (t->handle);
        }
        free_toplevel (t);
    }
    g_list_free (toplevel_list);
    toplevel_list = NULL;

    g_list_free_full (desktop_hidden_list, g_free);
    desktop_hidden_list = NULL;
    showing_desktop = FALSE;

    if (toplevel_manager) {
        zwlr_foreign_toplevel_manager_v1_stop (toplevel_manager);
        zwlr_foreign_toplevel_manager_v1_destroy (toplevel_manager);
        toplevel_manager = NULL;
    }
    if (default_seat) {
        if (wl_seat_get_version (default_seat) >= WL_SEAT_RELEASE_SINCE_VERSION)
            wl_seat_release (default_seat);
        else
            wl_seat_destroy (default_seat);
        default_seat = NULL;
    }
    default_seat_name = 0;
    if (wl_registry_obj) {
        wl_registry_destroy (wl_registry_obj);
        wl_registry_obj = NULL;
    }
    if (wl_display_conn)
        wl_display_flush (wl_display_conn);

    bridge_initialized = FALSE;
}

gboolean
wlr_toplevel_bridge_is_available (void)
{
    return (toplevel_manager != NULL);
}

static gchar *
json_escape_string (const gchar *str)
{
    if (!str)
        return g_strdup ("");

    GString *out = g_string_sized_new (strlen (str) + 16);
    const gchar *p = str;

    while (*p) {
        guchar c = (guchar)*p;
        switch (c) {
            case '"':
                g_string_append (out, "\\\"");
                break;
            case '\\':
                g_string_append (out, "\\\\");
                break;
            case '\b':
                g_string_append (out, "\\b");
                break;
            case '\f':
                g_string_append (out, "\\f");
                break;
            case '\n':
                g_string_append (out, "\\n");
                break;
            case '\r':
                g_string_append (out, "\\r");
                break;
            case '\t':
                g_string_append (out, "\\t");
                break;
            default:
                if (c < 0x20) {
                    g_string_append_printf (out, "\\u%04x", c);
                } else {
                    g_string_append_c (out, (gchar)c);
                }
                break;
        }
        p++;
    }

    return g_string_free (out, FALSE);
}

gchar *
wlr_toplevel_bridge_get_window_json (void)
{
    GString *json = g_string_new ("[");
    gboolean first = TRUE;

    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (is_wayplank_toplevel (t))
            continue;
        if (!first)
            g_string_append (json, ",");
        first = FALSE;

        gchar *escaped_title = json_escape_string (t->title ? t->title : "");
        gchar *escaped_app_id = json_escape_string (t->app_id ? t->app_id : "");

        g_string_append_printf (json,
            "{\"uuid\":\"%s\","
            "\"caption\":\"%s\","
            "\"desktopFileName\":\"%s\","
            "\"resourceClass\":\"%s\","
            "\"resourceName\":\"%s\","
            "\"minimized\":%s,"
            "\"active\":%s,"
            "\"maximized\":%s,"
            "\"fullscreen\":%s,"
            "\"normal\":%s,"
            "\"visible\":%s,"
            "\"minimizedSequence\":%d}",
            t->uuid,
            escaped_title,
            escaped_app_id,
            escaped_app_id,
            escaped_app_id,
            t->minimized ? "true" : "false",
            t->active ? "true" : "false",
            (t->maximized || t->fullscreen) ? "true" : "false",
            t->fullscreen ? "true" : "false",
            t->has_parent ? "false" : "true",
            t->minimized ? "false" : "true",
            t->minimized_sequence
        );

        g_free (escaped_title);
        g_free (escaped_app_id);
    }

    g_string_append (json, "]");
    return g_string_free (json, FALSE);
}

gboolean
wlr_toplevel_bridge_queue_command (const gchar *target, const gchar *action)
{
    if (!target || !action || !toplevel_manager)
        return FALSE;

    if (g_strcmp0 (target, "desktop") == 0 || g_strcmp0 (action, "toggle_desktop") == 0) {
        gboolean any_unminimized = FALSE;
        for (GList *l = toplevel_list; l != NULL; l = l->next) {
            WlrToplevel *t = (WlrToplevel *)l->data;
            if (!t->minimized && !is_wayplank_toplevel (t)) {
                any_unminimized = TRUE;
                break;
            }
        }

        if (any_unminimized) {
            g_list_free_full (desktop_hidden_list, g_free);
            desktop_hidden_list = NULL;
            for (GList *l = toplevel_list; l != NULL; l = l->next) {
                WlrToplevel *t = (WlrToplevel *)l->data;
                if (!t->minimized && t->handle && !is_wayplank_toplevel (t)) {
                    desktop_hidden_list = g_list_append (desktop_hidden_list, g_strdup (t->uuid));
                    zwlr_foreign_toplevel_handle_v1_set_minimized (t->handle);
                }
            }
            showing_desktop = TRUE;
        } else {
            WlrToplevel *last_restored = NULL;
            for (GList *l = toplevel_list; l != NULL; l = l->next) {
                WlrToplevel *t = (WlrToplevel *)l->data;
                gboolean should_restore = FALSE;
                if (desktop_hidden_list != NULL) {
                    for (GList *h = desktop_hidden_list; h != NULL; h = h->next) {
                        if (g_strcmp0 ((const gchar *)h->data, t->uuid) == 0) {
                            should_restore = TRUE;
                            break;
                        }
                    }
                } else if (!is_wayplank_toplevel (t)) {
                    should_restore = TRUE;
                }

                if (should_restore && t->handle) {
                    zwlr_foreign_toplevel_handle_v1_unset_minimized (t->handle);
                    last_restored = t;
                }
            }
            if (last_restored && last_restored->handle && default_seat) {
                zwlr_foreign_toplevel_handle_v1_activate (last_restored->handle, default_seat);
            }
            g_list_free_full (desktop_hidden_list, g_free);
            desktop_hidden_list = NULL;
            showing_desktop = FALSE;
        }
        if (wl_display_conn)
            wl_display_flush (wl_display_conn);
        return TRUE;
    }

    WlrToplevel *found_toplevel = NULL;
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (g_strcmp0 (t->uuid, target) == 0) {
            found_toplevel = t;
            break;
        }
    }

    if (!found_toplevel || !found_toplevel->handle)
        return FALSE;

    if (g_strcmp0 (action, "activate") == 0) {
        if (found_toplevel->minimized) {
            zwlr_foreign_toplevel_handle_v1_unset_minimized (found_toplevel->handle);
        }
        if (default_seat) {
            zwlr_foreign_toplevel_handle_v1_activate (found_toplevel->handle, default_seat);
        }
    } else if (g_strcmp0 (action, "toggle") == 0) {
        if (found_toplevel->minimized) {
            zwlr_foreign_toplevel_handle_v1_unset_minimized (found_toplevel->handle);
            if (default_seat) {
                zwlr_foreign_toplevel_handle_v1_activate (found_toplevel->handle, default_seat);
            }
        } else if (found_toplevel->active) {
            zwlr_foreign_toplevel_handle_v1_set_minimized (found_toplevel->handle);
        } else {
            if (default_seat) {
                zwlr_foreign_toplevel_handle_v1_activate (found_toplevel->handle, default_seat);
            }
        }
    } else if (g_strcmp0 (action, "minimize") == 0) {
        zwlr_foreign_toplevel_handle_v1_set_minimized (found_toplevel->handle);
    } else if (g_strcmp0 (action, "close") == 0) {
        zwlr_foreign_toplevel_handle_v1_close (found_toplevel->handle);
    }

    if (wl_display_conn)
        wl_display_flush (wl_display_conn);

    return TRUE;
}

/*
 * wlr-foreign-toplevel exposes no window coordinates, only the outputs a
 * toplevel is on (HAL_BUSES.md §3.6 "active-output approximation"). Resolve
 * the dock's output from the global dock rect so windows on another monitor
 * never hide the dock. Unknown output info keeps the previous behaviour
 * (window counted).
 */
static struct wl_output *
resolve_dock_output (int x, int y, int width, int height)
{
#ifdef GDK_WINDOWING_WAYLAND
    if (width <= 0 || height <= 0)
        return NULL;
    GdkDisplay *display = gdk_display_get_default ();
    if (!display || !GDK_IS_WAYLAND_DISPLAY (display))
        return NULL;
    GdkMonitor *monitor = gdk_display_get_monitor_at_point (display, x + width / 2, y + height / 2);
    if (!monitor)
        return NULL;
    return gdk_wayland_monitor_get_wl_output (monitor);
#else
    (void)x; (void)y; (void)width; (void)height;
    return NULL;
#endif
}

static gboolean
toplevel_on_output (WlrToplevel *t, struct wl_output *output)
{
    if (!output || !t->outputs || t->outputs->len == 0)
        return TRUE;
    for (guint i = 0; i < t->outputs->len; i++) {
        if (g_ptr_array_index (t->outputs, i) == output)
            return TRUE;
    }
    return FALSE;
}

gboolean
wlr_toplevel_bridge_any_window_intersects (int x, int y, int width, int height)
{
    if (showing_desktop)
        return FALSE;
    struct wl_output *dock_output = resolve_dock_output (x, y, width, height);
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (!t->minimized && !is_wayplank_toplevel (t)
            && toplevel_on_output (t, dock_output)) {
            return TRUE;
        }
    }
    return FALSE;
}

gboolean
wlr_toplevel_bridge_active_window_intersects (int x, int y, int width, int height)
{
    struct wl_output *dock_output = resolve_dock_output (x, y, width, height);
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (t->active && !t->minimized && !is_wayplank_toplevel (t)
            && toplevel_on_output (t, dock_output)) {
            return TRUE;
        }
    }
    return FALSE;
}

gboolean
wlr_toplevel_bridge_maximized_window_intersects (int x, int y, int width, int height)
{
    struct wl_output *dock_output = resolve_dock_output (x, y, width, height);
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (t->active && !t->minimized && (t->maximized || t->fullscreen) && !is_wayplank_toplevel (t)
            && toplevel_on_output (t, dock_output)) {
            return TRUE;
        }
    }
    return FALSE;
}

gboolean
wlr_toplevel_bridge_fullscreen_window_intersects (int x, int y, int width, int height)
{
    struct wl_output *dock_output = resolve_dock_output (x, y, width, height);
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (t->active && !t->minimized && t->fullscreen && !is_wayplank_toplevel (t)
            && toplevel_on_output (t, dock_output)) {
            return TRUE;
        }
    }
    return FALSE;
}

gboolean
wlr_toplevel_bridge_get_match_info (const gchar *uuid, gchar **app_id, gchar **title, gint *dup_index)
{
    WlrToplevel *found = NULL;
    for (GList *l = toplevel_list; l != NULL; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (g_strcmp0 (t->uuid, uuid) == 0) {
            found = t;
            break;
        }
    }
    if (!found)
        return FALSE;

    gint idx = 0;
    for (GList *l = toplevel_list; l != NULL && l->data != found; l = l->next) {
        WlrToplevel *t = (WlrToplevel *)l->data;
        if (g_strcmp0 (t->app_id, found->app_id) == 0 && g_strcmp0 (t->title, found->title) == 0)
            idx++;
    }
    *app_id = g_strdup (found->app_id ? found->app_id : "");
    *title = g_strdup (found->title ? found->title : "");
    *dup_index = idx;
    return TRUE;
}
