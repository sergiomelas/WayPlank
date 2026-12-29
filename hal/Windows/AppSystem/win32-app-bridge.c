/*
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
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

#ifdef _WIN32
#ifdef DATADIR
#undef DATADIR
#endif
#ifndef COBJMACROS
#define COBJMACROS
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <ole2.h>
#include <objbase.h>
#include <propsys.h>
#include <shlobj.h>
#include <shobjidl.h>
#include <shellapi.h>
#include <shlwapi.h>
#include <commoncontrols.h>
#include <tlhelp32.h>
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <wctype.h>
#endif

#include "win32-app-bridge.h"

#ifdef _WIN32

static const GUID WP_CLSID_ShellLink =
	{ 0x00021401, 0x0000, 0x0000, { 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46 } };
static const GUID WP_IID_IShellLinkW =
	{ 0x000214F9, 0x0000, 0x0000, { 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46 } };
static const GUID WP_IID_IPersistFile =
	{ 0x0000010B, 0x0000, 0x0000, { 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46 } };
static const GUID WP_IID_IImageList =
	{ 0x46EB5926, 0x582E, 0x4017, { 0x9F, 0xDF, 0xE8, 0x99, 0x8D, 0xAA, 0x09, 0x50 } };
static const GUID WP_APP_IID_IPropertyStore =
	{ 0x886D8EEB, 0x8CF2, 0x4446, { 0x8D, 0x02, 0xCD, 0xBA, 0x1D, 0xBD, 0xCF, 0x99 } };
static const GUID WP_CLSID_ApplicationDocumentLists =
	{ 0x86BEC222, 0x30F2, 0x47E0, { 0x9F, 0x25, 0x60, 0xD1, 0x1C, 0xD7, 0x5C, 0x28 } };
static const GUID WP_IID_IApplicationDocumentLists =
	{ 0x3C594F9F, 0x9F30, 0x47A1, { 0x97, 0x9A, 0xC9, 0xE8, 0x3D, 0x3D, 0x0A, 0x06 } };
static const GUID WP_IID_IObjectArray =
	{ 0x92CA9DCD, 0x5622, 0x4BBA, { 0xA8, 0x05, 0x5E, 0x9F, 0x54, 0x1B, 0xD8, 0xC9 } };
static const GUID WP_IID_IShellItem =
	{ 0x43826D1E, 0xE718, 0x42EE, { 0xBC, 0x55, 0xA1, 0xE2, 0x61, 0xC3, 0x7B, 0xFE } };
static const PROPERTYKEY WP_APP_PKEY_AppUserModel_ID =
	{ { 0x9F4C2855, 0x9F79, 0x4B39, { 0xA8, 0xD0, 0xE1, 0xD4, 0x2D, 0xE1, 0xD5, 0xF3 } }, 5 };
static const PROPERTYKEY WP_APP_PKEY_AppUserModel_PackageInstallPath =
	{ { 0x9F4C2855, 0x9F79, 0x4B39, { 0xA8, 0xD0, 0xE1, 0xD4, 0x2D, 0xE1, 0xD5, 0xF3 } }, 15 };
static const GUID WP_CLSID_ApplicationActivationManager =
	{ 0x45BA127D, 0x10A8, 0x46EA, { 0x8A, 0xB7, 0x56, 0xEA, 0x90, 0x78, 0x94, 0x3C } };
static const GUID WP_IID_IApplicationActivationManager =
	{ 0x2E941141, 0x7F97, 0x4756, { 0xBA, 0x1D, 0x9D, 0xEC, 0xDE, 0x89, 0x4A, 0x3D } };
static const GUID WP_FOLDERID_AppsFolder =
	{ 0x1E87508D, 0x89C2, 0x42F0, { 0x8A, 0x7E, 0x64, 0x5A, 0x0F, 0x50, 0xCA, 0x58 } };
static const GUID WP_BHID_EnumItems =
	{ 0x94F60519, 0x2850, 0x4924, { 0xAA, 0x5A, 0xD1, 0x5E, 0x84, 0x86, 0x80, 0x39 } };
static const GUID WP_IID_IEnumShellItems =
	{ 0x70629033, 0xE363, 0x4A28, { 0xA5, 0x67, 0x0D, 0xB7, 0x80, 0x06, 0xE6, 0xD7 } };
static const GUID WP_IID_IShellItem2 =
	{ 0x7E9FB0D3, 0x919F, 0x4307, { 0xAB, 0x2E, 0x9B, 0x18, 0x60, 0x31, 0x0C, 0x93 } };
static const GUID WP_IID_IShellItemImageFactory =
	{ 0xBCC18B79, 0xBA16, 0x442F, { 0x80, 0xC4, 0x8A, 0x59, 0xC3, 0x0C, 0x46, 0x3B } };

typedef HRESULT (WINAPI *PFN_SHGetImageList) (int iImageList, REFIID riid, void **ppvObj);
typedef HRESULT (WINAPI *PFN_SHGetStockIconInfo) (SHSTOCKICONID siid, UINT uFlags, SHSTOCKICONINFO *psii);
typedef HRESULT (WINAPI *PFN_SHGetKnownFolderItem) (REFKNOWNFOLDERID rfid, DWORD flags, HANDLE hToken, REFIID riid, void **ppv);
typedef HRESULT (WINAPI *PFN_SHCreateItemFromParsingName) (PCWSTR pszPath, IBindCtx *pbc, REFIID riid, void **ppv);
typedef LONG (WINAPI *PFN_GetApplicationUserModelId) (HANDLE hProcess, UINT32 *applicationUserModelIdLength, PWSTR applicationUserModelId);

/* Explicit Vista+ COM IShellItemImageFactory vtable */
typedef struct WP_IShellItemImageFactory WP_IShellItemImageFactory;
typedef struct WP_IShellItemImageFactoryVtbl {
	HRESULT (STDMETHODCALLTYPE *QueryInterface) (WP_IShellItemImageFactory *This, REFIID riid, void **ppvObject);
	ULONG   (STDMETHODCALLTYPE *AddRef) (WP_IShellItemImageFactory *This);
	ULONG   (STDMETHODCALLTYPE *Release) (WP_IShellItemImageFactory *This);
	HRESULT (STDMETHODCALLTYPE *GetImage) (WP_IShellItemImageFactory *This, SIZE size, int flags, HBITMAP *phbm);
} WP_IShellItemImageFactoryVtbl;
struct WP_IShellItemImageFactory {
	const WP_IShellItemImageFactoryVtbl *lpVtbl;
};

/* Explicit Win8+ COM IApplicationActivationManager vtable (safe with _WIN32_WINNT=0x0601) */
typedef struct WP_IApplicationActivationManager WP_IApplicationActivationManager;
typedef struct WP_IApplicationActivationManagerVtbl {
	HRESULT (STDMETHODCALLTYPE *QueryInterface) (WP_IApplicationActivationManager *This, REFIID riid, void **ppvObject);
	ULONG   (STDMETHODCALLTYPE *AddRef) (WP_IApplicationActivationManager *This);
	ULONG   (STDMETHODCALLTYPE *Release) (WP_IApplicationActivationManager *This);
	HRESULT (STDMETHODCALLTYPE *ActivateApplication) (WP_IApplicationActivationManager *This, LPCWSTR appUserModelId, LPCWSTR arguments, DWORD options, DWORD *processId);
	HRESULT (STDMETHODCALLTYPE *ActivateForFile) (WP_IApplicationActivationManager *This, LPCWSTR appUserModelId, IShellItemArray *itemArray, LPCWSTR verb, DWORD *processId);
	HRESULT (STDMETHODCALLTYPE *ActivateForProtocol) (WP_IApplicationActivationManager *This, LPCWSTR appUserModelId, IShellItemArray *itemArray, DWORD *processId);
} WP_IApplicationActivationManagerVtbl;
struct WP_IApplicationActivationManager {
	const WP_IApplicationActivationManagerVtbl *lpVtbl;
};

static int g_com_initialized = 0;

static void
ensure_com (void)
{
	if (!g_com_initialized) {
		HRESULT hr = OleInitialize (NULL);
		if (SUCCEEDED (hr) || hr == RPC_E_CHANGED_MODE)
			g_com_initialized = 1;
	}
}

static WCHAR *
utf8_to_wide (const char *utf8)
{
	if (utf8 == NULL || utf8[0] == '\0')
		return NULL;
	int needed = MultiByteToWideChar (CP_UTF8, 0, utf8, -1, NULL, 0);
	if (needed <= 0)
		return NULL;
	WCHAR *out = (WCHAR *) g_malloc ((gsize) needed * sizeof (WCHAR));
	MultiByteToWideChar (CP_UTF8, 0, utf8, -1, out, needed);
	return out;
}

static char *
wide_to_utf8 (const WCHAR *wstr)
{
	if (wstr == NULL || wstr[0] == L'\0')
		return g_strdup ("");
	int needed = WideCharToMultiByte (CP_UTF8, 0, wstr, -1, NULL, 0, NULL, NULL);
	if (needed <= 0)
		return g_strdup ("");
	char *out = (char *) g_malloc ((gsize) needed);
	WideCharToMultiByte (CP_UTF8, 0, wstr, -1, out, needed, NULL, NULL);
	return out;
}

#endif /* _WIN32 */

char *
win32_app_get_known_folder (int folder_id)
{
#ifdef _WIN32
	int csidl = -1;
	switch (folder_id) {
	case WIN32_FOLDER_COMMON_PROGRAMS:   csidl = CSIDL_COMMON_PROGRAMS; break;
	case WIN32_FOLDER_USER_PROGRAMS:     csidl = CSIDL_PROGRAMS; break;
	case WIN32_FOLDER_USER_DESKTOP:      csidl = CSIDL_DESKTOPDIRECTORY; break;
	case WIN32_FOLDER_COMMON_DESKTOP:    csidl = CSIDL_COMMON_DESKTOPDIRECTORY; break;
	case WIN32_FOLDER_RECENT:            csidl = CSIDL_RECENT; break;
	case WIN32_FOLDER_PROGRAM_FILES:     csidl = CSIDL_PROGRAM_FILES; break;
	case WIN32_FOLDER_PROGRAM_FILES_X86: csidl = CSIDL_PROGRAM_FILESX86; break;
	case WIN32_FOLDER_LOCAL_APPDATA:     csidl = CSIDL_LOCAL_APPDATA; break;
	case WIN32_FOLDER_ROAMING_APPDATA:   csidl = CSIDL_APPDATA; break;
	case WIN32_FOLDER_COMMON_STARTMENU:  csidl = CSIDL_COMMON_STARTMENU; break;
	case WIN32_FOLDER_USER_STARTMENU:    csidl = CSIDL_STARTMENU; break;
	default: return NULL;
	}

	WCHAR path_w[MAX_PATH * 2];
	path_w[0] = L'\0';
	if (SUCCEEDED (SHGetFolderPathW (NULL, csidl, NULL, SHGFP_TYPE_CURRENT, path_w)) && path_w[0] != L'\0')
		return wide_to_utf8 (path_w);
	return NULL;
#else
	(void) folder_id;
	return NULL;
#endif
}

int
win32_app_get_file_stamp (const char *path, int64_t *out_mtime_sec, int64_t *out_size)
{
	if (out_mtime_sec) *out_mtime_sec = 0;
	if (out_size) *out_size = 0;

#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return 0;
	WCHAR *wpath = utf8_to_wide (path);
	if (wpath == NULL)
		return 0;

	WIN32_FILE_ATTRIBUTE_DATA fad;
	BOOL ok = GetFileAttributesExW (wpath, GetFileExInfoStandard, &fad);
	g_free (wpath);
	if (!ok || (fad.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) != 0)
		return 0;

	uint64_t ft = (((uint64_t) fad.ftLastWriteTime.dwHighDateTime) << 32)
		| (uint64_t) fad.ftLastWriteTime.dwLowDateTime;
	uint64_t fsz = (((uint64_t) fad.nFileSizeHigh) << 32)
		| (uint64_t) fad.nFileSizeLow;

	if (out_mtime_sec) *out_mtime_sec = (int64_t) (ft / 10000000ULL);
	if (out_size) *out_size = (int64_t) fsz;
	return 1;
#else
	(void) path;
	return 0;
#endif
}

