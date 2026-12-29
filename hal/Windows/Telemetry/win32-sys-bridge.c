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
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
#include <windows.h>
#include <tlhelp32.h>
#include <winioctl.h>
#include <setupapi.h>
#include <ole2.h>
#include <objbase.h>
#include <oleauto.h>
#include <propsys.h>
#include <wbemcli.h>
#include <shellapi.h>
#include <shlobj.h>
#include <shobjidl.h>
#include <mmdeviceapi.h>
#include <endpointvolume.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#endif

#include "win32-sys-bridge.h"

#ifdef _WIN32

static const GUID WP_CLSID_MMDeviceEnumerator =
	{ 0xBCDE0395, 0xE52F, 0x467C, { 0x8E, 0x3D, 0xC4, 0x57, 0x92, 0x91, 0x69, 0x2E } };
static const GUID WP_IID_IMMDeviceEnumerator =
	{ 0xA95664D2, 0x9614, 0x4F35, { 0xA7, 0x46, 0xDE, 0x8D, 0xB6, 0x36, 0x17, 0xE6 } };
static const GUID WP_IID_IAudioEndpointVolume =
	{ 0x5CDF2C82, 0x841E, 0x4546, { 0x97, 0x22, 0x0C, 0xF7, 0x40, 0x78, 0x22, 0x9A } };
static const GUID WP_SYS_FOLDERID_RecycleBinFolder =
	{ 0xB7534046, 0x3ECB, 0x4C18, { 0xBE, 0x4E, 0x64, 0xCD, 0x4C, 0xB7, 0xD6, 0xAC } };
static const GUID WP_SYS_BHID_EnumItems =
	{ 0x94F60519, 0x2850, 0x4924, { 0xAA, 0x5A, 0xD1, 0x5E, 0x84, 0x86, 0x80, 0x39 } };
static const GUID WP_SYS_BHID_SFUIObject =
	{ 0x3981E225, 0xF559, 0x11D3, { 0x8E, 0x3A, 0x00, 0xC0, 0x4F, 0x68, 0x37, 0xD5 } };
static const GUID WP_SYS_IID_IShellItem =
	{ 0x43826D1E, 0xE718, 0x42EE, { 0xBC, 0x55, 0xA1, 0xE2, 0x61, 0xC3, 0x7B, 0xFE } };
static const GUID WP_SYS_IID_IShellItem2 =
	{ 0x7E9FB0D3, 0x919F, 0x4307, { 0xAB, 0x2E, 0x9B, 0x18, 0x60, 0x31, 0x0C, 0x93 } };
static const GUID WP_SYS_IID_IEnumShellItems =
	{ 0x70629033, 0xE363, 0x4A28, { 0xA5, 0x67, 0x0D, 0xB7, 0x80, 0x06, 0xE6, 0xD7 } };
static const GUID WP_SYS_IID_IContextMenu =
	{ 0x000214E4, 0x0000, 0x0000, { 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46 } };
static const PROPERTYKEY WP_SYS_PKEY_Recycle_DeletedFrom =
	{ { 0x9B174B33, 0x40FF, 0x11D2, { 0xA2, 0x7E, 0x00, 0xC0, 0x4F, 0xC3, 0x08, 0x71 } }, 2 };
static const PROPERTYKEY WP_SYS_PKEY_Recycle_DateDeleted =
	{ { 0x9B174B33, 0x40FF, 0x11D2, { 0xA2, 0x7E, 0x00, 0xC0, 0x4F, 0xC3, 0x08, 0x71 } }, 3 };

typedef HRESULT (WINAPI *PFN_Sys_SHGetKnownFolderItem) (REFKNOWNFOLDERID rfid, DWORD flags, HANDLE hToken, REFIID riid, void **ppv);

static int
sys_com_enter (void)
{
	HRESULT hr = CoInitializeEx (NULL, COINIT_MULTITHREADED);
	return SUCCEEDED (hr) ? 1 : 0;
}

static void
sys_com_leave (int did_init)
{
	if (did_init)
		CoUninitialize ();
}

static WCHAR *
sys_utf8_to_wide (const char *utf8)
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
sys_wide_to_utf8 (const WCHAR *wstr)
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

/* ============================================================================
 * 1. Trash / Recycle Bin
 * ============================================================================ */

uint32_t
win32_sys_trash_get_count (void)
{
#ifdef _WIN32
	/* SHQueryRecycleBinW uses COM internally; initialize STA when called from worker threads. */
	HRESULT hr_com = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	int did_init = (hr_com == S_OK || hr_com == S_FALSE) ? 1 : 0;
	uint32_t count = 0;
	SHQUERYRBINFO info;
	memset (&info, 0, sizeof (info));
	info.cbSize = sizeof (info);
	if (SUCCEEDED (SHQueryRecycleBinW (NULL, &info))) {
		if (info.i64NumItems > 0xFFFFFFFFLL)
			count = 0xFFFFFFFFU;
		else if (info.i64NumItems > 0)
			count = (uint32_t) info.i64NumItems;
	}
	if (did_init)
		CoUninitialize ();
	return count;
#else
	return 0;
#endif
}

int
win32_sys_trash_move_path (const char *path)
{
#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return 0;
	int needed = MultiByteToWideChar (CP_UTF8, 0, path, -1, NULL, 0);
	if (needed <= 0)
		return 0;
	/* SHFileOperationW requires double-NUL-terminated string */
	WCHAR *wpath = (WCHAR *) g_malloc0 ((gsize) (needed + 2) * sizeof (WCHAR));
	MultiByteToWideChar (CP_UTF8, 0, path, -1, wpath, needed);

	SHFILEOPSTRUCTW op;
	memset (&op, 0, sizeof (op));
	op.wFunc = FO_DELETE;
	op.pFrom = wpath;
	op.fFlags = FOF_ALLOWUNDO | FOF_NOCONFIRMATION | FOF_SILENT | FOF_NOERRORUI;

	int res = SHFileOperationW (&op);
	g_free (wpath);
	return (res == 0 && !op.fAnyOperationsAborted) ? 1 : 0;
#else
	(void) path;
	return 0;
#endif
}

int
win32_sys_trash_empty (void)
{
#ifdef _WIN32
	HRESULT hr = SHEmptyRecycleBinW (NULL, NULL, SHERB_NOCONFIRMATION | SHERB_NOPROGRESSUI | SHERB_NOSOUND);
	return SUCCEEDED (hr) ? 1 : 0;
#else
	return 0;
#endif
}

void
win32_sys_trash_open_ui (void)
{
#ifdef _WIN32
	ShellExecuteW (NULL, L"open", L"shell:RecycleBinFolder", NULL, NULL, SW_SHOWNORMAL);
#endif
}

#ifdef _WIN32
static PFN_Sys_SHGetKnownFolderItem
sys_get_sh_known_folder_item (void)
{
	static PFN_Sys_SHGetKnownFolderItem pfn = NULL;
	static gsize kf_init = 0;
	if (g_once_init_enter (&kf_init)) {
		HMODULE hShell = GetModuleHandleW (L"shell32.dll");
		if (hShell == NULL)
			hShell = LoadLibraryW (L"shell32.dll");
		if (hShell != NULL)
			pfn = (PFN_Sys_SHGetKnownFolderItem) (void *) GetProcAddress (hShell, "SHGetKnownFolderItem");
		g_once_init_leave (&kf_init, 1);
	}
	return pfn;
}

static int
sys_trash_invoke_verb_by_id (const char *id, const char *verb)
{
	if (id == NULL || id[0] == '\0' || verb == NULL || verb[0] == '\0')
		return 0;
	PFN_Sys_SHGetKnownFolderItem pfn = sys_get_sh_known_folder_item ();
	if (pfn == NULL)
		return 0;

	HRESULT com_hr = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	int did_com = SUCCEEDED (com_hr) ? 1 : 0;

	IShellItem *rb = NULL;
	HRESULT hr = pfn (&WP_SYS_FOLDERID_RecycleBinFolder, 0, NULL, &WP_SYS_IID_IShellItem, (void **) &rb);
	if (FAILED (hr) || rb == NULL) {
		if (did_com) CoUninitialize ();
		return 0;
	}

	IEnumShellItems *en = NULL;
	hr = IShellItem_BindToHandler (rb, NULL, &WP_SYS_BHID_EnumItems, &WP_SYS_IID_IEnumShellItems, (void **) &en);
	IShellItem_Release (rb);

	int invoked = 0;
	if (SUCCEEDED (hr) && en != NULL) {
		IShellItem *item = NULL;
		ULONG fetched = 0;
		while (IEnumShellItems_Next (en, 1, &item, &fetched) == S_OK && fetched == 1 && item != NULL) {
			PWSTR wparse = NULL;
			int matched = 0;
			if (SUCCEEDED (IShellItem_GetDisplayName (item, SIGDN_DESKTOPABSOLUTEPARSING, &wparse)) && wparse != NULL) {
				char *parse_u8 = sys_wide_to_utf8 (wparse);
				CoTaskMemFree (wparse);
				if (parse_u8 != NULL && g_ascii_strcasecmp (parse_u8, id) == 0)
					matched = 1;
				g_free (parse_u8);
			}
			if (matched) {
				IContextMenu *cm = NULL;
				if (SUCCEEDED (IShellItem_BindToHandler (item, NULL, &WP_SYS_BHID_SFUIObject, &WP_SYS_IID_IContextMenu, (void **) &cm)) && cm != NULL) {
					HMENU hmenu = CreatePopupMenu ();
					if (hmenu != NULL) {
						IContextMenu_QueryContextMenu (cm, hmenu, 0, 1, 0x7FFF, CMF_NORMAL);
						CMINVOKECOMMANDINFO ici;
						memset (&ici, 0, sizeof (ici));
						ici.cbSize = sizeof (ici);
						ici.fMask = CMIC_MASK_FLAG_NO_UI;
						ici.lpVerb = verb;
						ici.nShow = SW_HIDE;
						if (SUCCEEDED (IContextMenu_InvokeCommand (cm, &ici)))
							invoked = 1;
						DestroyMenu (hmenu);
					}
					IContextMenu_Release (cm);
				}
				IShellItem_Release (item);
				break;
			}
			IShellItem_Release (item);
		}
		IEnumShellItems_Release (en);
	}

	if (did_com) CoUninitialize ();
	return invoked;
}
#endif

void
win32_sys_trash_list_items (Win32TrashItemCallback cb, void *user_data)
{
#ifdef _WIN32
	if (cb == NULL)
		return;
	PFN_Sys_SHGetKnownFolderItem pfn = sys_get_sh_known_folder_item ();
	if (pfn == NULL)
		return;

	HRESULT com_hr = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	int did_com = SUCCEEDED (com_hr) ? 1 : 0;

	IShellItem *rb = NULL;
	HRESULT hr = pfn (&WP_SYS_FOLDERID_RecycleBinFolder, 0, NULL, &WP_SYS_IID_IShellItem, (void **) &rb);
	if (FAILED (hr) || rb == NULL) {
		if (did_com) CoUninitialize ();
		return;
	}

	IEnumShellItems *en = NULL;
	hr = IShellItem_BindToHandler (rb, NULL, &WP_SYS_BHID_EnumItems, &WP_SYS_IID_IEnumShellItems, (void **) &en);
	IShellItem_Release (rb);

	if (SUCCEEDED (hr) && en != NULL) {
		IShellItem *item = NULL;
		ULONG fetched = 0;
		int count = 0;
		while (count < 500 && IEnumShellItems_Next (en, 1, &item, &fetched) == S_OK && fetched == 1 && item != NULL) {
			PWSTR wparse = NULL;
			PWSTR wdisp = NULL;
			char *id_u8 = NULL;
			char *disp_u8 = NULL;
			char *orig_u8 = NULL;
			char *date_u8 = NULL;
			int is_dir = 0;

			if (SUCCEEDED (IShellItem_GetDisplayName (item, SIGDN_DESKTOPABSOLUTEPARSING, &wparse)) && wparse != NULL) {
				id_u8 = sys_wide_to_utf8 (wparse);
				CoTaskMemFree (wparse);
			}
			if (SUCCEEDED (IShellItem_GetDisplayName (item, SIGDN_NORMALDISPLAY, &wdisp)) && wdisp != NULL) {
				disp_u8 = sys_wide_to_utf8 (wdisp);
				CoTaskMemFree (wdisp);
			}
			SFGAOF attrs = 0;
			if (SUCCEEDED (IShellItem_GetAttributes (item, SFGAO_FOLDER, &attrs)) && (attrs & SFGAO_FOLDER) != 0)
				is_dir = 1;

			IShellItem2 *item2 = NULL;
			if (SUCCEEDED (IShellItem_QueryInterface (item, &WP_SYS_IID_IShellItem2, (void **) &item2)) && item2 != NULL) {
				PWSTR worig = NULL;
				if (SUCCEEDED (IShellItem2_GetString (item2, &WP_SYS_PKEY_Recycle_DeletedFrom, &worig)) && worig != NULL) {
					orig_u8 = sys_wide_to_utf8 (worig);
					CoTaskMemFree (worig);
				}
				FILETIME ft_utc, ft_loc;
				SYSTEMTIME st_loc;
				if (SUCCEEDED (IShellItem2_GetFileTime (item2, &WP_SYS_PKEY_Recycle_DateDeleted, &ft_utc))
					&& FileTimeToLocalFileTime (&ft_utc, &ft_loc)
					&& FileTimeToSystemTime (&ft_loc, &st_loc)) {
					date_u8 = g_strdup_printf ("%04u-%02u-%02u %02u:%02u:%02u",
						(unsigned) st_loc.wYear, (unsigned) st_loc.wMonth, (unsigned) st_loc.wDay,
						(unsigned) st_loc.wHour, (unsigned) st_loc.wMinute, (unsigned) st_loc.wSecond);
				}
				IShellItem2_Release (item2);
			}

			if (id_u8 != NULL && id_u8[0] != '\0') {
				cb (id_u8, (disp_u8 && disp_u8[0]) ? disp_u8 : id_u8, orig_u8 ? orig_u8 : "", date_u8 ? date_u8 : "", is_dir, user_data);
				count++;
			}

			g_free (id_u8);
			g_free (disp_u8);
			g_free (orig_u8);
			g_free (date_u8);
			IShellItem_Release (item);
		}
		IEnumShellItems_Release (en);
	}

	if (did_com) CoUninitialize ();
#else
	(void) cb;
	(void) user_data;
#endif
}

int
win32_sys_trash_restore_item (const char *id)
{
#ifdef _WIN32
	return sys_trash_invoke_verb_by_id (id, "undelete");
#else
	(void) id;
	return 0;
#endif
}

int
win32_sys_trash_delete_item (const char *id)
{
#ifdef _WIN32
	return sys_trash_invoke_verb_by_id (id, "delete");
#else
	(void) id;
	return 0;
#endif
}

/* ============================================================================
 * 2. Removable Drives / Ejector
 * ============================================================================ */

#ifdef _WIN32
static int
is_usb_fixed_drive (WCHAR drive_letter)
{
	WCHAR win_dir[MAX_PATH];
	if (GetWindowsDirectoryW (win_dir, MAX_PATH) > 0 && win_dir[0] != L'\0') {
		if (towupper (win_dir[0]) == towupper (drive_letter))
			return 0;
	}
	WCHAR dev[16];
	dev[0] = L'\\'; dev[1] = L'\\'; dev[2] = L'.'; dev[3] = L'\\';
	dev[4] = drive_letter; dev[5] = L':'; dev[6] = L'\0';

	HANDLE hDev = CreateFileW (dev, 0, FILE_SHARE_READ | FILE_SHARE_WRITE, NULL, OPEN_EXISTING, 0, NULL);
	if (hDev == INVALID_HANDLE_VALUE)
		return 0;

	STORAGE_PROPERTY_QUERY spq;
	memset (&spq, 0, sizeof (spq));
	spq.PropertyId = StorageDeviceProperty;
	spq.QueryType = PropertyStandardQuery;

	BYTE buf[1024];
	memset (buf, 0, sizeof (buf));
	DWORD bytes = 0;
	int is_usb = 0;
	if (DeviceIoControl (hDev, IOCTL_STORAGE_QUERY_PROPERTY, &spq, sizeof (spq), buf, sizeof (buf), &bytes, NULL)
		&& bytes >= sizeof (STORAGE_DEVICE_DESCRIPTOR)) {
		const STORAGE_DEVICE_DESCRIPTOR *desc = (const STORAGE_DEVICE_DESCRIPTOR *) (const void *) buf;
		if (desc->BusType == BusTypeUsb)
			is_usb = 1;
	}
	CloseHandle (hDev);
	return is_usb;
}

static int
eject_disk_devnode_by_number (DWORD target_dev_num, DWORD target_dev_type)
{
	typedef DWORD (WINAPI *PFN_CM_Get_Parent) (DWORD *, DWORD, ULONG);
	typedef DWORD (WINAPI *PFN_CM_Request_Device_EjectW) (DWORD, int *, LPWSTR, ULONG, ULONG);
	static gsize cm_init = 0;
	static PFN_CM_Get_Parent pCmGetParent = NULL;
	static PFN_CM_Request_Device_EjectW pCmEject = NULL;
	if (g_once_init_enter (&cm_init)) {
		HMODULE hCm = LoadLibraryW (L"cfgmgr32.dll");
		if (hCm == NULL)
			hCm = GetModuleHandleW (L"setupapi.dll");
		if (hCm != NULL) {
			pCmGetParent = (PFN_CM_Get_Parent) (void *) GetProcAddress (hCm, "CM_Get_Parent");
			pCmEject = (PFN_CM_Request_Device_EjectW) (void *) GetProcAddress (hCm, "CM_Request_Device_EjectW");
		}
		g_once_init_leave (&cm_init, 1);
	}
	if (pCmGetParent == NULL || pCmEject == NULL)
		return 0;

	static const GUID WP_GUID_DEVINTERFACE_DISK =
		{ 0x53f56307, 0xb6bf, 0x11d0, { 0x94, 0xf2, 0x00, 0xa0, 0xc9, 0x1e, 0xfb, 0x8b } };
	static const GUID WP_GUID_DEVINTERFACE_CDROM =
		{ 0x53f56308, 0xb6bf, 0x11d0, { 0x94, 0xf2, 0x00, 0xa0, 0xc9, 0x1e, 0xfb, 0x8b } };

	const GUID *iface_guid = (target_dev_type == FILE_DEVICE_CD_ROM)
		? &WP_GUID_DEVINTERFACE_CDROM
		: &WP_GUID_DEVINTERFACE_DISK;

	HDEVINFO hDevInfo = SetupDiGetClassDevsW (iface_guid, NULL, NULL, DIGCF_PRESENT | DIGCF_DEVICEINTERFACE);
	if (hDevInfo == INVALID_HANDLE_VALUE)
		return 0;

	int ejected = 0;
	SP_DEVICE_INTERFACE_DATA if_data;
	memset (&if_data, 0, sizeof (if_data));
	if_data.cbSize = sizeof (if_data);

	for (DWORD idx = 0; SetupDiEnumDeviceInterfaces (hDevInfo, NULL, iface_guid, idx, &if_data); idx++) {
		DWORD req_sz = 0;
		SetupDiGetDeviceInterfaceDetailW (hDevInfo, &if_data, NULL, 0, &req_sz, NULL);
		if (req_sz < sizeof (SP_DEVICE_INTERFACE_DETAIL_DATA_W) || req_sz > 4096)
			continue;

		SP_DEVICE_INTERFACE_DETAIL_DATA_W *detail = (SP_DEVICE_INTERFACE_DETAIL_DATA_W *) g_malloc0 (req_sz);
		detail->cbSize = sizeof (SP_DEVICE_INTERFACE_DETAIL_DATA_W);
		SP_DEVINFO_DATA dev_data;
		memset (&dev_data, 0, sizeof (dev_data));
		dev_data.cbSize = sizeof (dev_data);

		if (SetupDiGetDeviceInterfaceDetailW (hDevInfo, &if_data, detail, req_sz, NULL, &dev_data)) {
			HANDLE hDisk = CreateFileW (detail->DevicePath, 0, FILE_SHARE_READ | FILE_SHARE_WRITE, NULL, OPEN_EXISTING, 0, NULL);
			if (hDisk != INVALID_HANDLE_VALUE) {
				STORAGE_DEVICE_NUMBER sdn;
				DWORD bytes = 0;
				if (DeviceIoControl (hDisk, IOCTL_STORAGE_GET_DEVICE_NUMBER, NULL, 0, &sdn, sizeof (sdn), &bytes, NULL)
					&& sdn.DeviceNumber == target_dev_num
					&& sdn.DeviceType == target_dev_type) {
					CloseHandle (hDisk);
					DWORD dev_caps = 0;
					BOOL has_caps = SetupDiGetDeviceRegistryPropertyW (
						hDevInfo, &dev_data, SPDRP_CAPABILITIES, NULL,
						(PBYTE) &dev_caps, sizeof (dev_caps), NULL
					);
					/* Verify removable/ejectable capability (fail closed if caps unavailable, except CD-ROM) */
					if (target_dev_type == FILE_DEVICE_CD_ROM
						|| (has_caps && (dev_caps & (0x02U /* CM_DEVCAP_EJECTSUPPORTED */
							| 0x04U /* CM_DEVCAP_REMOVABLE */
							| 0x80U /* CM_DEVCAP_SURPRISEREMOVALOK */)) != 0)) {
						DWORD parent_inst = 0;
						if (pCmGetParent (&parent_inst, dev_data.DevInst, 0) == 0 && parent_inst != 0) {
							int veto_type = 0;
							if (pCmEject (parent_inst, &veto_type, NULL, 0, 0) == 0 && veto_type == 0)
								ejected = 1;
						}
					}
					g_free (detail);
					break;
				}
				CloseHandle (hDisk);
			}
		}
		g_free (detail);
	}

	SetupDiDestroyDeviceInfoList (hDevInfo);
	return ejected;
}
#endif

