/*
 *  Copyright (C) 2011-2012 Robert Dyer, Michal Hruby, Rico Tzschichholz
 *  Copyright (C) 2026-2027 Sergio Melas
 *
 *  This file is part of WayPlank.
 *
 *  WayPlank is free software: you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation, either version 3 of the License, or
 *  (at your option) any later version.
 *
 *  WayPlank is distributed in the hope that it will be useful,
 *  WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#pragma once

#define PACKAGE_NAME "WayPlank"
#define PACKAGE_TARNAME "wayplank"
#ifndef PACKAGE_VERSION
#error "PACKAGE_VERSION must be defined from root VERSION file ([Release] Version)"
#endif
#ifndef PACKAGE_VERSION_DECO
#error "PACKAGE_VERSION_DECO must be defined from root VERSION file ([Release] Decoration)"
#endif
#ifndef PACKAGE_YEAR
#error "PACKAGE_YEAR must be defined from root VERSION file ([Release] Year)"
#endif
#ifndef PACKAGE_STRING
#define PACKAGE_STRING "WayPlank " PACKAGE_VERSION
#endif
#ifndef PACKAGE_BUGREPORT
#error "PACKAGE_BUGREPORT must be defined from root VERSION file ([Release] IssuesUrl)"
#endif
#ifndef PACKAGE_URL
#error "PACKAGE_URL must be defined from root VERSION file ([Release] Homepage)"
#endif
#ifndef VERSION
#define VERSION PACKAGE_VERSION
#endif
#define GETTEXT_PACKAGE "wayplank"

#ifndef _WIN32
#define PREFIX "/usr"
#define DATADIR "/usr/share"
#define PKGDATADIR "/usr/share/wayplank"
#else
#define PREFIX "."
#define DATADIR "./share"
#define PKGDATADIR "./share/wayplank"
#endif
#define RELEASE_NAME "WayPlank"
#ifndef VERSION_INFO
#define VERSION_INFO "WayPlank " PACKAGE_VERSION " - " PACKAGE_VERSION_DECO
#endif
#define TEST_DATA_DIR ""

#include <glib/gi18n-lib.h>
const char *wayplank_i18n_get (const char *msgid);
#undef _
#define _(String) ((char *) wayplank_i18n_get (String))