#ifdef _WIN32
static volatile gint g_drive_type_cache[26] = { 0 };
#endif

int
win32_app_is_fixed_local_drive (const char *path)
{
#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return 0;
	if ((path[0] == '\\' && path[1] == '\\') || (path[0] == '/' && path[1] == '/'))
		return 0;
	if (path[1] != ':')
		return 0;

	char c = path[0];
	if (c >= 'a' && c <= 'z')
		c = (char) (c - 'a' + 'A');
	if (c < 'A' || c > 'Z')
		return 0;

	int idx = c - 'A';
	gint cached = g_atomic_int_get (&g_drive_type_cache[idx]);
	if (cached == 0) {
		WCHAR root[4] = { (WCHAR) c, L':', L'\\', L'\0' };
		UINT dtype = GetDriveTypeW (root);
		cached = (dtype == DRIVE_FIXED) ? 1 : 2;
		g_atomic_int_set (&g_drive_type_cache[idx], cached);
	}
	return (cached == 1) ? 1 : 0;
#else
	(void) path;
	return 1;
#endif
}

void
win32_app_set_thread_low_priority (void)
{
#ifdef _WIN32
	SetThreadPriority (GetCurrentThread (), THREAD_PRIORITY_BELOW_NORMAL);
#endif
}

void
win32_app_set_file_hidden (const char *path)
{
#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return;
	WCHAR *wpath = utf8_to_wide (path);
	if (wpath == NULL)
		return;
	DWORD attrs = GetFileAttributesW (wpath);
	if (attrs != INVALID_FILE_ATTRIBUTES && (attrs & FILE_ATTRIBUTE_HIDDEN) == 0)
		SetFileAttributesW (wpath, attrs | FILE_ATTRIBUTE_HIDDEN);
	g_free (wpath);
#else
	(void) path;
#endif
}

int
win32_app_resolve_lnk (
	const char *lnk_path,
	char **out_target,
	char **out_args,
	char **out_workdir,
	char **out_description,
	char **out_icon_path,
	int *out_icon_index,
	char **out_aumid
)
{
	if (out_target) *out_target = NULL;
	if (out_args) *out_args = NULL;
	if (out_workdir) *out_workdir = NULL;
	if (out_description) *out_description = NULL;
	if (out_icon_path) *out_icon_path = NULL;
	if (out_icon_index) *out_icon_index = 0;
	if (out_aumid) *out_aumid = NULL;

#ifdef _WIN32
	if (lnk_path == NULL || lnk_path[0] == '\0')
		return 0;

	HRESULT com_hr = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	int com_did_init = SUCCEEDED (com_hr) ? 1 : 0;

	WCHAR *wlnk = utf8_to_wide (lnk_path);
	if (wlnk == NULL) {
		if (com_did_init) CoUninitialize ();
		return 0;
	}

	IShellLinkW *psl = NULL;
	HRESULT hr = CoCreateInstance (&WP_CLSID_ShellLink, NULL, CLSCTX_INPROC_SERVER, &WP_IID_IShellLinkW, (void **) &psl);
	if (FAILED (hr) || psl == NULL) {
		g_free (wlnk);
		if (com_did_init) CoUninitialize ();
		return 0;
	}

	IPersistFile *ppf = NULL;
	hr = IShellLinkW_QueryInterface (psl, &WP_IID_IPersistFile, (void **) &ppf);
	if (FAILED (hr) || ppf == NULL) {
		IShellLinkW_Release (psl);
		g_free (wlnk);
		if (com_did_init) CoUninitialize ();
		return 0;
	}

	hr = IPersistFile_Load (ppf, wlnk, STGM_READ);
	g_free (wlnk);
	if (FAILED (hr)) {
		IPersistFile_Release (ppf);
		IShellLinkW_Release (psl);
		if (com_did_init) CoUninitialize ();
		return 0;
	}

	WCHAR target_w[MAX_PATH * 4];
	WCHAR args_w[2048];
	WCHAR workdir_w[MAX_PATH * 4];
	WCHAR desc_w[1024];
	WCHAR icon_w[MAX_PATH * 4];
	int icon_idx = 0;

	target_w[0] = L'\0';
	args_w[0] = L'\0';
	workdir_w[0] = L'\0';
	desc_w[0] = L'\0';
	icon_w[0] = L'\0';

	WIN32_FIND_DATAW wfd;
	memset (&wfd, 0, sizeof (wfd));
	/* Strictly non-blocking path extraction: use SLGP_RAWPATH + in-memory PIDL only.
	 * NEVER call GetPath(..., 0), which triggers 20-45s MSI Advertised Shortcut /
	 * Distributed Link Tracking / SMB timeouts on Start Menu subdirectories. */
	IShellLinkW_GetPath (psl, target_w, (int) (sizeof (target_w) / sizeof (target_w[0])), &wfd, SLGP_RAWPATH);
	if (target_w[0] == L'\0') {
		LPITEMIDLIST pidl = NULL;
		if (SUCCEEDED (IShellLinkW_GetIDList (psl, &pidl)) && pidl != NULL) {
			SHGetPathFromIDListW (pidl, target_w);
			CoTaskMemFree (pidl);
		}
	}

	/* Expand any %ENVVAR% in target/icon paths */
	WCHAR expanded_target[MAX_PATH * 4];
	if (target_w[0] != L'\0' && ExpandEnvironmentStringsW (target_w, expanded_target, (DWORD) (sizeof (expanded_target) / sizeof (expanded_target[0]))) > 0)
		wcsncpy (target_w, expanded_target, (sizeof (target_w) / sizeof (target_w[0])) - 1);

	IShellLinkW_GetArguments (psl, args_w, (int) (sizeof (args_w) / sizeof (args_w[0])));
	IShellLinkW_GetWorkingDirectory (psl, workdir_w, (int) (sizeof (workdir_w) / sizeof (workdir_w[0])));
	IShellLinkW_GetDescription (psl, desc_w, (int) (sizeof (desc_w) / sizeof (desc_w[0])));
	IShellLinkW_GetIconLocation (psl, icon_w, (int) (sizeof (icon_w) / sizeof (icon_w[0])), &icon_idx);

	WCHAR expanded_icon[MAX_PATH * 4];
	if (icon_w[0] != L'\0' && ExpandEnvironmentStringsW (icon_w, expanded_icon, (DWORD) (sizeof (expanded_icon) / sizeof (expanded_icon[0]))) > 0)
		wcsncpy (icon_w, expanded_icon, (sizeof (icon_w) / sizeof (icon_w[0])) - 1);

	char *aumid_utf8 = g_strdup ("");
	IPropertyStore *ps = NULL;
	if (SUCCEEDED (IShellLinkW_QueryInterface (psl, &WP_APP_IID_IPropertyStore, (void **) &ps)) && ps != NULL) {
		PROPVARIANT pv;
		memset (&pv, 0, sizeof (pv));
		if (SUCCEEDED (IPropertyStore_GetValue (ps, &WP_APP_PKEY_AppUserModel_ID, &pv))) {
			if (pv.vt == VT_LPWSTR && pv.pwszVal != NULL && pv.pwszVal[0] != L'\0') {
				g_free (aumid_utf8);
				aumid_utf8 = wide_to_utf8 (pv.pwszVal);
			}
			if (pv.vt == VT_LPWSTR && pv.pwszVal != NULL)
				CoTaskMemFree (pv.pwszVal);
		}
		IPropertyStore_Release (ps);
	}

	IPersistFile_Release (ppf);
	IShellLinkW_Release (psl);
	if (com_did_init) CoUninitialize ();

	if (out_target) *out_target = wide_to_utf8 (target_w);
	if (out_args) *out_args = wide_to_utf8 (args_w);
	if (out_workdir) *out_workdir = wide_to_utf8 (workdir_w);
	if (out_description) *out_description = wide_to_utf8 (desc_w);
	if (out_icon_path) *out_icon_path = wide_to_utf8 (icon_w);
	if (out_icon_index) *out_icon_index = icon_idx;
	if (out_aumid) *out_aumid = aumid_utf8; else g_free (aumid_utf8);
	return 1;
#else
	(void) lnk_path;
	return 0;
#endif
}

#ifdef _WIN32

static HICON
load_sys_image_list_icon (int sys_icon_index, int *out_from_jumbo)
{
	if (out_from_jumbo != NULL)
		*out_from_jumbo = 0;
	HICON hIcon = NULL;
	HMODULE hShell = GetModuleHandleW (L"shell32.dll");
	PFN_SHGetImageList pfn_SHGetImageList = NULL;
	if (hShell != NULL) {
		pfn_SHGetImageList = (PFN_SHGetImageList) GetProcAddress (hShell, "SHGetImageList");
		if (pfn_SHGetImageList == NULL)
			pfn_SHGetImageList = (PFN_SHGetImageList) GetProcAddress (hShell, MAKEINTRESOURCEA (727));
	}
	if (pfn_SHGetImageList != NULL) {
		int shil_order[2] = { SHIL_JUMBO, SHIL_EXTRALARGE };
		for (int k = 0; k < 2; k++) {
			IImageList *iml = NULL;
			if (SUCCEEDED (pfn_SHGetImageList (shil_order[k], &WP_IID_IImageList, (void **) &iml)) && iml != NULL) {
				HRESULT hr = IImageList_GetIcon (iml, sys_icon_index, ILD_TRANSPARENT, &hIcon);
				IImageList_Release (iml);
				if (SUCCEEDED (hr) && hIcon != NULL) {
					if (out_from_jumbo != NULL)
						*out_from_jumbo = (shil_order[k] == SHIL_JUMBO) ? 1 : 0;
					return hIcon;
				}
			}
		}
	}
	return NULL;
}

#ifdef _WIN32
#ifndef LOAD_LIBRARY_AS_IMAGE_RESOURCE
#define LOAD_LIBRARY_AS_IMAGE_RESOURCE 0x00000020
#endif

typedef struct {
	WCHAR wpath[MAX_PATH];
	char *utf8_path;
	HMODULE hmod;
} Win32IconStoreEntry;

static const WCHAR * const WIN32_EXPLORER_ICON_STORES[] = {
	L"imageres.dll",
	L"ddores.dll",
	L"shell32.dll",
	NULL
};

static Win32IconStoreEntry win32_icon_stores[4];
static int win32_icon_store_count = 0;
static int win32_icon_stores_initialized = 0;

static void
ensure_icon_stores_loaded (void)
{
	if (win32_icon_stores_initialized)
		return;
	win32_icon_stores_initialized = 1;

	WCHAR sys_dir[MAX_PATH];
	UINT sys_len = GetSystemDirectoryW (sys_dir, MAX_PATH);
	if (sys_len == 0 || sys_len >= MAX_PATH - 32)
		return;

	for (int i = 0; WIN32_EXPLORER_ICON_STORES[i] != NULL && win32_icon_store_count < 4; i++) {
		WCHAR full_path[MAX_PATH];
		wcsncpy (full_path, sys_dir, MAX_PATH - 1);
		full_path[MAX_PATH - 1] = L'\0';
		size_t cur_len = wcslen (full_path);
		if (cur_len > 0 && full_path[cur_len - 1] != L'\\' && cur_len + 1 < MAX_PATH) {
			full_path[cur_len++] = L'\\';
			full_path[cur_len] = L'\0';
		}
		wcsncat (full_path, WIN32_EXPLORER_ICON_STORES[i], MAX_PATH - 1 - cur_len);

		HMODULE hmod = LoadLibraryExW (
			full_path,
			NULL,
			LOAD_LIBRARY_AS_DATAFILE | LOAD_LIBRARY_AS_IMAGE_RESOURCE
		);
		if (hmod == NULL)
			hmod = LoadLibraryExW (full_path, NULL, LOAD_LIBRARY_AS_DATAFILE);
		if (hmod == NULL)
			continue;

		char *u8 = wide_to_utf8 (full_path);
		if (u8 == NULL) {
			FreeLibrary (hmod);
			continue;
		}
		Win32IconStoreEntry *ent = &win32_icon_stores[win32_icon_store_count++];
		wcsncpy (ent->wpath, full_path, MAX_PATH - 1);
		ent->wpath[MAX_PATH - 1] = L'\0';
		ent->utf8_path = u8;
		ent->hmod = hmod;
	}
}

