//
//  Copyright (C) 2026-2027 Sergio Melas
//  Copyright (C) 2026 史有虎 (IFtiger-hu)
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

namespace Plank
{
	public class KWinBridge : GLib.Object
	{
		const string KWIN_SCRIPT_BODY =
			"var wayplankMinimizeSequence = 0;\n"
			+ "var wayplankMinimizedWindows = {};\n"
			+ "var wayplankTrackedUuids = {};\n"
			+ "var wayplankReserves = {};\n"
			+ "function hasActiveWayplankReserves () {\n"
			+ "    for (var k in wayplankReserves) {\n"
			+ "        if (wayplankReserves.hasOwnProperty(k) && wayplankReserves[k] && wayplankReserves[k].enabled && wayplankReserves[k].thickness > 0)\n"
			+ "            return true;\n"
			+ "    }\n"
			+ "    return false;\n"
			+ "}\n"
			+ "\n"
			+ "function findWayplankDockOutput () {\n"
			+ "    var allClients = getAllWindows();\n"
			+ "    for (var i = 0; i < allClients.length; i++) {\n"
			+ "        var c = allClients[i];\n"
			+ "        if (!c || c.deleted === true) continue;\n"
			+ "        var rc = (c.resourceClass ? String(c.resourceClass).toLowerCase() : \"\");\n"
			+ "        var cap = (c.caption ? String(c.caption).toLowerCase() : \"\");\n"
			+ "        if ((rc === \"wayplank\" || rc === \"plank\") && c.popupWindow !== true &&\n"
			+ "            cap !== \"wayplank-hover\" && cap !== \"wayplank-folder-menu\" &&\n"
			+ "            cap !== \"wayplank-hover-cards\" && cap !== \"wayplank-poof\" &&\n"
			+ "            cap.indexOf(\"preferences\") === -1 && c.dialog !== true && c.output) {\n"
			+ "            return c.output;\n"
			+ "        }\n"
			+ "    }\n"
			+ "    return workspace.activeScreen || null;\n"
			+ "}\n"
			+ "\n"
			+ "function reserveMatchesOutput (rv, outObj, fallbackDockOut) {\n"
			+ "    if (!rv || !rv.enabled || rv.thickness <= 0 || !outObj || !outObj.geometry) return false;\n"
			+ "    if (rv.mw > 0 && rv.mh > 0) {\n"
			+ "        var og = outObj.geometry;\n"
			+ "        return (Math.abs(og.x - rv.mx) <= 2 && Math.abs(og.y - rv.my) <= 2);\n"
			+ "    }\n"
			+ "    var fb = fallbackDockOut || findWayplankDockOutput();\n"
			+ "    if (!fb) return false;\n"
			+ "    return (outObj === fb || (fb.name && outObj.name === fb.name));\n"
			+ "}\n"
			+ "\n"
			+ "function clampWindowToReserve (client, cachedFallbackOut, cachedAreaByOut) {\n"
			+ "    if (!hasActiveWayplankReserves()) return;\n"
			+ "    if (!client || client.deleted === true || isWayplankOrIgnoredClient(client)) return;\n"
			+ "    if (client.specialWindow === true || client.popupWindow === true || client.skipTaskbar === true) return;\n"
			+ "    if (typeof client.normalWindow !== \"undefined\" && client.normalWindow === false && client.dialog !== true) return;\n"
			+ "    if (client.minimized === true || client.fullScreen === true) return;\n"
			+ "    if (typeof client.maximizeMode === \"number\" && client.maximizeMode !== 0) return;\n"
			+ "    if (client.tile) return;\n"
			+ "    try {\n"
			+ "        var outObj = client.output;\n"
			+ "        if (!outObj || !outObj.geometry) return;\n"
			+ "        var og = outObj.geometry;\n"
			+ "        var clampBottom = false, clampTop = false, clampLeft = false, clampRight = false;\n"
			+ "        var resBottom = 0, resTop = 0, resLeft = 0, resRight = 0;\n"
			+ "        var matched = false;\n"
			+ "        var fbOut = cachedFallbackOut;\n"
			+ "        for (var rk in wayplankReserves) {\n"
			+ "            if (!wayplankReserves.hasOwnProperty(rk)) continue;\n"
			+ "            var rv = wayplankReserves[rk];\n"
			+ "            if (!rv || !rv.enabled || rv.thickness <= 0) continue;\n"
			+ "            if (rv.mw <= 0 && !fbOut) fbOut = findWayplankDockOutput();\n"
			+ "            if (!reserveMatchesOutput(rv, outObj, fbOut)) continue;\n"
			+ "            matched = true;\n"
			+ "            if (rv.pos === 3) {\n"
			+ "                resBottom = Math.max(resBottom, rv.thickness);\n"
			+ "                clampBottom = true;\n"
			+ "            } else if (rv.pos === 2) {\n"
			+ "                resTop = Math.max(resTop, rv.thickness);\n"
			+ "                clampTop = true;\n"
			+ "            } else if (rv.pos === 0) {\n"
			+ "                resLeft = Math.max(resLeft, rv.thickness);\n"
			+ "                clampLeft = true;\n"
			+ "            } else if (rv.pos === 1) {\n"
			+ "                resRight = Math.max(resRight, rv.thickness);\n"
			+ "                clampRight = true;\n"
			+ "            }\n"
			+ "        }\n"
			+ "        if (!matched) return;\n"
			+ "        var minX = og.x, minY = og.y, maxRight = og.x + og.width, maxBottom = og.y + og.height;\n"
			+ "        var outKey = (outObj.name ? String(outObj.name) : (og.x + \",\" + og.y));\n"
			+ "        var pa = (cachedAreaByOut && cachedAreaByOut.hasOwnProperty(outKey)) ? cachedAreaByOut[outKey] : null;\n"
			+ "        if (pa === null) {\n"
			+ "            try { pa = workspace.clientArea(0, outObj, workspace.currentDesktop); } catch (e) { pa = undefined; }\n"
			+ "            if (cachedAreaByOut) cachedAreaByOut[outKey] = pa;\n"
			+ "        }\n"
			+ "        if (pa && pa.width > 0 && pa.height > 0) {\n"
			+ "            if (pa.x > minX) minX = pa.x;\n"
			+ "            if (pa.y > minY) minY = pa.y;\n"
			+ "            if (pa.x + pa.width < maxRight) maxRight = pa.x + pa.width;\n"
			+ "            if (pa.y + pa.height < maxBottom) maxBottom = pa.y + pa.height;\n"
			+ "        }\n"
			+ "        if (clampBottom) maxBottom = Math.min(maxBottom, og.y + og.height - resBottom);\n"
			+ "        if (clampTop) minY = Math.max(minY, og.y + resTop);\n"
			+ "        if (clampLeft) minX = Math.max(minX, og.x + resLeft);\n"
			+ "        if (clampRight) maxRight = Math.min(maxRight, og.x + og.width - resRight);\n"
			+ "        var g = client.frameGeometry;\n"
			+ "        if (!g || g.width <= 0 || g.height <= 0) return;\n"
			+ "        var nx = g.x, ny = g.y, nw = g.width, nh = g.height;\n"
			+ "        if (clampBottom && ny + nh > maxBottom) {\n"
			+ "            if (client.moveable !== false) ny = Math.max(minY, maxBottom - nh);\n"
			+ "            if (ny + nh > maxBottom && client.resizable !== false) nh = Math.max(120, maxBottom - ny);\n"
			+ "        }\n"
			+ "        if (clampTop && ny < minY) {\n"
			+ "            if (client.moveable !== false) ny = minY;\n"
			+ "            if (ny + nh > maxBottom && client.resizable !== false) nh = Math.max(120, maxBottom - ny);\n"
			+ "        }\n"
			+ "        if (clampRight && nx + nw > maxRight) {\n"
			+ "            if (client.moveable !== false) nx = Math.max(minX, maxRight - nw);\n"
			+ "            if (nx + nw > maxRight && client.resizable !== false) nw = Math.max(160, maxRight - nx);\n"
			+ "        }\n"
			+ "        if (clampLeft && nx < minX) {\n"
			+ "            if (client.moveable !== false) nx = minX;\n"
			+ "            if (nx + nw > maxRight && client.resizable !== false) nw = Math.max(160, maxRight - nx);\n"
			+ "        }\n"
			+ "        if (Math.abs(nx - g.x) >= 1 || Math.abs(ny - g.y) >= 1 || Math.abs(nw - g.width) >= 1 || Math.abs(nh - g.height) >= 1) {\n"
			+ "            g.x = Math.round(nx);\n"
			+ "            g.y = Math.round(ny);\n"
			+ "            g.width = Math.round(nw);\n"
			+ "            g.height = Math.round(nh);\n"
			+ "            client.frameGeometry = g;\n"
			+ "        }\n"
			+ "    } catch (e) { }\n"
			+ "}\n"
			+ "\n"
			+ "function clampAllWindowsToReserve () {\n"
			+ "    if (!hasActiveWayplankReserves()) return;\n"
			+ "    var fbOut = null;\n"
			+ "    var cachedAreas = {};\n"
			+ "    var allClients = getAllWindows();\n"
			+ "    for (var i = 0; i < allClients.length; i++) {\n"
			+ "        clampWindowToReserve(allClients[i], fbOut, cachedAreas);\n"
			+ "    }\n"
			+ "}\n"
			+ "\n"
			+ "function isWayplankOrIgnoredClient (client) {\n"
			+ "    if (!client) return true;\n"
			+ "    var resClass = (client.resourceClass ? String(client.resourceClass).toLowerCase() : \"\");\n"
			+ "    var resName = (client.resourceName ? String(client.resourceName).toLowerCase() : \"\");\n"
			+ "    var capt = (client.caption ? String(client.caption).toLowerCase() : \"\");\n"
			+ "    var dName = (client.desktopFileName ? String(client.desktopFileName).toLowerCase() : \"\");\n"
			+ "    return (resClass === \"wayplank\" || resClass === \"plank\" ||\n"
			+ "        resClass === \"net.launchpad.plank\" || resClass.indexOf(\"net.launchpad.plank.\") === 0 ||\n"
			+ "        resName === \"wayplank\" || resName === \"plank\" ||\n"
			+ "        resName === \"net.launchpad.plank\" || resName.indexOf(\"net.launchpad.plank.\") === 0 ||\n"
			+ "        dName === \"wayplank\" || dName === \"plank\" || dName === \"wayplank.desktop\" || dName === \"plank.desktop\" ||\n"
			+ "        dName === \"net.launchpad.plank\" || dName === \"net.launchpad.plank.desktop\" || dName.indexOf(\"net.launchpad.plank.\") === 0 ||\n"
			+ "        capt === \"wayplank\" || capt === \"wayplank-hover\" || capt === \"wayplank-folder-menu\" || capt === \"wayplank-hover-cards\" || capt === \"wayplank-poof\" ||\n"
			+ "        resClass === \"xwaylandvideobridge\" || resName === \"xwaylandvideobridge\" ||\n"
			+ "        dName === \"xwaylandvideobridge\" || dName === \"org.kde.xwaylandvideobridge\" ||\n"
			+ "        capt.indexOf(\"xwaylandvideobridge\") !== -1);\n"
			+ "}\n"
			+ "\n"
			+ "function getAllWindows () {\n"
			+ "    if (typeof workspace.windowList === \"function\")\n"
			+ "        return workspace.windowList();\n"
			+ "    if (typeof workspace.clientList === \"function\")\n"
			+ "        return workspace.clientList();\n"
			+ "    if (typeof workspace.windows !== \"undefined\" && workspace.windows && workspace.windows.length > 0)\n"
			+ "        return workspace.windows;\n"
			+ "    return workspace.stackingOrder;\n"
			+ "}\n"
			+ "\n"
			+ "function sendWindowState () {\n"
			+ "    sendWindowStateEx(null);\n"
			+ "}\n"
			+ "\n"
			+ "function sendWindowStateEx (removedClient) {\n"
			+ "    var removedUuid = (removedClient && removedClient.internalId) ? String(removedClient.internalId) : null;\n"
			+ "    var windows = [];\n"
			+ "    var allClients = getAllWindows();\n"
			+ "    var panelReported = false;\n"
			+ "    var activeRoot = workspace.activeWindow || null;\n"
			+ "    var trGuard = 0;\n"
			+ "    while (activeRoot && activeRoot.transientFor && trGuard++ < 8) {\n"
			+ "        activeRoot = activeRoot.transientFor;\n"
			+ "    }\n"
			+ "    allClients.forEach(function (client) {\n"
			+ "        if (!client || client.deleted === true)\n"
			+ "            return;\n"
			+ "        if (!panelReported && client.dock === true && String(client.resourceClass || \"\").toLowerCase() === \"plasmashell\") {\n"
			+ "            if (client.internalId)\n"
			+ "                wayplankTrackedUuids[String(client.internalId)] = true;\n"
			+ "            var og = (client.output && client.output.geometry) ? client.output.geometry : null;\n"
			+ "            var ox = og ? og.x : client.frameGeometry.x;\n"
			+ "            var oy = og ? og.y : client.frameGeometry.y;\n"
			+ "            var ow = og ? og.width : 0;\n"
			+ "            var oh = og ? og.height : 0;\n"
			+ "            windows.push({\n"
			+ "                uuid: \"__wayplank_primary_panel__\",\n"
			+ "                x: ox,\n"
			+ "                y: oy,\n"
			+ "                width: ow,\n"
			+ "                height: oh\n"
			+ "            });\n"
			+ "            panelReported = true;\n"
			+ "            return;\n"
			+ "        }\n"
			+ "        if (client.skipTaskbar === true || client.specialWindow === true)\n"
			+ "            return;\n"
			+ "        if (client.popupWindow === true)\n"
			+ "            return;\n"
			+ "        if (typeof client.normalWindow !== \"undefined\" && client.normalWindow === false && client.dialog !== true)\n"
			+ "            return;\n"
			+ "        var resClass = (client.resourceClass ? String(client.resourceClass).toLowerCase() : \"\");\n"
			+ "        if (isWayplankOrIgnoredClient(client)) {\n"
			+ "            try {\n"
			+ "                if (resClass.indexOf(\"wayplank\") !== -1 || resClass.indexOf(\"plank\") !== -1) {\n"
			+ "                    if (client.onAllDesktops !== true) client.onAllDesktops = true;\n"
			+ "                    if (client.skipTaskbar !== true) client.skipTaskbar = true;\n"
			+ "                    if (client.skipPager !== true) client.skipPager = true;\n"
			+ "                }\n"
			+ "            } catch (e) { }\n"
			+ "            return;\n"
			+ "        }\n"
			+ "        var uuid = String(client.internalId);\n"
			+ "        if (removedUuid && uuid === removedUuid)\n"
			+ "            return;\n"
			+ "        wayplankTrackedUuids[uuid] = true;\n"
			+ "        if (client.minimized === true && !wayplankMinimizedWindows[uuid])\n"
			+ "            wayplankMinimizedWindows[uuid] = ++wayplankMinimizeSequence;\n"
			+ "        else if (client.minimized !== true)\n"
			+ "            delete wayplankMinimizedWindows[uuid];\n"
			+ "\n"
			+ "        var onCurr = false;\n"
			+ "        if (client.onAllDesktops === true) {\n"
			+ "            onCurr = true;\n"
			+ "        } else if (typeof client.isOnCurrentDesktop === \"function\") {\n"
			+ "            try { onCurr = client.isOnCurrentDesktop(); } catch (e) { onCurr = false; }\n"
			+ "        } else if (client.desktops && typeof client.desktops.length === \"number\") {\n"
			+ "            try {\n"
			+ "                if (client.desktops.length === 0) {\n"
			+ "                    onCurr = false;\n"
			+ "                } else if (workspace.currentDesktop) {\n"
			+ "                    for (var dIdx = 0; dIdx < client.desktops.length; dIdx++) {\n"
			+ "                        var cd = client.desktops[dIdx];\n"
			+ "                        if (cd === workspace.currentDesktop || (cd && cd.id && workspace.currentDesktop.id && cd.id === workspace.currentDesktop.id)) {\n"
			+ "                            onCurr = true;\n"
			+ "                            break;\n"
			+ "                        }\n"
			+ "                    }\n"
			+ "                }\n"
			+ "            } catch (e) { onCurr = false; }\n"
			+ "        } else if (typeof client.isOnDesktop === \"function\" && workspace.currentDesktop) {\n"
			+ "            try { onCurr = client.isOnDesktop(workspace.currentDesktop); } catch (e) { onCurr = false; }\n"
			+ "        } else if (typeof client.onCurrentDesktop !== \"undefined\") {\n"
			+ "            onCurr = (client.onCurrentDesktop !== false);\n"
			+ "        } else {\n"
			+ "            onCurr = true;\n"
			+ "        }\n"
			+ "\n"
			+ "        var fg = client.frameGeometry;\n"
			+ "        if (!fg)\n"
			+ "            return;\n"
			+ "        windows.push({\n"
			+ "            uuid: uuid,\n"
			+ "            caption: client.caption || \"\",\n"
			+ "            resourceClass: client.resourceClass || \"\",\n"
			+ "            resourceName: client.resourceName || \"\",\n"
			+ "            desktopFileName: client.desktopFileName || \"\",\n"
			+ "            pid: client.pid,\n"
			+ "            x: fg.x,\n"
			+ "            y: fg.y,\n"
			+ "            width: fg.width,\n"
			+ "            height: fg.height,\n"
			+ "            minimized: client.minimized === true,\n"
			+ "            minimizedSequence: wayplankMinimizedWindows[uuid] || 0,\n"
			+ "            demandsAttention: (client.demandsAttention === true && client !== workspace.activeWindow),\n"
			+ "            maximized: ((typeof client.maximizeMode === \"number\" && client.maximizeMode !== 0) || client.fullScreen === true),\n"
			+ "            fullscreen: (client.fullScreen === true),\n"
			+ "            active: (client === workspace.activeWindow || (activeRoot !== null && client === activeRoot)),\n"
			+ "            normal: client.normalWindow !== false,\n"
			+ "            visible: client.visible !== false,\n"
			+ "            currentDesktop: onCurr\n"
			+ "        });\n"
			+ "    });\n"
			+ "    if (wayplankCaptionTimer && wayplankCaptionTimer.active)\n"
			+ "        wayplankCaptionTimer.stop();\n"
			+ "    var payload = JSON.stringify(windows);\n"
			+ "    if (payload === wayplankLastWindowJson)\n"
			+ "        return;\n"
			+ "    wayplankLastWindowJson = payload;\n"
			+ "    callDBus(wayplankService, wayplankPath, wayplankInterface,\n"
			+ "        \"UpdateWindowState\", payload);\n"
			+ "}\n"
			+ "\n"
			+ "var wayplankLastWindowJson = \"\";\n"
			+ "var wayplankDebounceTimer = new QTimer();\n"
			+ "wayplankDebounceTimer.interval = 50;\n"
			+ "wayplankDebounceTimer.singleShot = true;\n"
			+ "wayplankDebounceTimer.timeout.connect(function () {\n"
			+ "    sendWindowState();\n"
			+ "});\n"
			+ "\n"
			+ "var wayplankCaptionTimer = new QTimer();\n"
			+ "wayplankCaptionTimer.interval = 400;\n"
			+ "wayplankCaptionTimer.singleShot = true;\n"
			+ "wayplankCaptionTimer.timeout.connect(function () {\n"
			+ "    sendWindowState();\n"
			+ "});\n"
			+ "\n"
			+ "function scheduleWindowState () {\n"
			+ "    if (wayplankDebounceTimer && !wayplankDebounceTimer.active) {\n"
			+ "        wayplankDebounceTimer.start();\n"
			+ "    }\n"
			+ "}\n"
			+ "\n"
			+ "function scheduleCaptionState () {\n"
			+ "    if (wayplankDebounceTimer && wayplankDebounceTimer.active)\n"
			+ "        return;\n"
			+ "    if (wayplankCaptionTimer && !wayplankCaptionTimer.active) {\n"
			+ "        wayplankCaptionTimer.start();\n"
			+ "    }\n"
			+ "}\n"
			+ "\n"
			+ "function connectWindow (window) {\n"
			+ "    if (!window) return false;\n"
			+ "    var resClass = (window.resourceClass ? String(window.resourceClass).toLowerCase() : \"\");\n"
			+ "    if (resClass === \"plasmashell\" && (window.dock === true || window.specialWindow === true)) {\n"
			+ "        if (window.internalId)\n"
			+ "            wayplankTrackedUuids[String(window.internalId)] = true;\n"
			+ "        if (window.frameGeometryChanged)\n"
			+ "            window.frameGeometryChanged.connect(scheduleWindowState);\n"
			+ "        if (window.outputChanged)\n"
			+ "            window.outputChanged.connect(scheduleWindowState);\n"
			+ "        return true;\n"
			+ "    }\n"
			+ "    if (isWayplankOrIgnoredClient(window)) {\n"
			+ "        try {\n"
			+ "            var wCap = (window.caption ? String(window.caption).toLowerCase() : \"\");\n"
			+ "            var isOverlay = (wCap === \"wayplank-hover\" || wCap === \"wayplank-folder-menu\" ||\n"
			+ "                wCap === \"wayplank-hover-cards\" || wCap === \"wayplank-poof\");\n"
			+ "            if ((resClass.indexOf(\"wayplank\") !== -1 || resClass.indexOf(\"plank\") !== -1) && window.popupWindow !== true) {\n"
			+ "                if (window.onAllDesktops !== true) window.onAllDesktops = true;\n"
			+ "                if (window.skipTaskbar !== true) window.skipTaskbar = true;\n"
			+ "                if (window.skipPager !== true) window.skipPager = true;\n"
			+ "                if (hasActiveWayplankReserves() && !isOverlay && window.dialog !== true)\n"
			+ "                    clampAllWindowsToReserve();\n"
			+ "            }\n"
			+ "        } catch (e) { }\n"
			+ "        return false;\n"
			+ "    }\n"
			+ "    if (window.skipTaskbar === true || window.specialWindow === true)\n"
			+ "        return false;\n"
			+ "    if (window.popupWindow === true)\n"
			+ "        return false;\n"
			+ "    if (typeof window.normalWindow !== \"undefined\" && window.normalWindow === false && window.dialog !== true)\n"
			+ "        return false;\n"
			+ "    if (window.internalId)\n"
			+ "        wayplankTrackedUuids[String(window.internalId)] = true;\n"
			+ "    if (window.frameGeometryChanged)\n"
			+ "        window.frameGeometryChanged.connect(scheduleWindowState);\n"
			+ "    if (window.minimizedChanged)\n"
			+ "        window.minimizedChanged.connect(scheduleWindowState);\n"
			+ "    if (window.maximizedChanged)\n"
			+ "        window.maximizedChanged.connect(scheduleWindowState);\n"
			+ "    if (window.fullScreenChanged)\n"
			+ "        window.fullScreenChanged.connect(scheduleWindowState);\n"
			+ "    if (window.activeChanged)\n"
			+ "        window.activeChanged.connect(scheduleWindowState);\n"
			+ "    if (window.desktopsChanged)\n"
			+ "        window.desktopsChanged.connect(scheduleWindowState);\n"
			+ "    if (window.desktopChanged)\n"
			+ "        window.desktopChanged.connect(scheduleWindowState);\n"
			+ "    if (window.demandsAttentionChanged) {\n"
			+ "        window.demandsAttentionChanged.connect(scheduleWindowState);\n"
			+ "    }\n"
			+ "    if (window.captionChanged) {\n"
			+ "        window.captionChanged.connect(scheduleCaptionState);\n"
			+ "    }\n"
			+ "    if (window.interactiveMoveResizeFinished) {\n"
			+ "        window.interactiveMoveResizeFinished.connect(function () {\n"
			+ "            clampWindowToReserve(window);\n"
			+ "        });\n"
			+ "    }\n"
			+ "    return true;\n"
			+ "}\n"
			+ "\n"
			+ "if (workspace.currentDesktopChanged) {\n"
			+ "    workspace.currentDesktopChanged.connect(scheduleWindowState);\n"
			+ "}\n"
			+ "if (workspace.screensChanged) {\n"
			+ "    workspace.screensChanged.connect(scheduleWindowState);\n"
			+ "}\n"
			+ "workspace.windowAdded.connect(function (window) {\n"
			+ "    if (connectWindow(window)) {\n"
			+ "        clampWindowToReserve(window);\n"
			+ "        scheduleWindowState();\n"
			+ "    }\n"
			+ "});\n"
			+ "workspace.windowRemoved.connect(function (w) {\n"
			+ "    var wUuid = (w && w.internalId) ? String(w.internalId) : null;\n"
			+ "    if (wUuid && wayplankTrackedUuids[wUuid]) {\n"
			+ "        delete wayplankTrackedUuids[wUuid];\n"
			+ "        delete wayplankMinimizedWindows[wUuid];\n"
			+ "        scheduleWindowState();\n"
			+ "    }\n"
			+ "});\n"
			+ "workspace.windowActivated.connect(function (client) {\n"
			+ "    if (client && (client.popupWindow === true || isWayplankOrIgnoredClient(client)))\n"
			+ "        return;\n"
			+ "    scheduleWindowState();\n"
			+ "    if (wayplankShowingDesktop && client && client.normalWindow && !client.minimized && client.specialWindow !== true) {\n"
			+ "        wayplankShowingDesktop = false;\n"
			+ "    }\n"
			+ "});\n"
			+ "getAllWindows().forEach(connectWindow);\n"
			+ "sendWindowState();\n"
			+ "\n"
			+ "function normalizeApplicationIdentity (value) {\n"
			+ "    return String(value || \"\").toLowerCase().replace(/\\.desktop$/, \"\");\n"
			+ "}\n"
			+ "\n"
			+ "function applicationIdentityMatches (client, appId) {\n"
			+ "    var identities = [client.desktopFileName, client.resourceClass, client.resourceName];\n"
			+ "    for (var i = 0; i < identities.length; i++) {\n"
			+ "        var identity = normalizeApplicationIdentity(identities[i]);\n"
			+ "        if (identity === appId)\n"
			+ "            return true;\n"
			+ "        var separator = identity.lastIndexOf(\".\");\n"
			+ "        if (separator >= 0 && identity.substring(separator + 1) === appId)\n"
			+ "            return true;\n"
			+ "    }\n"
			+ "    return false;\n"
			+ "}\n"
			+ "\n"
			+ "var wayplankDesktopHiddenClients = [];\n"
			+ "var wayplankShowingDesktop = false;\n"
			+ "\n"
			+ "function toggleDesktop () {\n"
			+ "    var allClients = getAllWindows();\n"
			+ "    var anyVisible = false;\n"
			+ "    allClients.forEach(function (client) {\n"
			+ "        if (!client || client.deleted === true || client.specialWindow === true)\n"
			+ "            return;\n"
			+ "        if (client.normalWindow !== false && client.minimized !== true && client.minimizable !== false) {\n"
			+ "            anyVisible = true;\n"
			+ "        }\n"
			+ "    });\n"
			+ "\n"
			+ "    if (anyVisible) {\n"
			+ "        wayplankDesktopHiddenClients = [];\n"
			+ "        allClients.forEach(function (client) {\n"
			+ "            if (!client || client.deleted === true || client.specialWindow === true)\n"
			+ "                return;\n"
			+ "            if (client.normalWindow !== false && client.minimized !== true && client.minimizable !== false) {\n"
			+ "                wayplankDesktopHiddenClients.push(String(client.internalId));\n"
			+ "                client.minimized = true;\n"
			+ "            }\n"
			+ "        });\n"
			+ "        wayplankShowingDesktop = true;\n"
			+ "        print(\"Wayplank: entered show desktop mode, minimized \" + wayplankDesktopHiddenClients.length + \" windows\");\n"
			+ "    } else {\n"
			+ "        var toRestore = wayplankDesktopHiddenClients;\n"
			+ "        wayplankDesktopHiddenClients = [];\n"
			+ "        wayplankShowingDesktop = false;\n"
			+ "        var lastClient = null;\n"
			+ "        allClients.forEach(function (client) {\n"
			+ "            if (!client || client.deleted === true)\n"
			+ "                return;\n"
			+ "            if (client.specialWindow === true || client.popupWindow === true || client.skipTaskbar === true)\n"
			+ "                return;\n"
			+ "            if (typeof client.normalWindow !== \"undefined\" && client.normalWindow === false)\n"
			+ "                return;\n"
			+ "            if (isWayplankOrIgnoredClient(client))\n"
			+ "                return;\n"
			+ "            var uuid = String(client.internalId);\n"
			+ "            if (toRestore.length > 0 ? (toRestore.indexOf(uuid) !== -1) : (client.minimized === true)) {\n"
			+ "                client.minimized = false;\n"
			+ "                lastClient = client;\n"
			+ "            }\n"
			+ "        });\n"
			+ "        if (lastClient) {\n"
			+ "            workspace.activeWindow = lastClient;\n"
			+ "        }\n"
			+ "        print(\"Wayplank: exited show desktop mode, restored \" + toRestore.length + \" windows\");\n"
			+ "    }\n"
			+ "}\n"
			+ "\n"
			+ "function applyWindowCommand (uuid, action) {\n"
			+ "    if (uuid === \"__reserve__\" || (uuid && String(uuid).indexOf(\"__reserve__:\") === 0)) {\n"
			+ "        var rKey = (String(uuid).indexOf(\"__reserve__:\") === 0) ? String(uuid).substring(\"__reserve__:\".length) : \"default\";\n"
			+ "        if (!rKey) rKey = \"default\";\n"
			+ "        if (action === \"release_reserve\") {\n"
			+ "            delete wayplankReserves[rKey];\n"
			+ "            return;\n"
			+ "        }\n"
			+ "        if (action && String(action).indexOf(\"set_reserve:\") === 0) {\n"
			+ "            var parts = String(action).split(\":\");\n"
			+ "            if (parts.length >= 4) {\n"
			+ "                var rEn = (parts[1] === \"1\");\n"
			+ "                var rTh = parseInt(parts[2], 10) || 0;\n"
			+ "                var rPos = parseInt(parts[3], 10);\n"
			+ "                if (isNaN(rPos)) rPos = 3;\n"
			+ "                var rMx = (parts.length >= 8) ? (parseInt(parts[4], 10) || 0) : 0;\n"
			+ "                var rMy = (parts.length >= 8) ? (parseInt(parts[5], 10) || 0) : 0;\n"
			+ "                var rMw = (parts.length >= 8) ? (parseInt(parts[6], 10) || 0) : 0;\n"
			+ "                var rMh = (parts.length >= 8) ? (parseInt(parts[7], 10) || 0) : 0;\n"
			+ "                if (!rEn || rTh <= 0) {\n"
			+ "                    delete wayplankReserves[rKey];\n"
			+ "                } else {\n"
			+ "                    wayplankReserves[rKey] = { enabled: true, thickness: rTh, pos: rPos, mx: rMx, my: rMy, mw: rMw, mh: rMh };\n"
			+ "                    clampAllWindowsToReserve();\n"
			+ "                }\n"
			+ "            }\n"
			+ "        }\n"
			+ "        return;\n"
			+ "    }\n"
			+ "    if (action === \"toggle_desktop\" || uuid === \"desktop\") {\n"
			+ "        toggleDesktop();\n"
			+ "        return;\n"
			+ "    }\n"
			+ "    var target = null;\n"
			+ "    var allClients = getAllWindows();\n"
			+ "    allClients.forEach(function (client) {\n"
			+ "        if (!client || client.deleted === true)\n"
			+ "            return;\n"
			+ "        if (String(client.internalId) === uuid)\n"
			+ "            target = client;\n"
			+ "    });\n"
			+ "    if (!target)\n"
			+ "        return;\n"
			+ "\n"
			+ "    var switchToDesktopIfNeeded = function (client) {\n"
			+ "        if (!client || client.onAllDesktops)\n"
			+ "            return;\n"
			+ "        if (client.desktops && client.desktops.length > 0 && typeof workspace.currentDesktop !== \"undefined\") {\n"
			+ "            if (typeof client.isOnDesktop === \"function\" ? !client.isOnDesktop(workspace.currentDesktop) : false) {\n"
			+ "                workspace.currentDesktop = client.desktops[0];\n"
			+ "            }\n"
			+ "        } else if (typeof client.desktop !== \"undefined\" && typeof workspace.currentDesktop !== \"undefined\") {\n"
			+ "            if (client.desktop > 0 && client.desktop !== workspace.currentDesktop) {\n"
			+ "                workspace.currentDesktop = client.desktop;\n"
			+ "            }\n"
			+ "        }\n"
			+ "    };\n"
			+ "\n"
			+ "    if (action === \"activate\") {\n"
			+ "        if (target.minimized)\n"
			+ "            target.minimized = false;\n"
			+ "        switchToDesktopIfNeeded(target);\n"
			+ "        workspace.activeWindow = target;\n"
			+ "    } else if (action === \"toggle\") {\n"
			+ "        if (target.minimized) {\n"
			+ "            target.minimized = false;\n"
			+ "            switchToDesktopIfNeeded(target);\n"
			+ "            workspace.activeWindow = target;\n"
			+ "        } else if (target === workspace.activeWindow) {\n"
			+ "            target.minimized = true;\n"
			+ "        } else {\n"
			+ "            switchToDesktopIfNeeded(target);\n"
			+ "            workspace.activeWindow = target;\n"
			+ "        }\n"
			+ "    } else if (action === \"minimize\") {\n"
			+ "        target.minimized = true;\n"
			+ "    } else if (action === \"close\") {\n"
			+ "        if (typeof target.closeWindow === \"function\")\n"
			+ "            target.closeWindow();\n"
			+ "        else if (typeof workspace.closeWindow === \"function\")\n"
			+ "            workspace.closeWindow(target);\n"
			+ "    }\n"
			+ "}\n"
			+ "\n"
			+ "function pollWayplankCommand () {\n"
			+ "    callDBus(wayplankService, wayplankPath, wayplankInterface, \"FetchPendingCommand\",\n"
			+ "        function (reply) {\n"
			+ "            if (!reply)\n"
			+ "                return;\n"
			+ "            try {\n"
			+ "                var data = JSON.parse(reply);\n"
			+ "                if (Array.isArray(data)) {\n"
			+ "                    data.forEach(function (cmd) {\n"
			+ "                        if (cmd && cmd.uuid)\n"
			+ "                            applyWindowCommand(cmd.uuid, cmd.action);\n"
			+ "                    });\n"
			+ "                } else if (data && data.uuid) {\n"
			+ "                    applyWindowCommand(data.uuid, data.action);\n"
			+ "                }\n"
			+ "            } catch (e) {\n"
			+ "                print(\"Wayplank: invalid pending command: \" + e);\n"
			+ "            }\n"
			+ "        });\n"
			+ "}\n"
			+ "\n"
			+ "print(\"Wayplank: KWin bridge script loaded, command channel ready\");\n"
			+ "\n"
			+ "var wayplankShortcutRegistered = registerShortcut(\n"
			+ "    wayplankShortcutName, wayplankShortcutTitle, \"\",\n"
			+ "    pollWayplankCommand);\n"
			+ "print(\"Wayplank: command shortcut registered: \" + wayplankShortcutRegistered);\n"
			+ "pollWayplankCommand();\n";