void
win32_sys_enum_removable_drives (Win32RemovableDriveCallback cb, void *user_data)
{
#ifdef _WIN32
	if (cb == NULL)
		return;
	DWORD prev_err_mode = 0;
	SetThreadErrorMode (SEM_FAILCRITICALERRORS | SEM_NOOPENFILEERRORBOX, &prev_err_mode);
	DWORD mask = GetLogicalDrives ();
	for (int i = 0; i < 26; i++) {
		if ((mask & (1U << i)) == 0)
			continue;
		WCHAR letter = (WCHAR) (L'A' + i);
		WCHAR root_w[4] = { letter, L':', L'\\', L'\0' };
		UINT dtype = GetDriveTypeW (root_w);
		if (dtype != DRIVE_REMOVABLE && dtype != DRIVE_CDROM) {
			if (dtype != DRIVE_FIXED || !is_usb_fixed_drive (letter))
				continue;
		}

		WCHAR vol_w[MAX_PATH];
		vol_w[0] = L'\0';
		/* Skip safely-ejected or empty-slot drives where no volume is mounted */
		if (!GetVolumeInformationW (root_w, vol_w, MAX_PATH, NULL, NULL, NULL, NULL, 0))
			continue;

		char *root_u8 = sys_wide_to_utf8 (root_w);
		char *label_u8 = (vol_w[0] != L'\0') ? sys_wide_to_utf8 (vol_w) : g_strdup_printf ("Drive (%c:)", 'A' + i);
		cb (root_u8, label_u8, user_data);
		g_free (root_u8);
		g_free (label_u8);
	}
	SetThreadErrorMode (prev_err_mode, NULL);
#else
	(void) cb;
	(void) user_data;
#endif
}

int
win32_sys_eject_drive (const char *drive_root)
{
#ifdef _WIN32
	if (drive_root == NULL || drive_root[0] == '\0')
		return 0;
	char ch = drive_root[0];
	if (!((ch >= 'A' && ch <= 'Z') || (ch >= 'a' && ch <= 'z')))
		return 0;
	WCHAR dev[16];
	dev[0] = L'\\'; dev[1] = L'\\'; dev[2] = L'.'; dev[3] = L'\\';
	dev[4] = (WCHAR) ((ch >= 'a' && ch <= 'z') ? (ch - 'a' + 'A') : ch);
	dev[5] = L':'; dev[6] = L'\0';

	HANDLE hVol = CreateFileW (
		dev,
		GENERIC_READ | GENERIC_WRITE,
		FILE_SHARE_READ | FILE_SHARE_WRITE,
		NULL,
		OPEN_EXISTING,
		0,
		NULL
	);
	if (hVol == INVALID_HANDLE_VALUE) {
		/* Read-only media fallback (CD-ROM, write-protected SD cards) */
		hVol = CreateFileW (
			dev,
			GENERIC_READ,
			FILE_SHARE_READ | FILE_SHARE_WRITE,
			NULL,
			OPEN_EXISTING,
			0,
			NULL
		);
	}
	if (hVol == INVALID_HANDLE_VALUE)
		return 0;

	DWORD bytes = 0;
	STORAGE_DEVICE_NUMBER sdn;
	memset (&sdn, 0, sizeof (sdn));
	BOOL have_devnum = DeviceIoControl (hVol, IOCTL_STORAGE_GET_DEVICE_NUMBER, NULL, 0, &sdn, sizeof (sdn), &bytes, NULL);

	/* Never force-dismount an actively used volume if FSCTL_LOCK_VOLUME fails
	 * (prevents filesystem corruption and open-handle crashes). */
	if (!DeviceIoControl (hVol, FSCTL_LOCK_VOLUME, NULL, 0, NULL, 0, &bytes, NULL)) {
		CloseHandle (hVol);
		return 0;
	}
	DeviceIoControl (hVol, FSCTL_DISMOUNT_VOLUME, NULL, 0, NULL, 0, &bytes, NULL);
	BOOL media_ok = DeviceIoControl (hVol, IOCTL_STORAGE_EJECT_MEDIA, NULL, 0, NULL, 0, &bytes, NULL);
	/* Close our volume handle BEFORE CM_Request_Device_EjectW so PnP never vetoes on our own handle */
	CloseHandle (hVol);

	if (have_devnum && eject_disk_devnode_by_number (sdn.DeviceNumber, sdn.DeviceType))
		return 1;
	return media_ok ? 1 : 0;
#else
	(void) drive_root;
	return 0;
#endif
}

/* ============================================================================
 * 3. Battery
 * ============================================================================ */

int
win32_sys_query_battery (int *has_battery, int *percent, int *is_charging, int *is_full, int *is_ac_online)
{
	if (has_battery) *has_battery = 0;
	if (percent) *percent = 100;
	if (is_charging) *is_charging = 0;
	if (is_full) *is_full = 1;
	if (is_ac_online) *is_ac_online = 1;

#ifdef _WIN32
	SYSTEM_POWER_STATUS sps;
	if (!GetSystemPowerStatus (&sps))
		return 0;

	int present = ((sps.BatteryFlag & 128) == 0 && sps.BatteryLifePercent <= 100) ? 1 : 0;
	int pct = present ? (int) sps.BatteryLifePercent : 100;
	int ac = (sps.ACLineStatus == 1) ? 1 : 0;
	/* Official Win32 BATTERY_FLAG_CHARGING (0x08): avoids false "Charging" at 80% AC conservation threshold */
	int charging = (present && (sps.BatteryFlag & 8) != 0) ? 1 : 0;
	int full = (present && ac && !charging && pct >= 99) ? 1 : 0;

	if (has_battery) *has_battery = present;
	if (percent) *percent = pct;
	if (is_charging) *is_charging = charging;
	if (is_full) *is_full = full;
	if (is_ac_online) *is_ac_online = ac;
	return 1;
#else
	return 0;
#endif
}

/* ============================================================================
 * 4. CPU & Memory
 * ============================================================================ */

#ifdef _WIN32
static ULONGLONG g_prev_idle = 0;
static ULONGLONG g_prev_kernel = 0;
static ULONGLONG g_prev_user = 0;
static int g_cpu_primed = 0;

static ULONGLONG
ft_to_u64 (FILETIME ft)
{
	return (((ULONGLONG) ft.dwHighDateTime) << 32) | (ULONGLONG) ft.dwLowDateTime;
}
#endif

int
win32_sys_sample_cpu_mem (int *cpu_pct, int *ram_pct, double *ram_used_gb, double *ram_total_gb)
{
	if (cpu_pct) *cpu_pct = 0;
	if (ram_pct) *ram_pct = 0;
	if (ram_used_gb) *ram_used_gb = 0.0;
	if (ram_total_gb) *ram_total_gb = 0.0;

#ifdef _WIN32
	FILETIME ft_idle, ft_kernel, ft_user;
	if (GetSystemTimes (&ft_idle, &ft_kernel, &ft_user)) {
		ULONGLONG idle = ft_to_u64 (ft_idle);
		ULONGLONG kernel = ft_to_u64 (ft_kernel);
		ULONGLONG user = ft_to_u64 (ft_user);

		if (g_cpu_primed) {
			ULONGLONG d_idle = idle - g_prev_idle;
			ULONGLONG d_total = (kernel - g_prev_kernel) + (user - g_prev_user);
			if (d_total > 0) {
				int pct = (int) (((d_total - d_idle) * 100ULL) / d_total);
				if (pct < 0) pct = 0;
				if (pct > 100) pct = 100;
				if (cpu_pct) *cpu_pct = pct;
			}
		}
		g_prev_idle = idle;
		g_prev_kernel = kernel;
		g_prev_user = user;
		g_cpu_primed = 1;
	}

	MEMORYSTATUSEX ms;
	memset (&ms, 0, sizeof (ms));
	ms.dwLength = sizeof (ms);
	if (GlobalMemoryStatusEx (&ms)) {
		double total_gb = (double) ms.ullTotalPhys / (1024.0 * 1024.0 * 1024.0);
		double used_gb = (double) (ms.ullTotalPhys - ms.ullAvailPhys) / (1024.0 * 1024.0 * 1024.0);
		if (ram_pct) *ram_pct = (int) ms.dwMemoryLoad;
		if (ram_used_gb) *ram_used_gb = used_gb;
		if (ram_total_gb) *ram_total_gb = total_gb;
	}
	return 1;
#else
	return 0;
#endif
}

/* Dynamic PDH Disk I/O % (\PhysicalDisk(_Total)\% Disk Time — zero Admin needed) */
#ifdef _WIN32
G_LOCK_DEFINE_STATIC (pdh_disk_io);
typedef LONG (WINAPI *PFN_PdhOpenQueryW) (LPCWSTR, DWORD_PTR, HANDLE *);
typedef LONG (WINAPI *PFN_PdhAddEnglishCounterW) (HANDLE, LPCWSTR, DWORD_PTR, HANDLE *);
typedef LONG (WINAPI *PFN_PdhCollectQueryData) (HANDLE);
typedef LONG (WINAPI *PFN_PdhCloseQuery) (HANDLE);
typedef struct {
	DWORD CStatus;
	union {
		LONG longValue;
		double doubleValue;
		LONGLONG largeValue;
		LPCSTR AnsiStringValue;
		LPCWSTR WideStringValue;
	};
} WP_PDH_FMT_COUNTERVALUE;
typedef LONG (WINAPI *PFN_PdhGetFormattedCounterValue) (HANDLE, DWORD, LPDWORD, WP_PDH_FMT_COUNTERVALUE *);

static int g_pdh_inited = 0;
static int g_pdh_primed = 0;
static HANDLE g_pdh_query = NULL;
static HMODULE g_pdh_mod = NULL;
static HANDLE g_pdh_counter = NULL;
static PFN_PdhCollectQueryData g_pdh_collect = NULL;
static PFN_PdhGetFormattedCounterValue g_pdh_get_fmt = NULL;
static PFN_PdhCloseQuery g_pdh_close = NULL;
#endif

int
win32_sys_sample_disk_io (void)
{
#ifdef _WIN32
	G_LOCK (pdh_disk_io);
	if (!g_pdh_inited) {
		g_pdh_inited = 1;
		if (g_pdh_mod == NULL)
			g_pdh_mod = LoadLibraryW (L"pdh.dll");
		HMODULE hPdh = g_pdh_mod;
		if (hPdh != NULL) {
			PFN_PdhOpenQueryW pOpen = (PFN_PdhOpenQueryW) (void *) GetProcAddress (hPdh, "PdhOpenQueryW");
			PFN_PdhAddEnglishCounterW pAdd = (PFN_PdhAddEnglishCounterW) (void *) GetProcAddress (hPdh, "PdhAddEnglishCounterW");
			g_pdh_collect = (PFN_PdhCollectQueryData) (void *) GetProcAddress (hPdh, "PdhCollectQueryData");
			g_pdh_get_fmt = (PFN_PdhGetFormattedCounterValue) (void *) GetProcAddress (hPdh, "PdhGetFormattedCounterValue");
			g_pdh_close = (PFN_PdhCloseQuery) (void *) GetProcAddress (hPdh, "PdhCloseQuery");
			if (pOpen && pAdd && g_pdh_collect && g_pdh_get_fmt) {
				if (pOpen (NULL, 0, &g_pdh_query) == 0 && g_pdh_query != NULL) {
					if (pAdd (g_pdh_query, L"\\PhysicalDisk(_Total)\\% Disk Time", 0, &g_pdh_counter) == 0 && g_pdh_counter != NULL) {
						g_pdh_collect (g_pdh_query);
						g_pdh_primed = 1;
					} else {
						if (g_pdh_close != NULL)
							g_pdh_close (g_pdh_query);
						g_pdh_query = NULL;
						g_pdh_counter = NULL;
					}
				}
			}
		}
	}

	if (!g_pdh_primed || g_pdh_query == NULL || g_pdh_counter == NULL || g_pdh_collect == NULL || g_pdh_get_fmt == NULL) {
		G_UNLOCK (pdh_disk_io);
		return 0;
	}

	if (g_pdh_collect (g_pdh_query) != 0) {
		G_UNLOCK (pdh_disk_io);
		return 0;
	}

	WP_PDH_FMT_COUNTERVALUE val;
	memset (&val, 0, sizeof (val));
	/* PDH_FMT_DOUBLE = 0x00000200 */
	LONG rc = g_pdh_get_fmt (g_pdh_counter, 0x00000200U, NULL, &val);
	G_UNLOCK (pdh_disk_io);
	if (rc != 0)
		return 0;

	int pct = (int) (val.doubleValue + 0.5);
	if (pct < 0) pct = 0;
	if (pct > 100) pct = 100;
	return pct;
#else
	return 0;
#endif
}

void
win32_sys_cleanup_disk_io (void)
{
#ifdef _WIN32
	G_LOCK (pdh_disk_io);
	if (g_pdh_query != NULL && g_pdh_close != NULL)
		g_pdh_close (g_pdh_query);
	g_pdh_query = NULL;
	g_pdh_counter = NULL;
	g_pdh_primed = 0;
	g_pdh_inited = 0;
	G_UNLOCK (pdh_disk_io);
#endif
}

/* ============================================================================
 * 5. CoreAudio Volume (IMMDeviceEnumerator -> IAudioEndpointVolume)
 * ============================================================================ */

#ifdef _WIN32

static IAudioEndpointVolume *
get_default_endpoint_volume (void)
{
	IMMDeviceEnumerator *enumerator = NULL;
	HRESULT hr = CoCreateInstance (
		&WP_CLSID_MMDeviceEnumerator, NULL, CLSCTX_ALL,
		&WP_IID_IMMDeviceEnumerator, (void **) &enumerator
	);
	if (FAILED (hr) || enumerator == NULL)
		return NULL;

	IMMDevice *device = NULL;
	hr = IMMDeviceEnumerator_GetDefaultAudioEndpoint (enumerator, eRender, eMultimedia, &device);
	IMMDeviceEnumerator_Release (enumerator);
	if (FAILED (hr) || device == NULL)
		return NULL;

	IAudioEndpointVolume *vol = NULL;
	hr = IMMDevice_Activate (device, &WP_IID_IAudioEndpointVolume, CLSCTX_ALL, NULL, (void **) &vol);
	IMMDevice_Release (device);
	if (FAILED (hr))
		return NULL;
	return vol;
}

#endif

int
win32_sys_audio_probe (int *volume_percent, int *is_muted)
{
	if (volume_percent) *volume_percent = 70;
	if (is_muted) *is_muted = 0;

#ifdef _WIN32
	int com_init = sys_com_enter ();
	IAudioEndpointVolume *vol = get_default_endpoint_volume ();
	if (vol == NULL) {
		sys_com_leave (com_init);
		return 0;
	}

	float scalar = 0.0f;
	BOOL muted = FALSE;
	HRESULT hr1 = IAudioEndpointVolume_GetMasterVolumeLevelScalar (vol, &scalar);
	HRESULT hr2 = IAudioEndpointVolume_GetMute (vol, &muted);
	IAudioEndpointVolume_Release (vol);
	sys_com_leave (com_init);

	if (FAILED (hr1) && FAILED (hr2))
		return 0;

	int pct = (int) (scalar * 100.0f + 0.5f);
	if (pct < 0) pct = 0;
	if (pct > 100) pct = 100;
	if (volume_percent) *volume_percent = pct;
	if (is_muted) *is_muted = muted ? 1 : 0;
	return 1;
#else
	return 0;
#endif
}

void
win32_sys_audio_set_muted (int muted)
{
#ifdef _WIN32
	int com_init = sys_com_enter ();
	IAudioEndpointVolume *vol = get_default_endpoint_volume ();
	if (vol != NULL) {
		IAudioEndpointVolume_SetMute (vol, muted ? TRUE : FALSE, NULL);
		IAudioEndpointVolume_Release (vol);
	}
	sys_com_leave (com_init);
#else
	(void) muted;
#endif
}

void
win32_sys_audio_set_volume_percent (int percent)
{
#ifdef _WIN32
	int com_init = sys_com_enter ();
	IAudioEndpointVolume *vol = get_default_endpoint_volume ();
	if (vol != NULL) {
		if (percent < 0) percent = 0;
		if (percent > 100) percent = 100;
		IAudioEndpointVolume_SetMasterVolumeLevelScalar (vol, (float) percent / 100.0f, NULL);
		IAudioEndpointVolume_Release (vol);
	}
	sys_com_leave (com_init);
#else
	(void) percent;
#endif
}

/* ============================================================================
 * 6. Display Brightness (4-Tier Hardened Cascade:
 *    1) WMI root\WMI Laptop Backlight (Active-preferred + enumerator proxy blanket)
 *    2) Kernel \\.\LCD IOCTL (discrete level snapping, zero extra DLLs)
 *    3) Dynamic dxva2.dll High-Level DDC/CI (Get/SetMonitorBrightness)
 *    4) Dynamic dxva2.dll Low-Level DDC/CI VCP 0x10 Luminance fallback)
 * ============================================================================ */

#ifdef _WIN32

G_LOCK_DEFINE_STATIC (bright_hw);

static const GUID WP_CLSID_WbemLocator =
	{ 0x4590F811, 0x1D3A, 0x11D0, { 0x89, 0x1F, 0x00, 0xAA, 0x00, 0x4B, 0x2E, 0x24 } };
static const GUID WP_IID_IWbemLocator =
	{ 0xDC12A687, 0x737F, 0x11CF, { 0x88, 0x4D, 0x00, 0xAA, 0x00, 0x4B, 0x2E, 0x24 } };

static int g_wmi_bright_checked = 0;
static int g_wmi_bright_supported = 0;

static void
wmi_set_proxy_blanket (IUnknown *unk)
{
	if (unk == NULL)
		return;
	CoSetProxyBlanket (
		unk,
		RPC_C_AUTHN_WINNT,
		RPC_C_AUTHZ_NONE,
		NULL,
		RPC_C_AUTHN_LEVEL_CALL,
		RPC_C_IMP_LEVEL_IMPERSONATE,
		NULL,
		EOAC_NONE
	);
}

static int
wmi_variant_to_int (const VARIANT *vt, int *out_val)
{
	if (vt == NULL || out_val == NULL)
		return 0;
	if (vt->vt == VT_UI1) { *out_val = (int) vt->bVal; return 1; }
	if (vt->vt == VT_I4)  { *out_val = (int) vt->lVal; return 1; }
	if (vt->vt == VT_UI4) { *out_val = (int) vt->ulVal; return 1; }
	if (vt->vt == VT_I2)  { *out_val = (int) vt->iVal; return 1; }
	if (vt->vt == VT_UI2) { *out_val = (int) vt->uiVal; return 1; }
	return 0;
}

static int
wmi_object_is_active (IWbemClassObject *obj)
{
	VARIANT vt;
	VariantInit (&vt);
	int active = -1;
	if (SUCCEEDED (IWbemClassObject_Get (obj, L"Active", 0, &vt, NULL, NULL))) {
		if (vt.vt == VT_BOOL)
			active = (vt.boolVal != VARIANT_FALSE) ? 1 : 0;
	}
	VariantClear (&vt);
	return active;
}

static int
wmi_exec_set_brightness_on_path (IWbemServices *svc, IWbemClassObject *in_def, BSTR relpath, BSTR method_name, int target_pct)
{
	int ok = 0;
	IWbemClassObject *in_inst = NULL;
	if (SUCCEEDED (IWbemClassObject_SpawnInstance (in_def, 0, &in_inst)) && in_inst != NULL) {
		VARIANT vt_to, vt_br;
		VariantInit (&vt_to);
		vt_to.vt = VT_I4;
		vt_to.lVal = 1;
		IWbemClassObject_Put (in_inst, L"Timeout", 0, &vt_to, 0);

		VariantInit (&vt_br);
		vt_br.vt = VT_UI1;
		vt_br.bVal = (BYTE) target_pct;
		IWbemClassObject_Put (in_inst, L"Brightness", 0, &vt_br, 0);

		IWbemClassObject *out_params = NULL;
		if (SUCCEEDED (IWbemServices_ExecMethod (
			svc, relpath, method_name, 0, NULL, in_inst, &out_params, NULL
		))) {
			ok = 1;
			if (out_params != NULL)
				IWbemClassObject_Release (out_params);
		}
		IWbemClassObject_Release (in_inst);
	}
	return ok;
}

