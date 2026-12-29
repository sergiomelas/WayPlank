//
//  Copyright (C) 2011-2012 Robert Dyer, Michal Hruby, Rico Tzschichholz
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

namespace Plank
{
	/**
	 * Handles animated rendering.  Uses a timer and continues requesting
	 * redraws for a widget until no more animation is needed.
	 */
	public abstract class Renderer : GLib.Object
	{
		public Gtk.Widget widget { get; construct; }
		
		[CCode (notify = false)]
		public int64 frame_time { get; private set; }
		
		uint timer_id = 0U;
		ulong widget_realize_handler_id = 0UL;
		bool is_updating = false;
		bool is_renderer_cleaned_up = false;
		
		/**
		 * Creates a new animation renderer.
		 */
		protected Renderer (Gtk.Widget widget)
		{
			Object (widget : widget);
		}
		
		construct
		{
			timer_id = widget.add_tick_callback ((Gtk.TickCallback) draw_timeout);
			widget_realize_handler_id = widget.realize.connect (on_widget_realize);
		}
		
		public virtual void cleanup ()
		{
			if (is_renderer_cleaned_up)
				return;
			is_renderer_cleaned_up = true;

			if (widget != null) {
				if (is_updating) {
					unowned Gdk.FrameClock? frame_clock = widget.get_frame_clock ();
					if (frame_clock != null)
						frame_clock.end_updating ();
					is_updating = false;
				}
				if (timer_id > 0U) {
					widget.remove_tick_callback (timer_id);
					timer_id = 0U;
				}
				if (widget_realize_handler_id > 0UL) {
					widget.disconnect (widget_realize_handler_id);
					widget_realize_handler_id = 0UL;
				}
			} else {
				is_updating = false;
				timer_id = 0U;
				widget_realize_handler_id = 0UL;
			}
		}

		~Renderer ()
		{
			cleanup ();
		}
		
		/**
		 * Determines if animation should continue.
		 *
		 * @param frame_time the current time for this frame's render
		 * @return if another animation frame is needed
		 */
		protected abstract bool animation_needed (int64 frame_time);
		
		/**
		 * Preparations which are not requiring a drawing context yet.
		 *
		 * @param frame_time the current time for this frame's render
		 */
		protected abstract void initialize_frame (int64 frame_time);
		
		/**
		 * Draws onto a context.
		 *
		 * @param cr the context to use for drawing
		 */
		public abstract void draw (Cairo.Context cr, int64 frame_time);
		
		/**
		 * Force an immediate update of the frame_time property.
		 */
		protected void force_frame_time_update ()
		{
			frame_time = GLib.get_monotonic_time ();
		}
		
		protected virtual bool can_skip_draw (int64 frame_time)
		{
			return false;
		}

		/**
		 * Request re-drawing.
		 */
		public void animated_draw ()
		{
			if (is_updating || !widget.get_realized ())
				return;
			
			force_frame_time_update ();
			initialize_frame (frame_time);
			
			if (can_skip_draw (frame_time))
				return;

			widget.queue_draw ();
			
			if (!animation_needed (frame_time)) {
				animation_finished ();
				return;
			}

			unowned Gdk.FrameClock? frame_clock = widget.get_frame_clock ();
			if (frame_clock != null) {
				frame_clock.begin_updating ();
				is_updating = true;
			}
		}
		
		protected virtual void animation_finished ()
		{
		}

		[CCode (instance_pos = -1)]
		bool draw_timeout (Gtk.Widget widget, Gdk.FrameClock frame_clock)
		{
			if (!is_updating)
				return true;

			frame_time = GLib.get_monotonic_time ();
			initialize_frame (frame_time);
			widget.queue_draw ();
			
			if (animation_needed (frame_time))
				return true;
			
			frame_clock.end_updating ();
			is_updating = false;
			animation_finished ();
			return true;
		}
		
		[CCode (instance_pos = -1)]
		void on_widget_realize (Gtk.Widget widget)
		{
			force_frame_time_update ();
			initialize_frame (frame_time);
			
			if (widget_realize_handler_id > 0UL) {
				widget.disconnect (widget_realize_handler_id);
				widget_realize_handler_id = 0UL;
			}
		}
		
	}
}