		static KWinBridge? instance;
		static string? window_state;
		static Json.Array? window_state_array = null;
		static Gee.ArrayList<WindowInfo> window_infos = new Gee.ArrayList<WindowInfo> ();
		static string? script_path;
		static int script_id = -1;
		static DBusConnection? dbus_connection;
		static uint dbus_registration_id = 0U;
		static string active_dbus_service = "net.launchpad.plank";
		static string active_kwin_path = "/net/launchpad/plank/KWin";
		static string active_shortcut_name = "WayplankApplyCommand";
		static uint kwin_watch_id = 0U;
		static string last_kwin_owner = "";
		static uint showing_desktop_signal_id = 0U;
		static uint plasma_edit_mode_signal_id = 0U;
		static bool handling_show_desktop = false;
		static bool plasma_edit_mode_active = false;
		static bool desktop_show_desktop_active = false;
		static bool has_panel_mon = false;
		static int panel_mon_x = 0;
		static int panel_mon_y = 0;
		static int panel_mon_w = 0;
		static int panel_mon_h = 0;
		public signal void state_changed ();
		public signal void bridge_reconnected ();

		public static bool get_primary_panel_monitor (out int x, out int y)
		{
			x = panel_mon_x;
			y = panel_mon_y;
			return has_panel_mon;
		}