static int
wmi_brightness_get_or_set (int do_set, int target_pct, int *out_pct)
{
	if (g_wmi_bright_checked && !g_wmi_bright_supported)
		return 0;

	int com_init = sys_com_enter ();

	IWbemLocator *loc = NULL;
	HRESULT hr = CoCreateInstance (
		&WP_CLSID_WbemLocator, NULL, CLSCTX_INPROC_SERVER,
		&WP_IID_IWbemLocator, (void **) &loc
	);
	if (FAILED (hr) || loc == NULL) {
		sys_com_leave (com_init);
		return 0;
	}

	BSTR ns = SysAllocString (L"ROOT\\WMI");
	IWbemServices *svc = NULL;
	hr = IWbemLocator_ConnectServer (loc, ns, NULL, NULL, NULL, 0, NULL, NULL, &svc);
	SysFreeString (ns);
	IWbemLocator_Release (loc);
	if (FAILED (hr) || svc == NULL) {
		sys_com_leave (com_init);
		return 0;
	}

	wmi_set_proxy_blanket ((IUnknown *) svc);

	BSTR wql = SysAllocString (L"WQL");
	int ok = 0;

	if (!do_set) {
		BSTR q = SysAllocString (L"SELECT CurrentBrightness, Active FROM WmiMonitorBrightness");
		IEnumWbemClassObject *en = NULL;
		hr = IWbemServices_ExecQuery (
			svc, wql, q,
			WBEM_FLAG_FORWARD_ONLY | WBEM_FLAG_RETURN_IMMEDIATELY,
			NULL, &en
		);
		SysFreeString (q);
		if (SUCCEEDED (hr) && en != NULL) {
			wmi_set_proxy_blanket ((IUnknown *) en);
			IWbemClassObject *obj = NULL;
			ULONG ret = 0;
			int first_pct = -1;
			int active_pct = -1;
			while (SUCCEEDED (IEnumWbemClassObject_Next (en, 1000, 1, &obj, &ret)) && ret == 1 && obj != NULL) {
				VARIANT vt;
				VariantInit (&vt);
				if (SUCCEEDED (IWbemClassObject_Get (obj, L"CurrentBrightness", 0, &vt, NULL, NULL))) {
					int pct = -1;
					if (wmi_variant_to_int (&vt, &pct) && pct >= 0 && pct <= 100) {
						if (first_pct < 0)
							first_pct = pct;
						if (wmi_object_is_active (obj) == 1 && active_pct < 0)
							active_pct = pct;
					}
				}
				VariantClear (&vt);
				IWbemClassObject_Release (obj);
				if (active_pct >= 0)
					break;
			}
			IEnumWbemClassObject_Release (en);

			int chosen = (active_pct >= 0) ? active_pct : first_pct;
			if (chosen >= 0) {
				if (out_pct) *out_pct = chosen;
				ok = 1;
			}
			g_wmi_bright_checked = 1;
			g_wmi_bright_supported = ok;
		}
	} else {
		if (target_pct < 0) target_pct = 0;
		if (target_pct > 100) target_pct = 100;

		BSTR cls_name = SysAllocString (L"WmiMonitorBrightnessMethods");
		BSTR method_name = SysAllocString (L"WmiSetBrightness");
		IWbemClassObject *cls_obj = NULL;
		IWbemClassObject *in_def = NULL;

		if (SUCCEEDED (IWbemServices_GetObject (svc, cls_name, 0, NULL, &cls_obj, NULL)) && cls_obj != NULL) {
			if (SUCCEEDED (IWbemClassObject_GetMethod (cls_obj, L"WmiSetBrightness", 0, &in_def, NULL)) && in_def != NULL) {
				BSTR q = SysAllocString (L"SELECT InstanceName, Active FROM WmiMonitorBrightnessMethods");
				IEnumWbemClassObject *en = NULL;
				if (SUCCEEDED (IWbemServices_ExecQuery (
					svc, wql, q,
					WBEM_FLAG_FORWARD_ONLY | WBEM_FLAG_RETURN_IMMEDIATELY,
					NULL, &en
				)) && en != NULL) {
					wmi_set_proxy_blanket ((IUnknown *) en);
					IWbemClassObject *obj = NULL;
					ULONG ret = 0;
					BSTR fallback_paths[8];
					int fallback_count = 0;
					while (SUCCEEDED (IEnumWbemClassObject_Next (en, 1000, 1, &obj, &ret)) && ret == 1 && obj != NULL) {
						VARIANT vt_path;
						VariantInit (&vt_path);
						if (SUCCEEDED (IWbemClassObject_Get (obj, L"__RELPATH", 0, &vt_path, NULL, NULL))
							&& vt_path.vt == VT_BSTR && vt_path.bstrVal != NULL) {
							int act = wmi_object_is_active (obj);
							if (act != 0) {
								if (wmi_exec_set_brightness_on_path (svc, in_def, vt_path.bstrVal, method_name, target_pct))
									ok = 1;
							} else if (fallback_count < 8) {
								fallback_paths[fallback_count++] = SysAllocString (vt_path.bstrVal);
							}
						}
						VariantClear (&vt_path);
						IWbemClassObject_Release (obj);
					}
					if (!ok) {
						for (int i = 0; i < fallback_count; i++) {
							if (wmi_exec_set_brightness_on_path (svc, in_def, fallback_paths[i], method_name, target_pct))
								ok = 1;
						}
					}
					for (int i = 0; i < fallback_count; i++)
						SysFreeString (fallback_paths[i]);
					IEnumWbemClassObject_Release (en);
				}
				SysFreeString (q);
				IWbemClassObject_Release (in_def);
			}
			IWbemClassObject_Release (cls_obj);
		}
		SysFreeString (method_name);
		SysFreeString (cls_name);
	}

	SysFreeString (wql);
	IWbemServices_Release (svc);
	sys_com_leave (com_init);
	return ok;
}

#define WP_IOCTL_VIDEO_QUERY_SUPPORTED_BRIGHTNESS 0x00230494UL
#define WP_IOCTL_VIDEO_QUERY_DISPLAY_BRIGHTNESS   0x00230498UL
#define WP_IOCTL_VIDEO_SET_DISPLAY_BRIGHTNESS     0x0023049CUL

typedef struct {
	UCHAR ucDisplayPolicy;
	UCHAR ucACBrightness;
	UCHAR ucDCBrightness;
} WP_DISPLAY_BRIGHTNESS;

static int
lcd_ioctl_brightness_get_or_set (int do_set, int target_pct, int *out_pct)
{
	HANDLE h = CreateFileW (
		L"\\\\.\\LCD",
		GENERIC_READ | GENERIC_WRITE,
		FILE_SHARE_READ | FILE_SHARE_WRITE,
		NULL, OPEN_EXISTING, 0, NULL
	);
	if (h == INVALID_HANDLE_VALUE)
		return 0;

	int ok = 0;
	DWORD bytes = 0;
	if (!do_set) {
		WP_DISPLAY_BRIGHTNESS db;
		memset (&db, 0, sizeof (db));
		if (DeviceIoControl (h, WP_IOCTL_VIDEO_QUERY_DISPLAY_BRIGHTNESS, NULL, 0, &db, sizeof (db), &bytes, NULL)
			&& bytes >= sizeof (db)) {
			int pct = (db.ucDisplayPolicy == 2) ? (int) db.ucDCBrightness : (int) db.ucACBrightness;
			if (pct < 0) pct = 0;
			if (pct > 100) pct = 100;
			if (out_pct) *out_pct = pct;
			ok = 1;
		}
	} else {
		if (target_pct < 0) target_pct = 0;
		if (target_pct > 100) target_pct = 100;
		UCHAR snapped = (UCHAR) target_pct;
		UCHAR levels[256];
		DWORD lvl_bytes = 0;
		if (DeviceIoControl (h, WP_IOCTL_VIDEO_QUERY_SUPPORTED_BRIGHTNESS, NULL, 0, levels, sizeof (levels), &lvl_bytes, NULL)
			&& lvl_bytes > 0 && lvl_bytes <= sizeof (levels)) {
			int best_diff = 1000;
			for (DWORD i = 0; i < lvl_bytes; i++) {
				int diff = (int) levels[i] - target_pct;
				if (diff < 0) diff = -diff;
				if (diff < best_diff) {
					best_diff = diff;
					snapped = levels[i];
				}
			}
		}
		WP_DISPLAY_BRIGHTNESS db;
		db.ucDisplayPolicy = 3; /* DISPLAYPOLICY_BOTH (AC + DC) */
		db.ucACBrightness = snapped;
		db.ucDCBrightness = snapped;
		if (DeviceIoControl (h, WP_IOCTL_VIDEO_SET_DISPLAY_BRIGHTNESS, &db, sizeof (db), NULL, 0, &bytes, NULL))
			ok = 1;
	}

	CloseHandle (h);
	return ok;
}

typedef struct {
	HANDLE hPhysicalMonitor;
	WCHAR szPhysicalMonitorDescription[128];
} WP_PHYSICAL_MONITOR;

typedef BOOL (WINAPI *PFN_GetNumPhys) (HMONITOR, LPDWORD);
typedef BOOL (WINAPI *PFN_GetPhys) (HMONITOR, DWORD, WP_PHYSICAL_MONITOR *);
typedef BOOL (WINAPI *PFN_DestroyPhys) (DWORD, WP_PHYSICAL_MONITOR *);
typedef BOOL (WINAPI *PFN_GetBright) (HANDLE, LPDWORD, LPDWORD, LPDWORD);
typedef BOOL (WINAPI *PFN_SetBright) (HANDLE, DWORD);
typedef BOOL (WINAPI *PFN_GetVCP) (HANDLE, BYTE, DWORD *, LPDWORD, LPDWORD);
typedef BOOL (WINAPI *PFN_SetVCP) (HANDLE, BYTE, DWORD);

static PFN_GetNumPhys pfn_GetNumPhys = NULL;
static PFN_GetPhys pfn_GetPhys = NULL;
static PFN_DestroyPhys pfn_DestroyPhys = NULL;
static PFN_GetBright pfn_GetBright = NULL;
static PFN_SetBright pfn_SetBright = NULL;
static PFN_GetVCP pfn_GetVCP = NULL;
static PFN_SetVCP pfn_SetVCP = NULL;
static gsize g_dxva2_init = 0;

static void
ensure_dxva2 (void)
{
	if (g_once_init_enter (&g_dxva2_init)) {
		HMODULE h = LoadLibraryW (L"dxva2.dll");
		if (h != NULL) {
			pfn_GetNumPhys = (PFN_GetNumPhys) GetProcAddress (h, "GetNumberOfPhysicalMonitorsFromHMONITOR");
			pfn_GetPhys = (PFN_GetPhys) GetProcAddress (h, "GetPhysicalMonitorsFromHMONITOR");
			pfn_DestroyPhys = (PFN_DestroyPhys) GetProcAddress (h, "DestroyPhysicalMonitors");
			pfn_GetBright = (PFN_GetBright) GetProcAddress (h, "GetMonitorBrightness");
			pfn_SetBright = (PFN_SetBright) GetProcAddress (h, "SetMonitorBrightness");
			pfn_GetVCP = (PFN_GetVCP) GetProcAddress (h, "GetVCPFeatureAndVCPFeatureReply");
			pfn_SetVCP = (PFN_SetVCP) GetProcAddress (h, "SetVCPFeature");
		}
		g_once_init_leave (&g_dxva2_init, 1);
	}
}

typedef struct {
	int do_set;
	int target_pct;
	int out_pct;
	int any_ok;
} Dxva2EnumCtx;

static BOOL CALLBACK
dxva2_enum_mon_cb (HMONITOR hMon, HDC hdc, LPRECT rc, LPARAM lparam)
{
	(void) hdc;
	(void) rc;
	Dxva2EnumCtx *ctx = (Dxva2EnumCtx *) lparam;
	if (hMon == NULL)
		return TRUE;

	DWORD count = 0;
	if (!pfn_GetNumPhys (hMon, &count) || count == 0)
		return TRUE;

	WP_PHYSICAL_MONITOR *mons = (WP_PHYSICAL_MONITOR *) g_malloc0 (count * sizeof (WP_PHYSICAL_MONITOR));
	if (!pfn_GetPhys (hMon, count, mons)) {
		g_free (mons);
		return TRUE;
	}

	for (DWORD i = 0; i < count; i++) {
		int mon_handled = 0;
		DWORD min_b = 0, cur_b = 0, max_b = 0;
		if (pfn_GetBright != NULL && pfn_SetBright != NULL
			&& pfn_GetBright (mons[i].hPhysicalMonitor, &min_b, &cur_b, &max_b) && max_b > min_b) {
			if (ctx->do_set) {
				int pct = ctx->target_pct;
				if (pct < 0) pct = 0;
				if (pct > 100) pct = 100;
				DWORD val = min_b + ((max_b - min_b) * (DWORD) pct + 50) / 100;
				if (val < min_b) val = min_b;
				if (val > max_b) val = max_b;
				if (pfn_SetBright (mons[i].hPhysicalMonitor, val)) {
					ctx->any_ok = 1;
					mon_handled = 1;
				}
			} else {
				if (cur_b < min_b) cur_b = min_b;
				if (cur_b > max_b) cur_b = max_b;
				ctx->out_pct = (int) (((cur_b - min_b) * 100) / (max_b - min_b));
				ctx->any_ok = 1;
				mon_handled = 1;
				break;
			}
		}

		/* Low-Level DDC/CI VCP 0x10 (Luminance) fallback for desktop monitors whose MCCS
		 * capabilities string fails High-Level GetMonitorBrightness/SetMonitorBrightness */
		if (!mon_handled && pfn_GetVCP != NULL && pfn_SetVCP != NULL) {
			DWORD cur_v = 0, max_v = 0;
			if (pfn_GetVCP (mons[i].hPhysicalMonitor, 0x10, NULL, &cur_v, &max_v) && max_v > 0) {
				if (ctx->do_set) {
					int pct = ctx->target_pct;
					if (pct < 0) pct = 0;
					if (pct > 100) pct = 100;
					DWORD val = (max_v * (DWORD) pct + 50) / 100;
					if (val > max_v) val = max_v;
					if (pfn_SetVCP (mons[i].hPhysicalMonitor, 0x10, val))
						ctx->any_ok = 1;
				} else {
					if (cur_v > max_v) cur_v = max_v;
					ctx->out_pct = (int) ((cur_v * 100) / max_v);
					ctx->any_ok = 1;
					break;
				}
			}
		}
	}

	pfn_DestroyPhys (count, mons);
	g_free (mons);
	/* For queries, stop on first working DDC/CI monitor; for sets, update all external monitors */
	return (ctx->do_set || !ctx->any_ok) ? TRUE : FALSE;
}

static int
dxva2_get_or_set (int do_set, int target_pct, int *out_pct)
{
	ensure_dxva2 ();
	if (!pfn_GetNumPhys || !pfn_GetPhys || !pfn_DestroyPhys)
		return 0;
	if ((!pfn_GetBright || !pfn_SetBright) && (!pfn_GetVCP || !pfn_SetVCP))
		return 0;

	Dxva2EnumCtx ctx;
	ctx.do_set = do_set;
	ctx.target_pct = target_pct;
	ctx.out_pct = 100;
	ctx.any_ok = 0;

	EnumDisplayMonitors (NULL, NULL, dxva2_enum_mon_cb, (LPARAM) &ctx);
	if (ctx.any_ok && out_pct != NULL)
		*out_pct = ctx.out_pct;
	return ctx.any_ok;
}

#endif

int
win32_sys_brightness_is_available (void)
{
#ifdef _WIN32
	G_LOCK (bright_hw);
	int pct = 100;
	int ok = 0;
	if (wmi_brightness_get_or_set (0, 0, &pct))
		ok = 1;
	else if (lcd_ioctl_brightness_get_or_set (0, 0, &pct))
		ok = 1;
	else if (dxva2_get_or_set (0, 0, &pct))
		ok = 1;
	G_UNLOCK (bright_hw);
	return ok;
#else
	return 0;
#endif
}

int
win32_sys_brightness_get_percent (void)
{
#ifdef _WIN32
	G_LOCK (bright_hw);
	int pct = 100;
	if (wmi_brightness_get_or_set (0, 0, &pct)) {
		G_UNLOCK (bright_hw);
		return pct;
	}
	if (lcd_ioctl_brightness_get_or_set (0, 0, &pct)) {
		G_UNLOCK (bright_hw);
		return pct;
	}
	if (dxva2_get_or_set (0, 0, &pct)) {
		G_UNLOCK (bright_hw);
		return pct;
	}
	G_UNLOCK (bright_hw);
	return 100;
#else
	return 100;
#endif
}

void
win32_sys_brightness_set_percent (int percent)
{
#ifdef _WIN32
	G_LOCK (bright_hw);
	int wmi_ok = wmi_brightness_get_or_set (1, percent, NULL);
	if (!wmi_ok)
		lcd_ioctl_brightness_get_or_set (1, percent, NULL);
	dxva2_get_or_set (1, percent, NULL);
	G_UNLOCK (bright_hw);
#else
	(void) percent;
#endif
}

/* ============================================================================
 * 7. Network (GetAdaptersAddresses + Dynamic wlanapi.dll Signal Quality)
 * ============================================================================ */

#ifdef _WIN32
#ifndef IF_TYPE_PROP_VIRTUAL
#define IF_TYPE_PROP_VIRTUAL 53
#endif

static int
win32_str_contains_ci (const char *haystack, const char *needle)
{
	if (haystack == NULL || needle == NULL || needle[0] == '\0')
		return 0;
	char *h_low = g_ascii_strdown (haystack, -1);
	char *n_low = g_ascii_strdown (needle, -1);
	int found = (strstr (h_low, n_low) != NULL) ? 1 : 0;
	g_free (h_low);
	g_free (n_low);
	return found;
}

static int
win32_is_virtual_adapter (ULONG if_type, const char *desc, const char *friendly)
{
	if (if_type == IF_TYPE_TUNNEL || if_type == IF_TYPE_PROP_VIRTUAL)
		return 1;

	static const char *const virtual_hints[] = {
		"vmware", "vmnet", "virtualbox", "vbox", "hyper-v", "vethernet",
		"virtual", "tap-windows", "tap-", "wintun", "wireguard", "zerotier",
		"tailscale", "wsl", "openvpn", "nordlynx", "protonvpn", "hamachi",
		"radmin", "tunnel", "teredo", "isatap", "npcap", "km-test", "loopback",
		NULL
	};

	for (int i = 0; virtual_hints[i] != NULL; i++) {
		if (win32_str_contains_ci (desc, virtual_hints[i])
			|| win32_str_contains_ci (friendly, virtual_hints[i])) {
			return 1;
		}
	}
	return 0;
}

static void
win32_query_if_octets (NET_LUID luid, DWORD if_index, uint64_t *out_rx, uint64_t *out_tx)
{
	*out_rx = 0;
	*out_tx = 0;

	/* Official Vista+/Win7+ 64-bit counter API GetIfEntry2 from already-linked iphlpapi.dll */
	typedef DWORD (WINAPI *PFN_GetIfEntry2) (PMIB_IF_ROW2);
	static gsize ife2_init = 0;
	static PFN_GetIfEntry2 pGetIfEntry2 = NULL;
	if (g_once_init_enter (&ife2_init)) {
		HMODULE hIp = GetModuleHandleW (L"iphlpapi.dll");
		if (hIp == NULL)
			hIp = LoadLibraryW (L"iphlpapi.dll");
		if (hIp != NULL)
			pGetIfEntry2 = (PFN_GetIfEntry2) (void *) GetProcAddress (hIp, "GetIfEntry2");
		g_once_init_leave (&ife2_init, 1);
	}

	if (pGetIfEntry2 != NULL) {
		MIB_IF_ROW2 row;
		memset (&row, 0, sizeof (row));
		row.InterfaceLuid = luid;
		row.InterfaceIndex = if_index;
		if (pGetIfEntry2 (&row) == NO_ERROR) {
			*out_rx = (uint64_t) row.InOctets;
			*out_tx = (uint64_t) row.OutOctets;
			return;
		}
	}

	if (if_index != 0) {
		MIB_IFROW row32;
		memset (&row32, 0, sizeof (row32));
		row32.dwIndex = if_index;
		if (GetIfEntry (&row32) == NO_ERROR) {
			*out_rx = (uint64_t) row32.dwInOctets;
			*out_tx = (uint64_t) row32.dwOutOctets;
		}
	}
}

static int
query_wifi_signal_and_ssid_for_adapter (const char *adapter_guid_str, char **out_ssid)
{
	if (out_ssid) *out_ssid = NULL;

	/* Official wlanapi.h ABI structs (loaded dynamically via LoadLibraryW — 0 static DLLs) */
	typedef struct {
		GUID InterfaceGuid;
		WCHAR strInterfaceDescription[256];
		DWORD isState;
	} WP_WLAN_INTERFACE_INFO;
	typedef struct {
		DWORD dwNumberOfItems;
		DWORD dwIndex;
		WP_WLAN_INTERFACE_INFO InterfaceInfo[1];
	} WP_WLAN_INTERFACE_INFO_LIST;
	typedef struct {
		ULONG uSSIDLength;
		UCHAR ucSSID[32];
	} WP_DOT11_SSID;
	typedef struct {
		WP_DOT11_SSID dot11Ssid;
		DWORD dot11BssType;
		UCHAR dot11Bssid[6];
		DWORD dot11PhyType;
		ULONG uDot11PhyIndex;
		ULONG wlanSignalQuality;
		ULONG ulRxRate;
		ULONG ulTxRate;
	} WP_WLAN_ASSOCIATION_ATTRIBUTES;
	typedef struct {
		DWORD isState;
		DWORD wlanConnectionMode;
		WCHAR strProfileName[256];
		WP_WLAN_ASSOCIATION_ATTRIBUTES wlanAssociationAttributes;
	} WP_WLAN_CONNECTION_ATTRIBUTES_PREFIX;

	typedef DWORD (WINAPI *PFN_WlanOpenHandle) (DWORD, PVOID, PDWORD, PHANDLE);
	typedef DWORD (WINAPI *PFN_WlanCloseHandle) (HANDLE, PVOID);
	typedef DWORD (WINAPI *PFN_WlanEnumInterfaces) (HANDLE, PVOID, WP_WLAN_INTERFACE_INFO_LIST **);
	typedef DWORD (WINAPI *PFN_WlanQueryInterface) (HANDLE, const GUID *, DWORD, PVOID, PDWORD, PVOID *, DWORD *);
	typedef void  (WINAPI *PFN_WlanFreeMemory) (PVOID);

	static gsize wlan_init = 0;
	static PFN_WlanOpenHandle pOpen = NULL;
	static PFN_WlanCloseHandle pClose = NULL;
	static PFN_WlanEnumInterfaces pEnum = NULL;
	static PFN_WlanQueryInterface pQuery = NULL;
	static PFN_WlanFreeMemory pFree = NULL;

	if (g_once_init_enter (&wlan_init)) {
		HMODULE hWlan = LoadLibraryW (L"wlanapi.dll");
		if (hWlan != NULL) {
			pOpen = (PFN_WlanOpenHandle) (void *) GetProcAddress (hWlan, "WlanOpenHandle");
			pClose = (PFN_WlanCloseHandle) (void *) GetProcAddress (hWlan, "WlanCloseHandle");
			pEnum = (PFN_WlanEnumInterfaces) (void *) GetProcAddress (hWlan, "WlanEnumInterfaces");
			pQuery = (PFN_WlanQueryInterface) (void *) GetProcAddress (hWlan, "WlanQueryInterface");
			pFree = (PFN_WlanFreeMemory) (void *) GetProcAddress (hWlan, "WlanFreeMemory");
		}
		g_once_init_leave (&wlan_init, 1);
	}
	if (!pOpen || !pClose || !pEnum || !pQuery || !pFree)
		return -1;

	DWORD neg_ver = 0;
	HANDLE hClient = NULL;
	if (pOpen (2, NULL, &neg_ver, &hClient) != ERROR_SUCCESS || hClient == NULL)
		return -1;

	int quality = -1;
	WP_WLAN_INTERFACE_INFO_LIST *list = NULL;
	if (pEnum (hClient, NULL, &list) == ERROR_SUCCESS && list != NULL) {
		/* First try exact GUID match against adapter_guid_str, then fallback to any connected WLAN */
		for (int pass = 0; pass < 2 && quality < 0; pass++) {
			for (DWORD i = 0; i < list->dwNumberOfItems; i++) {
				if (list->InterfaceInfo[i].isState != 1 /* wlan_interface_state_connected */)
					continue;
				if (pass == 0 && adapter_guid_str != NULL && adapter_guid_str[0] != '\0') {
					const GUID *g = &list->InterfaceInfo[i].InterfaceGuid;
					char guid_buf[64];
					g_snprintf (guid_buf, sizeof (guid_buf),
						"{%08lX-%04X-%04X-%02X%02X-%02X%02X%02X%02X%02X%02X}",
						(unsigned long) g->Data1, (unsigned int) g->Data2, (unsigned int) g->Data3,
						g->Data4[0], g->Data4[1], g->Data4[2], g->Data4[3],
						g->Data4[4], g->Data4[5], g->Data4[6], g->Data4[7]);
					if (g_ascii_strcasecmp (guid_buf, adapter_guid_str) != 0)
						continue;
				}
				DWORD data_sz = 0;
				WP_WLAN_CONNECTION_ATTRIBUTES_PREFIX *attrs = NULL;
				/* wlan_intf_opcode_current_connection = 7 */
				if (pQuery (hClient, &list->InterfaceInfo[i].InterfaceGuid, 7, NULL, &data_sz, (PVOID *) &attrs, NULL) == ERROR_SUCCESS
					&& attrs != NULL && data_sz >= sizeof (WP_WLAN_CONNECTION_ATTRIBUTES_PREFIX)) {
					ULONG q = attrs->wlanAssociationAttributes.wlanSignalQuality;
					quality = (q > 100U) ? 100 : (int) q;
					if (out_ssid != NULL && attrs->wlanAssociationAttributes.dot11Ssid.uSSIDLength > 0
						&& attrs->wlanAssociationAttributes.dot11Ssid.uSSIDLength <= 32) {
						*out_ssid = g_strndup (
							(const char *) attrs->wlanAssociationAttributes.dot11Ssid.ucSSID,
							(gsize) attrs->wlanAssociationAttributes.dot11Ssid.uSSIDLength
						);
					}
					pFree (attrs);
					break;
				}
			}
		}
		pFree (list);
	}
	pClose (hClient, NULL);
	return quality;
}
#endif