static HICON
load_hicon_from_cached_store (const WCHAR *wpath, int icon_index, int desired_size)
{
	if (wpath == NULL || icon_index >= 0)
		return NULL;

	ensure_icon_stores_loaded ();
	unsigned int res_id = (unsigned int) (-icon_index);
	if (res_id == 0 || res_id > 0xFFFFU)
		return NULL;

	for (int i = 0; i < win32_icon_store_count; i++) {
		if (_wcsicmp (wpath, win32_icon_stores[i].wpath) != 0)
			continue;
		HMODULE hmod = win32_icon_stores[i].hmod;
		HRSRC hGrp = FindResourceW (hmod, MAKEINTRESOURCEW ((WORD) res_id), MAKEINTRESOURCEW ((WORD) (uintptr_t) RT_GROUP_ICON));
		if (hGrp == NULL)
			return NULL;
		HGLOBAL hGrpMem = LoadResource (hmod, hGrp);
		if (hGrpMem == NULL)
			return NULL;
		PBYTE grp_bits = (PBYTE) LockResource (hGrpMem);
		if (grp_bits == NULL)
			return NULL;

		int want_sz = (desired_size <= 48) ? 64 : ((desired_size < 256) ? 256 : desired_size);
		int best_id = LookupIconIdFromDirectoryEx (grp_bits, TRUE, want_sz, want_sz, LR_DEFAULTCOLOR);
		if (best_id <= 0)
			return NULL;

		HRSRC hIco = FindResourceW (hmod, MAKEINTRESOURCEW ((WORD) best_id), MAKEINTRESOURCEW ((WORD) (uintptr_t) RT_ICON));
		if (hIco == NULL)
			return NULL;
		HGLOBAL hIcoMem = LoadResource (hmod, hIco);
		DWORD ico_sz = SizeofResource (hmod, hIco);
		if (hIcoMem == NULL || ico_sz == 0)
			return NULL;
		PBYTE ico_bits = (PBYTE) LockResource (hIcoMem);
		if (ico_bits == NULL)
			return NULL;

		return CreateIconFromResourceEx (
			ico_bits, ico_sz, TRUE, 0x00030000, want_sz, want_sz, LR_DEFAULTCOLOR
		);
	}
	return NULL;
}

typedef struct {
	const char *utf8_path;
	Win32EnumIconTokenCallback cb;
	void *user_data;
} Win32EnumStoreCtx;

static BOOL CALLBACK
enum_res_group_icon_cb (HMODULE hModule, LPCWSTR lpType, LPWSTR lpName, LONG_PTR lParam)
{
	(void) hModule;
	(void) lpType;
	Win32EnumStoreCtx *ctx = (Win32EnumStoreCtx *) lParam;
	if (ctx == NULL || ctx->cb == NULL || ctx->utf8_path == NULL)
		return FALSE;

	if (IS_INTRESOURCE (lpName)) {
		unsigned int res_id = (unsigned int) (uintptr_t) lpName;
		if (res_id > 0 && res_id <= 0xFFFFU) {
			char token[MAX_PATH * 4];
			g_snprintf (token, sizeof (token), "%s,-%u", ctx->utf8_path, res_id);
			ctx->cb (token, ctx->user_data);
		}
	}
	return TRUE;
}
#endif

static HICON
load_best_hicon (const WCHAR *wpath, int icon_index, int desired_size, int *out_from_jumbo)
{
	if (out_from_jumbo != NULL)
		*out_from_jumbo = 0;
	HICON hIcon = NULL;
	int hi_size = (desired_size <= 48) ? 64 : ((desired_size < 256) ? 256 : desired_size);

	/* 0. Fast zero-NTFS-reopen path for cached read-only system Explorer icon stores */
	if (icon_index < 0) {
		hIcon = load_hicon_from_cached_store (wpath, icon_index, desired_size);
		if (hIcon != NULL)
			return hIcon;
	}

	/* 1. For index 0, prefer SHGetImageList(SHIL_JUMBO = 256x256) first so Windows
	 * returns native 256px Fluent/Aero/Flat icons instead of upscaling 32x32 resources. */
	if (icon_index == 0) {
		SHFILEINFOW sfi;
		memset (&sfi, 0, sizeof (sfi));
		if (SHGetFileInfoW (wpath, 0, &sfi, sizeof (sfi), SHGFI_SYSICONINDEX) != 0) {
			hIcon = load_sys_image_list_icon (sfi.iIcon, out_from_jumbo);
			if (hIcon != NULL)
				return hIcon;
		}
	}

	/* 2. Explicit icon index or direct .exe/.dll/.ico via PrivateExtractIconsW at 256px first */
	{
		UINT icon_id = 0;
		UINT extracted = PrivateExtractIconsW (
			wpath, icon_index, hi_size, hi_size,
			&hIcon, &icon_id, 1, LR_DEFAULTCOLOR
		);
		if (extracted > 0 && hIcon != NULL)
			return hIcon;
		if (hi_size != desired_size) {
			extracted = PrivateExtractIconsW (
				wpath, icon_index, desired_size, desired_size,
				&hIcon, &icon_id, 1, LR_DEFAULTCOLOR
			);
			if (extracted > 0 && hIcon != NULL)
				return hIcon;
		}
	}

	/* 3. ExtractIconExW fallback */
	if (ExtractIconExW (wpath, icon_index, &hIcon, NULL, 1) > 0 && hIcon != NULL)
		return hIcon;

	/* 4. SHGetFileInfoW large icon fallback */
	SHFILEINFOW sfi;
	memset (&sfi, 0, sizeof (sfi));
	if (SHGetFileInfoW (wpath, 0, &sfi, sizeof (sfi), SHGFI_ICON | SHGFI_LARGEICON) != 0 && sfi.hIcon != NULL)
		return sfi.hIcon;

	return NULL;
}

/* Detect and trim Windows SHIL_JUMBO 256x256 top-left postage stamps (32x32/48x48
 * icons placed at (0,0) inside a transparent 256x256 canvas) as well as over-padded
 * UWP Start-tile logos, recentering the visible glyph cleanly while preserving aspect ratio. */
static void
trim_and_center_icon_rgba (uint8_t **io_rgba, int *io_w, int *io_h)
{
	if (io_rgba == NULL || *io_rgba == NULL || io_w == NULL || io_h == NULL)
		return;
	int w = *io_w;
	int h = *io_h;
	if (w <= 8 || h <= 8)
		return;

	const uint8_t *src = *io_rgba;
	int min_x = w, min_y = h, max_x = -1, max_y = -1;
	for (int pass = 0; pass < 2 && max_x < 0; pass++) {
		uint8_t thresh = (pass == 0) ? 16 : 1;
		for (int y = 0; y < h; y++) {
			const uint8_t *row = src + (size_t) y * (size_t) w * 4;
			for (int x = 0; x < w; x++) {
				if (row[x * 4 + 3] >= thresh) {
					if (x < min_x) min_x = x;
					if (x > max_x) max_x = x;
					if (y < min_y) min_y = y;
					if (y > max_y) max_y = y;
				}
			}
		}
	}
	if (max_x < min_x || max_y < min_y)
		return;

	int bbox_w = max_x - min_x + 1;
	int bbox_h = max_y - min_y + 1;
	int content_span = (bbox_w > bbox_h) ? bbox_w : bbox_h;
	int canvas_span = (w > h) ? w : h;

	int is_top_left_stamp = (max_x < (w * 55) / 100 && max_y < (h * 55) / 100);
	int is_over_padded = (content_span < (canvas_span * 65) / 100);
	if (!is_top_left_stamp && !is_over_padded)
		return;

	/* Keep a 2px safety halo around the detected alpha box so soft shadows/AA are never clipped */
	int x0 = (min_x > 2) ? (min_x - 2) : 0;
	int y0 = (min_y > 2) ? (min_y - 2) : 0;
	int x1 = (max_x + 2 < w) ? (max_x + 2) : (w - 1);
	int y1 = (max_y + 2 < h) ? (max_y + 2) : (h - 1);
	int cw = x1 - x0 + 1;
	int ch = y1 - y0 + 1;
	int span = (cw > ch) ? cw : ch;
	int pad = (span * 6 + 50) / 100;
	if (pad < 2)
		pad = 2;
	int out_side = span + pad * 2;
	if (out_side <= 0 || out_side >= canvas_span)
		return;

	uint8_t *dst = (uint8_t *) g_malloc0 ((size_t) out_side * (size_t) out_side * 4);
	int dst_x = (out_side - cw) / 2;
	int dst_y = (out_side - ch) / 2;
	for (int y = 0; y < ch; y++) {
		memcpy (
			dst + ((size_t) (dst_y + y) * (size_t) out_side + (size_t) dst_x) * 4,
			src + ((size_t) (y0 + y) * (size_t) w + (size_t) x0) * 4,
			(size_t) cw * 4
		);
	}

	g_free (*io_rgba);
	*io_rgba = dst;
	*io_w = out_side;
	*io_h = out_side;
}

static int
render_hicon_to_rgba (HICON hIcon, int size, uint8_t **out_rgba, int *out_w, int *out_h)
{
	if (hIcon == NULL || size <= 0)
		return 0;

	HDC hdcScreen = GetDC (NULL);
	if (hdcScreen == NULL)
		return 0;

	BITMAPINFO bmi;
	memset (&bmi, 0, sizeof (bmi));
	bmi.bmiHeader.biSize = sizeof (BITMAPINFOHEADER);
	bmi.bmiHeader.biWidth = size;
	bmi.bmiHeader.biHeight = -size; /* Top-down */
	bmi.bmiHeader.biPlanes = 1;
	bmi.bmiHeader.biBitCount = 32;
	bmi.bmiHeader.biCompression = BI_RGB;

	void *color_bits = NULL;
	HDC hdcColor = CreateCompatibleDC (hdcScreen);
	HBITMAP hbmColor = CreateDIBSection (hdcColor, &bmi, DIB_RGB_COLORS, &color_bits, NULL, 0);
	if (hdcColor == NULL || hbmColor == NULL || color_bits == NULL) {
		if (hbmColor) DeleteObject (hbmColor);
		if (hdcColor) DeleteDC (hdcColor);
		ReleaseDC (NULL, hdcScreen);
		return 0;
	}

	size_t byte_len = (size_t) size * (size_t) size * 4;
	memset (color_bits, 0, byte_len);

	HGDIOBJ oldColor = SelectObject (hdcColor, hbmColor);
	DrawIconEx (hdcColor, 0, 0, hIcon, size, size, 0, NULL, DI_NORMAL);
	GdiFlush ();

	const uint8_t *bgra = (const uint8_t *) color_bits;
	int has_alpha = 0;
	for (size_t i = 3; i < byte_len; i += 4) {
		if (bgra[i] != 0) {
			has_alpha = 1;
			break;
		}
	}

	uint8_t *rgba = (uint8_t *) g_malloc (byte_len);

	if (has_alpha) {
		for (size_t i = 0; i < byte_len; i += 4) {
			rgba[i + 0] = bgra[i + 2];
			rgba[i + 1] = bgra[i + 1];
			rgba[i + 2] = bgra[i + 0];
			rgba[i + 3] = bgra[i + 3];
		}
	} else {
		/* Legacy 24-bit icon without alpha channel: render DI_MASK for transparency */
		void *mask_bits = NULL;
		HDC hdcMask = CreateCompatibleDC (hdcScreen);
		HBITMAP hbmMask = CreateDIBSection (hdcMask, &bmi, DIB_RGB_COLORS, &mask_bits, NULL, 0);
		if (hdcMask != NULL && hbmMask != NULL && mask_bits != NULL) {
			memset (mask_bits, 0xFF, byte_len);
			HGDIOBJ oldMask = SelectObject (hdcMask, hbmMask);
			DrawIconEx (hdcMask, 0, 0, hIcon, size, size, 0, NULL, DI_MASK);
			GdiFlush ();
			const uint8_t *m = (const uint8_t *) mask_bits;
			for (size_t i = 0; i < byte_len; i += 4) {
				rgba[i + 0] = bgra[i + 2];
				rgba[i + 1] = bgra[i + 1];
				rgba[i + 2] = bgra[i + 0];
				rgba[i + 3] = (m[i] == 0) ? 255 : 0;
			}
			SelectObject (hdcMask, oldMask);
		} else {
			for (size_t i = 0; i < byte_len; i += 4) {
				rgba[i + 0] = bgra[i + 2];
				rgba[i + 1] = bgra[i + 1];
				rgba[i + 2] = bgra[i + 0];
				rgba[i + 3] = (bgra[i] | bgra[i + 1] | bgra[i + 2]) ? 255 : 0;
			}
		}
		if (hbmMask) DeleteObject (hbmMask);
		if (hdcMask) DeleteDC (hdcMask);
	}

	SelectObject (hdcColor, oldColor);
	DeleteObject (hbmColor);
	DeleteDC (hdcColor);
	ReleaseDC (NULL, hdcScreen);

	/* Reject completely transparent/empty bitmaps (e.g. deprecated/empty Windows 11 stock slots) */
	int has_visible = 0;
	for (size_t i = 3; i < byte_len; i += 4) {
		if (rgba[i] > 0) {
			has_visible = 1;
			break;
		}
	}
	if (!has_visible) {
		g_free (rgba);
		return 0;
	}

	int rw = size;
	int rh = size;
	trim_and_center_icon_rgba (&rgba, &rw, &rh);

	if (out_rgba) *out_rgba = rgba; else g_free (rgba);
	if (out_w) *out_w = rw;
	if (out_h) *out_h = rh;
	return 1;
}