		public static bool get_primary_panel_monitor_geometry (out int x, out int y, out int width, out int height)
		{
			x = panel_mon_x;
			y = panel_mon_y;
			width = panel_mon_w;
			height = panel_mon_h;
			return has_panel_mon;
		}

		public static unowned KWinBridge get_default ()
		{
			if (instance == null)
				instance = new KWinBridge ();
			return instance;
		}

		public static void update_window_state (string state)
		{
			if (window_state != null && window_state == state)
				return;
			window_state = state;
			window_infos = parse_window_infos (state);
			get_default ().state_changed ();
		}

		public static bool has_window_state ()
		{
			return window_state != null;
		}

		public static void register_dbus (DBusConnection connection, string object_path) throws GLib.IOError
		{
			int last_slash = object_path.last_index_of ("/");
			var kwin_path = "%s/KWin".printf (object_path.substring (0, last_slash));
			string dock_seg = (last_slash >= 0 && last_slash + 1 < object_path.length)
				? object_path.substring (last_slash + 1) : "dock1";
			string? uniq = connection.get_unique_name ();
			if (uniq != null && uniq != "")
				active_dbus_service = uniq;
			if (dbus_registration_id > 0U && dbus_connection == connection && active_kwin_path == kwin_path)
				return;
			if (dbus_registration_id > 0U && dbus_connection != null) {
				dbus_connection.unregister_object (dbus_registration_id);
				dbus_registration_id = 0U;
			}
			active_shortcut_name = (dock_seg == "" || dock_seg == "dock1")
				? "WayplankApplyCommand"
				: "WayplankApplyCommand_%s".printf (dock_seg);
			dbus_connection = connection;
			active_kwin_path = kwin_path;
			dbus_registration_id = connection.register_object<Plank.DBusKWinIface> (kwin_path, new KWinDbus ());
		}