void
win32_sys_network_list_interfaces (Win32NetInterfaceCallback cb, void *user_data)
{
	if (cb == NULL)
		return;
#ifdef _WIN32
	ULONG flags = GAA_FLAG_SKIP_ANYCAST | GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER | GAA_FLAG_INCLUDE_GATEWAYS;
	ULONG buf_len = 32768;
	IP_ADAPTER_ADDRESSES *addrs = (IP_ADAPTER_ADDRESSES *) g_malloc (buf_len);
	ULONG ret = GetAdaptersAddresses (AF_INET, flags, NULL, addrs, &buf_len);
	if (ret == ERROR_BUFFER_OVERFLOW) {
		g_free (addrs);
		addrs = (IP_ADAPTER_ADDRESSES *) g_malloc (buf_len);
		ret = GetAdaptersAddresses (AF_INET, flags, NULL, addrs, &buf_len);
	}
	if (ret != NO_ERROR) {
		g_free (addrs);
		return;
	}

	for (IP_ADAPTER_ADDRESSES *cur = addrs; cur != NULL; cur = cur->Next) {
		if (cur->OperStatus != IfOperStatusUp)
			continue;
		if (cur->IfType == IF_TYPE_SOFTWARE_LOOPBACK)
			continue;

		char ip_buf[64];
		ip_buf[0] = '\0';
		for (IP_ADAPTER_UNICAST_ADDRESS *ua = cur->FirstUnicastAddress; ua != NULL; ua = ua->Next) {
			if (ua->Address.lpSockaddr == NULL || ua->Address.lpSockaddr->sa_family != AF_INET)
				continue;
			struct sockaddr_in *sa = (struct sockaddr_in *) ua->Address.lpSockaddr;
			const unsigned char *b = (const unsigned char *) &sa->sin_addr;
			if (b[0] == 127 || (b[0] == 169 && b[1] == 254))
				continue;
			g_snprintf (ip_buf, sizeof (ip_buf), "%u.%u.%u.%u", b[0], b[1], b[2], b[3]);
			break;
		}
		if (ip_buf[0] == '\0')
			continue;

		char gw_buf[64];
		gw_buf[0] = '\0';
		if (cur->FirstGatewayAddress != NULL && cur->FirstGatewayAddress->Address.lpSockaddr != NULL) {
			struct sockaddr_in *gwa = (struct sockaddr_in *) cur->FirstGatewayAddress->Address.lpSockaddr;
			if (gwa->sin_family == AF_INET) {
				const unsigned char *gb = (const unsigned char *) &gwa->sin_addr;
				g_snprintf (gw_buf, sizeof (gw_buf), "%u.%u.%u.%u", gb[0], gb[1], gb[2], gb[3]);
			}
		}

		char *friendly = sys_wide_to_utf8 (cur->FriendlyName);
		char *desc = sys_wide_to_utf8 (cur->Description);
		int is_virt = win32_is_virtual_adapter (cur->IfType, desc, friendly);
		/* Skip host-only / local virtual adapters (e.g. VMware VMnet1/8, VirtualBox
		 * Host-Only, WSL) that have no default gateway; virtual guest NICs with a
		 * real default gateway remain visible inside Windows VMs. */
		if (is_virt && gw_buf[0] == '\0') {
			g_free (friendly);
			g_free (desc);
			continue;
		}
		int is_wifi = (cur->IfType == IF_TYPE_IEEE80211 && !is_virt) ? 1 : 0;
		const char *kind = is_wifi ? "wifi" : (is_virt ? "virtual" : "ethernet");

		char *display = (friendly != NULL && friendly[0] != '\0') ? g_strdup (friendly) : g_strdup (desc);
		int wifi_q = 0;
		if (is_wifi) {
			char *ssid = NULL;
			int real_q = query_wifi_signal_and_ssid_for_adapter (cur->AdapterName, &ssid);
			wifi_q = (real_q >= 0) ? real_q : 80;
			if (ssid != NULL && ssid[0] != '\0') {
				g_free (display);
				display = ssid;
			} else {
				g_free (ssid);
			}
		}

		uint64_t rx_bytes = 0, tx_bytes = 0;
		win32_query_if_octets (cur->Luid, cur->IfIndex, &rx_bytes, &tx_bytes);

		const char *iface_id = (cur->AdapterName != NULL && cur->AdapterName[0] != '\0')
			? cur->AdapterName : display;
		cb (iface_id, display, kind, wifi_q, ip_buf, gw_buf, rx_bytes, tx_bytes, user_data);

		g_free (display);
		g_free (friendly);
		g_free (desc);
	}

	g_free (addrs);
#else
	(void) user_data;
#endif
}

typedef struct {
	int best_rank;
	int best_has_gw;
	int best_wifi_q;
	int found;
	char *type;
	char *name;
	char *ip;
	char *gw;
	int wifi_q;
} Win32BestNetCtx;

static void
win32_best_net_cb (
	const char *iface_id,
	const char *display_name,
	const char *kind,
	int wifi_strength,
	const char *ip_address,
	const char *gateway,
	uint64_t rx_bytes,
	uint64_t tx_bytes,
	void *user_data
)
{
	(void) iface_id;
	(void) rx_bytes;
	(void) tx_bytes;
	Win32BestNetCtx *ctx = (Win32BestNetCtx *) user_data;
	int rank = (g_strcmp0 (kind, "wifi") == 0) ? 0 : ((g_strcmp0 (kind, "ethernet") == 0) ? 1 : 2);
	int has_gw = (gateway != NULL && gateway[0] != '\0') ? 1 : 0;

	int better = 0;
	if (!ctx->found)
		better = 1;
	else if (rank < ctx->best_rank)
		better = 1;
	else if (rank == ctx->best_rank && has_gw > ctx->best_has_gw)
		better = 1;
	else if (rank == ctx->best_rank && has_gw == ctx->best_has_gw && rank == 0 && wifi_strength > ctx->best_wifi_q)
		better = 1;

	if (better) {
		ctx->found = 1;
		ctx->best_rank = rank;
		ctx->best_has_gw = has_gw;
		ctx->best_wifi_q = wifi_strength;
		g_free (ctx->type); ctx->type = g_strdup (kind);
		g_free (ctx->name); ctx->name = g_strdup (display_name);
		g_free (ctx->ip); ctx->ip = g_strdup (ip_address);
		g_free (ctx->gw); ctx->gw = g_strdup (gateway);
		ctx->wifi_q = wifi_strength;
	}
}

int
win32_sys_network_probe (
	int *is_connected,
	char **out_type,
	char **out_name,
	char **out_ip,
	char **out_gateway,
	int *out_wifi_strength
)
{
	if (is_connected) *is_connected = 0;
	if (out_type) *out_type = g_strdup ("none");
	if (out_name) *out_name = g_strdup ("");
	if (out_ip) *out_ip = g_strdup ("");
	if (out_gateway) *out_gateway = g_strdup ("");
	if (out_wifi_strength) *out_wifi_strength = 0;

#ifdef _WIN32
	Win32BestNetCtx ctx;
	memset (&ctx, 0, sizeof (ctx));
	ctx.best_rank = 99;
	win32_sys_network_list_interfaces (win32_best_net_cb, &ctx);
	if (ctx.found) {
		if (is_connected) *is_connected = 1;
		if (out_type) { g_free (*out_type); *out_type = ctx.type; ctx.type = NULL; }
		if (out_name) { g_free (*out_name); *out_name = ctx.name; ctx.name = NULL; }
		if (out_ip) { g_free (*out_ip); *out_ip = ctx.ip; ctx.ip = NULL; }
		if (out_gateway) { g_free (*out_gateway); *out_gateway = ctx.gw; ctx.gw = NULL; }
		if (out_wifi_strength) *out_wifi_strength = ctx.wifi_q;
	}
	g_free (ctx.type);
	g_free (ctx.name);
	g_free (ctx.ip);
	g_free (ctx.gw);
	return 1;
#else
	return 0;
#endif
}

/* ============================================================================
 * 8. Session & Power
 * ============================================================================ */

void
win32_sys_get_user_and_host (char **out_user, char **out_host)
{
#ifdef _WIN32
	WCHAR user_w[256];
	DWORD ulen = 256;
	user_w[0] = L'\0';

	/* Prefer human full display name (secur32.dll!GetUserNameExW NameDisplay=3) */
	typedef BOOLEAN (WINAPI *PFN_GetUserNameExW) (int, LPWSTR, PULONG);
	static gsize sec_init = 0;
	static PFN_GetUserNameExW pGetUserNameExW = NULL;
	if (g_once_init_enter (&sec_init)) {
		HMODULE hSec = LoadLibraryW (L"secur32.dll");
		if (hSec != NULL)
			pGetUserNameExW = (PFN_GetUserNameExW) (void *) GetProcAddress (hSec, "GetUserNameExW");
		g_once_init_leave (&sec_init, 1);
	}
	ULONG dlen = 256;
	if (pGetUserNameExW == NULL || !pGetUserNameExW (3 /* NameDisplay */, user_w, &dlen) || user_w[0] == L'\0') {
		ulen = 256;
		user_w[0] = L'\0';
		GetUserNameW (user_w, &ulen);
	}

	WCHAR host_w[256];
	DWORD hlen = 256;
	host_w[0] = L'\0';
	GetComputerNameW (host_w, &hlen);

	if (out_user) *out_user = sys_wide_to_utf8 (user_w);
	if (out_host) *out_host = sys_wide_to_utf8 (host_w);
#else
	if (out_user) *out_user = g_strdup ("");
	if (out_host) *out_host = g_strdup ("");
#endif
}

void
win32_sys_query_power_caps (int *can_hibernate, int *can_hybrid_sleep)
{
	if (can_hibernate) *can_hibernate = 0;
	if (can_hybrid_sleep) *can_hybrid_sleep = 0;
#ifdef _WIN32
	typedef BOOLEAN (WINAPI *PFN_GetPwrCapabilities) (PSYSTEM_POWER_CAPABILITIES);
	static gsize pwr_init = 0;
	static PFN_GetPwrCapabilities pfn = NULL;
	if (g_once_init_enter (&pwr_init)) {
		HMODULE hPowr = LoadLibraryW (L"powrprof.dll");
		if (hPowr != NULL)
			pfn = (PFN_GetPwrCapabilities) (void *) GetProcAddress (hPowr, "GetPwrCapabilities");
		g_once_init_leave (&pwr_init, 1);
	}
	if (pfn != NULL) {
		SYSTEM_POWER_CAPABILITIES spc;
		memset (&spc, 0, sizeof (spc));
		if (pfn (&spc)) {
			if (can_hibernate)
				*can_hibernate = (spc.SystemS4 && spc.HiberFilePresent) ? 1 : 0;
			if (can_hybrid_sleep)
				*can_hybrid_sleep = (spc.SystemS3 && spc.HiberFilePresent) ? 1 : 0;
		}
	}
#endif
}

int
win32_sys_can_reboot_to_firmware (void)
{
#ifdef _WIN32
	/* Windows 8+: official GetFirmwareType (FirmwareTypeUefi == 2) */
	typedef BOOL (WINAPI *PFN_GetFirmwareType) (int *);
	HMODULE hK32 = GetModuleHandleW (L"kernel32.dll");
	if (hK32 != NULL) {
		PFN_GetFirmwareType pFw = (PFN_GetFirmwareType) (void *) GetProcAddress (hK32, "GetFirmwareType");
		if (pFw != NULL) {
			int ft = 0;
			if (pFw (&ft))
				return (ft == 2) ? 1 : 0;
		}
	}
	/* Windows 7 fallback: official Microsoft UEFI probe */
	SetLastError (ERROR_SUCCESS);
	GetFirmwareEnvironmentVariableW (L"", L"{00000000-0000-0000-0000-000000000000}", NULL, 0);
	return (GetLastError () != ERROR_INVALID_FUNCTION) ? 1 : 0;
#else
	return 0;
#endif
}

int
win32_sys_switch_user (void)
{
#ifdef _WIN32
	/* Official WTSDisconnectSession (works on Windows Home where tsdiscon.exe is absent) */
	typedef BOOL (WINAPI *PFN_WTSDisconnectSession) (HANDLE, DWORD, BOOL);
	static gsize wts_init = 0;
	static PFN_WTSDisconnectSession pWtsDisc = NULL;
	if (g_once_init_enter (&wts_init)) {
		HMODULE hWts = LoadLibraryW (L"wtsapi32.dll");
		if (hWts != NULL)
			pWtsDisc = (PFN_WTSDisconnectSession) (void *) GetProcAddress (hWts, "WTSDisconnectSession");
		g_once_init_leave (&wts_init, 1);
	}
	if (pWtsDisc != NULL && pWtsDisc (NULL /* WTS_CURRENT_SERVER_HANDLE */, (DWORD) -1 /* WTS_CURRENT_SESSION */, FALSE))
		return 1;
	return 0;
#else
	return 0;
#endif
}

void
win32_sys_lock_workstation (void)
{
#ifdef _WIN32
	LockWorkStation ();
#endif
}

void
win32_sys_suspend (int hibernate)
{
#ifdef _WIN32
	typedef BOOLEAN (WINAPI *PFN_SetSuspendState) (BOOLEAN, BOOLEAN, BOOLEAN);
	static HMODULE hPowr = NULL;
	static PFN_SetSuspendState pfn = NULL;
	static gsize susp_init = 0;
	if (g_once_init_enter (&susp_init)) {
		hPowr = LoadLibraryW (L"powrprof.dll");
		if (hPowr != NULL)
			pfn = (PFN_SetSuspendState) (void *) GetProcAddress (hPowr, "SetSuspendState");
		g_once_init_leave (&susp_init, 1);
	}
	if (pfn != NULL)
		pfn (hibernate ? TRUE : FALSE, FALSE, FALSE);
#else
	(void) hibernate;
#endif
}

void
win32_sys_logout (void)
{
#ifdef _WIN32
	ExitWindowsEx (EWX_LOGOFF, 0);
#endif
}

/* ============================================================================
 * 9. Desktop Theme (AppsUseLightTheme) & Media Keys
 * ============================================================================ */

int
win32_sys_query_prefer_dark (int *out_prefer_dark)
{
	if (out_prefer_dark) *out_prefer_dark = 0;
#ifdef _WIN32
	DWORD val = 1;
	DWORD sz = sizeof (val);
	LSTATUS st = RegGetValueW (
		HKEY_CURRENT_USER,
		L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
		L"AppsUseLightTheme",
		RRF_RT_REG_DWORD,
		NULL,
		&val,
		&sz
	);
	if (st == ERROR_SUCCESS) {
		if (out_prefer_dark) *out_prefer_dark = (val == 0) ? 1 : 0;
		return 1;
	}
	return 0;
#else
	return 0;
#endif
}

double
win32_sys_query_font_scale_factor (void)
{
#ifdef _WIN32
	DWORD val = 100;
	DWORD sz = sizeof (val);
	LSTATUS st = RegGetValueW (
		HKEY_CURRENT_USER,
		L"Software\\Microsoft\\Accessibility",
		L"TextScaleFactor",
		RRF_RT_REG_DWORD,
		NULL,
		&val,
		&sz
	);
	if (st == ERROR_SUCCESS && val >= 100 && val <= 225)
		return (double) val / 100.0;
	return 1.0;
#else
	return 1.0;
#endif
}

#ifdef _WIN32
#define WP_NOTIF_REG_PATH_WIN10 L"Software\\Microsoft\\Windows\\CurrentVersion\\PushNotifications"
#define WP_NOTIF_VAL_WIN10      L"ToastEnabled"
#define WP_NOTIF_REG_PATH_WIN8  L"Software\\Microsoft\\Windows\\CurrentVersion\\Notifications\\Settings"
#define WP_NOTIF_VAL_WIN8       L"NOC_GLOBAL_SETTING_TOASTS_ENABLED"
#define WP_NOTIF_REG_PATH_WIN7  L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Advanced"
#define WP_NOTIF_VAL_WIN7       L"EnableBalloonTips"
#define WP_WNF_QUIETHOURS_NAME  0x0D83063EA3BF1C75ULL

static int
wp_get_windows_version_cached (DWORD *out_major, DWORD *out_minor, DWORD *out_build)
{
	static gsize ver_init = 0;
	static int ver_ok = 0;
	static DWORD s_major = 0;
	static DWORD s_minor = 0;
	static DWORD s_build = 0;

	if (g_once_init_enter (&ver_init)) {
		typedef LONG (WINAPI *PFN_RtlGetVersion) (OSVERSIONINFOW *);
		HMODULE hNt = GetModuleHandleW (L"ntdll.dll");
		if (hNt != NULL) {
			PFN_RtlGetVersion pfn = (PFN_RtlGetVersion) (void *) GetProcAddress (hNt, "RtlGetVersion");
			if (pfn != NULL) {
				OSVERSIONINFOW ovi;
				memset (&ovi, 0, sizeof (ovi));
				ovi.dwOSVersionInfoSize = sizeof (ovi);
				if (pfn (&ovi) == 0) {
					s_major = ovi.dwMajorVersion;
					s_minor = ovi.dwMinorVersion;
					s_build = ovi.dwBuildNumber;
					ver_ok = 1;
				}
			}
		}
		g_once_init_leave (&ver_init, 1);
	}
	if (out_major != NULL) *out_major = s_major;
	if (out_minor != NULL) *out_minor = s_minor;
	if (out_build != NULL) *out_build = s_build;
	return ver_ok;
}

static void
wp_select_dnd_reg_target (const WCHAR **out_path, const WCHAR **out_value)
{
	DWORD major = 0, minor = 0, build = 0;
	if (wp_get_windows_version_cached (&major, &minor, &build)) {
		if (major >= 10) {
			*out_path = WP_NOTIF_REG_PATH_WIN10;
			*out_value = WP_NOTIF_VAL_WIN10;
			return;
		}
		if (major == 6 && minor <= 1) {
			*out_path = WP_NOTIF_REG_PATH_WIN7;
			*out_value = WP_NOTIF_VAL_WIN7;
			return;
		}
		*out_path = WP_NOTIF_REG_PATH_WIN8;
		*out_value = WP_NOTIF_VAL_WIN8;
		return;
	}
	*out_path = WP_NOTIF_REG_PATH_WIN10;
	*out_value = WP_NOTIF_VAL_WIN10;
}
#endif

int
win32_sys_query_dnd_inhibited (void)
{
#ifdef _WIN32
	/* 0. OS-version-dispatched HKCU notifications master switch (Win 7 / Win 8-8.1 / Win 10-11+) */
	const WCHAR *reg_path = NULL;
	const WCHAR *reg_val = NULL;
	wp_select_dnd_reg_target (&reg_path, &reg_val);

	DWORD toasts_enabled = 1;
	DWORD reg_sz = sizeof (toasts_enabled);
	if (RegGetValueW (
		HKEY_CURRENT_USER,
		reg_path,
		reg_val,
		RRF_RT_REG_DWORD,
		NULL,
		&toasts_enabled,
		&reg_sz
	) == ERROR_SUCCESS) {
		if (toasts_enabled == 0)
			return 1;
	}

	/* 1. Windows 10 (1803+) / Windows 11 Focus Assist / Do Not Disturb via WNF (ntdll.dll, dynamic) */
	DWORD major = 0, minor = 0, build = 0;
	if (!wp_get_windows_version_cached (&major, &minor, &build) || (major >= 10 && build >= 17134)) {
		typedef LONG (WINAPI *PFN_NtQueryWnfStateData) (const ULONG *, const void *, const void *, ULONG *, void *, ULONG *);
		static gsize wnf_init = 0;
		static PFN_NtQueryWnfStateData pNtWnf = NULL;
		if (g_once_init_enter (&wnf_init)) {
			HMODULE hNt = GetModuleHandleW (L"ntdll.dll");
			if (hNt != NULL)
				pNtWnf = (PFN_NtQueryWnfStateData) (void *) GetProcAddress (hNt, "NtQueryWnfStateData");
			g_once_init_leave (&wnf_init, 1);
		}
		if (pNtWnf != NULL) {
			/* WNF_SHEL_QUIETHOURS_ACTIVE_PROFILE_CHANGED */
			static const ULONG wnf_qh[2] = { 0xA3BF1C75U, 0x0D83063EU };
			ULONG stamp = 0;
			DWORD profile = 0;
			ULONG buf_sz = sizeof (profile);
			if (pNtWnf (wnf_qh, NULL, NULL, &stamp, &profile, &buf_sz) == 0 && buf_sz >= sizeof (DWORD)) {
				if (profile > 0)
					return 1;
			}
		}
	}

	/* 2. Official Shell user notification state (busy / D3D fullscreen / presentation, Win 7..11+) */
	typedef HRESULT (WINAPI *PFN_SHQueryUserNotificationState) (int *);
	static gsize sh_init = 0;
	static PFN_SHQueryUserNotificationState pQuns = NULL;
	if (g_once_init_enter (&sh_init)) {
		HMODULE hShell = GetModuleHandleW (L"shell32.dll");
		if (hShell == NULL)
			hShell = LoadLibraryW (L"shell32.dll");
		if (hShell != NULL)
			pQuns = (PFN_SHQueryUserNotificationState) (void *) GetProcAddress (hShell, "SHQueryUserNotificationState");
		g_once_init_leave (&sh_init, 1);
	}
	if (pQuns != NULL) {
		int state = 0;
		/* QUNS_BUSY=2, QUNS_RUNNING_D3D_FULL_SCREEN=3, QUNS_PRESENTATION_MODE=4 */
		if (SUCCEEDED (pQuns (&state)) && (state == 2 || state == 3 || state == 4))
			return 1;
	}
	return 0;
#else
	return 0;
#endif
}