#endif /* _WIN32 */

int
win32_app_extract_icon_rgba (
	const char *path_or_icon_spec,
	int desired_size,
	uint8_t **out_rgba,
	int *out_w,
	int *out_h
)
{
	if (out_rgba) *out_rgba = NULL;
	if (out_w) *out_w = 0;
	if (out_h) *out_h = 0;

#ifdef _WIN32
	if (path_or_icon_spec == NULL || path_or_icon_spec[0] == '\0')
		return 0;

	ensure_com ();
	int size = (desired_size > 0) ? desired_size : 64;
	if (size > 256) size = 256;

	/* Parse optional ",<index>" suffix (e.g. "C:\...\app.exe,0" or "shell32.dll,-4") */
	char *path_copy = g_strdup (path_or_icon_spec);
	int icon_index = 0;
	char *comma = strrchr (path_copy, ',');
	if (comma != NULL && comma[1] != '\0') {
		char *endptr = NULL;
		long val = strtol (comma + 1, &endptr, 10);
		if (endptr != NULL && *endptr == '\0') {
			*comma = '\0';
			icon_index = (int) val;
		}
	}

	WCHAR *wpath = utf8_to_wide (path_copy);
	g_free (path_copy);
	if (wpath == NULL)
		return 0;

	int from_jumbo = 0;
	HICON hIcon = load_best_hicon (wpath, icon_index, size, &from_jumbo);
	g_free (wpath);
	if (hIcon == NULL)
		return 0;

	/* Render SHIL_JUMBO at native 256px before alpha-bbox trimming so 32x32/48x48
	 * top-left postage stamps are cropped at full native sharpness with zero blur. */
	int render_sz = from_jumbo ? 256 : ((size <= 48) ? 64 : ((size < 128) ? 128 : size));
	int ok = render_hicon_to_rgba (hIcon, render_sz, out_rgba, out_w, out_h);
	DestroyIcon (hIcon);
	return ok;
#else
	(void) path_or_icon_spec;
	(void) desired_size;
	return 0;
#endif
}

int
win32_app_extract_stock_icon_rgba (
	int stock_id,
	int desired_size,
	uint8_t **out_rgba,
	int *out_w,
	int *out_h
)
{
	if (out_rgba) *out_rgba = NULL;
	if (out_w) *out_w = 0;
	if (out_h) *out_h = 0;

#ifdef _WIN32
	if (stock_id < 0)
		return 0;

	ensure_com ();
	int size = (desired_size > 0) ? desired_size : 64;
	if (size > 256) size = 256;
	int render_sz = (size <= 48) ? 64 : ((size < 128) ? 128 : size);

	HMODULE hShell = GetModuleHandleW (L"shell32.dll");
	if (hShell == NULL)
		hShell = LoadLibraryW (L"shell32.dll");
	if (hShell == NULL)
		return 0;

	PFN_SHGetStockIconInfo pfn_SHGetStockIconInfo =
		(PFN_SHGetStockIconInfo) GetProcAddress (hShell, "SHGetStockIconInfo");
	if (pfn_SHGetStockIconInfo == NULL)
		return 0;

	SHSTOCKICONINFO sii;
	memset (&sii, 0, sizeof (sii));
	sii.cbSize = sizeof (sii);
	if (SUCCEEDED (pfn_SHGetStockIconInfo ((SHSTOCKICONID) stock_id, SHGSI_SYSICONINDEX, &sii))) {
		int from_jumbo = 0;
		HICON hIcon = load_sys_image_list_icon (sii.iSysImageIndex, &from_jumbo);
		if (hIcon != NULL) {
			int ok = render_hicon_to_rgba (hIcon, from_jumbo ? 256 : render_sz, out_rgba, out_w, out_h);
			DestroyIcon (hIcon);
			if (ok != 0)
				return ok;
		}
	}

	memset (&sii, 0, sizeof (sii));
	sii.cbSize = sizeof (sii);
	if (SUCCEEDED (pfn_SHGetStockIconInfo ((SHSTOCKICONID) stock_id, SHGSI_ICON | SHGSI_LARGEICON, &sii))
		&& sii.hIcon != NULL) {
		int ok = render_hicon_to_rgba (sii.hIcon, render_sz, out_rgba, out_w, out_h);
		DestroyIcon (sii.hIcon);
		if (ok != 0)
			return ok;
	}
	return 0;
#else
	(void) stock_id;
	(void) desired_size;
	return 0;
#endif
}

int
win32_app_extract_aumid_icon_rgba (
	const char *aumid,
	int desired_size,
	uint8_t **out_rgba,
	int *out_w,
	int *out_h
)
{
	if (out_rgba) *out_rgba = NULL;
	if (out_w) *out_w = 0;
	if (out_h) *out_h = 0;

#ifdef _WIN32
	if (aumid == NULL || aumid[0] == '\0')
		return 0;
	ensure_com ();

	static PFN_SHCreateItemFromParsingName pfn_create_item = NULL;
	static gsize create_item_init = 0;
	if (g_once_init_enter (&create_item_init)) {
		HMODULE hShell = GetModuleHandleW (L"shell32.dll");
		if (hShell == NULL)
			hShell = LoadLibraryW (L"shell32.dll");
		if (hShell != NULL)
			pfn_create_item = (PFN_SHCreateItemFromParsingName) (void *) GetProcAddress (hShell, "SHCreateItemFromParsingName");
		g_once_init_leave (&create_item_init, 1);
	}
	if (pfn_create_item == NULL)
		return 0;

	WCHAR *waumid = utf8_to_wide (aumid);
	if (waumid == NULL)
		return 0;

	gsize prefix_len = wcslen (L"shell:AppsFolder\\");
	gsize id_len = wcslen (waumid);
	WCHAR *parse_name = (WCHAR *) g_malloc ((prefix_len + id_len + 1) * sizeof (WCHAR));
	memcpy (parse_name, L"shell:AppsFolder\\", prefix_len * sizeof (WCHAR));
	memcpy (parse_name + prefix_len, waumid, (id_len + 1) * sizeof (WCHAR));
	g_free (waumid);

	WP_IShellItemImageFactory *factory = NULL;
	HRESULT hr = pfn_create_item (parse_name, NULL, &WP_IID_IShellItemImageFactory, (void **) &factory);
	g_free (parse_name);
	if (FAILED (hr) || factory == NULL)
		return 0;

	int size = (desired_size > 0) ? desired_size : 64;
	if (size > 256) size = 256;
	int render_sz = (size <= 48) ? 64 : ((size < 128) ? 128 : size);

	SIZE sz;
	sz.cx = render_sz;
	sz.cy = render_sz;
	HBITMAP hbm = NULL;
	/* Prefer clean transparent icon logo without solid UWP Start tile background */
	hr = factory->lpVtbl->GetImage (factory, sz, 0x04 | 0x01 /* SIIGBF_ICONONLY | SIIGBF_BIGGERSIZEOK */, &hbm);
	if (FAILED (hr) || hbm == NULL) {
		hbm = NULL;
		hr = factory->lpVtbl->GetImage (factory, sz, 0x01 /* SIIGBF_BIGGERSIZEOK */, &hbm);
	}
	factory->lpVtbl->Release (factory);
	if (FAILED (hr) || hbm == NULL)
		return 0;

	BITMAP bm;
	memset (&bm, 0, sizeof (bm));
	if (GetObjectW (hbm, sizeof (bm), &bm) == 0 || bm.bmWidth <= 0 || bm.bmHeight <= 0) {
		DeleteObject (hbm);
		return 0;
	}

	int w = bm.bmWidth;
	int h = bm.bmHeight;
	size_t byte_len = (size_t) w * (size_t) h * 4;
	uint8_t *bgra = (uint8_t *) g_malloc0 (byte_len);

	BITMAPINFO bmi;
	memset (&bmi, 0, sizeof (bmi));
	bmi.bmiHeader.biSize = sizeof (BITMAPINFOHEADER);
	bmi.bmiHeader.biWidth = w;
	bmi.bmiHeader.biHeight = -h; /* Top-down */
	bmi.bmiHeader.biPlanes = 1;
	bmi.bmiHeader.biBitCount = 32;
	bmi.bmiHeader.biCompression = BI_RGB;

	HDC hdc = GetDC (NULL);
	int got = (hdc != NULL) ? GetDIBits (hdc, hbm, 0, (UINT) h, bgra, &bmi, DIB_RGB_COLORS) : 0;
	if (hdc != NULL)
		ReleaseDC (NULL, hdc);
	DeleteObject (hbm);

	if (got == 0) {
		g_free (bgra);
		return 0;
	}

	int has_alpha = 0;
	for (size_t i = 3; i < byte_len; i += 4) {
		if (bgra[i] != 0) {
			has_alpha = 1;
			break;
		}
	}

	uint8_t *rgba = (uint8_t *) g_malloc (byte_len);
	if (has_alpha) {
		/* Un-premultiply 32-bit BGRA Shell bitmap -> straight RGBA for GdkPixbuf */
		for (size_t i = 0; i < byte_len; i += 4) {
			uint8_t a = bgra[i + 3];
			if (a == 0) {
				rgba[i + 0] = 0;
				rgba[i + 1] = 0;
				rgba[i + 2] = 0;
				rgba[i + 3] = 0;
			} else if (a == 255) {
				rgba[i + 0] = bgra[i + 2];
				rgba[i + 1] = bgra[i + 1];
				rgba[i + 2] = bgra[i + 0];
				rgba[i + 3] = 255;
			} else {
				unsigned int r = ((unsigned int) bgra[i + 2] * 255U + (unsigned int) (a / 2)) / (unsigned int) a;
				unsigned int g = ((unsigned int) bgra[i + 1] * 255U + (unsigned int) (a / 2)) / (unsigned int) a;
				unsigned int b = ((unsigned int) bgra[i + 0] * 255U + (unsigned int) (a / 2)) / (unsigned int) a;
				rgba[i + 0] = (uint8_t) (r > 255U ? 255U : r);
				rgba[i + 1] = (uint8_t) (g > 255U ? 255U : g);
				rgba[i + 2] = (uint8_t) (b > 255U ? 255U : b);
				rgba[i + 3] = a;
			}
		}
	} else {
		for (size_t i = 0; i < byte_len; i += 4) {
			rgba[i + 0] = bgra[i + 2];
			rgba[i + 1] = bgra[i + 1];
			rgba[i + 2] = bgra[i + 0];
			rgba[i + 3] = 255;
		}
	}
	g_free (bgra);

	trim_and_center_icon_rgba (&rgba, &w, &h);

	if (out_rgba) *out_rgba = rgba;
	else g_free (rgba);
	if (out_w) *out_w = w;
	if (out_h) *out_h = h;
	return 1;
#else
	(void) aumid;
	(void) desired_size;
	return 0;
#endif
}