		public static Gee.ArrayList<WindowInfo> get_window_infos ()
		{
			var result = new Gee.ArrayList<WindowInfo> ();
			result.add_all (window_infos);
			return result;
		}

		static Gee.ArrayList<WindowInfo> parse_window_infos (string state)
		{
			var result = new Gee.ArrayList<WindowInfo> ();
			window_state_array = null;
			try {
				var parser = new Json.Parser ();
				parser.load_from_data (state);
				var root = parser.get_root ();
				if (root == null || root.get_node_type () != Json.NodeType.ARRAY)
					return result;
				window_state_array = root.get_array ();
				foreach (var node in window_state_array.get_elements ()) {
					if (node.get_node_type () != Json.NodeType.OBJECT)
						continue;
					var json = node.get_object ();
					if (!json.has_member ("uuid") || json.get_null_member ("uuid"))
						continue;
					var uuid_str = json.get_string_member ("uuid") ?? "";
					if (uuid_str == "__wayplank_primary_panel__") {
						if (json.has_member ("x") && json.has_member ("y")) {
							panel_mon_x = (int) json.get_double_member ("x");
							panel_mon_y = (int) json.get_double_member ("y");
							panel_mon_w = (json.has_member ("width") && !json.get_null_member ("width")) ? (int) json.get_double_member ("width") : 0;
							panel_mon_h = (json.has_member ("height") && !json.get_null_member ("height")) ? (int) json.get_double_member ("height") : 0;
							has_panel_mon = true;
						}
						continue;
					}
					var raw_rc = (json.has_member ("resourceClass") && !json.get_null_member ("resourceClass")) ? (json.get_string_member ("resourceClass") ?? "") : "";
					var raw_rn = (json.has_member ("resourceName") && !json.get_null_member ("resourceName")) ? (json.get_string_member ("resourceName") ?? "") : "";
					var raw_capt = (json.has_member ("caption") && !json.get_null_member ("caption")) ? (json.get_string_member ("caption") ?? "") : "";
					var raw_dname = (json.has_member ("desktopFileName") && !json.get_null_member ("desktopFileName")) ? (json.get_string_member ("desktopFileName") ?? "") : "";
					var res_class_chk = raw_rc.down ();
					var res_name_chk = raw_rn.down ();
					var capt_chk = raw_capt.down ();
					var dname_chk = raw_dname.down ();
					if (res_class_chk == "wayplank" || res_class_chk == "plank" ||
					    res_class_chk == "net.launchpad.plank" || res_class_chk.has_prefix ("net.launchpad.plank.") ||
					    res_name_chk == "wayplank" || res_name_chk == "plank" ||
					    res_name_chk == "net.launchpad.plank" || res_name_chk.has_prefix ("net.launchpad.plank.") ||
					    dname_chk == "wayplank" || dname_chk == "plank" || dname_chk == "wayplank.desktop" || dname_chk == "plank.desktop" ||
					    dname_chk == "net.launchpad.plank" || dname_chk == "net.launchpad.plank.desktop" || dname_chk.has_prefix ("net.launchpad.plank.") ||
					    capt_chk == "wayplank" || capt_chk == "wayplank-hover" ||
					    capt_chk == "wayplank-folder-menu" || capt_chk == "wayplank-hover-cards" || capt_chk == "wayplank-poof")
						continue;
					var info = new WindowInfo ();
					info.Id = uuid_str;
					info.DesktopFileName = raw_dname;
					info.ResourceClass = raw_rc;
					info.ResourceName = raw_rn;
					if (info.DesktopFileName != "")
						info.ApplicationId = normalize_resource_id (info.DesktopFileName);
					else if (info.ResourceClass != "")
						info.ApplicationId = normalize_resource_id (info.ResourceClass);
					else
						info.ApplicationId = normalize_resource_id (info.ResourceName);
					info.Minimized = json.has_member ("minimized") && !json.get_null_member ("minimized") && json.get_boolean_member ("minimized");
					info.Active = json.has_member ("active") && !json.get_null_member ("active") && json.get_boolean_member ("active");
					info.Maximized = json.has_member ("maximized") && !json.get_null_member ("maximized") && json.get_boolean_member ("maximized");
					info.Fullscreen = json.has_member ("fullscreen") && !json.get_null_member ("fullscreen") && json.get_boolean_member ("fullscreen");
					info.IsDialog = json.has_member ("normal") && !json.get_null_member ("normal") && !json.get_boolean_member ("normal");
					info.DemandsAttention = json.has_member ("demandsAttention") && !json.get_null_member ("demandsAttention") && json.get_boolean_member ("demandsAttention");
					info.CurrentDesktop = !json.has_member ("currentDesktop") || json.get_null_member ("currentDesktop") || json.get_boolean_member ("currentDesktop");
					info.MinimizedSequence = (json.has_member ("minimizedSequence") && !json.get_null_member ("minimizedSequence")) ? json.get_int_member ("minimizedSequence") : 0;
					info.Caption = raw_capt;
					info.Pid = (json.has_member ("pid") && !json.get_null_member ("pid")) ? (int) json.get_int_member ("pid") : 0;
					if (info.Pid > 0) {
						var snap = Hal.Apps.inspect_process (info.Pid, false);
						info.Cmdline = snap.full_cmdline;
						info.Executable = snap.executable_comm;
					}
					if (json.has_member ("x") && json.has_member ("y") && json.has_member ("width") && json.has_member ("height"))
						info.Geometry = { (int) json.get_double_member ("x"), (int) json.get_double_member ("y"),
							(int) json.get_double_member ("width"), (int) json.get_double_member ("height") };
					result.add (info);
				}
			} catch (Error e) {
				debug ("Unable to convert KWin window state: %s", e.message);
			}
			return result;
		}