#ifdef _WIN32
typedef struct _WP_IQuietHoursSettings WP_IQuietHoursSettings;
typedef struct _WP_IQuietHoursSettingsVtbl {
	HRESULT (STDMETHODCALLTYPE *QueryInterface) (WP_IQuietHoursSettings *This, REFIID riid, void **ppvObject);
	ULONG   (STDMETHODCALLTYPE *AddRef) (WP_IQuietHoursSettings *This);
	ULONG   (STDMETHODCALLTYPE *Release) (WP_IQuietHoursSettings *This);
	HRESULT (STDMETHODCALLTYPE *get_UserSelectedProfile) (WP_IQuietHoursSettings *This, LPWSTR *profileId);
	HRESULT (STDMETHODCALLTYPE *put_UserSelectedProfile) (WP_IQuietHoursSettings *This, LPCWSTR profileId);
} WP_IQuietHoursSettingsVtbl;
struct _WP_IQuietHoursSettings {
	const WP_IQuietHoursSettingsVtbl *lpVtbl;
};

static const CLSID WP_CLSID_QuietHoursSettings =
	{ 0xf53321fa, 0x34f8, 0x4b7f, { 0xb9, 0xa3, 0x36, 0x18, 0x77, 0xcb, 0x94, 0xcf } };
static const IID WP_IID_IQuietHoursSettings =
	{ 0x6bff4732, 0x81ec, 0x4ffb, { 0xae, 0x67, 0xb6, 0xc1, 0xbc, 0x29, 0x63, 0x1f } };

static int
wp_set_win10_quiet_hours_com (int inhibited)
{
	HRESULT hr_co = CoInitializeEx (NULL, COINIT_APARTMENTTHREADED);
	int did_init = (hr_co == S_OK || hr_co == S_FALSE);
	if (FAILED (hr_co) && hr_co != RPC_E_CHANGED_MODE)
		return 0;

	int ok = 0;
	WP_IQuietHoursSettings *qh = NULL;
	HRESULT hr = CoCreateInstance (
		&WP_CLSID_QuietHoursSettings,
		NULL,
		CLSCTX_LOCAL_SERVER,
		&WP_IID_IQuietHoursSettings,
		(void **) &qh
	);
	if (SUCCEEDED (hr) && qh != NULL) {
		LPCWSTR target_profile = inhibited
			? L"Microsoft.QuietHoursProfile.PriorityOnly"
			: L"Microsoft.QuietHoursProfile.Unrestricted";
		hr = qh->lpVtbl->put_UserSelectedProfile (qh, target_profile);
		if (SUCCEEDED (hr))
			ok = 1;
		qh->lpVtbl->Release (qh);
	}

	if (did_init)
		CoUninitialize ();
	return ok;
}
#endif

int
win32_sys_set_dnd_inhibited (int inhibited)
{
#ifdef _WIN32
	DWORD major = 0, minor = 0, build = 0;
	int is_win10_plus = (wp_get_windows_version_cached (&major, &minor, &build) && major >= 10);

	/* On Windows 10/11+, drive WpnUserService's live Do Not Disturb / Focus Assist
	 * profile directly via IQuietHoursSettings so Windows Settings & Notification
	 * Center toggle immediately and broadcast WNF_SHEL_QUIETHOURS_ACTIVE_PROFILE_CHANGED. */
	if (is_win10_plus && wp_set_win10_quiet_hours_com (inhibited)) {
		if (!inhibited) {
			/* Ensure an older PushNotifications\ToastEnabled=0 does not keep DND latched */
			HKEY hToast = NULL;
			if (RegOpenKeyExW (HKEY_CURRENT_USER, WP_NOTIF_REG_PATH_WIN10, 0, KEY_QUERY_VALUE | KEY_SET_VALUE, &hToast) == ERROR_SUCCESS && hToast != NULL) {
				DWORD cur = 1, type = 0, cb = sizeof (cur);
				if (RegQueryValueExW (hToast, WP_NOTIF_VAL_WIN10, NULL, &type, (LPBYTE) &cur, &cb) == ERROR_SUCCESS && type == REG_DWORD && cur == 0) {
					DWORD one = 1U;
					RegSetValueExW (hToast, WP_NOTIF_VAL_WIN10, 0, REG_DWORD, (const BYTE *) &one, sizeof (one));
				}
				RegCloseKey (hToast);
			}
		}
		return 1;
	}

	/* Fallback for Windows 7 / 8 / 8.1 (or restricted Win 10 where COM server is unavailable) */
	const WCHAR *reg_path = NULL;
	const WCHAR *reg_val = NULL;
	wp_select_dnd_reg_target (&reg_path, &reg_val);

	HKEY hKey = NULL;
	LONG rc = RegCreateKeyExW (
		HKEY_CURRENT_USER,
		reg_path,
		0,
		NULL,
		REG_OPTION_NON_VOLATILE,
		KEY_SET_VALUE,
		NULL,
		&hKey,
		NULL
	);
	if (rc != ERROR_SUCCESS || hKey == NULL)
		return 0;

	DWORD val = inhibited ? 0U : 1U;
	rc = RegSetValueExW (
		hKey,
		reg_val,
		0,
		REG_DWORD,
		(const BYTE *) &val,
		sizeof (val)
	);
	RegCloseKey (hKey);
	if (rc != ERROR_SUCCESS)
		return 0;

	/* On Win 10/11+, mirror legacy Win8 key only if already present for older listeners */
	if (is_win10_plus) {
		HKEY hLegacy = NULL;
		if (RegOpenKeyExW (HKEY_CURRENT_USER, WP_NOTIF_REG_PATH_WIN8, 0, KEY_SET_VALUE, &hLegacy) == ERROR_SUCCESS && hLegacy != NULL) {
			RegSetValueExW (hLegacy, WP_NOTIF_VAL_WIN8, 0, REG_DWORD, (const BYTE *) &val, sizeof (val));
			RegCloseKey (hLegacy);
		}
	}

	/* Non-blocking broadcast so Windows Settings & listeners refresh immediately */
	SendNotifyMessageW (HWND_BROADCAST, WM_SETTINGCHANGE, 0, (LPARAM) reg_path);
	return 1;
#else
	(void) inhibited;
	return 0;
#endif
}

#ifdef _WIN32
typedef struct {
	volatile gint refcount;
	HANDLE h_stop;
	HANDLE h_reg;
	HKEY h_key;
} DndWatchCtx;

static DndWatchCtx *
dnd_watch_ctx_ref (DndWatchCtx *ctx)
{
	if (ctx != NULL)
		g_atomic_int_inc (&ctx->refcount);
	return ctx;
}

static void
dnd_watch_ctx_unref (DndWatchCtx *ctx)
{
	if (ctx == NULL)
		return;
	if (g_atomic_int_dec_and_test (&ctx->refcount)) {
		if (ctx->h_key != NULL)
			RegCloseKey (ctx->h_key);
		if (ctx->h_reg != NULL)
			CloseHandle (ctx->h_reg);
		if (ctx->h_stop != NULL)
			CloseHandle (ctx->h_stop);
		g_free (ctx);
	}
}

G_LOCK_DEFINE_STATIC (dnd_watch);
static Win32SysDndCallback g_dnd_cb = NULL;
static guint g_dnd_idle_id = 0;
static int g_dnd_pending_state = 0;
static HANDLE g_dnd_thread = NULL;
static DndWatchCtx *g_dnd_ctx = NULL;
static void *g_dnd_wnf_sub = NULL;

typedef LONG (WINAPI *PFN_WpWnfUserCallback) (
	ULONGLONG state_name,
	ULONG change_stamp,
	const void *type_id,
	void *callback_context,
	const void *buffer,
	ULONG buffer_size
);
typedef LONG (WINAPI *PFN_RtlSubscribeWnfStateChangeNotification) (
	void **subscription,
	ULONGLONG state_name,
	ULONG change_stamp,
	PFN_WpWnfUserCallback callback,
	void *callback_context,
	const void *type_id,
	ULONG serialization_group,
	ULONG flags
);
typedef LONG (WINAPI *PFN_RtlUnsubscribeWnfNotificationWaitForCompletion) (
	void *subscription
);

static gboolean
dispatch_dnd_idle (gpointer user_data)
{
	(void) user_data;
	Win32SysDndCallback cb = NULL;
	int state = 0;
	G_LOCK (dnd_watch);
	g_dnd_idle_id = 0;
	cb = g_dnd_cb;
	state = g_dnd_pending_state;
	G_UNLOCK (dnd_watch);
	if (cb != NULL)
		cb (state);
	return G_SOURCE_REMOVE;
}

static LONG WINAPI
wp_wnf_dnd_callback (
	ULONGLONG state_name,
	ULONG change_stamp,
	const void *type_id,
	void *callback_context,
	const void *buffer,
	ULONG buffer_size)
{
	(void) state_name;
	(void) change_stamp;
	(void) type_id;
	(void) callback_context;
	(void) buffer;
	(void) buffer_size;
	int state = win32_sys_query_dnd_inhibited ();
	G_LOCK (dnd_watch);
	g_dnd_pending_state = state;
	if (g_dnd_cb != NULL && g_dnd_idle_id == 0)
		g_dnd_idle_id = g_idle_add (dispatch_dnd_idle, NULL);
	G_UNLOCK (dnd_watch);
	return 0;
}

static DWORD WINAPI
dnd_watch_thread_proc (LPVOID param)
{
	DndWatchCtx *ctx = (DndWatchCtx *) param;
	if (ctx == NULL)
		return 0;
	HANDLE waits[2] = { ctx->h_stop, ctx->h_reg };
	for (;;) {
		LONG rc = RegNotifyChangeKeyValue (
			ctx->h_key,
			FALSE,
			REG_NOTIFY_CHANGE_LAST_SET,
			ctx->h_reg,
			TRUE
		);
		if (rc != ERROR_SUCCESS)
			break;
		DWORD wr = WaitForMultipleObjects (2, waits, FALSE, INFINITE);
		if (wr != WAIT_OBJECT_0 + 1)
			break;
		int state = win32_sys_query_dnd_inhibited ();
		G_LOCK (dnd_watch);
		g_dnd_pending_state = state;
		if (g_dnd_cb != NULL && g_dnd_idle_id == 0)
			g_dnd_idle_id = g_idle_add (dispatch_dnd_idle, NULL);
		G_UNLOCK (dnd_watch);
	}
	dnd_watch_ctx_unref (ctx);
	return 0;
}

static void
stop_dnd_watcher_internal (void)
{
	G_LOCK (dnd_watch);
	g_dnd_cb = NULL;
	if (g_dnd_idle_id != 0) {
		g_source_remove (g_dnd_idle_id);
		g_dnd_idle_id = 0;
	}
	DndWatchCtx *ctx = g_dnd_ctx;
	g_dnd_ctx = NULL;
	HANDLE h_thr = g_dnd_thread;
	g_dnd_thread = NULL;
	void *wnf_sub = g_dnd_wnf_sub;
	g_dnd_wnf_sub = NULL;
	G_UNLOCK (dnd_watch);

	if (wnf_sub != NULL) {
		HMODULE hNt = GetModuleHandleW (L"ntdll.dll");
		if (hNt != NULL) {
			PFN_RtlUnsubscribeWnfNotificationWaitForCompletion pUnsub =
				(PFN_RtlUnsubscribeWnfNotificationWaitForCompletion) (void *)
					GetProcAddress (hNt, "RtlUnsubscribeWnfNotificationWaitForCompletion");
			if (pUnsub != NULL)
				pUnsub (wnf_sub);
		}
	}
	if (ctx != NULL && ctx->h_stop != NULL)
		SetEvent (ctx->h_stop);
	if (h_thr != NULL) {
		WaitForSingleObject (h_thr, 2000);
		CloseHandle (h_thr);
	}
	dnd_watch_ctx_unref (ctx);
}
#endif

int
win32_sys_set_dnd_callback (Win32SysDndCallback cb)
{
#ifdef _WIN32
	if (cb == NULL) {
		stop_dnd_watcher_internal ();
		return 0;
	}

	int need_restart = 0;
	G_LOCK (dnd_watch);
	if (g_dnd_thread != NULL) {
		if (WaitForSingleObject (g_dnd_thread, 0) == WAIT_TIMEOUT) {
			g_dnd_cb = cb;
			G_UNLOCK (dnd_watch);
			return 1;
		}
		need_restart = 1;
	}
	G_UNLOCK (dnd_watch);

	if (need_restart)
		stop_dnd_watcher_internal ();

	const WCHAR *reg_path = NULL;
	const WCHAR *reg_val = NULL;
	wp_select_dnd_reg_target (&reg_path, &reg_val);

	HKEY hKey = NULL;
	LONG rc = RegCreateKeyExW (
		HKEY_CURRENT_USER,
		reg_path,
		0,
		NULL,
		REG_OPTION_NON_VOLATILE,
		KEY_NOTIFY,
		NULL,
		&hKey,
		NULL
	);
	if (rc != ERROR_SUCCESS || hKey == NULL)
		return 0;

	HANDLE hStop = CreateEventW (NULL, TRUE, FALSE, NULL);
	HANDLE hReg = CreateEventW (NULL, FALSE, FALSE, NULL);
	if (hStop == NULL || hReg == NULL) {
		if (hStop != NULL) CloseHandle (hStop);
		if (hReg != NULL) CloseHandle (hReg);
		RegCloseKey (hKey);
		return 0;
	}

	DndWatchCtx *ctx = g_new0 (DndWatchCtx, 1);
	ctx->refcount = 1;
	ctx->h_key = hKey;
	ctx->h_stop = hStop;
	ctx->h_reg = hReg;

	G_LOCK (dnd_watch);
	g_dnd_ctx = ctx;
	g_dnd_cb = cb;
	G_UNLOCK (dnd_watch);

	/* On Windows 10 (1803+) / 11+, also subscribe to Focus Assist / Do Not Disturb WNF push */
	DWORD major = 0, minor = 0, build = 0;
	if (!wp_get_windows_version_cached (&major, &minor, &build) || (major >= 10 && build >= 17134)) {
		HMODULE hNt = GetModuleHandleW (L"ntdll.dll");
		if (hNt != NULL) {
			PFN_RtlSubscribeWnfStateChangeNotification pSub =
				(PFN_RtlSubscribeWnfStateChangeNotification) (void *)
					GetProcAddress (hNt, "RtlSubscribeWnfStateChangeNotification");
			if (pSub != NULL) {
				void *sub = NULL;
				if (pSub (&sub, WP_WNF_QUIETHOURS_NAME, 0, wp_wnf_dnd_callback, NULL, NULL, 0, 0) == 0 && sub != NULL) {
					G_LOCK (dnd_watch);
					g_dnd_wnf_sub = sub;
					G_UNLOCK (dnd_watch);
				}
			}
		}
	}

	HANDLE hThr = CreateThread (NULL, 0, dnd_watch_thread_proc, dnd_watch_ctx_ref (ctx), 0, NULL);
	if (hThr == NULL) {
		dnd_watch_ctx_unref (ctx);
		stop_dnd_watcher_internal ();
		return 0;
	}
	G_LOCK (dnd_watch);
	g_dnd_thread = hThr;
	G_UNLOCK (dnd_watch);
	return 1;
#else
	(void) cb;
	return 0;
#endif
}

#ifdef _WIN32
static HWND g_toast_hwnd = NULL;
static guint g_toast_cleanup_id = 0;

static gboolean
toast_cleanup_cb (gpointer user_data)
{
	(void) user_data;
	g_toast_cleanup_id = 0;
	if (g_toast_hwnd != NULL) {
		HWND tray = FindWindowW (L"Shell_TrayWnd", NULL);
		if (tray != NULL && !IsHungAppWindow (tray)) {
			NOTIFYICONDATAW nid;
			memset (&nid, 0, sizeof (nid));
			nid.cbSize = sizeof (nid);
			nid.hWnd = g_toast_hwnd;
			nid.uID = 0x5750;
			Shell_NotifyIconW (NIM_DELETE, &nid);
		}
		DestroyWindow (g_toast_hwnd);
		g_toast_hwnd = NULL;
	}
	return G_SOURCE_REMOVE;
}
#endif

void
win32_sys_toast_cleanup (void)
{
#ifdef _WIN32
	if (g_toast_cleanup_id != 0) {
		g_source_remove (g_toast_cleanup_id);
		g_toast_cleanup_id = 0;
	}
	toast_cleanup_cb (NULL);
#endif
}

void
win32_sys_send_toast (const char *summary, const char *body, const char *icon_name)
{
#ifdef _WIN32
	if ((summary == NULL || summary[0] == '\0') && (body == NULL || body[0] == '\0'))
		return;

	/* Never block GTK main thread inside Shell_NotifyIconW if Explorer is hung/restarting */
	HWND tray = FindWindowW (L"Shell_TrayWnd", NULL);
	if (tray == NULL || IsHungAppWindow (tray))
		return;

	if (g_toast_cleanup_id != 0) {
		g_source_remove (g_toast_cleanup_id);
		g_toast_cleanup_id = 0;
	}
	if (g_toast_hwnd == NULL) {
		g_toast_hwnd = CreateWindowExW (0, L"STATIC", L"WayPlankToast", 0, 0, 0, 0, 0, HWND_MESSAGE, NULL, GetModuleHandleW (NULL), NULL);
		if (g_toast_hwnd == NULL)
			return;
	}

	NOTIFYICONDATAW nid;
	memset (&nid, 0, sizeof (nid));
	nid.cbSize = sizeof (nid);
	nid.hWnd = g_toast_hwnd;
	nid.uID = 0x5750;
	nid.uFlags = NIF_ICON | NIF_TIP | NIF_INFO;
	nid.hIcon = LoadIconW (GetModuleHandleW (NULL), MAKEINTRESOURCEW (1));
	if (nid.hIcon == NULL)
		nid.hIcon = LoadIconW (NULL, MAKEINTRESOURCEW (32512)); /* IDI_APPLICATION */
	wcsncpy (nid.szTip, L"WayPlank", (sizeof (nid.szTip) / sizeof (WCHAR)) - 1);
	nid.dwInfoFlags = NIIF_INFO;
	if (icon_name != NULL && icon_name[0] != '\0') {
		char *low = g_ascii_strdown (icon_name, -1);
		if (strstr (low, "error") != NULL || strstr (low, "critical") != NULL) {
			nid.dwInfoFlags = NIIF_ERROR;
		} else if (strstr (low, "warning") != NULL || strstr (low, "caution") != NULL || strstr (low, "low") != NULL) {
			nid.dwInfoFlags = NIIF_WARNING;
		} else if (nid.hIcon != NULL) {
#ifdef NIIF_LARGE_ICON
			nid.dwInfoFlags = NIIF_USER | NIIF_LARGE_ICON;
			nid.hBalloonIcon = nid.hIcon;
#else
			nid.dwInfoFlags = NIIF_INFO;
#endif
		}
		g_free (low);
	}

	WCHAR *wsum = sys_utf8_to_wide (summary ? summary : "WayPlank");
	WCHAR *wbod = sys_utf8_to_wide (body ? body : "");
	if (wsum != NULL)
		wcsncpy (nid.szInfoTitle, wsum, (sizeof (nid.szInfoTitle) / sizeof (WCHAR)) - 1);
	if (wbod != NULL)
		wcsncpy (nid.szInfo, wbod, (sizeof (nid.szInfo) / sizeof (WCHAR)) - 1);
	g_free (wsum);
	g_free (wbod);

	Shell_NotifyIconW (NIM_DELETE, &nid);
	Shell_NotifyIconW (NIM_ADD, &nid);
	g_toast_cleanup_id = g_timeout_add_seconds (6, toast_cleanup_cb, NULL);
#else
	(void) summary;
	(void) body;
	(void) icon_name;
#endif
}

void
win32_sys_send_media_key (int kind)
{
#ifdef _WIN32
	WORD vk = VK_MEDIA_PLAY_PAUSE;
	switch (kind) {
	case 1: vk = VK_MEDIA_NEXT_TRACK; break;
	case 2: vk = VK_MEDIA_PREV_TRACK; break;
	case 3: vk = VK_MEDIA_STOP; break;
	default: vk = VK_MEDIA_PLAY_PAUSE; break;
	}
	WORD scan = (WORD) MapVirtualKeyW (vk, MAPVK_VK_TO_VSC);
	INPUT inputs[2];
	memset (inputs, 0, sizeof (inputs));
	inputs[0].type = INPUT_KEYBOARD;
	inputs[0].ki.wVk = vk;
	inputs[0].ki.wScan = scan;
	inputs[0].ki.dwFlags = KEYEVENTF_EXTENDEDKEY;
	inputs[1].type = INPUT_KEYBOARD;
	inputs[1].ki.wVk = vk;
	inputs[1].ki.wScan = scan;
	inputs[1].ki.dwFlags = KEYEVENTF_EXTENDEDKEY | KEYEVENTF_KEYUP;
	SendInput (2, inputs, sizeof (INPUT));
#else
	(void) kind;
#endif
}

/* ============================================================================
 * 10. WinHTTP Synchronous GET (Dynamic winhttp.dll — Weather Docklet)
 * ============================================================================ */

#ifdef _WIN32
typedef LPVOID HINTERNET_WP;

typedef struct {
	DWORD dwStructSize;
	LPWSTR lpszScheme;
	DWORD dwSchemeLength;
	int nScheme;
	LPWSTR lpszHostName;
	DWORD dwHostNameLength;
	WORD nPort;
	LPWSTR lpszUserName;
	DWORD dwUserNameLength;
	LPWSTR lpszPassword;
	DWORD dwPasswordLength;
	LPWSTR lpszUrlPath;
	DWORD dwUrlPathLength;
	LPWSTR lpszExtraInfo;
	DWORD dwExtraInfoLength;
} WP_URL_COMPONENTS;