void
win32_app_enum_system_icon_stores (Win32EnumIconTokenCallback cb, void *user_data)
{
#ifdef _WIN32
	if (cb == NULL)
		return;
	ensure_icon_stores_loaded ();
	for (int i = 0; i < win32_icon_store_count; i++) {
		Win32EnumStoreCtx ctx;
		ctx.utf8_path = win32_icon_stores[i].utf8_path;
		ctx.cb = cb;
		ctx.user_data = user_data;
		EnumResourceNamesW (
			win32_icon_stores[i].hmod,
			MAKEINTRESOURCEW ((WORD) (uintptr_t) RT_GROUP_ICON),
			enum_res_group_icon_cb,
			(LONG_PTR) &ctx
		);
	}
#else
	(void) cb;
	(void) user_data;
#endif
}

#ifdef _WIN32
static void
extract_exe_basename_lower (const WCHAR *cmd, char *out_buf, size_t out_sz)
{
	out_buf[0] = '\0';
	if (cmd == NULL || cmd[0] == L'\0' || out_sz < 2)
		return;

	while (*cmd == L' ' || *cmd == L'\t')
		cmd++;
	WCHAR tok[MAX_PATH * 2];
	size_t ti = 0;
	if (*cmd == L'"') {
		cmd++;
		while (*cmd != L'\0' && *cmd != L'"' && ti + 1 < sizeof (tok) / sizeof (tok[0]))
			tok[ti++] = *cmd++;
	} else {
		while (*cmd != L'\0' && *cmd != L' ' && *cmd != L'\t' && ti + 1 < sizeof (tok) / sizeof (tok[0]))
			tok[ti++] = *cmd++;
	}
	tok[ti] = L'\0';
	if (tok[0] == L'\0')
		return;

	const WCHAR *base = tok;
	for (const WCHAR *p = tok; *p != L'\0'; p++) {
		if (*p == L'\\' || *p == L'/')
			base = p + 1;
	}
	char *u8 = wide_to_utf8 (base);
	if (u8 != NULL) {
		size_t i = 0;
		for (; u8[i] != '\0' && i + 1 < out_sz; i++)
			out_buf[i] = (char) tolower ((unsigned char) u8[i]);
		out_buf[i] = '\0';
		g_free (u8);
	}
}

static int
progid_matches_exe (const WCHAR *progid, const char *target_exe)
{
	if (progid == NULL || progid[0] == L'\0')
		return 0;
	static const WCHAR *verbs[2] = { L"open", L"edit" };
	for (int v = 0; v < 2; v++) {
		WCHAR subkey[512];
		if (_snwprintf (subkey, sizeof (subkey) / sizeof (subkey[0]), L"%ls\\shell\\%ls\\command", progid, verbs[v]) <= 0)
			continue;
		subkey[(sizeof (subkey) / sizeof (subkey[0])) - 1] = L'\0';
		WCHAR cmd[MAX_PATH * 4];
		DWORD sz = sizeof (cmd);
		DWORD type = 0;
		if (RegGetValueW (HKEY_CLASSES_ROOT, subkey, NULL, RRF_RT_REG_SZ | RRF_RT_REG_EXPAND_SZ, &type, cmd, &sz) == ERROR_SUCCESS) {
			char exe_low[260];
			extract_exe_basename_lower (cmd, exe_low, sizeof (exe_low));
			if (exe_low[0] != '\0' && strcmp (exe_low, target_exe) == 0)
				return 1;
		}
	}
	return 0;
}
#endif