		class CommandEntry {
			public string uuid;
			public string action;

			public CommandEntry (string uuid, string action)
			{
				this.uuid = uuid;
				this.action = action;
			}
		}

		static Gee.ArrayList<CommandEntry> pending_commands = new Gee.ArrayList<CommandEntry> ();

		/**
		 * Queues a window command (e.g. "activate", "toggle", or "close") to be applied
		 * the next time the KWin script polls for pending commands.
		 */
		public static bool queue_command (string uuid, string action)
		{
			if (is_shutting_down || script_id < 0 || uuid == "" || action == "")
				return false;
			if (DbusBroker.get_default ().get_session_bus () == null)
				return false;
			debug ("Wayplank: queued KWin command uuid=%s action=%s", uuid, action);
			pending_commands.add (new CommandEntry (uuid, action));
			invoke_apply_shortcut ();
			return true;
		}

		static bool is_shutting_down = false;
		static uint reload_retry_timer_id = 0U;
		static int reload_retry_attempts = 0;
		static int64 last_script_start_us = 0;

		static string get_kwin_plugin_name ()
		{
			return "wayplank-bridge-%s".printf (active_shortcut_name);
		}

		class ReserveEntry {
			public bool enabled;
			public int thickness;
			public Gtk.PositionType position;
			public Gdk.Rectangle mon_geom;

			public ReserveEntry (bool enabled, int thickness, Gtk.PositionType position, Gdk.Rectangle mon_geom)
			{
				this.enabled = enabled;
				this.thickness = thickness;
				this.position = position;
				this.mon_geom = mon_geom;
			}
		}

		static Gee.HashMap<string, ReserveEntry> reserve_states = new Gee.HashMap<string, ReserveEntry> ();

		public static void set_reserve_space (bool enabled, int thickness, Gtk.PositionType position)
		{
			set_reserve_space_for_monitor ("default", Gdk.Rectangle (), enabled, thickness, position);
		}

