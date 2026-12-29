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

[CCode (cprefix = "ext_capture_bridge_", lower_case_cprefix = "ext_capture_bridge_", cheader_filename = "ext-capture-bridge.h")]
namespace Plank.ExtCapture {
	[CCode (cname = "ExtCaptureReadyCallback", has_target = false)]
	public delegate void ReadyCallback (uint request_id, Gdk.Pixbuf? pixbuf);

	public static bool init (ReadyCallback callback);
	public static bool is_available ();
	public static uint request (string uuid, int max_w, int max_h);
	public static void cleanup ();
}