int
win32_app_exe_handles_ext (const char *exe_basename, const char *dot_ext)
{
#ifdef _WIN32
	if (exe_basename == NULL || exe_basename[0] == '\0'
		|| dot_ext == NULL || dot_ext[0] != '.' || dot_ext[1] == '\0')
		return 0;

	char target_exe[260];
	size_t n = 0;
	for (; exe_basename[n] != '\0' && n + 1 < sizeof (target_exe); n++)
		target_exe[n] = (char) tolower ((unsigned char) exe_basename[n]);
	target_exe[n] = '\0';

	WCHAR *wext = utf8_to_wide (dot_ext);
	if (wext == NULL)
		return 0;

	/* 1. Default handler via AssocQueryStringW (shlwapi.dll) */
	WCHAR assoc_buf[MAX_PATH * 2];
	DWORD assoc_len = (DWORD) (sizeof (assoc_buf) / sizeof (assoc_buf[0]));
	if (SUCCEEDED (AssocQueryStringW (ASSOCF_NONE, ASSOCSTR_EXECUTABLE, wext, NULL, assoc_buf, &assoc_len)) && assoc_buf[0] != L'\0') {
		char def_exe[260];
		extract_exe_basename_lower (assoc_buf, def_exe, sizeof (def_exe));
		if (def_exe[0] != '\0' && strcmp (def_exe, target_exe) == 0) {
			g_free (wext);
			return 2;
		}
	}

	/* 2. HKCU Explorer\FileExts\<ext>\UserChoice */
	WCHAR fe_key[512];
	int n_fe = _snwprintf (fe_key, 511,
		L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FileExts\\%ls\\UserChoice", wext);
	fe_key[511] = L'\0';
	if (n_fe > 0 && n_fe < 512) {
		WCHAR progid[256];
		DWORD sz = sizeof (progid);
		if (RegGetValueW (HKEY_CURRENT_USER, fe_key, L"ProgId", RRF_RT_REG_SZ, NULL, progid, &sz) == ERROR_SUCCESS) {
			if (progid_matches_exe (progid, target_exe)) {
				g_free (wext);
				return 2;
			}
		}
	}

	/* 3. HKCU Explorer\FileExts\<ext>\OpenWithList */
	n_fe = _snwprintf (fe_key, 511,
		L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FileExts\\%ls\\OpenWithList", wext);
	fe_key[511] = L'\0';
	if (n_fe > 0 && n_fe < 512) {
		HKEY hKey = NULL;
		if (RegOpenKeyExW (HKEY_CURRENT_USER, fe_key, 0, KEY_READ, &hKey) == ERROR_SUCCESS) {
			for (DWORD i = 0; i < 64; i++) {
				WCHAR vname[128];
				DWORD vname_len = (DWORD) (sizeof (vname) / sizeof (vname[0]));
				WCHAR vdata[260];
				DWORD vdata_sz = sizeof (vdata);
				DWORD type = 0;
				if (RegEnumValueW (hKey, i, vname, &vname_len, NULL, &type, (LPBYTE) vdata, &vdata_sz) != ERROR_SUCCESS)
					break;
				if (type == REG_SZ && _wcsicmp (vname, L"MRUList") != 0) {
					char cand[260];
					extract_exe_basename_lower (vdata, cand, sizeof (cand));
					if (cand[0] != '\0' && strcmp (cand, target_exe) == 0) {
						RegCloseKey (hKey);
						g_free (wext);
						return 1;
					}
				}
			}
			RegCloseKey (hKey);
		}
	}

	/* 4. HKCU FileExts\<ext>\OpenWithProgids and HKCR\<ext>\OpenWithProgids */
	HKEY roots[2] = { HKEY_CURRENT_USER, HKEY_CLASSES_ROOT };
	WCHAR pid_keys[2][512];
	int n_pk[2];
	n_pk[0] = _snwprintf (pid_keys[0], 511, L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\FileExts\\%ls\\OpenWithProgids", wext);
	pid_keys[0][511] = L'\0';
	n_pk[1] = _snwprintf (pid_keys[1], 511, L"%ls\\OpenWithProgids", wext);
	pid_keys[1][511] = L'\0';
	for (int r = 0; r < 2; r++) {
		if (n_pk[r] <= 0 || n_pk[r] >= 512)
			continue;
		HKEY hKey = NULL;
		if (RegOpenKeyExW (roots[r], pid_keys[r], 0, KEY_READ, &hKey) == ERROR_SUCCESS) {
			for (DWORD i = 0; i < 64; i++) {
				WCHAR vname[256];
				DWORD vname_len = (DWORD) (sizeof (vname) / sizeof (vname[0]));
				if (RegEnumValueW (hKey, i, vname, &vname_len, NULL, NULL, NULL, NULL) != ERROR_SUCCESS)
					break;
				if (vname[0] != L'\0' && progid_matches_exe (vname, target_exe)) {
					RegCloseKey (hKey);
					g_free (wext);
					return 1;
				}
			}
			RegCloseKey (hKey);
		}
	}

	/* 5. HKCR\<ext>\OpenWithList\<exe_basename> and HKCR\Applications\<exe_basename>\SupportedTypes\<ext> */
	WCHAR *wexe = utf8_to_wide (target_exe);
	if (wexe != NULL) {
		WCHAR owl_sub[512];
		int n_owl = _snwprintf (owl_sub, 511, L"%ls\\OpenWithList\\%ls", wext, wexe);
		owl_sub[511] = L'\0';
		if (n_owl > 0 && n_owl < 512) {
			HKEY hTest = NULL;
			if (RegOpenKeyExW (HKEY_CLASSES_ROOT, owl_sub, 0, KEY_READ, &hTest) == ERROR_SUCCESS) {
				RegCloseKey (hTest);
				g_free (wexe);
				g_free (wext);
				return 1;
			}
		}
		WCHAR sup_sub[512];
		int n_sup = _snwprintf (sup_sub, 511, L"Applications\\%ls\\SupportedTypes", wexe);
		sup_sub[511] = L'\0';
		if (n_sup > 0 && n_sup < 512) {
			HKEY hSup = NULL;
			if (RegOpenKeyExW (HKEY_CLASSES_ROOT, sup_sub, 0, KEY_READ, &hSup) == ERROR_SUCCESS) {
				LONG st = RegQueryValueExW (hSup, wext, NULL, NULL, NULL, NULL);
				RegCloseKey (hSup);
				if (st == ERROR_SUCCESS) {
					g_free (wexe);
					g_free (wext);
					return 1;
				}
			}
		}
		g_free (wexe);
	}

	g_free (wext);
	return 0;
#else
	(void) exe_basename;
	(void) dot_ext;
	return 0;
#endif
}

char *
win32_app_query_default_exe (const char *assoc_key)
{
#ifdef _WIN32
	if (assoc_key == NULL || assoc_key[0] == '\0')
		return g_strdup ("");

	WCHAR *wkey = utf8_to_wide (assoc_key);
	if (wkey == NULL)
		return g_strdup ("");

	WCHAR assoc_buf[MAX_PATH * 4];
	assoc_buf[0] = L'\0';

	/* For URL schemes (e.g. "https", "http"), prefer HKCU UrlAssociations UserChoice ProgId */
	if (assoc_key[0] != '.') {
		WCHAR ua_key[512];
		int n_ua = _snwprintf (ua_key, (sizeof (ua_key) / sizeof (ua_key[0])) - 1,
			L"Software\\Microsoft\\Windows\\Shell\\Associations\\UrlAssociations\\%ls\\UserChoice", wkey);
		ua_key[(sizeof (ua_key) / sizeof (ua_key[0])) - 1] = L'\0';
		if (n_ua > 0 && n_ua < (int) (sizeof (ua_key) / sizeof (ua_key[0]))) {
			WCHAR progid[256];
			DWORD sz = sizeof (progid);
			if (RegGetValueW (HKEY_CURRENT_USER, ua_key, L"ProgId", RRF_RT_REG_SZ, NULL, progid, &sz) == ERROR_SUCCESS
				&& progid[0] != L'\0') {
				DWORD len = (DWORD) (sizeof (assoc_buf) / sizeof (assoc_buf[0]));
				if (FAILED (AssocQueryStringW (ASSOCF_NONE, ASSOCSTR_EXECUTABLE, progid, L"open", assoc_buf, &len)))
					assoc_buf[0] = L'\0';
			}
		}
	}

	if (assoc_buf[0] == L'\0') {
		DWORD len = (DWORD) (sizeof (assoc_buf) / sizeof (assoc_buf[0]));
		if (FAILED (AssocQueryStringW (ASSOCF_NONE, ASSOCSTR_EXECUTABLE, wkey, L"open", assoc_buf, &len))) {
			len = (DWORD) (sizeof (assoc_buf) / sizeof (assoc_buf[0]));
			if (FAILED (AssocQueryStringW (ASSOCF_NONE, ASSOCSTR_EXECUTABLE, wkey, NULL, assoc_buf, &len)))
				assoc_buf[0] = L'\0';
		}
	}

	g_free (wkey);
	if (assoc_buf[0] == L'\0')
		return g_strdup ("");
	return wide_to_utf8 (assoc_buf);
#else
	(void) assoc_key;
	return g_strdup ("");
#endif
}

int
win32_app_enum_jump_list_recent (
	const char *app_id,
	int max_items,
	Win32EnumRecentDocCallback cb,
	void *user_data)
{
#ifdef _WIN32
	if (app_id == NULL || app_id[0] == '\0' || max_items <= 0 || cb == NULL)
		return 0;

	WCHAR *wapp_id = utf8_to_wide (app_id);
	if (wapp_id == NULL)
		return 0;

	HRESULT hr_com = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	BOOL need_uninit = SUCCEEDED (hr_com);

	int emitted = 0;
	IApplicationDocumentLists *pDocLists = NULL;
	HRESULT hr = CoCreateInstance (
		&WP_CLSID_ApplicationDocumentLists,
		NULL,
		CLSCTX_INPROC_SERVER,
		&WP_IID_IApplicationDocumentLists,
		(void **) &pDocLists);

	if (SUCCEEDED (hr) && pDocLists != NULL) {
		if (SUCCEEDED (pDocLists->lpVtbl->SetAppID (pDocLists, wapp_id))) {
			APPDOCLISTTYPE list_types[2] = { ADLT_RECENT, ADLT_FREQUENT };
			for (int lt = 0; lt < 2 && emitted == 0; lt++) {
				IObjectArray *pArr = NULL;
				hr = pDocLists->lpVtbl->GetList (
					pDocLists,
					list_types[lt],
					(UINT) max_items,
					&WP_IID_IObjectArray,
					(void **) &pArr);
				if (FAILED (hr) || pArr == NULL)
					continue;

				UINT count = 0;
				if (SUCCEEDED (pArr->lpVtbl->GetCount (pArr, &count))) {
					for (UINT i = 0; i < count && emitted < max_items; i++) {
						char *resolved = NULL;

						IShellItem *pItem = NULL;
						if (SUCCEEDED (pArr->lpVtbl->GetAt (pArr, i, &WP_IID_IShellItem, (void **) &pItem)) && pItem != NULL) {
							PWSTR wpath = NULL;
							if (SUCCEEDED (pItem->lpVtbl->GetDisplayName (pItem, SIGDN_FILESYSPATH, &wpath)) && wpath != NULL) {
								if (wpath[0] != L'\0')
									resolved = wide_to_utf8 (wpath);
								CoTaskMemFree (wpath);
							}
							pItem->lpVtbl->Release (pItem);
						} else {
							IShellLinkW *pLink = NULL;
							if (SUCCEEDED (pArr->lpVtbl->GetAt (pArr, i, &WP_IID_IShellLinkW, (void **) &pLink)) && pLink != NULL) {
								WCHAR buf[MAX_PATH * 4];
								buf[0] = L'\0';
								if (SUCCEEDED (pLink->lpVtbl->GetPath (pLink, buf, MAX_PATH * 4, NULL, SLGP_RAWPATH)) && buf[0] != L'\0') {
									resolved = wide_to_utf8 (buf);
								} else {
									PIDLIST_ABSOLUTE pidl = NULL;
									if (SUCCEEDED (pLink->lpVtbl->GetIDList (pLink, &pidl)) && pidl != NULL) {
										if (SHGetPathFromIDListW (pidl, buf) && buf[0] != L'\0')
											resolved = wide_to_utf8 (buf);
										CoTaskMemFree (pidl);
									}
								}
								pLink->lpVtbl->Release (pLink);
							}
						}

						if (resolved != NULL && resolved[0] != '\0') {
							if (win32_app_is_fixed_local_drive (resolved) != 0) {
								cb (resolved, user_data);
								emitted++;
							}
						}
						g_free (resolved);
					}
				}
				pArr->lpVtbl->Release (pArr);
			}
		}
		pDocLists->lpVtbl->Release (pDocLists);
	}

	if (need_uninit)
		CoUninitialize ();
	g_free (wapp_id);
	return emitted;
#else
	(void) app_id;
	(void) max_items;
	(void) cb;
	(void) user_data;
	return 0;
#endif
}

void
win32_app_free_buffer (void *ptr)
{
	if (ptr != NULL)
		g_free (ptr);
}

int
win32_app_shell_execute (
	const char *target,
	const char *args,
	const char *working_dir
)
{
#ifdef _WIN32
	if (target == NULL || target[0] == '\0')
		return 0;
	ensure_com ();

	WCHAR *wtarget = utf8_to_wide (target);
	WCHAR *wargs = (args != NULL && args[0] != '\0') ? utf8_to_wide (args) : NULL;
	WCHAR *wdir = (working_dir != NULL && working_dir[0] != '\0') ? utf8_to_wide (working_dir) : NULL;

	SHELLEXECUTEINFOW sei;
	memset (&sei, 0, sizeof (sei));
	sei.cbSize = sizeof (sei);
	sei.fMask = SEE_MASK_FLAG_NO_UI | SEE_MASK_ASYNCOK;
	sei.lpVerb = L"open";
	sei.lpFile = wtarget;
	sei.lpParameters = wargs;
	sei.lpDirectory = wdir;
	sei.nShow = SW_SHOWNORMAL;

	BOOL ok = ShellExecuteExW (&sei);

	g_free (wtarget);
	g_free (wargs);
	g_free (wdir);
	return ok ? 1 : 0;
#else
	(void) target;
	(void) args;
	(void) working_dir;
	return 0;
#endif
}

int
win32_app_activate_aumid (
	const char *aumid,
	const char *args
)
{
#ifdef _WIN32
	if (aumid == NULL || aumid[0] == '\0')
		return 0;
	ensure_com ();

	WCHAR *waumid = utf8_to_wide (aumid);
	if (waumid == NULL)
		return 0;
	WCHAR *wargs = (args != NULL && args[0] != '\0') ? utf8_to_wide (args) : NULL;

	int launched = 0;
	WP_IApplicationActivationManager *paam = NULL;
	HRESULT hr = CoCreateInstance (
		&WP_CLSID_ApplicationActivationManager,
		NULL,
		CLSCTX_INPROC_SERVER | CLSCTX_LOCAL_SERVER,
		&WP_IID_IApplicationActivationManager,
		(void **) &paam
	);
	if (SUCCEEDED (hr) && paam != NULL) {
		DWORD pid = 0;
		hr = paam->lpVtbl->ActivateApplication (paam, waumid, wargs, 0 /* AO_NONE */, &pid);
		if (SUCCEEDED (hr))
			launched = 1;
		paam->lpVtbl->Release (paam);
	}

	if (!launched) {
		gsize prefix_len = wcslen (L"shell:AppsFolder\\");
		gsize id_len = wcslen (waumid);
		WCHAR *shell_uri = (WCHAR *) g_malloc ((prefix_len + id_len + 1) * sizeof (WCHAR));
		memcpy (shell_uri, L"shell:AppsFolder\\", prefix_len * sizeof (WCHAR));
		memcpy (shell_uri + prefix_len, waumid, (id_len + 1) * sizeof (WCHAR));
		SHELLEXECUTEINFOW sei;
		memset (&sei, 0, sizeof (sei));
		sei.cbSize = sizeof (sei);
		sei.fMask = SEE_MASK_FLAG_NO_UI | SEE_MASK_ASYNCOK;
		sei.lpVerb = L"open";
		sei.lpFile = shell_uri;
		sei.lpParameters = wargs;
		sei.nShow = SW_SHOWNORMAL;
		BOOL ok = ShellExecuteExW (&sei);
		g_free (shell_uri);
		if (ok)
			launched = 1;
	}

	g_free (waumid);
	g_free (wargs);
	return launched;
#else
	(void) aumid;
	(void) args;
	return 0;
#endif
}

char *
win32_app_get_process_aumid (int pid)
{
#ifdef _WIN32
	if (pid <= 0)
		return NULL;
	static PFN_GetApplicationUserModelId pfn_get_aumid = NULL;
	static gsize aumid_init = 0;
	if (g_once_init_enter (&aumid_init)) {
		HMODULE hKernel = GetModuleHandleW (L"kernel32.dll");
		if (hKernel != NULL)
			pfn_get_aumid = (PFN_GetApplicationUserModelId) (void *) GetProcAddress (hKernel, "GetApplicationUserModelId");
		g_once_init_leave (&aumid_init, 1);
	}
	if (pfn_get_aumid == NULL)
		return NULL;

	HANDLE hProc = OpenProcess (PROCESS_QUERY_LIMITED_INFORMATION, FALSE, (DWORD) pid);
	if (hProc == NULL)
		return NULL;

	UINT32 len = 0;
	LONG rc = pfn_get_aumid (hProc, &len, NULL);
	char *result = NULL;
	if (rc == ERROR_INSUFFICIENT_BUFFER && len > 1 && len < 2048) {
		WCHAR *buf = (WCHAR *) g_malloc0 ((gsize) (len + 2) * sizeof (WCHAR));
		if (pfn_get_aumid (hProc, &len, buf) == ERROR_SUCCESS && buf[0] != L'\0')
			result = wide_to_utf8 (buf);
		g_free (buf);
	}
	CloseHandle (hProc);
	return result;
#else
	(void) pid;
	return NULL;
#endif
}

#ifdef _WIN32
static int
extract_windowsapps_family_and_stem (const char *exe_path, char **out_family, char **out_stem)
{
	if (out_family) *out_family = NULL;
	if (out_stem) *out_stem = NULL;
	if (exe_path == NULL || exe_path[0] == '\0')
		return 0;

	char *lower = g_ascii_strdown (exe_path, -1);
	const char *marker = strstr (lower, "\\windowsapps\\");
	if (marker == NULL)
		marker = strstr (lower, "/windowsapps/");
	if (marker == NULL) {
		g_free (lower);
		return 0;
	}

	gsize offset = (gsize) (marker - lower) + 13;
	const char *pkg_start = exe_path + offset;
	const char *pkg_end = pkg_start;
	while (*pkg_end != '\0' && *pkg_end != '\\' && *pkg_end != '/')
		pkg_end++;
	if (pkg_end <= pkg_start) {
		g_free (lower);
		return 0;
	}

	char *pkg_full = g_strndup (pkg_start, (gsize) (pkg_end - pkg_start));
	const char *first_us = strchr (pkg_full, '_');
	const char *last_us = strrchr (pkg_full, '_');
	if (first_us != NULL && last_us != NULL && last_us > first_us && last_us[1] != '\0') {
		char *pkg_name = g_strndup (pkg_full, (gsize) (first_us - pkg_full));
		char *family = g_strdup_printf ("%s_%s", pkg_name, last_us + 1);
		if (out_family) *out_family = family;
		else g_free (family);
		g_free (pkg_name);
	}
	g_free (pkg_full);

	const char *base = strrchr (exe_path, '\\');
	const char *slash = strrchr (exe_path, '/');
	if (slash != NULL && (base == NULL || slash > base))
		base = slash;
	base = (base != NULL) ? (base + 1) : exe_path;
	const char *dot = strrchr (base, '.');
	if (out_stem) {
		*out_stem = (dot != NULL && dot > base)
			? g_strndup (base, (gsize) (dot - base))
			: g_strdup (base);
	}

	g_free (lower);
	return 1;
}
#endif

char *
win32_app_find_aumid_for_package_path (const char *exe_path)
{
#ifdef _WIN32
	if (exe_path == NULL || exe_path[0] == '\0')
		return NULL;
	ensure_com ();

	static PFN_SHGetKnownFolderItem pfn_get_kf_item = NULL;
	static gsize kf_find_init = 0;
	if (g_once_init_enter (&kf_find_init)) {
		HMODULE hShell = GetModuleHandleW (L"shell32.dll");
		if (hShell == NULL)
			hShell = LoadLibraryW (L"shell32.dll");
		if (hShell != NULL)
			pfn_get_kf_item = (PFN_SHGetKnownFolderItem) (void *) GetProcAddress (hShell, "SHGetKnownFolderItem");
		g_once_init_leave (&kf_find_init, 1);
	}
	if (pfn_get_kf_item == NULL)
		return NULL;

	char *expected_family = NULL;
	char *exe_stem = NULL;
	extract_windowsapps_family_and_stem (exe_path, &expected_family, &exe_stem);
	char *exe_lower = g_ascii_strdown (exe_path, -1);
	for (char *p = exe_lower; *p != '\0'; p++) {
		if (*p == '/') *p = '\\';
	}
	char *fam_lower = (expected_family != NULL) ? g_ascii_strdown (expected_family, -1) : NULL;
	char *stem_lower = (exe_stem != NULL) ? g_ascii_strdown (exe_stem, -1) : NULL;

	IShellItem *apps_folder = NULL;
	HRESULT hr = pfn_get_kf_item (&WP_FOLDERID_AppsFolder, 0, NULL, &WP_IID_IShellItem, (void **) &apps_folder);
	if (FAILED (hr) || apps_folder == NULL) {
		g_free (expected_family);
		g_free (exe_stem);
		g_free (exe_lower);
		g_free (fam_lower);
		g_free (stem_lower);
		return NULL;
	}

	IEnumShellItems *enum_items = NULL;
	hr = IShellItem_BindToHandler (apps_folder, NULL, &WP_BHID_EnumItems, &WP_IID_IEnumShellItems, (void **) &enum_items);
	IShellItem_Release (apps_folder);

	char *best_aumid = NULL;
	int best_score = 0;

	if (SUCCEEDED (hr) && enum_items != NULL) {
		IShellItem *item = NULL;
		ULONG fetched = 0;
		while (IEnumShellItems_Next (enum_items, 1, &item, &fetched) == S_OK && fetched == 1 && item != NULL) {
			IShellItem2 *item2 = NULL;
			if (SUCCEEDED (IShellItem_QueryInterface (item, &WP_IID_IShellItem2, (void **) &item2)) && item2 != NULL) {
				PWSTR waumid = NULL;
				if (SUCCEEDED (IShellItem2_GetString (item2, &WP_APP_PKEY_AppUserModel_ID, &waumid)) && waumid != NULL) {
					char *aumid = wide_to_utf8 (waumid);
					CoTaskMemFree (waumid);

					int score = 0;
					PWSTR winstall = NULL;
					if (SUCCEEDED (IShellItem2_GetString (item2, &WP_APP_PKEY_AppUserModel_PackageInstallPath, &winstall)) && winstall != NULL) {
						char *install = wide_to_utf8 (winstall);
						CoTaskMemFree (winstall);
						char *inst_lower = g_ascii_strdown (install, -1);
						gsize ilen = strlen (inst_lower);
						while (ilen > 0 && (inst_lower[ilen - 1] == '\\' || inst_lower[ilen - 1] == '/'))
							inst_lower[--ilen] = '\0';
						if (ilen > 0 && strncmp (exe_lower, inst_lower, ilen) == 0
							&& (exe_lower[ilen] == '\\' || exe_lower[ilen] == '\0')) {
							score = 20;
						}
						g_free (inst_lower);
						g_free (install);
					}

					if (score == 0 && fam_lower != NULL && aumid != NULL) {
						char *aumid_lower = g_ascii_strdown (aumid, -1);
						char *bang = strchr (aumid_lower, '!');
						if (bang != NULL) {
							*bang = '\0';
							if (strcmp (aumid_lower, fam_lower) == 0)
								score = 10;
						}
						g_free (aumid_lower);
					}

					if (score > 0 && stem_lower != NULL && aumid != NULL) {
						char *aumid_lower = g_ascii_strdown (aumid, -1);
						const char *bang = strchr (aumid_lower, '!');
						if (bang != NULL && strstr (bang + 1, stem_lower) != NULL)
							score += 5;
						g_free (aumid_lower);
					}

					if (score > best_score) {
						g_free (best_aumid);
						best_aumid = aumid;
						best_score = score;
					} else {
						g_free (aumid);
					}
				}
				IShellItem2_Release (item2);
			}
			IShellItem_Release (item);
		}
		IEnumShellItems_Release (enum_items);
	}

	g_free (expected_family);
	g_free (exe_stem);
	g_free (exe_lower);
	g_free (fam_lower);
	g_free (stem_lower);
	return best_aumid;
#else
	(void) exe_path;
	return NULL;
#endif
}

void
win32_app_enum_uwp_apps (Win32EnumUwpAppCallback cb, void *user_data)
{
#ifdef _WIN32
	if (cb == NULL)
		return;
	ensure_com ();

	static PFN_SHGetKnownFolderItem pfn_get_kf_item = NULL;
	static gsize kf_find_init = 0;
	if (g_once_init_enter (&kf_find_init)) {
		HMODULE hShell = GetModuleHandleW (L"shell32.dll");
		if (hShell == NULL)
			hShell = LoadLibraryW (L"shell32.dll");
		if (hShell != NULL)
			pfn_get_kf_item = (PFN_SHGetKnownFolderItem) (void *) GetProcAddress (hShell, "SHGetKnownFolderItem");
		g_once_init_leave (&kf_find_init, 1);
	}
	if (pfn_get_kf_item == NULL)
		return;

	IShellItem *apps_folder = NULL;
	HRESULT hr = pfn_get_kf_item (&WP_FOLDERID_AppsFolder, 0, NULL, &WP_IID_IShellItem, (void **) &apps_folder);
	if (FAILED (hr) || apps_folder == NULL)
		return;

	IEnumShellItems *enum_items = NULL;
	hr = IShellItem_BindToHandler (apps_folder, NULL, &WP_BHID_EnumItems, &WP_IID_IEnumShellItems, (void **) &enum_items);
	IShellItem_Release (apps_folder);
	if (FAILED (hr) || enum_items == NULL)
		return;

	IShellItem *item = NULL;
	ULONG fetched = 0;
	while (IEnumShellItems_Next (enum_items, 1, &item, &fetched) == S_OK && fetched == 1 && item != NULL) {
		IShellItem2 *item2 = NULL;
		if (SUCCEEDED (IShellItem_QueryInterface (item, &WP_IID_IShellItem2, (void **) &item2)) && item2 != NULL) {
			PWSTR waumid = NULL;
			if (SUCCEEDED (IShellItem2_GetString (item2, &WP_APP_PKEY_AppUserModel_ID, &waumid)) && waumid != NULL) {
				char *aumid = wide_to_utf8 (waumid);
				CoTaskMemFree (waumid);

				/* Only emit packaged UWP/MSIX apps (AUMID contains '!' and has PackageInstallPath or packaged family) */
				if (aumid != NULL && strchr (aumid, '!') != NULL) {
					char *install = NULL;
					PWSTR winstall = NULL;
					if (SUCCEEDED (IShellItem2_GetString (item2, &WP_APP_PKEY_AppUserModel_PackageInstallPath, &winstall)) && winstall != NULL) {
						install = wide_to_utf8 (winstall);
						CoTaskMemFree (winstall);
					}
					char *display = NULL;
					PWSTR wdisp = NULL;
					if (SUCCEEDED (IShellItem_GetDisplayName (item, SIGDN_NORMALDISPLAY, &wdisp)) && wdisp != NULL) {
						display = wide_to_utf8 (wdisp);
						CoTaskMemFree (wdisp);
					}
					if (display != NULL && display[0] != '\0')
						cb (aumid, display, install != NULL ? install : "", user_data);
					g_free (display);
					g_free (install);
				}
				g_free (aumid);
			}
			IShellItem2_Release (item2);
		}
		IShellItem_Release (item);
	}
	IEnumShellItems_Release (enum_items);
#else
	(void) cb;
	(void) user_data;
#endif
}

int
win32_app_is_process_alive (int pid)
{
#ifdef _WIN32
	if (pid <= 0)
		return 0;
	HANDLE hProc = OpenProcess (PROCESS_QUERY_LIMITED_INFORMATION, FALSE, (DWORD) pid);
	if (hProc == NULL)
		return (GetLastError () == ERROR_ACCESS_DENIED) ? 1 : 0;
	DWORD exit_code = 0;
	int alive = (GetExitCodeProcess (hProc, &exit_code) && exit_code == STILL_ACTIVE) ? 1 : 0;
	CloseHandle (hProc);
	return alive;
#else
	(void) pid;
	return 0;
#endif
}

char *
win32_app_get_process_exe (int pid)
{
#ifdef _WIN32
	if (pid <= 0)
		return g_strdup ("");
	HANDLE hProc = OpenProcess (PROCESS_QUERY_LIMITED_INFORMATION, FALSE, (DWORD) pid);
	if (hProc != NULL) {
		WCHAR buf[MAX_PATH * 4];
		DWORD size = (DWORD) (sizeof (buf) / sizeof (buf[0]));
		char *res = NULL;
		if (QueryFullProcessImageNameW (hProc, 0, buf, &size))
			res = wide_to_utf8 (buf);
		CloseHandle (hProc);
		if (res != NULL && res[0] != '\0')
			return res;
		g_free (res);
	}
	HANDLE hSnap = CreateToolhelp32Snapshot (TH32CS_SNAPPROCESS, 0);
	if (hSnap != INVALID_HANDLE_VALUE) {
		PROCESSENTRY32W pe;
		memset (&pe, 0, sizeof (pe));
		pe.dwSize = sizeof (pe);
		if (Process32FirstW (hSnap, &pe)) {
			do {
				if (pe.th32ProcessID == (DWORD) pid && pe.szExeFile[0] != L'\0') {
					char *res = wide_to_utf8 (pe.szExeFile);
					CloseHandle (hSnap);
					return res;
				}
			} while (Process32NextW (hSnap, &pe));
		}
		CloseHandle (hSnap);
	}
	return g_strdup ("");
#else
	(void) pid;
	return g_strdup ("");
#endif
}

#ifdef _WIN32
typedef struct {
	USHORT Length;
	USHORT MaximumLength;
	ULONG ReservedPad;
	uint64_t Buffer;
} WP_UNICODE_STRING64;

typedef struct {
	void *Reserved1;
	void *PebBaseAddress;
	void *Reserved2[2];
	ULONG_PTR UniqueProcessId;
	void *Reserved3;
} WP_PROCESS_BASIC_INFO;

static char *
read_remote_unicode_string64 (HANDLE hProc, const WP_UNICODE_STRING64 *us)
{
	if (us == NULL || us->Buffer == 0 || us->Length == 0 || us->Length > 32768 || (us->Length & 1) != 0)
		return g_strdup ("");
	size_t n_wchars = (size_t) (us->Length / 2);
	WCHAR *wbuf = (WCHAR *) g_malloc0 ((n_wchars + 1) * sizeof (WCHAR));
	SIZE_T nread = 0;
	if (!ReadProcessMemory (hProc, (LPCVOID) (uintptr_t) us->Buffer, wbuf, us->Length, &nread) || nread < 2) {
		g_free (wbuf);
		return g_strdup ("");
	}
	wbuf[nread / 2] = L'\0';
	char *utf8 = wide_to_utf8 (wbuf);
	g_free (wbuf);
	return utf8 ? utf8 : g_strdup ("");
}
#endif

int
win32_app_get_process_cmdline_and_cwd (int pid, char **out_cmdline, char **out_cwd)
{
	if (out_cmdline != NULL) *out_cmdline = g_strdup ("");
	if (out_cwd != NULL) *out_cwd = g_strdup ("");
#ifdef _WIN32
	if (pid <= 0)
		return 0;

	/* Fast path for current process */
	if ((DWORD) pid == GetCurrentProcessId ()) {
		if (out_cmdline != NULL) {
			g_free (*out_cmdline);
			const WCHAR *cl = GetCommandLineW ();
			*out_cmdline = (cl != NULL) ? wide_to_utf8 (cl) : g_strdup ("");
		}
		if (out_cwd != NULL) {
			WCHAR wdir[MAX_PATH * 4];
			DWORD n = GetCurrentDirectoryW ((DWORD) (sizeof (wdir) / sizeof (wdir[0])), wdir);
			if (n > 0 && n < (sizeof (wdir) / sizeof (wdir[0]))) {
				g_free (*out_cwd);
				*out_cwd = wide_to_utf8 (wdir);
			}
		}
		return 1;
	}

	typedef LONG (WINAPI *PFN_NtQueryInformationProcess) (HANDLE, ULONG, PVOID, ULONG, PULONG);
	static gsize nt_init = 0;
	static PFN_NtQueryInformationProcess pNtQip = NULL;
	if (g_once_init_enter (&nt_init)) {
		HMODULE hNt = GetModuleHandleW (L"ntdll.dll");
		if (hNt != NULL)
			pNtQip = (PFN_NtQueryInformationProcess) (void *) GetProcAddress (hNt, "NtQueryInformationProcess");
		g_once_init_leave (&nt_init, 1);
	}
	if (pNtQip == NULL)
		return 0;

	HANDLE hProc = OpenProcess (PROCESS_QUERY_INFORMATION | PROCESS_VM_READ, FALSE, (DWORD) pid);
	if (hProc == NULL)
		return 0;

	int ok = 0;
	int got_wow64_cwd = 0;
	/* For 32-bit WOW64 targets, runtime CWD updates live in PEB32->ProcessParameters->CurrentDirectory */
	if (out_cwd != NULL) {
		typedef struct {
			uint16_t Length;
			uint16_t MaximumLength;
			uint32_t Buffer;
		} WP_UNICODE_STRING32;

		uintptr_t peb32_addr = 0;
		ULONG wow_len = 0;
		if (pNtQip (hProc, 26 /* ProcessWow64Information */, &peb32_addr, sizeof (peb32_addr), &wow_len) == 0
			&& peb32_addr != 0) {
			uint32_t pp32_addr = 0;
			SIZE_T nread32 = 0;
			const BYTE *peb32_ptr = (const BYTE *) peb32_addr;
			/* x86 PEB32 offset 0x10 -> PRTL_USER_PROCESS_PARAMETERS32 */
			if (ReadProcessMemory (hProc, peb32_ptr + 0x10, &pp32_addr, sizeof (pp32_addr), &nread32)
				&& nread32 == sizeof (pp32_addr) && pp32_addr != 0) {
				WP_UNICODE_STRING32 cwd32;
				memset (&cwd32, 0, sizeof (cwd32));
				/* x86 RTL_USER_PROCESS_PARAMETERS32 offset 0x24 -> CurrentDirectory.DosPath */
				if (ReadProcessMemory (hProc, (const BYTE *) (uintptr_t) pp32_addr + 0x24, &cwd32, sizeof (cwd32), &nread32)
					&& nread32 == sizeof (cwd32) && cwd32.Length > 0 && cwd32.Buffer != 0) {
					WP_UNICODE_STRING64 cwd_widen;
					memset (&cwd_widen, 0, sizeof (cwd_widen));
					cwd_widen.Length = cwd32.Length;
					cwd_widen.MaximumLength = cwd32.MaximumLength;
					cwd_widen.Buffer = (uint64_t) cwd32.Buffer;
					char *cwd = read_remote_unicode_string64 (hProc, &cwd_widen);
					if (cwd != NULL && cwd[0] != '\0') {
						size_t len = strlen (cwd);
						while (len > 3 && (cwd[len - 1] == '\\' || cwd[len - 1] == '/')) {
							cwd[len - 1] = '\0';
							len--;
						}
						g_free (*out_cwd);
						*out_cwd = cwd;
						got_wow64_cwd = 1;
						ok = 1;
					} else {
						g_free (cwd);
					}
				}
			}
		}
	}

	WP_PROCESS_BASIC_INFO pbi;
	memset (&pbi, 0, sizeof (pbi));
	ULONG ret_len = 0;
	if (pNtQip (hProc, 0 /* ProcessBasicInformation */, &pbi, sizeof (pbi), &ret_len) == 0
		&& pbi.PebBaseAddress != NULL) {
		/* x64 PEB offset 0x20 -> PRTL_USER_PROCESS_PARAMETERS */
		uint64_t proc_params_addr = 0;
		SIZE_T nread = 0;
		const BYTE *peb_ptr = (const BYTE *) pbi.PebBaseAddress;
		if (ReadProcessMemory (hProc, peb_ptr + 0x20, &proc_params_addr, sizeof (proc_params_addr), &nread)
			&& nread == sizeof (proc_params_addr) && proc_params_addr != 0) {
			const BYTE *pp_ptr = (const BYTE *) (uintptr_t) proc_params_addr;
			/* x64 RTL_USER_PROCESS_PARAMETERS: 0x38 = CurrentDirectory.DosPath, 0x70 = CommandLine */
			if (out_cwd != NULL && !got_wow64_cwd) {
				WP_UNICODE_STRING64 cwd_us;
				memset (&cwd_us, 0, sizeof (cwd_us));
				if (ReadProcessMemory (hProc, pp_ptr + 0x38, &cwd_us, sizeof (cwd_us), &nread)
					&& nread == sizeof (cwd_us)) {
					char *cwd = read_remote_unicode_string64 (hProc, &cwd_us);
					if (cwd != NULL && cwd[0] != '\0') {
						/* Strip trailing backslash unless drive root (e.g. C:\) */
						size_t len = strlen (cwd);
						while (len > 3 && (cwd[len - 1] == '\\' || cwd[len - 1] == '/')) {
							cwd[len - 1] = '\0';
							len--;
						}
						g_free (*out_cwd);
						*out_cwd = cwd;
						ok = 1;
					} else {
						g_free (cwd);
					}
				}
			}
			if (out_cmdline != NULL) {
				WP_UNICODE_STRING64 cmd_us;
				memset (&cmd_us, 0, sizeof (cmd_us));
				if (ReadProcessMemory (hProc, pp_ptr + 0x70, &cmd_us, sizeof (cmd_us), &nread)
					&& nread == sizeof (cmd_us)) {
					char *cmd = read_remote_unicode_string64 (hProc, &cmd_us);
					if (cmd != NULL && cmd[0] != '\0') {
						g_free (*out_cmdline);
						*out_cmdline = cmd;
						ok = 1;
					} else {
						g_free (cmd);
					}
				}
			}
		}
	}

	CloseHandle (hProc);
	return ok;
#else
	(void) pid;
	return 0;
#endif
}

void
win32_app_enum_child_pids (int parent_pid, Win32ChildPidCallback cb, void *user_data)
{
#ifdef _WIN32
	if (parent_pid <= 0 || cb == NULL)
		return;
	HANDLE hSnap = CreateToolhelp32Snapshot (TH32CS_SNAPPROCESS, 0);
	if (hSnap == INVALID_HANDLE_VALUE)
		return;

	PROCESSENTRY32W pe;
	memset (&pe, 0, sizeof (pe));
	pe.dwSize = sizeof (pe);
	if (Process32FirstW (hSnap, &pe)) {
		do {
			if (pe.th32ParentProcessID == (DWORD) parent_pid && pe.th32ProcessID != (DWORD) parent_pid)
				cb ((int) pe.th32ProcessID, user_data);
		} while (Process32NextW (hSnap, &pe));
	}
	CloseHandle (hSnap);
#else
	(void) parent_pid;
	(void) cb;
	(void) user_data;
#endif
}

void
win32_app_enum_processes (Win32EnumProcessCallback cb, void *user_data)
{
#ifdef _WIN32
	if (cb == NULL)
		return;
	HANDLE hSnap = CreateToolhelp32Snapshot (TH32CS_SNAPPROCESS, 0);
	if (hSnap == INVALID_HANDLE_VALUE)
		return;

	DWORD my_session = 0;
	BOOL has_my_session = ProcessIdToSessionId (GetCurrentProcessId (), &my_session);

	PROCESSENTRY32W pe;
	pe.dwSize = sizeof (pe);
	if (Process32FirstW (hSnap, &pe)) {
		do {
			if (has_my_session) {
				DWORD proc_session = 0;
				if (ProcessIdToSessionId (pe.th32ProcessID, &proc_session) && proc_session != my_session)
					continue;
			}
			char *exe_name = wide_to_utf8 (pe.szExeFile);
			char *exe_path = NULL;
			HANDLE hProc = OpenProcess (PROCESS_QUERY_LIMITED_INFORMATION, FALSE, pe.th32ProcessID);
			if (hProc != NULL) {
				WCHAR buf[MAX_PATH * 4];
				DWORD size = (DWORD) (sizeof (buf) / sizeof (buf[0]));
				if (QueryFullProcessImageNameW (hProc, 0, buf, &size))
					exe_path = wide_to_utf8 (buf);
				CloseHandle (hProc);
			}
			if (exe_path == NULL || exe_path[0] == '\0') {
				g_free (exe_path);
				exe_path = g_strdup (exe_name);
			}
			cb ((int) pe.th32ProcessID, exe_name, exe_path, user_data);
			g_free (exe_name);
			g_free (exe_path);
		} while (Process32NextW (hSnap, &pe));
	}
	CloseHandle (hSnap);
#else
	(void) cb;
	(void) user_data;
#endif
}

#ifdef _WIN32
typedef struct {
	DWORD target_pid;
	int posted;
} QuitPidCtx;

static BOOL CALLBACK
quit_pid_window_proc (HWND hwnd, LPARAM lParam)
{
	QuitPidCtx *qctx = (QuitPidCtx *) lParam;
	DWORD wpid = 0;
	GetWindowThreadProcessId (hwnd, &wpid);
	if (wpid == qctx->target_pid && IsWindowVisible (hwnd) && GetWindow (hwnd, GW_OWNER) == NULL) {
		PostMessageW (hwnd, WM_CLOSE, 0, 0);
		qctx->posted++;
	}
	return TRUE;
}
#endif

int
win32_app_quit_process (int pid)
{
#ifdef _WIN32
	if (pid <= 0 || (DWORD) pid == GetCurrentProcessId ())
		return 0;
	QuitPidCtx qctx = { (DWORD) pid, 0 };
	EnumWindows (quit_pid_window_proc, (LPARAM) &qctx);
	if (qctx.posted > 0)
		return 1;
	HANDLE hProc = OpenProcess (PROCESS_TERMINATE, FALSE, (DWORD) pid);
	if (hProc != NULL) {
		BOOL ok = TerminateProcess (hProc, 0);
		CloseHandle (hProc);
		return ok ? 1 : 0;
	}
	return 0;
#else
	(void) pid;
	return 0;
#endif
}