		public static void set_reserve_space_for (string dock_key, bool enabled, int thickness, Gtk.PositionType position)
		{
			set_reserve_space_for_monitor (dock_key, Gdk.Rectangle (), enabled, thickness, position);
		}

		static void enqueue_reserve_space_command (string key, ReserveEntry st)
		{
			if (is_shutting_down)
				return;
			string target_uuid = "__reserve__:%s".printf (key);
			for (int i = pending_commands.size - 1; i >= 0; i--) {
				if (pending_commands.get (i).uuid == target_uuid)
					pending_commands.remove_at (i);
			}
			string act = "set_reserve:%d:%d:%d:%d:%d:%d:%d".printf (
				st.enabled ? 1 : 0, st.thickness, (int) st.position,
				st.mon_geom.x, st.mon_geom.y, st.mon_geom.width, st.mon_geom.height);
			pending_commands.add (new CommandEntry (target_uuid, act));
		}

		public static void set_reserve_space_for_monitor (string dock_key, Gdk.Rectangle mon_geom, bool enabled, int thickness, Gtk.PositionType position)
		{
			string key = (dock_key != "") ? dock_key : "default";
			var st = new ReserveEntry (enabled, thickness, position, mon_geom);
			reserve_states.set (key, st);
			enqueue_reserve_space_command (key, st);
			if (!is_shutting_down && script_id >= 0)
				invoke_apply_shortcut ();
		}

		public static void release_reserve_space_for (string dock_key)
		{
			string key = (dock_key != "") ? dock_key : "default";
			reserve_states.unset (key);
			if (is_shutting_down)
				return;
			string target_uuid = "__reserve__:%s".printf (key);
			for (int i = pending_commands.size - 1; i >= 0; i--) {
				if (pending_commands.get (i).uuid == target_uuid)
					pending_commands.remove_at (i);
			}
			pending_commands.add (new CommandEntry (target_uuid, "release_reserve"));
			if (script_id >= 0)
				invoke_apply_shortcut ();
		}

		static void replay_active_reserves ()
		{
			if (is_shutting_down)
				return;
			bool any_queued = false;
			foreach (var entry in reserve_states.entries) {
				var st = entry.value;
				if (st.enabled && st.thickness > 0) {
					enqueue_reserve_space_command (entry.key, st);
					any_queued = true;
				}
			}
			if (any_queued && script_id >= 0)
				invoke_apply_shortcut ();
		}
		
		/**
		 * Triggers the KWin script's registered global shortcut via KGlobalAccel's
		 * D-Bus interface asynchronously (NO_AUTO_START), avoiding main-thread stalls.
		 */
		static void invoke_apply_shortcut ()
		{
			var connection = DbusBroker.get_default ().get_session_bus ();
			if (connection == null)
				return;
			connection.call.begin ("org.kde.kglobalaccel", "/component/kwin",
				"org.kde.kglobalaccel.Component", "invokeShortcut",
				new Variant ("(s)", active_shortcut_name),
				null, DBusCallFlags.NO_AUTO_START, 250, null, (obj, res) => {
					try {
						connection.call.end (res);
					} catch (Error e) {
						debug ("Wayplank: unable to invoke KWin shortcut (%s)", e.message);
					}
				});
		}

		/**
		 * Returns and clears the currently queued commands as a JSON string array,
		 * or an empty string if none is pending. Called by the KWin script.
		 */
		public static string fetch_pending_command ()
		{
			if (pending_commands.is_empty)
				return "";
			
			var builder = new Json.Builder ();
			builder.begin_array ();
			foreach (var cmd in pending_commands) {
				debug ("Wayplank: KWin script fetched pending command uuid=%s action=%s", cmd.uuid, cmd.action);
				builder.begin_object ();
				builder.set_member_name ("uuid");
				builder.add_string_value (cmd.uuid);
				builder.set_member_name ("action");
				builder.add_string_value (cmd.action);
				builder.end_object ();
			}
			pending_commands.clear ();
			builder.end_array ();

			var generator = new Json.Generator ();
			generator.set_root (builder.get_root ());
			return generator.to_data (null);
		}

		static string normalize_resource_id (string id)
		{
			var normalized = id.down ();
			if (normalized.has_suffix (".desktop"))
				normalized = normalized.substring (0, normalized.length - ".desktop".length);
			return normalized;
		}

		static void cancel_reload_retry ()
		{
			if (reload_retry_timer_id > 0U) {
				GLib.Source.remove (reload_retry_timer_id);
				reload_retry_timer_id = 0U;
			}
			reload_retry_attempts = 0;
		}

		static void unload_existing_script (DBusConnection? connection)
		{
			if (connection == null)
				return;
			if (script_id >= 0) {
				try {
					connection.call_sync ("org.kde.KWin", "/Scripting/Script%d".printf (script_id),
						"org.kde.kwin.Script", "stop", null, null,
						DBusCallFlags.NO_AUTO_START, 300, null);
				} catch (Error e) {
					debug ("Unable to stop KWin script %d: %s", script_id, e.message);
				}
			}
			// Always unload independently of stop() result (by pluginName and by script_path).
			try {
				connection.call_sync ("org.kde.KWin", "/Scripting",
					"org.kde.kwin.Scripting", "unloadScript",
					new Variant ("(s)", get_kwin_plugin_name ()), null,
					DBusCallFlags.NO_AUTO_START, 300, null);
			} catch (Error e) { }
			if (script_path != null) {
				try {
					connection.call_sync ("org.kde.KWin", "/Scripting",
						"org.kde.kwin.Scripting", "unloadScript",
						new Variant ("(s)", script_path), null,
						DBusCallFlags.NO_AUTO_START, 300, null);
				} catch (Error e) { }
			}
			script_id = -1;
		}

		public static void cleanup ()
		{
			is_shutting_down = true;
			last_script_start_us = 0;
			cancel_reload_retry ();
			reserve_states.clear ();
			window_state = null;
			window_state_array = null;
			if (showing_desktop_signal_id > 0U || plasma_edit_mode_signal_id > 0U) {
				var connection = DbusBroker.get_default ().get_session_bus ();
				if (connection != null) {
					if (showing_desktop_signal_id > 0U)
						connection.signal_unsubscribe (showing_desktop_signal_id);
					if (plasma_edit_mode_signal_id > 0U)
						connection.signal_unsubscribe (plasma_edit_mode_signal_id);
				}
				showing_desktop_signal_id = 0U;
				plasma_edit_mode_signal_id = 0U;
			}
			plasma_edit_mode_active = false;
			desktop_show_desktop_active = false;

			if (kwin_watch_id > 0U) {
				DbusBroker.get_default ().unwatch_name (kwin_watch_id);
				kwin_watch_id = 0U;
			}

			if (dbus_registration_id > 0U && dbus_connection != null) {
				dbus_connection.unregister_object (dbus_registration_id);
				dbus_registration_id = 0U;
			}
			dbus_connection = null;

			unload_existing_script (DbusBroker.get_default ().get_session_bus ());

			if (script_path == null)
				return;

			if (FileUtils.remove (script_path) != 0)
				debug ("Unable to remove temporary KWin script '%s'", script_path);
			script_path = null;
		}

		public static void reload_script ()
		{
			if (is_shutting_down)
				return;
			cancel_reload_retry ();
			unload_existing_script (DbusBroker.get_default ().get_session_bus ());

			if (script_path != null) {
				if (FileUtils.remove (script_path) != 0)
					debug ("Unable to remove temporary KWin script '%s'", script_path);
				script_path = null;
			}

			start ();
			if (script_id >= 0) {
				replay_active_reserves ();
				get_default ().bridge_reconnected ();
			} else {
				schedule_reload_retry ();
			}
		}

		static void schedule_reload_retry ()
		{
			if (is_shutting_down || reload_retry_timer_id > 0U || reload_retry_attempts >= 5)
				return;
			reload_retry_attempts++;
			uint delay_ms = (reload_retry_attempts == 1) ? 350U : (reload_retry_attempts == 2 ? 1000U : 2000U);
			reload_retry_timer_id = GLib.Timeout.add (delay_ms, () => {
				reload_retry_timer_id = 0U;
				if (is_shutting_down)
					return GLib.Source.REMOVE;
				start ();
				if (script_id >= 0) {
					reload_retry_attempts = 0;
					replay_active_reserves ();
					get_default ().bridge_reconnected ();
				} else {
					schedule_reload_retry ();
				}
				return GLib.Source.REMOVE;
			});
		}

		public static void handle_system_resume ()
		{
			if (is_shutting_down)
				return;

			// Guard against re-entrant reload triggered by bridge_reconnected() -> refresh_docks()
			if (script_id >= 0 && last_script_start_us > 0
				&& (GLib.get_monotonic_time () - last_script_start_us) < 2000000) {
				return;
			}

			if (script_id >= 0 && script_path != null) {
				try {
					var connection = DbusBroker.get_default ().get_session_bus ();
					if (connection != null) {
						var result = connection.call_sync ("org.kde.KWin", "/Scripting",
							"org.kde.kwin.Scripting", "isScriptLoaded",
							new Variant ("(s)", get_kwin_plugin_name ()),
							new VariantType ("(b)"), DBusCallFlags.NO_AUTO_START, 250, null);
						bool is_loaded = false;
						result.get ("(b)", out is_loaded);
						if (is_loaded) {
							debug ("Wayplank: KWin bridge script is already alive across resume, skipping reload");
							return;
						}
					}
				} catch (Error e) {
					debug ("Wayplank: KWin script check failed: %s", e.message);
				}
			}

			reload_script ();
		}

