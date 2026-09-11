package temp

import imd "../imd"

scrollbar_state: struct {
    is_dragging: [2]bool,
    scroll_offset: [2]f32,
}

scrollbar :: proc(scrollbar_size: f32) {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    if block_state_ok {
        inner_size := get_block_inner_size(block)
        content_size := block_state.content_size

        is_overflow := [2]bool{
            block.overflow_x == .Scroll && content_size.x > inner_size.x,
            block.overflow_y == .Scroll && content_size.y > inner_size.y,
        }
        is_overflow_both := is_overflow.x && is_overflow.y

        if is_overflow.x {
            block.padding.bottom += scrollbar_size

            scroll_offset := block_state.scroll_offset.x
            scroll_offset_max := content_size.x - inner_size.x

            track_position := block.position + {block.border.left, -block.size.y + block.border.bottom + scrollbar_size}
            track_size := [2]f32{block.size.x - block.border.left - block.border.right, scrollbar_size}

            if is_overflow_both {
                track_size.x -= scrollbar_size
            }

            thumb_length := track_size.x * (inner_size.x / content_size.x)

            thumb_position := track_position + {scroll_offset / scroll_offset_max * (track_size.x - thumb_length), 0}
            thumb_size := [2]f32{thumb_length, scrollbar_size}

            if is_box_mouse_over(thumb_position, thumb_size) && was_drag_started(.Zero) {
                scrollbar_state.is_dragging.x = true
                scrollbar_state.scroll_offset.x = scroll_offset
            }

            if scrollbar_state.is_dragging.x {
                delta := get_drag_delta(.Zero).x * (scroll_offset_max / (track_size.x - thumb_length))

                block_state.scroll_offset.x = clamp(scrollbar_state.scroll_offset.x + delta, 0, content_size.x - inner_size.x)
            }

            if was_drag_ended(.Zero) {
                scrollbar_state.is_dragging.x = false
                scrollbar_state.scroll_offset.x = 0
            }

            imd.draw_2d_rect_tl(track_position, track_size, 0x000000ff)
            imd.draw_2d_rect_tl(thumb_position, thumb_size, 0xff0000ff)
        }

        if is_overflow.y {
            block.padding.right += scrollbar_size

            scroll_offset := block_state.scroll_offset.y
            scroll_offset_max := content_size.y - inner_size.y

            track_position := block.position + {block.size.x - block.border.right - scrollbar_size, -block.border.top}
            track_size := [2]f32{scrollbar_size, block.size.y - block.border.top - block.border.bottom}

            if is_overflow_both {
                track_size.y -= scrollbar_size
            }

            thumb_length := track_size.y * (inner_size.y / content_size.y)

            thumb_position := track_position + {0, scroll_offset / scroll_offset_max * (track_size.y - thumb_length)}
            thumb_size := [2]f32{scrollbar_size, thumb_length}

            if is_box_mouse_over(thumb_position, thumb_size) && was_drag_started(.Zero) {
                scrollbar_state.is_dragging.y = true
                scrollbar_state.scroll_offset.y = scroll_offset
            }

            if scrollbar_state.is_dragging.y {
                delta := get_drag_delta(.Zero).y * (scroll_offset_max / (track_size.y - thumb_length))

                block_state.scroll_offset.y = clamp(scrollbar_state.scroll_offset.y + delta, -content_size.y + inner_size.y, 0)
            }

            if was_drag_ended(.Zero) {
                scrollbar_state.is_dragging.y = false
                scrollbar_state.scroll_offset.y = 0
            }

            imd.draw_2d_rect_tl(track_position, track_size, 0x000000ff)
            imd.draw_2d_rect_tl(thumb_position, thumb_size, 0xff0000ff)
        }
    }
}