#define WP_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY 0
#define WP_WINHTTP_FLAG_SECURE 0x00800000
#define WP_INTERNET_SCHEME_HTTPS 2
#define WP_WINHTTP_QUERY_STATUS_CODE 19
#define WP_WINHTTP_QUERY_FLAG_NUMBER 0x20000000

typedef HINTERNET_WP (WINAPI *PFN_WinHttpOpen) (LPCWSTR, DWORD, LPCWSTR, LPCWSTR, DWORD);
typedef BOOL (WINAPI *PFN_WinHttpSetTimeouts) (HINTERNET_WP, int, int, int, int);
typedef BOOL (WINAPI *PFN_WinHttpCrackUrl) (LPCWSTR, DWORD, DWORD, WP_URL_COMPONENTS *);
typedef HINTERNET_WP (WINAPI *PFN_WinHttpConnect) (HINTERNET_WP, LPCWSTR, WORD, DWORD);
typedef HINTERNET_WP (WINAPI *PFN_WinHttpOpenRequest) (HINTERNET_WP, LPCWSTR, LPCWSTR, LPCWSTR, LPCWSTR, LPCWSTR *, DWORD);
typedef BOOL (WINAPI *PFN_WinHttpSendRequest) (HINTERNET_WP, LPCWSTR, DWORD, LPVOID, DWORD, DWORD, DWORD_PTR);
typedef BOOL (WINAPI *PFN_WinHttpReceiveResponse) (HINTERNET_WP, LPVOID);
typedef BOOL (WINAPI *PFN_WinHttpQueryHeaders) (HINTERNET_WP, DWORD, LPCWSTR, LPVOID, LPDWORD, LPDWORD);
typedef BOOL (WINAPI *PFN_WinHttpQueryDataAvailable) (HINTERNET_WP, LPDWORD);
typedef BOOL (WINAPI *PFN_WinHttpReadData) (HINTERNET_WP, LPVOID, DWORD, LPDWORD);
typedef BOOL (WINAPI *PFN_WinHttpCloseHandle) (HINTERNET_WP);

static int
win32_sys_http_get_raw (const char *url, int timeout_sec, int require_200, char **out_data, gsize *out_len)
{
	if (out_data) *out_data = NULL;
	if (out_len) *out_len = 0;
	if (url == NULL || url[0] == '\0')
		return 0;

	static HMODULE hHttp = NULL;
	static gsize http_init = 0;
	if (g_once_init_enter (&http_init)) {
		hHttp = LoadLibraryW (L"winhttp.dll");
		g_once_init_leave (&http_init, 1);
	}
	if (hHttp == NULL)
		return 0;

	PFN_WinHttpOpen pOpen = (PFN_WinHttpOpen) GetProcAddress (hHttp, "WinHttpOpen");
	PFN_WinHttpSetTimeouts pTimeouts = (PFN_WinHttpSetTimeouts) GetProcAddress (hHttp, "WinHttpSetTimeouts");
	PFN_WinHttpCrackUrl pCrack = (PFN_WinHttpCrackUrl) GetProcAddress (hHttp, "WinHttpCrackUrl");
	PFN_WinHttpConnect pConnect = (PFN_WinHttpConnect) GetProcAddress (hHttp, "WinHttpConnect");
	PFN_WinHttpOpenRequest pOpenReq = (PFN_WinHttpOpenRequest) GetProcAddress (hHttp, "WinHttpOpenRequest");
	PFN_WinHttpSendRequest pSend = (PFN_WinHttpSendRequest) GetProcAddress (hHttp, "WinHttpSendRequest");
	PFN_WinHttpReceiveResponse pRecv = (PFN_WinHttpReceiveResponse) GetProcAddress (hHttp, "WinHttpReceiveResponse");
	PFN_WinHttpQueryHeaders pQueryHdr = (PFN_WinHttpQueryHeaders) GetProcAddress (hHttp, "WinHttpQueryHeaders");
	PFN_WinHttpQueryDataAvailable pAvail = (PFN_WinHttpQueryDataAvailable) GetProcAddress (hHttp, "WinHttpQueryDataAvailable");
	PFN_WinHttpReadData pRead = (PFN_WinHttpReadData) GetProcAddress (hHttp, "WinHttpReadData");
	PFN_WinHttpCloseHandle pClose = (PFN_WinHttpCloseHandle) GetProcAddress (hHttp, "WinHttpCloseHandle");

	if (!pOpen || !pCrack || !pConnect || !pOpenReq || !pSend || !pRecv || !pAvail || !pRead || !pClose)
		return 0;

	WCHAR *wurl = sys_utf8_to_wide (url);
	if (wurl == NULL)
		return 0;

	WCHAR host[512];
	WCHAR path[2048];
	WCHAR extra[1024];
	host[0] = L'\0'; path[0] = L'\0'; extra[0] = L'\0';

	WP_URL_COMPONENTS uc;
	memset (&uc, 0, sizeof (uc));
	uc.dwStructSize = sizeof (uc);
	uc.lpszHostName = host; uc.dwHostNameLength = 512;
	uc.lpszUrlPath = path; uc.dwUrlPathLength = 2048;
	uc.lpszExtraInfo = extra; uc.dwExtraInfoLength = 1024;

	if (!pCrack (wurl, 0, 0, &uc)) {
		g_free (wurl);
		return 0;
	}
	g_free (wurl);

	WCHAR full_path[3072];
	full_path[0] = L'\0';
	wcsncpy (full_path, path[0] ? path : L"/", 2047);
	full_path[2047] = L'\0';
	if (extra[0])
		wcsncat (full_path, extra, 1023);

#define WP_WIDE_HELPER(x) L##x
#define WP_WIDE(x) WP_WIDE_HELPER(x)
	HINTERNET_WP hSession = pOpen (L"WayPlank/" WP_WIDE (PACKAGE_VERSION), WP_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, NULL, NULL, 0);
#undef WP_WIDE
#undef WP_WIDE_HELPER
	if (!hSession)
		return 0;

	int ms = (timeout_sec > 0 ? timeout_sec : 10) * 1000;
	if (pTimeouts)
		pTimeouts (hSession, ms, ms, ms, ms);

	HINTERNET_WP hConn = pConnect (hSession, host, uc.nPort, 0);
	if (!hConn) {
		pClose (hSession);
		return 0;
	}

	DWORD flags = (uc.nScheme == WP_INTERNET_SCHEME_HTTPS) ? WP_WINHTTP_FLAG_SECURE : 0;
	HINTERNET_WP hReq = pOpenReq (hConn, L"GET", full_path, NULL, NULL, NULL, flags);
	if (!hReq) {
		pClose (hConn);
		pClose (hSession);
		return 0;
	}

	int ok = 0;
	if (pSend (hReq, NULL, 0, NULL, 0, 0, 0) && pRecv (hReq, NULL)) {
		int status_ok = 1;
		if (require_200 && pQueryHdr) {
			DWORD status_code = 0;
			DWORD status_size = sizeof (status_code);
			if (!pQueryHdr (hReq, WP_WINHTTP_QUERY_STATUS_CODE | WP_WINHTTP_QUERY_FLAG_NUMBER, NULL, &status_code, &status_size, NULL)
				|| status_code < 200 || status_code >= 300)
				status_ok = 0;
		}
		if (status_ok) {
			const gsize max_body_bytes = 8U * 1024U * 1024U;
			ULONGLONG deadline = GetTickCount64 () + (ULONGLONG) ms + 5000ULL;
			GString *buf = g_string_new ("");
			DWORD avail = 0;
			int capped = 0;
			int read_err = 0;
			for (;;) {
				if (!pAvail (hReq, &avail)) {
					read_err = 1;
					break;
				}
				if (avail == 0)
					break;
				if (GetTickCount64 () > deadline) {
					capped = 1;
					break;
				}
				gsize remaining = (buf->len < max_body_bytes) ? (max_body_bytes - buf->len) : 0;
				if (remaining == 0) {
					capped = 1;
					break;
				}
				DWORD to_read = (avail > (DWORD) remaining) ? (DWORD) remaining : avail;
				if (to_read > 65536U)
					to_read = 65536U;
				char *chunk = (char *) g_malloc (to_read + 1);
				DWORD got = 0;
				BOOL rd_ok = pRead (hReq, chunk, to_read, &got);
				if (rd_ok && got > 0)
					g_string_append_len (buf, chunk, (gssize) got);
				g_free (chunk);
				if (!rd_ok) {
					read_err = 1;
					break;
				}
				if (got == 0)
					break;
			}
			if (!capped && !read_err && out_data) {
				if (out_len) *out_len = buf->len;
				*out_data = g_string_free (buf, FALSE);
				ok = 1;
			} else {
				g_string_free (buf, TRUE);
			}
		}
	}

	pClose (hReq);
	pClose (hConn);
	pClose (hSession);
	return ok;
}
#endif

int
win32_sys_http_get_sync (const char *url, int timeout_sec, char **out_body)
{
	if (out_body) *out_body = g_strdup ("");
#ifdef _WIN32
	char *raw = NULL;
	gsize len = 0;
	if (win32_sys_http_get_raw (url, timeout_sec, 0, &raw, &len)) {
		if (out_body) {
			g_free (*out_body);
			*out_body = raw;
		} else {
			g_free (raw);
		}
		return 1;
	}
	return 0;
#else
	(void) url;
	(void) timeout_sec;
	return 0;
#endif
}

int
win32_sys_http_get_file_sync (const char *url, int timeout_sec, const char *dest_path)
{
#ifdef _WIN32
	if (dest_path == NULL || dest_path[0] == '\0')
		return 0;
	char *raw = NULL;
	gsize len = 0;
	if (!win32_sys_http_get_raw (url, timeout_sec, 1, &raw, &len) || raw == NULL || len == 0) {
		g_free (raw);
		return 0;
	}
	int written = g_file_set_contents (dest_path, raw, (gssize) len, NULL) ? 1 : 0;
	g_free (raw);
	return written;
#else
	(void) url;
	(void) timeout_sec;
	(void) dest_path;
	return 0;
#endif
}

/* ============================================================================
 * 11. Registry Autostart (HKCU/HKLM\...\Run + StartupApproved\Run self-heal)
 * ============================================================================ */

#ifdef _WIN32
static const WCHAR * const WIN32_RUN_KEY = L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
static const WCHAR * const WIN32_APPROVED_RUN_KEY = L"Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\StartupApproved\\Run";

static int
build_quoted_self_exe_w (WCHAR *out_val, size_t out_cap)
{
	if (out_val == NULL || out_cap < 8)
		return 0;
	WCHAR exe_w[MAX_PATH * 2];
	DWORD len = GetModuleFileNameW (NULL, exe_w, MAX_PATH * 2);
	if (len == 0 || len >= MAX_PATH * 2 || (size_t) len + 3 > out_cap)
		return 0;
	out_val[0] = L'"';
	memcpy (out_val + 1, exe_w, (size_t) len * sizeof (WCHAR));
	out_val[len + 1] = L'"';
	out_val[len + 2] = L'\0';
	return 1;
}

static int
is_startup_approved_disabled (HKEY root)
{
	HKEY hKey = NULL;
	if (RegOpenKeyExW (root, WIN32_APPROVED_RUN_KEY, 0, KEY_READ, &hKey) != ERROR_SUCCESS)
		return 0;
	DWORD type = 0;
	BYTE buf[32];
	DWORD sz = sizeof (buf);
	LSTATUS st = RegQueryValueExW (hKey, L"WayPlank", NULL, &type, buf, &sz);
	RegCloseKey (hKey);
	/* Windows 10/11 StartupApproved: odd byte 0 (0x03/0x07/0x01) = disabled */
	return (st == ERROR_SUCCESS && type == REG_BINARY && sz >= 1 && (buf[0] & 1) != 0) ? 1 : 0;
}