		public static bool any_window_intersects (Gdk.Rectangle dock_rect)
		{
			return window_intersects (dock_rect, false, false);
		}

		public static bool active_window_intersects (Gdk.Rectangle dock_rect)
		{
			return window_intersects (dock_rect, true, false);
		}

		public static bool maximized_window_intersects (Gdk.Rectangle dock_rect)
		{
			return window_intersects (dock_rect, false, true);
		}

		static bool is_wayplank_json_window (Json.Object window)
		{
			if (!window.has_member ("resourceClass") || window.get_null_member ("resourceClass"))
				return false;
			string rc = (window.get_string_member ("resourceClass") ?? "").down ();
			return (rc == "wayplank" || rc == "plank" || rc == "net.launchpad.plank" || rc.has_prefix ("net.launchpad.plank."));
		}

		public static bool fullscreen_window_intersects (Gdk.Rectangle dock_rect)
		{
			if (plasma_edit_mode_active || desktop_show_desktop_active)
				return true;

			if (window_state_array == null)
				return false;

			foreach (var node in window_state_array.get_elements ()) {
				if (node.get_node_type () != Json.NodeType.OBJECT)
					continue;
				var window = node.get_object ();
				if (window.has_member ("uuid") && !window.get_null_member ("uuid") && window.get_string_member ("uuid") == "__wayplank_primary_panel__")
					continue;
				if (is_wayplank_json_window (window))
					continue;
				if (window.has_member ("minimized") && window.get_boolean_member ("minimized"))
					continue;
				if (window.has_member ("normal") && !window.get_boolean_member ("normal"))
					continue;
				if (window.has_member ("visible") && !window.get_boolean_member ("visible"))
					continue;
				if (window.has_member ("currentDesktop") && !window.get_boolean_member ("currentDesktop"))
					continue;
				if (!window.has_member ("active") || !window.get_boolean_member ("active"))
					continue;
				if (!window.has_member ("fullscreen") || !window.get_boolean_member ("fullscreen"))
					continue;
				if (!window.has_member ("x") || !window.has_member ("y")
					|| !window.has_member ("width") || !window.has_member ("height"))
					continue;

				Gdk.Rectangle window_rect = {
					(int) window.get_double_member ("x"),
					(int) window.get_double_member ("y"),
					(int) window.get_double_member ("width"),
					(int) window.get_double_member ("height")
				};
				if (window_rect.intersect (dock_rect, null))
					return true;
			}

			return false;
		}

		static bool window_intersects (Gdk.Rectangle dock_rect, bool active_only, bool maximized_only)
		{
			if (window_state_array == null)
				return false;

			foreach (var node in window_state_array.get_elements ()) {
				if (node.get_node_type () != Json.NodeType.OBJECT)
					continue;
				var window = node.get_object ();
				if (window.has_member ("uuid") && !window.get_null_member ("uuid") && window.get_string_member ("uuid") == "__wayplank_primary_panel__")
					continue;
				if (is_wayplank_json_window (window))
					continue;
				if (window.has_member ("minimized") && window.get_boolean_member ("minimized"))
					continue;
				if (window.has_member ("normal") && !window.get_boolean_member ("normal"))
					continue;
				if (window.has_member ("visible") && !window.get_boolean_member ("visible"))
					continue;
				if (window.has_member ("currentDesktop") && !window.get_boolean_member ("currentDesktop"))
					continue;
				if (active_only && (!window.has_member ("active") || !window.get_boolean_member ("active")))
					continue;
				if (maximized_only && (!window.has_member ("maximized") || !window.get_boolean_member ("maximized")))
					continue;
				if (!window.has_member ("x") || !window.has_member ("y")
					|| !window.has_member ("width") || !window.has_member ("height"))
					continue;

				Gdk.Rectangle window_rect = {
					(int) window.get_double_member ("x"),
					(int) window.get_double_member ("y"),
					(int) window.get_double_member ("width"),
					(int) window.get_double_member ("height")
				};
				if (window_rect.intersect (dock_rect, null))
					return true;
			}

			return false;
		}

		public static bool has_maximized_window_on_current_desktop (Gdk.Rectangle? mon_geom = null)
		{
			if (window_state_array == null)
				return false;

			foreach (var node in window_state_array.get_elements ()) {
				if (node.get_node_type () != Json.NodeType.OBJECT)
					continue;
				var window = node.get_object ();
				if (window.has_member ("uuid") && !window.get_null_member ("uuid") && window.get_string_member ("uuid") == "__wayplank_primary_panel__")
					continue;
				if (is_wayplank_json_window (window))
					continue;
				if (window.has_member ("minimized") && window.get_boolean_member ("minimized"))
					continue;
				if (window.has_member ("normal") && !window.get_boolean_member ("normal"))
					continue;
				if (window.has_member ("visible") && !window.get_boolean_member ("visible"))
					continue;
				if (window.has_member ("currentDesktop") && !window.get_boolean_member ("currentDesktop"))
					continue;

				if (mon_geom != null && mon_geom.width > 0) {
					double wx = window.has_member ("x") ? window.get_double_member ("x") : 0.0;
					double ww = window.has_member ("width") ? window.get_double_member ("width") : 0.0;
					double wy = window.has_member ("y") ? window.get_double_member ("y") : 0.0;
					double wh = window.has_member ("height") ? window.get_double_member ("height") : 0.0;
					if (wx + ww <= mon_geom.x || wx >= mon_geom.x + mon_geom.width ||
						wy + wh <= mon_geom.y || wy >= mon_geom.y + mon_geom.height) {
						continue;
					}
				}

				bool is_max = window.has_member ("maximized") && window.get_boolean_member ("maximized");
				double y = window.has_member ("y") ? window.get_double_member ("y") : 999.0;
				double mon_top = (mon_geom != null) ? mon_geom.y : 0.0;
				if (is_max || (y <= mon_top + 36.0 && y >= mon_top))
					return true;
			}

			return false;
		}

		static string get_kwin_script_dir ()
		{
			var runtime_dir = Environment.get_user_runtime_dir ();
			if (runtime_dir != null && runtime_dir != "" && FileUtils.test (runtime_dir, FileTest.IS_DIR))
				return runtime_dir;
			return "/tmp";
		}

		static bool is_pid_alive (int pid)
		{
			if (pid <= 0)
				return false;
			if (pid == (int) Posix.getpid ())
				return true;
			if (Posix.kill ((Posix.pid_t) pid, 0) == 0)
				return true;
			return (Posix.errno == Posix.EPERM);
		}

		static void clean_old_script_files ()
		{
			DBusConnection? conn = DbusBroker.get_default ().get_session_bus ();

			string[] dirs = { get_kwin_script_dir (), "/tmp" };
			string seen_dir = "";
			foreach (unowned string dir_path in dirs) {
				if (dir_path == seen_dir || !FileUtils.test (dir_path, FileTest.IS_DIR))
					continue;
				seen_dir = dir_path;
				try {
					var tmp_dir = File.new_for_path (dir_path);
					var enumerator = tmp_dir.enumerate_children ("standard::name,unix::uid", FileQueryInfoFlags.NONE);
					FileInfo? info = null;
					while ((info = enumerator.next_file ()) != null) {
						var name = info.get_name ();
						if (name.has_prefix ("wayplank-kwin-") && name.has_suffix (".js")) {
							if (info.has_attribute (FileAttribute.UNIX_UID)
								&& info.get_attribute_uint32 (FileAttribute.UNIX_UID) != (uint32) Posix.getuid ())
								continue;
							var pid_str = name.substring ("wayplank-kwin-".length, name.length - "wayplank-kwin-".length - ".js".length);
							int parsed_pid = int.parse (pid_str);
							if (is_pid_alive (parsed_pid))
								continue;
							var full_path = Path.build_filename (dir_path, name);
							if (conn != null) {
								try {
									conn.call_sync ("org.kde.KWin", "/Scripting",
										"org.kde.kwin.Scripting", "unloadScript",
										new Variant ("(s)", full_path), null,
										DBusCallFlags.NONE, 200, null);
								} catch (Error e) {}
							}
							FileUtils.remove (full_path);
						}
					}
				} catch (Error e) {}
			}
		}

		static void setup_kwin_watcher ()
		{
			if (kwin_watch_id > 0U)
				return;

			kwin_watch_id = DbusBroker.get_default ().watch_session_name (
				"org.kde.KWin",
				BusNameWatcherFlags.NONE,
				on_kwin_appeared,
				on_kwin_vanished
			);
		}

		static void setup_showing_desktop_listener (DBusConnection? conn = null)
		{
			var connection = conn != null ? conn : DbusBroker.get_default ().get_session_bus ();
			if (connection == null)
				return;
			if (showing_desktop_signal_id == 0U) {
				showing_desktop_signal_id = connection.signal_subscribe (
					"org.kde.KWin",
					"org.kde.KWin",
					"showingDesktopChanged",
					"/KWin",
					null,
					DBusSignalFlags.NONE,
					on_showing_desktop_changed
				);
				debug ("KWinBridge: subscribed to org.kde.KWin showingDesktopChanged signal (id=%u)", showing_desktop_signal_id);
			}
			if (plasma_edit_mode_signal_id == 0U) {
				plasma_edit_mode_signal_id = connection.signal_subscribe (
					"org.kde.plasmashell",
					"org.freedesktop.DBus.Properties",
					"PropertiesChanged",
					"/PlasmaShell",
					"org.kde.PlasmaShell",
					DBusSignalFlags.NONE,
					on_plasma_properties_changed
				);
				plasma_edit_mode_active = query_plasma_edit_mode (connection);
				debug ("KWinBridge: subscribed to org.kde.PlasmaShell PropertiesChanged (id=%u, editMode=%s)",
					plasma_edit_mode_signal_id, plasma_edit_mode_active ? "true" : "false");
			}
		}

		static bool query_plasma_edit_mode (DBusConnection connection)
		{
			try {
				var res = connection.call_sync (
					"org.kde.plasmashell",
					"/PlasmaShell",
					"org.freedesktop.DBus.Properties",
					"Get",
					new Variant ("(ss)", "org.kde.PlasmaShell", "editMode"),
					new VariantType ("(v)"),
					DBusCallFlags.NO_AUTO_START,
					150,
					null
				);
				Variant inner = res.get_child_value (0).get_variant ();
				if (inner.is_of_type (VariantType.BOOLEAN))
					return inner.get_boolean ();
			} catch (Error e) {
				// org.kde.plasmashell may not be running on non-Plasma KWin sessions (e.g. LXQt/XFCE on KWin)
			}
			return false;
		}

		static void on_plasma_properties_changed (DBusConnection connection,
		                                          string? sender_name,
		                                          string object_path,
		                                          string interface_name,
		                                          string signal_name,
		                                          Variant parameters)
		{
			if (!parameters.is_of_type (new VariantType ("(sa{sv}as)")))
				return;

			string iface_name = "";
			VariantIter changed_props;
			parameters.get ("(sa{sv}as)", out iface_name, out changed_props, null);
			if (iface_name != "org.kde.PlasmaShell")
				return;

			string key;
			Variant val;
			while (changed_props.next ("{sv}", out key, out val)) {
				if (key == "editMode" && val.is_of_type (VariantType.BOOLEAN)) {
					bool new_edit_mode = val.get_boolean ();
					if (plasma_edit_mode_active != new_edit_mode) {
						plasma_edit_mode_active = new_edit_mode;
						if (!new_edit_mode)
							desktop_show_desktop_active = false;
						debug ("KWinBridge: KDE Plasma editMode changed to %s", new_edit_mode ? "true" : "false");
						get_default ().state_changed ();
					}
				}
			}
		}

		static bool is_show_desktop_leader (DBusConnection connection)
		{
			string? my_unique = connection.get_unique_name ();
			if (my_unique == null || my_unique == "")
				return true;
			try {
				var res = connection.call_sync (
					"org.freedesktop.DBus",
					"/org/freedesktop/DBus",
					"org.freedesktop.DBus",
					"GetNameOwner",
					new Variant ("(s)", "net.launchpad.plank"),
					new VariantType ("(s)"),
					DBusCallFlags.NO_AUTO_START,
					100,
					null
				);
				string owner = "";
				res.get ("(s)", out owner);
				if (owner != "" && owner != my_unique)
					return false;
			} catch (Error e) {
				// No primary net.launchpad.plank owner running; act as fallback leader.
			}
			return true;
		}

		static void on_showing_desktop_changed (DBusConnection connection,
		                                        string? sender_name,
		                                        string object_path,
		                                        string interface_name,
		                                        string signal_name,
		                                        Variant parameters)
		{
			if (handling_show_desktop)
				return;

			bool showing = false;
			parameters.get ("(b)", out showing);
			debug ("KWinBridge: showingDesktopChanged received showing=%s", showing ? "true" : "false");

			if (showing) {
				if (plasma_edit_mode_active || query_plasma_edit_mode (connection)) {
					plasma_edit_mode_active = true;
					desktop_show_desktop_active = true;
					debug ("KWinBridge: desktop editMode initiated showingDesktop=true; letting it pass and hiding dock");
					get_default ().state_changed ();
					return;
				}

				if (!is_show_desktop_leader (connection))
					return;

				handling_show_desktop = true;
				try {
					connection.call_sync ("org.kde.KWin", "/KWin",
						"org.kde.KWin", "showDesktop",
						new Variant ("(b)", false), null,
						DBusCallFlags.NONE, 250, null);
				} catch (Error e) {
					debug ("KWinBridge: failed to reset KWin showDesktop: %s", e.message);
				}

				queue_command ("desktop", "toggle_desktop");
				handling_show_desktop = false;
			} else if (desktop_show_desktop_active || plasma_edit_mode_active) {
				desktop_show_desktop_active = false;
				plasma_edit_mode_active = query_plasma_edit_mode (connection);
				get_default ().state_changed ();
			}
		}

		static void on_kwin_appeared (DBusConnection connection, string name, string name_owner)
		{
			message ("KWinBridge: org.kde.KWin appeared on D-Bus (owner=%s), ensuring bridge script is active", name_owner);
			setup_showing_desktop_listener (connection);
			if (script_id >= 0 && script_path != null && (last_kwin_owner == "" || last_kwin_owner == name_owner)) {
				last_kwin_owner = name_owner;
				debug ("KWinBridge: bridge script (id %d) is already active for current KWin owner", script_id);
				return;
			}
			last_kwin_owner = name_owner;
			reload_script ();
		}

		static void on_kwin_vanished (DBusConnection? connection, string name)
		{
			message ("KWinBridge: org.kde.KWin vanished from D-Bus, resetting bridge state");
			if (showing_desktop_signal_id > 0U) {
				if (connection != null)
					connection.signal_unsubscribe (showing_desktop_signal_id);
				showing_desktop_signal_id = 0U;
			}
			if (plasma_edit_mode_signal_id > 0U) {
				if (connection != null)
					connection.signal_unsubscribe (plasma_edit_mode_signal_id);
				plasma_edit_mode_signal_id = 0U;
			}
			plasma_edit_mode_active = false;
			desktop_show_desktop_active = false;
			last_kwin_owner = "";
			script_id = -1;
			if (script_path != null) {
				FileUtils.remove (script_path);
				script_path = null;
			}
		}

		static string build_kwin_script (DBusConnection? connection)
		{
			if (connection != null) {
				string? uniq = connection.get_unique_name ();
				if (uniq != null && uniq != "")
					active_dbus_service = uniq;
			}
			string human_title = (active_shortcut_name == "WayplankApplyCommand")
				? "Wayplank: Apply pending window command"
				: "Wayplank: Apply pending window command (%s)".printf (active_shortcut_name);
			return "var wayplankService = \"%s\";\n".printf (active_dbus_service)
				+ "var wayplankPath = \"%s\";\n".printf (active_kwin_path)
				+ "var wayplankInterface = \"net.launchpad.plank.KWin\";\n"
				+ "var wayplankShortcutName = \"%s\";\n".printf (active_shortcut_name)
				+ "var wayplankShortcutTitle = \"%s\";\n".printf (human_title)
				+ KWIN_SCRIPT_BODY;
		}

		public static void start ()
		{
			if (!environment_is_session_desktop (XdgSessionDesktop.KDE)
				|| !environment_is_session_type (XdgSessionType.WAYLAND))
				return;

			setup_kwin_watcher ();
			setup_showing_desktop_listener ();
			clean_old_script_files ();

			try {
				var connection = DbusBroker.get_default ().get_session_bus ();
				if (connection == null)
					return;
				is_shutting_down = false;
				unload_existing_script (connection);
				int self_pid = Hal.Runtime.get_current_pid ();
				script_path = Path.build_filename (get_kwin_script_dir (), "wayplank-kwin-%i.js".printf (self_pid));
				FileUtils.set_contents (script_path, build_kwin_script (connection));
				string plugin_name = get_kwin_plugin_name ();
				var result = connection.call_sync ("org.kde.KWin", "/Scripting",
					"org.kde.kwin.Scripting", "loadScript",
					new Variant ("(ss)", script_path, plugin_name),
					new VariantType ("(i)"), DBusCallFlags.NO_AUTO_START, 1500, null);
				int loaded_id = result.get_child_value (0).get_int32 ();
				if (loaded_id < 0) {
					warning ("KWin Scripting.loadScript returned %d for %s", loaded_id, script_path);
					script_id = -1;
					return;
				}
				script_id = loaded_id;
				last_script_start_us = GLib.get_monotonic_time ();
				try {
					connection.call_sync ("org.kde.KWin", "/Scripting/Script%d".printf (script_id),
						"org.kde.kwin.Script", "run", null, null,
						DBusCallFlags.NO_AUTO_START, 1000, null);
				} catch (Error run_err) {
					connection.call_sync ("org.kde.KWin", "/Scripting",
						"org.kde.kwin.Scripting", "start", null, null,
						DBusCallFlags.NO_AUTO_START, 1500, null);
				}
				debug ("KWin bridge script loaded (id %d, plugin %s)", script_id, plugin_name);
			} catch (Error e) {
				warning ("Unable to start KWin bridge: %s", e.message);
			}
		}
	}
}