static void
set_startup_approved_state (HKEY root, int enabled)
{
	HKEY hKey = NULL;
	if (enabled) {
		if (RegOpenKeyExW (root, WIN32_APPROVED_RUN_KEY, 0, KEY_SET_VALUE, &hKey) == ERROR_SUCCESS) {
			RegDeleteValueW (hKey, L"WayPlank");
			RegCloseKey (hKey);
		}
	} else {
		if (RegCreateKeyExW (root, WIN32_APPROVED_RUN_KEY, 0, NULL, REG_OPTION_NON_VOLATILE,
			KEY_SET_VALUE, NULL, &hKey, NULL) == ERROR_SUCCESS) {
			BYTE disabled_val[12] = { 0x03, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
			RegSetValueExW (hKey, L"WayPlank", 0, REG_BINARY, disabled_val, sizeof (disabled_val));
			RegCloseKey (hKey);
		}
	}
}

static int
query_run_value_w (HKEY root, WCHAR *out_buf, DWORD out_chars)
{
	HKEY hKey = NULL;
	if (RegOpenKeyExW (root, WIN32_RUN_KEY, 0, KEY_READ, &hKey) != ERROR_SUCCESS)
		return 0;
	DWORD type = 0;
	DWORD sz = out_chars * (DWORD) sizeof (WCHAR);
	LSTATUS st = RegQueryValueExW (hKey, L"WayPlank", NULL, &type, (LPBYTE) out_buf, &sz);
	RegCloseKey (hKey);
	if (st == ERROR_SUCCESS && (type == REG_SZ || type == REG_EXPAND_SZ) && sz > sizeof (WCHAR)) {
		out_buf[out_chars - 1] = L'\0';
		return 1;
	}
	return 0;
}
static void
delete_run_value_w (HKEY root)
{
	HKEY hKey = NULL;
	if (RegOpenKeyExW (root, WIN32_RUN_KEY, 0, KEY_SET_VALUE, &hKey) == ERROR_SUCCESS) {
		RegDeleteValueW (hKey, L"WayPlank");
		RegCloseKey (hKey);
	}
}

/* Remove duplicate HKCU\...\Run\WayPlank when AllUsers HKLM\...\Run\WayPlank
 * already points to the exact running executable (prevents 2 Task Manager entries). */
static void
gc_duplicate_autostart_entries (const WCHAR *cur_w)
{
	WCHAR hkcu_w[MAX_PATH * 2 + 8];
	WCHAR hklm_w[MAX_PATH * 2 + 8];
	memset (hkcu_w, 0, sizeof (hkcu_w));
	memset (hklm_w, 0, sizeof (hklm_w));

	int has_hkcu = query_run_value_w (HKEY_CURRENT_USER, hkcu_w, MAX_PATH * 2 + 8);
	int has_hklm = query_run_value_w (HKEY_LOCAL_MACHINE, hklm_w, MAX_PATH * 2 + 8);

	if (has_hkcu && has_hklm && cur_w != NULL && _wcsicmp (hklm_w, cur_w) == 0) {
		/* HKLM already launches this exact binary; drop redundant HKCU Run entry.
		 * Preserve HKCU StartupApproved if user explicitly disabled autostart. */
		delete_run_value_w (HKEY_CURRENT_USER);
		if (!is_startup_approved_disabled (HKEY_CURRENT_USER))
			set_startup_approved_state (HKEY_CURRENT_USER, 1);
	}
}
#endif

int
win32_sys_is_autostart_enabled (void)
{
#ifdef _WIN32
	WCHAR cur_w[MAX_PATH * 2 + 8];
	int has_cur = build_quoted_self_exe_w (cur_w, MAX_PATH * 2 + 8);
	if (has_cur)
		gc_duplicate_autostart_entries (cur_w);

	WCHAR stored_w[MAX_PATH * 2 + 8];
	memset (stored_w, 0, sizeof (stored_w));

	if (query_run_value_w (HKEY_CURRENT_USER, stored_w, MAX_PATH * 2 + 8)) {
		if (is_startup_approved_disabled (HKEY_CURRENT_USER))
			return 0;
		/* Self-heal stale HKCU Run path (e.g. moved portable binary or old folder) */
		if (has_cur && _wcsicmp (stored_w, cur_w) != 0) {
			HKEY hSet = NULL;
			if (RegCreateKeyExW (HKEY_CURRENT_USER, WIN32_RUN_KEY, 0, NULL, REG_OPTION_NON_VOLATILE,
				KEY_SET_VALUE, NULL, &hSet, NULL) == ERROR_SUCCESS) {
				DWORD bytes = (DWORD) ((wcslen (cur_w) + 1) * sizeof (WCHAR));
				RegSetValueExW (hSet, L"WayPlank", 0, REG_SZ, (const BYTE *) cur_w, bytes);
				RegCloseKey (hSet);
			}
		}
		return 1;
	}

	/* Fallback: AllUsers NSIS install registers HKLM\...\Run */
	memset (stored_w, 0, sizeof (stored_w));
	if (query_run_value_w (HKEY_LOCAL_MACHINE, stored_w, MAX_PATH * 2 + 8)) {
		if (is_startup_approved_disabled (HKEY_LOCAL_MACHINE) || is_startup_approved_disabled (HKEY_CURRENT_USER))
			return 0;
		return 1;
	}
	return 0;
#else
	return 0;
#endif
}

int
win32_sys_set_autostart_enabled (int enabled)
{
#ifdef _WIN32
	HKEY hKey = NULL;
	if (RegCreateKeyExW (HKEY_CURRENT_USER, WIN32_RUN_KEY, 0, NULL, REG_OPTION_NON_VOLATILE,
		KEY_SET_VALUE, NULL, &hKey, NULL) != ERROR_SUCCESS)
		return 0;

	LSTATUS st;
	if (enabled) {
		WCHAR val_w[MAX_PATH * 2 + 8];
		if (!build_quoted_self_exe_w (val_w, MAX_PATH * 2 + 8)) {
			RegCloseKey (hKey);
			return 0;
		}
		/* If AllUsers HKLM Run already targets this exact binary and is not machine-disabled,
		 * reuse HKLM instead of creating a duplicate HKCU Run entry. */
		WCHAR hklm_val[MAX_PATH * 2 + 8];
		memset (hklm_val, 0, sizeof (hklm_val));
		if (query_run_value_w (HKEY_LOCAL_MACHINE, hklm_val, MAX_PATH * 2 + 8)
			&& _wcsicmp (hklm_val, val_w) == 0
			&& !is_startup_approved_disabled (HKEY_LOCAL_MACHINE)) {
			st = RegDeleteValueW (hKey, L"WayPlank");
			if (st == ERROR_FILE_NOT_FOUND)
				st = ERROR_SUCCESS;
			set_startup_approved_state (HKEY_CURRENT_USER, 1);
		} else {
			DWORD bytes = (DWORD) ((wcslen (val_w) + 1) * sizeof (WCHAR));
			st = RegSetValueExW (hKey, L"WayPlank", 0, REG_SZ, (const BYTE *) val_w, bytes);
			if (st == ERROR_SUCCESS) {
				set_startup_approved_state (HKEY_CURRENT_USER, 1);
				set_startup_approved_state (HKEY_LOCAL_MACHINE, 1);
			}
		}
	} else {
		st = RegDeleteValueW (hKey, L"WayPlank");
		if (st == ERROR_FILE_NOT_FOUND)
			st = ERROR_SUCCESS;
		/* If an AllUsers HKLM Run entry exists, remove it when elevated or mark disabled for this user */
		WCHAR hklm_val[MAX_PATH * 2 + 8];
		if (query_run_value_w (HKEY_LOCAL_MACHINE, hklm_val, MAX_PATH * 2 + 8)) {
			HKEY hLm = NULL;
			int removed_lm = 0;
			if (RegOpenKeyExW (HKEY_LOCAL_MACHINE, WIN32_RUN_KEY, 0, KEY_SET_VALUE, &hLm) == ERROR_SUCCESS) {
				LSTATUS dst = RegDeleteValueW (hLm, L"WayPlank");
				if (dst == ERROR_SUCCESS || dst == ERROR_FILE_NOT_FOUND)
					removed_lm = 1;
				RegCloseKey (hLm);
			}
			if (!removed_lm)
				set_startup_approved_state (HKEY_CURRENT_USER, 0);
		}
	}
	RegCloseKey (hKey);
	return (st == ERROR_SUCCESS) ? 1 : 0;
#else
	(void) enabled;
	return 0;
#endif
}

/* ============================================================================
 * 12. Full-Screen Screenshot Capture & Screenshots Folder
 * ============================================================================ */

int
win32_sys_capture_screen_rgba (uint8_t **out_rgba, int *out_w, int *out_h)
{
	if (out_rgba) *out_rgba = NULL;
	if (out_w) *out_w = 0;
	if (out_h) *out_h = 0;

#ifdef _WIN32
	int vx = GetSystemMetrics (SM_XVIRTUALSCREEN);
	int vy = GetSystemMetrics (SM_YVIRTUALSCREEN);
	int w = GetSystemMetrics (SM_CXVIRTUALSCREEN);
	int h = GetSystemMetrics (SM_CYVIRTUALSCREEN);
	if (w <= 0 || h <= 0) {
		vx = 0;
		vy = 0;
		w = GetSystemMetrics (SM_CXSCREEN);
		h = GetSystemMetrics (SM_CYSCREEN);
	}
	if (w <= 0 || h <= 0)
		return 0;

	HDC hdcScreen = GetDC (NULL);
	if (!hdcScreen)
		return 0;

	BITMAPINFO bmi;
	memset (&bmi, 0, sizeof (bmi));
	bmi.bmiHeader.biSize = sizeof (BITMAPINFOHEADER);
	bmi.bmiHeader.biWidth = w;
	bmi.bmiHeader.biHeight = -h;
	bmi.bmiHeader.biPlanes = 1;
	bmi.bmiHeader.biBitCount = 32;
	bmi.bmiHeader.biCompression = BI_RGB;

	void *bits = NULL;
	HDC hdcMem = CreateCompatibleDC (hdcScreen);
	HBITMAP hbm = CreateDIBSection (hdcMem, &bmi, DIB_RGB_COLORS, &bits, NULL, 0);
	if (!hdcMem || !hbm || !bits) {
		if (hbm) DeleteObject (hbm);
		if (hdcMem) DeleteDC (hdcMem);
		ReleaseDC (NULL, hdcScreen);
		return 0;
	}

	HGDIOBJ old = SelectObject (hdcMem, hbm);
	BitBlt (hdcMem, 0, 0, w, h, hdcScreen, vx, vy, SRCCOPY);
	GdiFlush ();

	size_t byte_len = (size_t) w * (size_t) h * 4;
	uint8_t *rgba = (uint8_t *) g_malloc (byte_len);
	const uint8_t *bgra = (const uint8_t *) bits;
	for (size_t i = 0; i < byte_len; i += 4) {
		rgba[i + 0] = bgra[i + 2];
		rgba[i + 1] = bgra[i + 1];
		rgba[i + 2] = bgra[i + 0];
		rgba[i + 3] = 255;
	}

	SelectObject (hdcMem, old);
	DeleteObject (hbm);
	DeleteDC (hdcMem);
	ReleaseDC (NULL, hdcScreen);

	if (out_rgba) *out_rgba = rgba; else g_free (rgba);
	if (out_w) *out_w = w;
	if (out_h) *out_h = h;
	return 1;
#else
	return 0;
#endif
}

char *
win32_sys_get_screenshots_dir (void)
{
#ifdef _WIN32
	WCHAR pic_w[MAX_PATH * 2];
	pic_w[0] = L'\0';
	if (SUCCEEDED (SHGetFolderPathW (NULL, CSIDL_MYPICTURES, NULL, SHGFP_TYPE_CURRENT, pic_w)) && pic_w[0] != L'\0') {
		char *pic_u8 = sys_wide_to_utf8 (pic_w);
		char *full = g_build_filename (pic_u8, "Screenshots", NULL);
		g_free (pic_u8);
		return full;
	}
	return g_build_filename (g_get_home_dir (), "Pictures", "Screenshots", NULL);
#else
	return g_strdup ("");
#endif
}

#ifdef _WIN32
static HANDLE g_single_instance_mutex = NULL;
#endif

int
win32_sys_acquire_single_instance (const char *dock_name)
{
#ifdef _WIN32
	if (g_single_instance_mutex != NULL)
		return 0;

	const char *dn = (dock_name != NULL && dock_name[0] != '\0') ? dock_name : "dock1";
	char *utf8_name = g_strdup_printf ("Local\\WayPlank_SingleInstance_%s", dn);
	WCHAR *wname = sys_utf8_to_wide (utf8_name);
	g_free (utf8_name);
	if (wname == NULL)
		return 0;

	HANDLE h = CreateMutexW (NULL, TRUE, wname);
	DWORD err = GetLastError ();
	g_free (wname);

	if (h == NULL)
		return 0;

	if (err == ERROR_ALREADY_EXISTS) {
		CloseHandle (h);
		return 1; /* Another instance is already running */
	}

	/* Keep handle open until process terminates */
	g_single_instance_mutex = h;
	return 0;
#else
	(void) dock_name;
	return 0;
#endif
}

#ifdef _WIN32
static BOOL CALLBACK
close_target_pid_windows_proc (HWND hwnd, LPARAM lParam)
{
	DWORD target_pid = (DWORD) lParam;
	DWORD pid = 0;
	GetWindowThreadProcessId (hwnd, &pid);
	if (pid == target_pid)
		PostMessageW (hwnd, WM_CLOSE, 0, 0);
	return TRUE;
}
#endif

void
win32_sys_replace_running_instances (void)
{
#ifdef _WIN32
	DWORD self_pid = GetCurrentProcessId ();
	DWORD self_session = 0;
	int has_session = ProcessIdToSessionId (self_pid, &self_session) ? 1 : 0;

	HANDLE snap = CreateToolhelp32Snapshot (TH32CS_SNAPPROCESS, 0);
	if (snap == INVALID_HANDLE_VALUE)
		return;

	PROCESSENTRY32W pe;
	memset (&pe, 0, sizeof (pe));
	pe.dwSize = sizeof (pe);

	if (Process32FirstW (snap, &pe)) {
		do {
			if (pe.th32ProcessID == 0 || pe.th32ProcessID == self_pid)
				continue;
			if (_wcsicmp (pe.szExeFile, L"wayplank.exe") != 0)
				continue;
			if (has_session) {
				DWORD target_sess = 0;
				if (!ProcessIdToSessionId (pe.th32ProcessID, &target_sess) || target_sess != self_session)
					continue;
			}
			HANDLE hp = OpenProcess (PROCESS_TERMINATE | SYNCHRONIZE, FALSE, pe.th32ProcessID);
			if (hp != NULL) {
				/* Ask gracefully first so WM_NCDESTROY executes SHAppBarMessage(ABM_REMOVE)
				 * and releases the work-area strut cleanly before hard termination. */
				EnumWindows (close_target_pid_windows_proc, (LPARAM) pe.th32ProcessID);
				if (WaitForSingleObject (hp, 2000) == WAIT_TIMEOUT) {
					TerminateProcess (hp, 0);
					WaitForSingleObject (hp, 1500);
				}
				CloseHandle (hp);
			}
		} while (Process32NextW (snap, &pe));
	}

	CloseHandle (snap);
#endif
}

#ifdef _WIN32
static void
append_quoted_win_arg_w (GString *buf, const WCHAR *warg)
{
	/* Append UTF-16 WCHARs packed as raw bytes into GString (2 bytes per WCHAR) */
	static const WCHAR q = L'"';
	static const WCHAR bs = L'\\';
	g_string_append_len (buf, (const char *) &q, sizeof (WCHAR));
	int pending_bs = 0;
	for (const WCHAR *p = warg; *p != L'\0'; p++) {
		if (*p == L'\\') {
			pending_bs++;
		} else if (*p == L'"') {
			for (int i = 0; i < pending_bs * 2 + 1; i++)
				g_string_append_len (buf, (const char *) &bs, sizeof (WCHAR));
			g_string_append_len (buf, (const char *) &q, sizeof (WCHAR));
			pending_bs = 0;
		} else {
			for (int i = 0; i < pending_bs; i++)
				g_string_append_len (buf, (const char *) &bs, sizeof (WCHAR));
			pending_bs = 0;
			g_string_append_len (buf, (const char *) p, sizeof (WCHAR));
		}
	}
	for (int i = 0; i < pending_bs * 2; i++)
		g_string_append_len (buf, (const char *) &bs, sizeof (WCHAR));
	g_string_append_len (buf, (const char *) &q, sizeof (WCHAR));
}
#endif

int
win32_sys_validate_keyfile_isolated (const char *path)
{
#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return 0;

	WCHAR self_exe[MAX_PATH * 4];
	DWORD nlen = GetModuleFileNameW (NULL, self_exe, (DWORD) (sizeof (self_exe) / sizeof (self_exe[0])));
	if (nlen == 0 || nlen >= (DWORD) (sizeof (self_exe) / sizeof (self_exe[0])))
		return 1;

	WCHAR *wpath = sys_utf8_to_wide (path);
	if (wpath == NULL)
		return 0;

	GString *cmd_buf = g_string_sized_new (512);
	append_quoted_win_arg_w (cmd_buf, self_exe);
	static const WCHAR flag_w[] = L" --validate-latch ";
	g_string_append_len (cmd_buf, (const char *) flag_w, (gssize) ((sizeof (flag_w) / sizeof (WCHAR) - 1) * sizeof (WCHAR)));
	append_quoted_win_arg_w (cmd_buf, wpath);
	static const WCHAR nul_w = L'\0';
	g_string_append_len (cmd_buf, (const char *) &nul_w, sizeof (WCHAR));
	g_free (wpath);

	STARTUPINFOW si;
	PROCESS_INFORMATION pi;
	memset (&si, 0, sizeof (si));
	memset (&pi, 0, sizeof (pi));
	si.cb = sizeof (si);
	si.dwFlags = STARTF_USESHOWWINDOW;
	si.wShowWindow = SW_HIDE;

	BOOL started = CreateProcessW (
		self_exe,
		(LPWSTR) cmd_buf->str,
		NULL,
		NULL,
		FALSE,
		CREATE_NO_WINDOW,
		NULL,
		NULL,
		&si,
		&pi
	);
	g_string_free (cmd_buf, TRUE);

	if (!started)
		return 1;

	int ok = 0;
	DWORD wr = WaitForSingleObject (pi.hProcess, 5000);
	if (wr == WAIT_OBJECT_0) {
		DWORD exit_code = 1;
		if (GetExitCodeProcess (pi.hProcess, &exit_code) && exit_code == 0)
			ok = 1;
	} else {
		TerminateProcess (pi.hProcess, 1);
	}
	CloseHandle (pi.hThread);
	CloseHandle (pi.hProcess);
	return ok;
#else
	(void) path;
	return 1;
#endif
}

char *
win32_sys_canonicalize_path (const char *path)
{
#ifdef _WIN32
	if (path == NULL || path[0] == '\0')
		return g_strdup ("");

	WCHAR *wpath = sys_utf8_to_wide (path);
	if (wpath == NULL)
		return g_strdup (path);

	WCHAR full_buf[MAX_PATH * 4];
	WCHAR long_buf[MAX_PATH * 4];
	const WCHAR *chosen = wpath;

	DWORD flen = GetFullPathNameW (wpath, (DWORD) (sizeof (full_buf) / sizeof (full_buf[0])), full_buf, NULL);
	if (flen > 0 && flen < (DWORD) (sizeof (full_buf) / sizeof (full_buf[0]))) {
		chosen = full_buf;
		/* Avoid SMB stalls on UNC paths; resolve 8.3 short paths on local drives */
		if (!(full_buf[0] == L'\\' && full_buf[1] == L'\\')) {
			DWORD llen = GetLongPathNameW (full_buf, long_buf, (DWORD) (sizeof (long_buf) / sizeof (long_buf[0])));
			if (llen > 0 && llen < (DWORD) (sizeof (long_buf) / sizeof (long_buf[0])))
				chosen = long_buf;
		}
	}

	char *utf8 = sys_wide_to_utf8 (chosen);
	g_free (wpath);

	if (utf8 != NULL) {
		size_t ulen = strlen (utf8);
		while (ulen > 3 && (utf8[ulen - 1] == '\\' || utf8[ulen - 1] == '/')) {
			utf8[ulen - 1] = '\0';
			ulen--;
		}
		return utf8;
	}
	return g_strdup (path);
#else
	return g_strdup (path ? path : "");
#endif
}

char *
win32_sys_get_os_version (void)
{
#ifdef _WIN32
	DWORD major = 0, minor = 0, build = 0;
	if (wp_get_windows_version_cached (&major, &minor, &build)) {
		const char *brand = "Windows";
		if (major >= 10)
			brand = (build >= 22000) ? "Windows 11" : "Windows 10";
		else if (major == 6 && minor == 3)
			brand = "Windows 8.1";
		else if (major == 6 && minor == 2)
			brand = "Windows 8";
		else if (major == 6 && minor == 1)
			brand = "Windows 7";
		return g_strdup_printf ("%s (%lu.%lu.%lu)",
			brand,
			(unsigned long) major,
			(unsigned long) minor,
			(unsigned long) build);
	}
	return g_strdup ("Windows (Win32 HAL)");
#else
	return g_strdup ("Windows (Win32 HAL)");
#endif
}

/* ============================================================================
 * 13. Per-User Named Pipe IPC Server & Client (\\.\pipe\WayPlank_<SID>_<dock>)
 * ============================================================================ */

#ifdef _WIN32
#ifndef PIPE_REJECT_REMOTE_CLIENTS
#define PIPE_REJECT_REMOTE_CLIENTS 0x00000008
#endif
#ifndef FILE_FLAG_FIRST_PIPE_INSTANCE
#define FILE_FLAG_FIRST_PIPE_INSTANCE 0x00080000
#endif

static void
get_current_user_sid_string (WCHAR *sid_buf, size_t sid_cch)
{
	sid_buf[0] = L'\0';
	typedef BOOL (WINAPI *PFN_ConvertSidToStringSidW) (PSID, LPWSTR *);
	HANDLE hToken = NULL;
	if (OpenProcessToken (GetCurrentProcess (), TOKEN_QUERY, &hToken)) {
		DWORD needed = 0;
		GetTokenInformation (hToken, TokenUser, NULL, 0, &needed);
		if (needed > 0 && needed < 4096) {
			BYTE *tbuf = (BYTE *) g_malloc0 (needed);
			if (GetTokenInformation (hToken, TokenUser, tbuf, needed, &needed)) {
				TOKEN_USER *tu = (TOKEN_USER *) (void *) tbuf;
				HMODULE hAdv = GetModuleHandleW (L"advapi32.dll");
				if (hAdv != NULL) {
					PFN_ConvertSidToStringSidW pConv = (PFN_ConvertSidToStringSidW) (void *)
						GetProcAddress (hAdv, "ConvertSidToStringSidW");
					LPWSTR sid_str = NULL;
					if (pConv != NULL && pConv (tu->User.Sid, &sid_str) && sid_str != NULL) {
						wcsncpy (sid_buf, sid_str, sid_cch - 1);
						sid_buf[sid_cch - 1] = L'\0';
						LocalFree (sid_str);
					}
				}
			}
			g_free (tbuf);
		}
		CloseHandle (hToken);
	}
}

char *
win32_sys_trash_get_watch_dirs (void)
{
	WCHAR sid_w[256];
	get_current_user_sid_string (sid_w, 256);
	if (sid_w[0] == L'\0')
		return g_strdup ("");

	GString *out = g_string_new ("");
	DWORD mask = GetLogicalDrives ();
	for (int i = 0; i < 26; i++) {
		if ((mask & (1U << i)) == 0)
			continue;
		WCHAR root[4] = { (WCHAR) (L'A' + i), L':', L'\\', L'\0' };
		if (GetDriveTypeW (root) != DRIVE_FIXED)
			continue;
		WCHAR bin_path[512];
		_snwprintf (bin_path, 511, L"%c:\\$Recycle.Bin\\%ls", (WCHAR) (L'A' + i), sid_w);
		bin_path[511] = L'\0';
		DWORD attrs = GetFileAttributesW (bin_path);
		if (attrs != INVALID_FILE_ATTRIBUTES && (attrs & FILE_ATTRIBUTE_DIRECTORY) != 0) {
			char *utf8 = sys_wide_to_utf8 (bin_path);
			if (utf8 != NULL && utf8[0] != '\0') {
				if (out->len > 0)
					g_string_append_c (out, '|');
				g_string_append (out, utf8);
			}
			g_free (utf8);
		}
	}
	return g_string_free (out, FALSE);
}

static void
build_user_pipe_name (const char *dock_name, WCHAR *out_buf, size_t out_cch, WCHAR *out_sid, size_t out_sid_cch)
{
	const char *dn = (dock_name != NULL && dock_name[0] != '\0') ? dock_name : "dock1";
	WCHAR sid_buf[128];
	get_current_user_sid_string (sid_buf, sizeof (sid_buf) / sizeof (WCHAR));
	if (out_sid != NULL && out_sid_cch > 0) {
		wcsncpy (out_sid, sid_buf, out_sid_cch - 1);
		out_sid[out_sid_cch - 1] = L'\0';
	}

	if (sid_buf[0] == L'\0') {
		DWORD ulen = (DWORD) (sizeof (sid_buf) / sizeof (WCHAR));
		if (!GetUserNameW (sid_buf, &ulen) || sid_buf[0] == L'\0')
			wcsncpy (sid_buf, L"user", (sizeof (sid_buf) / sizeof (WCHAR)) - 1);
	}

	WCHAR *wdn = sys_utf8_to_wide (dn);
	_snwprintf (out_buf, out_cch - 1, L"\\\\.\\pipe\\WayPlank_%ls_%ls", sid_buf, wdn ? wdn : L"dock1");
	out_buf[out_cch - 1] = L'\0';
	g_free (wdn);
}

typedef struct {
	volatile gint refcount;
	int server_id;
	WCHAR pipe_name[256];
	Win32SysIpcHandler handler;
	HANDLE h_pipe;
	HANDLE h_stop_event;
	HANDLE h_io_event;
	HANDLE h_reply_event;
	HANDLE h_thread;
	GMutex lock;
	int stopped;
	guint pending_idle_id;
	uint64_t req_gen;
	uint64_t pending_req_gen;
	uint64_t pending_resp_gen;
	char *pending_req;
	char *pending_resp;
} Win32SysIpcServer;

static Win32SysIpcServer *
ipc_server_ref (Win32SysIpcServer *srv)
{
	if (srv != NULL)
		g_atomic_int_inc (&srv->refcount);
	return srv;
}

static void
ipc_server_unref (Win32SysIpcServer *srv)
{
	if (srv == NULL)
		return;
	if (g_atomic_int_dec_and_test (&srv->refcount)) {
		if (srv->h_pipe != INVALID_HANDLE_VALUE && srv->h_pipe != NULL) {
			CloseHandle (srv->h_pipe);
			srv->h_pipe = INVALID_HANDLE_VALUE;
		}
		if (srv->h_stop_event != NULL) CloseHandle (srv->h_stop_event);
		if (srv->h_io_event != NULL) CloseHandle (srv->h_io_event);
		if (srv->h_reply_event != NULL) CloseHandle (srv->h_reply_event);
		g_free (srv->pending_req);
		g_free (srv->pending_resp);
		g_mutex_clear (&srv->lock);
		g_free (srv);
	}
}

static gboolean
ipc_dispatch_idle (gpointer user_data)
{
	Win32SysIpcServer *srv = (Win32SysIpcServer *) user_data;
	if (srv == NULL)
		return G_SOURCE_REMOVE;

	GSource *cur_src = g_main_current_source ();
	guint cur_id = cur_src ? g_source_get_id (cur_src) : 0;

	g_mutex_lock (&srv->lock);
	if (cur_id != 0 && srv->pending_idle_id == cur_id)
		srv->pending_idle_id = 0;
	if (srv->stopped || srv->handler == NULL || srv->pending_req == NULL) {
		g_mutex_unlock (&srv->lock);
		return G_SOURCE_REMOVE;
	}
	int sid = srv->server_id;
	Win32SysIpcHandler fn = srv->handler;
	uint64_t gen = srv->pending_req_gen;
	char *req = g_strdup (srv->pending_req);
	g_mutex_unlock (&srv->lock);

	char *resp = fn (sid, req);
	g_free (req);

	g_mutex_lock (&srv->lock);
	if (!srv->stopped && gen == srv->req_gen) {
		g_free (srv->pending_resp);
		srv->pending_resp = resp ? resp : g_strdup ("ERR");
		srv->pending_resp_gen = gen;
		if (srv->h_reply_event != NULL)
			SetEvent (srv->h_reply_event);
	} else {
		g_free (resp);
	}
	g_mutex_unlock (&srv->lock);
	return G_SOURCE_REMOVE;
}

/* Tri-state: 1 = I/O succeeded, 0 = stop signaled, -1 = transient client/pipe error */
static int
ipc_wait_overlapped (Win32SysIpcServer *srv, HANDLE h_pipe, OVERLAPPED *ov, DWORD *out_bytes)
{
	HANDLE waits[2] = { srv->h_stop_event, srv->h_io_event };
	DWORD wr = WaitForMultipleObjects (2, waits, FALSE, INFINITE);
	if (wr != WAIT_OBJECT_0 + 1) {
		if (CancelIoEx (h_pipe, ov) || GetLastError () != ERROR_NOT_FOUND) {
			DWORD dummy = 0;
			GetOverlappedResult (h_pipe, ov, &dummy, TRUE);
		}
		return 0;
	}
	if (!GetOverlappedResult (h_pipe, ov, out_bytes, FALSE)) {
		DWORD err = GetLastError ();
		if (err == ERROR_MORE_DATA && out_bytes != NULL && *out_bytes > 0)
			return 1;
		if (WaitForSingleObject (srv->h_stop_event, 0) == WAIT_OBJECT_0)
			return 0;
		return -1;
	}
	return 1;
}

static DWORD WINAPI
ipc_server_thread_proc (LPVOID param)
{
	Win32SysIpcServer *srv = (Win32SysIpcServer *) param;
	if (srv == NULL)
		return 0;

	char req_buf[8192];
	int consecutive_connect_errors = 0;
	for (;;) {
		if (WaitForSingleObject (srv->h_stop_event, 0) == WAIT_OBJECT_0)
			break;

		OVERLAPPED ov;
		memset (&ov, 0, sizeof (ov));
		ResetEvent (srv->h_io_event);
		ov.hEvent = srv->h_io_event;

		BOOL ok = ConnectNamedPipe (srv->h_pipe, &ov);
		if (!ok) {
			DWORD err = GetLastError ();
			if (err == ERROR_IO_PENDING) {
				DWORD dummy = 0;
				int w = ipc_wait_overlapped (srv, srv->h_pipe, &ov, &dummy);
				if (w == 0)
					break;
				if (w < 0) {
					DisconnectNamedPipe (srv->h_pipe);
					if (++consecutive_connect_errors >= 5)
						break;
					continue;
				}
			} else if (err != ERROR_PIPE_CONNECTED) {
				if (WaitForSingleObject (srv->h_stop_event, 0) == WAIT_OBJECT_0)
					break;
				DisconnectNamedPipe (srv->h_pipe);
				if (++consecutive_connect_errors >= 5)
					break;
				continue;
			}
		}
		consecutive_connect_errors = 0;

		memset (&ov, 0, sizeof (ov));
		ResetEvent (srv->h_io_event);
		ov.hEvent = srv->h_io_event;
		DWORD nread = 0;
		ok = ReadFile (srv->h_pipe, req_buf, (DWORD) (sizeof (req_buf) - 1), &nread, &ov);
		if (!ok) {
			DWORD err = GetLastError ();
			if (err == ERROR_IO_PENDING) {
				int w = ipc_wait_overlapped (srv, srv->h_pipe, &ov, &nread);
				if (w == 0) {
					DisconnectNamedPipe (srv->h_pipe);
					break;
				}
				if (w < 0) {
					DisconnectNamedPipe (srv->h_pipe);
					continue;
				}
			} else if (err == ERROR_MORE_DATA) {
				if (!GetOverlappedResult (srv->h_pipe, &ov, &nread, TRUE) && GetLastError () != ERROR_MORE_DATA) {
					DisconnectNamedPipe (srv->h_pipe);
					continue;
				}
			} else {
				DisconnectNamedPipe (srv->h_pipe);
				continue;
			}
		}

		if (nread > 0) {
			if (nread >= sizeof (req_buf))
				nread = (DWORD) (sizeof (req_buf) - 1);
			req_buf[nread] = '\0';
			uint64_t this_gen = 0;
			g_mutex_lock (&srv->lock);
			if (srv->stopped) {
				g_mutex_unlock (&srv->lock);
				DisconnectNamedPipe (srv->h_pipe);
				break;
			}
			if (srv->pending_idle_id != 0) {
				g_source_remove (srv->pending_idle_id);
				srv->pending_idle_id = 0;
			}
			this_gen = ++srv->req_gen;
			srv->pending_req_gen = this_gen;
			g_free (srv->pending_req);
			srv->pending_req = g_strdup (req_buf);
			g_free (srv->pending_resp);
			srv->pending_resp = NULL;
			srv->pending_resp_gen = 0;
			ResetEvent (srv->h_reply_event);
			srv->pending_idle_id = g_idle_add_full (
				G_PRIORITY_DEFAULT_IDLE,
				ipc_dispatch_idle,
				ipc_server_ref (srv),
				(GDestroyNotify) ipc_server_unref
			);
			g_mutex_unlock (&srv->lock);

			HANDLE rwaits[2] = { srv->h_stop_event, srv->h_reply_event };
			DWORD rwr = WaitForMultipleObjects (2, rwaits, FALSE, 3000);
			if (rwr == WAIT_OBJECT_0 + 1) {
				g_mutex_lock (&srv->lock);
				int is_stopped = srv->stopped;
				char *resp = (!is_stopped && srv->pending_resp_gen == this_gen && srv->pending_resp)
					? g_strdup (srv->pending_resp) : (!is_stopped ? g_strdup ("ERR") : NULL);
				g_mutex_unlock (&srv->lock);

				if (resp != NULL) {
					DWORD resp_len = (DWORD) strlen (resp);
					if (resp_len > 16000)
						resp_len = 16000;
					memset (&ov, 0, sizeof (ov));
					ResetEvent (srv->h_io_event);
					ov.hEvent = srv->h_io_event;
					DWORD nwritten = 0;
					int write_stopped = 0;
					int write_ok = 1;
					if (!WriteFile (srv->h_pipe, resp, resp_len, &nwritten, &ov)) {
						if (GetLastError () == ERROR_IO_PENDING) {
							int ww = ipc_wait_overlapped (srv, srv->h_pipe, &ov, &nwritten);
							if (ww == 0)
								write_stopped = 1;
							else if (ww < 0)
								write_ok = 0;
						} else {
							write_ok = 0;
						}
					}
					g_free (resp);
					if (write_stopped) {
						DisconnectNamedPipe (srv->h_pipe);
						break;
					}
					/* Bounded cancellable 500 ms drain ReadFile so CallNamedPipeW clients
					 * receive the full reply before DisconnectNamedPipe discards the buffer. */
					if (write_ok) {
						char drain_byte = 0;
						DWORD ndrain = 0;
						memset (&ov, 0, sizeof (ov));
						ResetEvent (srv->h_io_event);
						ov.hEvent = srv->h_io_event;
						if (!ReadFile (srv->h_pipe, &drain_byte, 1, &ndrain, &ov)
							&& GetLastError () == ERROR_IO_PENDING) {
							HANDLE dwaits[2] = { srv->h_stop_event, srv->h_io_event };
							DWORD dwr = WaitForMultipleObjects (2, dwaits, FALSE, 500);
							if (dwr != WAIT_OBJECT_0 + 1) {
								if (CancelIoEx (srv->h_pipe, &ov) || GetLastError () != ERROR_NOT_FOUND) {
									DWORD dummy = 0;
									GetOverlappedResult (srv->h_pipe, &ov, &dummy, TRUE);
								}
								if (dwr == WAIT_OBJECT_0) {
									DisconnectNamedPipe (srv->h_pipe);
									break;
								}
							} else {
								GetOverlappedResult (srv->h_pipe, &ov, &ndrain, FALSE);
							}
						}
					}
				}
			}
		}

		DisconnectNamedPipe (srv->h_pipe);
	}
	ipc_server_unref (srv);
	return 0;
}
#endif

void *
win32_sys_ipc_server_start (int server_id, const char *dock_name, Win32SysIpcHandler handler)
{
#ifdef _WIN32
	if (handler == NULL)
		return NULL;

	Win32SysIpcServer *srv = g_new0 (Win32SysIpcServer, 1);
	srv->refcount = 1;
	srv->server_id = server_id;
	srv->handler = handler;
	srv->h_pipe = INVALID_HANDLE_VALUE;
	g_mutex_init (&srv->lock);
	WCHAR sid_str[128];
	build_user_pipe_name (dock_name, srv->pipe_name, sizeof (srv->pipe_name) / sizeof (WCHAR),
		sid_str, sizeof (sid_str) / sizeof (WCHAR));

	/* Build owner-only DACL (D:P(A;;GA;;;<USER_SID>)) to prevent local pipe squatting */
	SECURITY_ATTRIBUTES sa;
	SECURITY_ATTRIBUTES *psa = NULL;
	PSECURITY_DESCRIPTOR sd = NULL;
	if (sid_str[0] != L'\0') {
		typedef BOOL (WINAPI *PFN_ConvertStringSecurityDescriptorToSecurityDescriptorW) (LPCWSTR, DWORD, PSECURITY_DESCRIPTOR *, PULONG);
		HMODULE hAdv = GetModuleHandleW (L"advapi32.dll");
		if (hAdv != NULL) {
			PFN_ConvertStringSecurityDescriptorToSecurityDescriptorW pConvSd =
				(PFN_ConvertStringSecurityDescriptorToSecurityDescriptorW) (void *)
				GetProcAddress (hAdv, "ConvertStringSecurityDescriptorToSecurityDescriptorW");
			if (pConvSd != NULL) {
				WCHAR sddl[256];
				_snwprintf (sddl, (sizeof (sddl) / sizeof (WCHAR)) - 1, L"D:P(A;;GA;;;%ls)", sid_str);
				sddl[(sizeof (sddl) / sizeof (WCHAR)) - 1] = L'\0';
				if (pConvSd (sddl, 1 /* SDDL_REVISION_1 */, &sd, NULL) && sd != NULL) {
					memset (&sa, 0, sizeof (sa));
					sa.nLength = sizeof (sa);
					sa.lpSecurityDescriptor = sd;
					sa.bInheritHandle = FALSE;
					psa = &sa;
				}
			}
		}
	}

	srv->h_pipe = CreateNamedPipeW (
		srv->pipe_name,
		PIPE_ACCESS_DUPLEX | FILE_FLAG_OVERLAPPED | FILE_FLAG_FIRST_PIPE_INSTANCE,
		PIPE_TYPE_MESSAGE | PIPE_READMODE_MESSAGE | PIPE_WAIT | PIPE_REJECT_REMOTE_CLIENTS,
		1,
		16384,
		16384,
		0,
		psa
	);
	if (sd != NULL)
		LocalFree (sd);
	if (srv->h_pipe == INVALID_HANDLE_VALUE) {
		ipc_server_unref (srv);
		return NULL;
	}

	srv->h_stop_event = CreateEventW (NULL, TRUE, FALSE, NULL);
	srv->h_io_event = CreateEventW (NULL, TRUE, FALSE, NULL);
	srv->h_reply_event = CreateEventW (NULL, FALSE, FALSE, NULL);
	if (srv->h_stop_event == NULL || srv->h_io_event == NULL || srv->h_reply_event == NULL) {
		ipc_server_unref (srv);
		return NULL;
	}

	srv->h_thread = CreateThread (NULL, 0, ipc_server_thread_proc, ipc_server_ref (srv), 0, NULL);
	if (srv->h_thread == NULL) {
		ipc_server_unref (srv); /* drop thread ref */
		ipc_server_unref (srv); /* drop owner ref */
		return NULL;
	}

	return (void *) srv;
#else
	(void) server_id;
	(void) dock_name;
	(void) handler;
	return NULL;
#endif
}

void
win32_sys_ipc_server_stop (void *server_handle)
{
#ifdef _WIN32
	Win32SysIpcServer *srv = (Win32SysIpcServer *) server_handle;
	if (srv == NULL)
		return;

	g_mutex_lock (&srv->lock);
	srv->stopped = 1;
	srv->handler = NULL;
	if (srv->pending_idle_id != 0) {
		g_source_remove (srv->pending_idle_id);
		srv->pending_idle_id = 0;
	}
	HANDLE h_thr = srv->h_thread;
	srv->h_thread = NULL;
	g_mutex_unlock (&srv->lock);

	if (srv->h_stop_event != NULL)
		SetEvent (srv->h_stop_event);
	if (srv->h_pipe != INVALID_HANDLE_VALUE && srv->h_pipe != NULL)
		CancelIoEx (srv->h_pipe, NULL);
	if (h_thr != NULL) {
		WaitForSingleObject (h_thr, 2000);
		CloseHandle (h_thr);
	}
	ipc_server_unref (srv);
#else
	(void) server_handle;
#endif
}

int
win32_sys_ipc_client_is_connected (const char *dock_name)
{
#ifdef _WIN32
	WCHAR pipe_name[256];
	build_user_pipe_name (dock_name, pipe_name, sizeof (pipe_name) / sizeof (WCHAR), NULL, 0);
	if (WaitNamedPipeW (pipe_name, NMPWAIT_NOWAIT))
		return 1;
	return (GetLastError () == ERROR_SEM_TIMEOUT) ? 1 : 0;
#else
	(void) dock_name;
	return 0;
#endif
}

int
win32_sys_ipc_client_call (const char *dock_name, const char *request, char **out_response)
{
	if (out_response != NULL)
		*out_response = NULL;
#ifdef _WIN32
	if (request == NULL || request[0] == '\0')
		return 0;
	WCHAR pipe_name[256];
	build_user_pipe_name (dock_name, pipe_name, sizeof (pipe_name) / sizeof (WCHAR), NULL, 0);

	char resp_buf[16384];
	DWORD nread = 0;
	BOOL ok = CallNamedPipeW (
		pipe_name,
		(LPVOID) request,
		(DWORD) strlen (request),
		resp_buf,
		(DWORD) (sizeof (resp_buf) - 1),
		&nread,
		500
	);
	if (!ok && GetLastError () != ERROR_MORE_DATA)
		return 0;
	resp_buf[nread] = '\0';
	if (out_response != NULL)
		*out_response = g_strdup (resp_buf);
	return 1;
#else
	(void) dock_name;
	(void) request;
	return 0;
#endif
}

/* ============================================================================
 * 14. Zero-Polling Kernel Process Exit Watcher (RegisterWaitForSingleObject)
 * ============================================================================ */

#ifdef _WIN32
typedef struct {
	volatile gint refcount;
	int pid;
	HANDLE h_proc;
	HANDLE h_wait;
	Win32SysPidExitCallback cb;
	GMutex lock;
	int cancelled;
	guint idle_id;
} PidExitWatch;

static PidExitWatch *
pid_watch_ref (PidExitWatch *w)
{
	if (w != NULL)
		g_atomic_int_inc (&w->refcount);
	return w;
}

static void
pid_watch_unref (PidExitWatch *w)
{
	if (w == NULL)
		return;
	if (g_atomic_int_dec_and_test (&w->refcount)) {
		if (w->h_proc != NULL)
			CloseHandle (w->h_proc);
		g_mutex_clear (&w->lock);
		g_free (w);
	}
}

static gboolean
dispatch_pid_exit_idle (gpointer user_data)
{
	PidExitWatch *w = (PidExitWatch *) user_data;
	if (w == NULL)
		return G_SOURCE_REMOVE;
	Win32SysPidExitCallback fn = NULL;
	int pid = 0;
	g_mutex_lock (&w->lock);
	w->idle_id = 0;
	if (!w->cancelled) {
		fn = w->cb;
		pid = w->pid;
	}
	g_mutex_unlock (&w->lock);
	if (fn != NULL)
		fn (pid);
	return G_SOURCE_REMOVE;
}

static VOID CALLBACK
on_pid_exit_wait_cb (PVOID param, BOOLEAN timed_out)
{
	(void) timed_out;
	PidExitWatch *w = (PidExitWatch *) param;
	if (w == NULL)
		return;
	g_mutex_lock (&w->lock);
	if (!w->cancelled && w->cb != NULL && w->idle_id == 0) {
		w->idle_id = g_idle_add_full (
			G_PRIORITY_DEFAULT_IDLE,
			dispatch_pid_exit_idle,
			pid_watch_ref (w),
			(GDestroyNotify) pid_watch_unref
		);
	}
	g_mutex_unlock (&w->lock);
}
#endif

void *
win32_sys_watch_pid_exit (int pid, Win32SysPidExitCallback cb)
{
#ifdef _WIN32
	if (pid <= 0 || cb == NULL)
		return NULL;
	HANDLE hProc = OpenProcess (SYNCHRONIZE, FALSE, (DWORD) pid);
	if (hProc == NULL)
		return NULL;
	PidExitWatch *w = g_new0 (PidExitWatch, 1);
	w->refcount = 1;
	w->pid = pid;
	w->h_proc = hProc;
	w->cb = cb;
	g_mutex_init (&w->lock);
	if (!RegisterWaitForSingleObject (&w->h_wait, hProc, on_pid_exit_wait_cb, w, INFINITE, WT_EXECUTEONLYONCE)) {
		pid_watch_unref (w);
		return NULL;
	}
	return (void *) w;
#else
	(void) pid;
	(void) cb;
	return NULL;
#endif
}

void
win32_sys_unwatch_pid_exit (void *watch_handle)
{
#ifdef _WIN32
	PidExitWatch *w = (PidExitWatch *) watch_handle;
	if (w == NULL)
		return;
	g_mutex_lock (&w->lock);
	w->cancelled = 1;
	w->cb = NULL;
	if (w->idle_id != 0) {
		g_source_remove (w->idle_id);
		w->idle_id = 0;
	}
	HANDLE h_wait = w->h_wait;
	w->h_wait = NULL;
	g_mutex_unlock (&w->lock);

	if (h_wait != NULL)
		UnregisterWaitEx (h_wait, INVALID_HANDLE_VALUE);
	pid_watch_unref (w);
#else
	(void) watch_handle;
#endif
}

#ifdef _WIN32
static void
wp_trim_trailing_backslashes_w (WCHAR *s)
{
	if (s == NULL)
		return;
	size_t n = wcslen (s);
	while (n > 1 && s[n - 1] == L'\\') {
		if (n == 3 && s[1] == L':')
			break;
		s[--n] = L'\0';
	}
}

static int
wp_update_registry_path (int is_machine, int do_add)
{
	const size_t exe_cap = 32768;
	WCHAR *exe_buf = (WCHAR *) g_malloc0 (exe_cap * sizeof (WCHAR));
	DWORD exe_len = GetModuleFileNameW (NULL, exe_buf, (DWORD) (exe_cap - 1));
	if (exe_len == 0 || exe_len >= exe_cap - 1) {
		g_free (exe_buf);
		return 0;
	}
	exe_buf[exe_len] = L'\0';

	WCHAR *last_sep = wcsrchr (exe_buf, L'\\');
	WCHAR *last_fsep = wcsrchr (exe_buf, L'/');
	if (last_fsep != NULL && (last_sep == NULL || last_fsep > last_sep))
		last_sep = last_fsep;
	if (last_sep == NULL) {
		g_free (exe_buf);
		return 0;
	}
	*last_sep = L'\0';
	wp_trim_trailing_backslashes_w (exe_buf);
	if (exe_buf[0] == L'\0') {
		g_free (exe_buf);
		return 0;
	}

	HKEY root = is_machine ? HKEY_LOCAL_MACHINE : HKEY_CURRENT_USER;
	const WCHAR *subkey = is_machine
		? L"SYSTEM\\CurrentControlSet\\Control\\Session Manager\\Environment"
		: L"Environment";

	HKEY hKey = NULL;
	LONG rc = is_machine
		? RegOpenKeyExW (root, subkey, 0, KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_WOW64_64KEY, &hKey)
		: RegCreateKeyExW (root, subkey, 0, NULL, REG_OPTION_NON_VOLATILE,
			KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_WOW64_64KEY, NULL, &hKey, NULL);
	if ((rc != ERROR_SUCCESS || hKey == NULL) && is_machine) {
		/* Standard-user fallback if HKLM Environment is not writable */
		root = HKEY_CURRENT_USER;
		subkey = L"Environment";
		rc = RegCreateKeyExW (root, subkey, 0, NULL, REG_OPTION_NON_VOLATILE,
			KEY_QUERY_VALUE | KEY_SET_VALUE | KEY_WOW64_64KEY, NULL, &hKey, NULL);
	}
	if (rc != ERROR_SUCCESS || hKey == NULL) {
		g_free (exe_buf);
		return 0;
	}

	DWORD reg_type = REG_EXPAND_SZ;
	DWORD cb_data = 0;
	WCHAR *old_val = NULL;
	rc = RegQueryValueExW (hKey, L"Path", NULL, &reg_type, NULL, &cb_data);
	if (rc == ERROR_SUCCESS && cb_data > 0) {
		old_val = (WCHAR *) g_malloc0 ((size_t) cb_data + 2 * sizeof (WCHAR));
		DWORD cb_read = cb_data;
		rc = RegQueryValueExW (hKey, L"Path", NULL, &reg_type, (LPBYTE) old_val, &cb_read);
		if (rc != ERROR_SUCCESS) {
			g_free (old_val);
			RegCloseKey (hKey);
			g_free (exe_buf);
			return 0;
		}
		old_val[cb_read / sizeof (WCHAR)] = L'\0';
	} else if (rc == ERROR_FILE_NOT_FOUND || (rc == ERROR_SUCCESS && cb_data == 0)) {
		old_val = (WCHAR *) g_malloc0 (sizeof (WCHAR));
	} else {
		RegCloseKey (hKey);
		g_free (exe_buf);
		return 0;
	}

	/* Split on ';', deduplicate case-insensitively (trimming trailing '\'),
	 * and rebuild preserving REG_EXPAND_SZ (never expanding %SystemRoot%). */
	GPtrArray *entries = g_ptr_array_new_with_free_func (g_free);
	WCHAR *p = old_val;
	while (p != NULL && *p != L'\0') {
		WCHAR *semi = wcschr (p, L';');
		size_t seg_len = (semi != NULL) ? (size_t) (semi - p) : wcslen (p);
		if (seg_len > 0) {
			WCHAR *orig_seg = (WCHAR *) g_malloc ((seg_len + 1) * sizeof (WCHAR));
			memcpy (orig_seg, p, seg_len * sizeof (WCHAR));
			orig_seg[seg_len] = L'\0';

			WCHAR *norm_seg = (WCHAR *) g_malloc ((seg_len + 1) * sizeof (WCHAR));
			memcpy (norm_seg, p, seg_len * sizeof (WCHAR));
			norm_seg[seg_len] = L'\0';
			wp_trim_trailing_backslashes_w (norm_seg);

			int skip = (norm_seg[0] == L'\0' || _wcsicmp (norm_seg, exe_buf) == 0);
			if (!skip) {
				for (guint i = 0; i < entries->len; i++) {
					const WCHAR *existing = (const WCHAR *) g_ptr_array_index (entries, i);
					size_t ex_len = wcslen (existing);
					WCHAR *norm_ex = (WCHAR *) g_malloc ((ex_len + 1) * sizeof (WCHAR));
					memcpy (norm_ex, existing, (ex_len + 1) * sizeof (WCHAR));
					wp_trim_trailing_backslashes_w (norm_ex);
					int dup = (_wcsicmp (norm_ex, norm_seg) == 0);
					g_free (norm_ex);
					if (dup) {
						skip = 1;
						break;
					}
				}
			}
			g_free (norm_seg);

			if (skip)
				g_free (orig_seg);
			else
				g_ptr_array_add (entries, orig_seg);
		}
		p = (semi != NULL) ? (semi + 1) : NULL;
	}

	if (do_add) {
		size_t dir_len = wcslen (exe_buf);
		WCHAR *dir_copy = (WCHAR *) g_malloc ((dir_len + 1) * sizeof (WCHAR));
		memcpy (dir_copy, exe_buf, (dir_len + 1) * sizeof (WCHAR));
		g_ptr_array_add (entries, dir_copy);
	}

	size_t total_wchars = 1;
	for (guint i = 0; i < entries->len; i++) {
		if (i > 0)
			total_wchars += 1;
		total_wchars += wcslen ((const WCHAR *) g_ptr_array_index (entries, i));
	}

	WCHAR *new_val = (WCHAR *) g_malloc (total_wchars * sizeof (WCHAR));
	WCHAR *dst = new_val;
	for (guint i = 0; i < entries->len; i++) {
		if (i > 0)
			*dst++ = L';';
		const WCHAR *seg = (const WCHAR *) g_ptr_array_index (entries, i);
		size_t slen = wcslen (seg);
		memcpy (dst, seg, slen * sizeof (WCHAR));
		dst += slen;
	}
	*dst = L'\0';

	DWORD write_bytes = (DWORD) ((wcslen (new_val) + 1) * sizeof (WCHAR));
	rc = RegSetValueExW (hKey, L"Path", 0, REG_EXPAND_SZ, (const BYTE *) new_val, write_bytes);
	RegCloseKey (hKey);

	int ok = (rc == ERROR_SUCCESS);
	if (ok) {
		DWORD_PTR msg_res = 0;
		SendMessageTimeoutW (
			HWND_BROADCAST,
			WM_SETTINGCHANGE,
			0,
			(LPARAM) L"Environment",
			SMTO_ABORTIFHUNG,
			5000,
			&msg_res
		);
		SendMessageTimeoutA (
			HWND_BROADCAST,
			WM_SETTINGCHANGE,
			0,
			(LPARAM) "Environment",
			SMTO_ABORTIFHUNG,
			5000,
			&msg_res
		);
	}

	g_free (new_val);
	g_ptr_array_unref (entries);
	g_free (old_val);
	g_free (exe_buf);
	return ok;
}
#endif

void
win32_sys_handle_path_cli_if_requested (void)
{
#ifdef _WIN32
	int argc = 0;
	LPWSTR *argv = CommandLineToArgvW (GetCommandLineW (), &argc);
	if (argv == NULL)
		return;

	int matched = 0;
	int is_machine = 0;
	int do_add = 0;
	for (int i = 1; i < argc; i++) {
		if (wcscmp (argv[i], L"--") == 0)
			break;
		if (wcscmp (argv[i], L"--register-path=machine") == 0) {
			matched = 1; is_machine = 1; do_add = 1; break;
		} else if (wcscmp (argv[i], L"--register-path=user") == 0) {
			matched = 1; is_machine = 0; do_add = 1; break;
		} else if (wcscmp (argv[i], L"--unregister-path=machine") == 0) {
			matched = 1; is_machine = 1; do_add = 0; break;
		} else if (wcscmp (argv[i], L"--unregister-path=user") == 0) {
			matched = 1; is_machine = 0; do_add = 0; break;
		}
	}
	LocalFree (argv);

	if (!matched)
		return;

	int ok = wp_update_registry_path (is_machine, do_add);
	ExitProcess (ok ? 0U : 1U);
#endif
}
