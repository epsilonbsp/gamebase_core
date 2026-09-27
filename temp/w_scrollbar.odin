package temp

import imd "../imd"

Scrollbar_Axis :: enum u8 {
    X,
    Y,
}

Scrollbar_Placement :: enum u8 {
    Start,
    End,
}

scrollbar_state: struct {
    is_active: [2]bool,
    offset: [2]f32,
}

get_scrollbar_position :: proc($axis: Scrollbar_Axis, $placement: Scrollbar_Placement, size: f32, box_size: [2]f32, box_position: [2]f32) -> (position: [2]f32) {
    when axis == .X && placement == .End {
        position.y = -box_size.y + size
    } else when axis == .Y && placement == .End {
        position.x = box_size.x - size
    }

    position += box_position

    return
}

get_scrollbar_size :: proc($axis: Scrollbar_Axis, size: f32, box_size: [2]f32) -> [2]f32 {
    when axis == .X {
        return {box_size.x, size}
    } else when axis == .Y {
        return {size, box_size.y}
    }
}

scrollbar_axis :: proc($axis: Scrollbar_Axis, $placement: Scrollbar_Placement) {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    if !block_state_ok {
        return
    }

    inner_size := get_block_inner_size(block)
    content_size := block_state.content_size

    is_overflow_x := block.overflow_x == .Scroll && content_size.x > inner_size.x
    is_overflow_y := block.overflow_y == .Scroll && content_size.y > inner_size.y

    padding_position := get_block_padding_position(block)
    padding_size := get_block_padding_size(block)
    scrollbar_position := get_scrollbar_position(axis, placement, style.scrollbar_size, padding_size, padding_position)
    scrollbar_size := get_scrollbar_size(axis, style.scrollbar_size, padding_size)

    imd.draw_2d_rect_tl(scrollbar_position, scrollbar_size, 0x00ff00ff)
}

scrollbar :: proc() {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    if block_state_ok {
        inner_position := get_block_inner_position(block)
        inner_size := get_block_inner_size(block)
        content_size := block_state.content_size

        is_overflow := [2]bool{
            block.overflow_x == .Scroll && content_size.x > inner_size.x,
            block.overflow_y == .Scroll && content_size.y > inner_size.y,
        }
        is_overflow_both := is_overflow.x && is_overflow.y

        if is_overflow.x {
            block.padding.bottom += style.scrollbar_size
        }

        if is_overflow.y {
            block.padding.right += style.scrollbar_size
        }

        inner_size = get_block_inner_size(block)

        if is_overflow.x {
            scroll_offset := block_state.scroll_offset.x
            scroll_offset_max := content_size.x - inner_size.x

            scrollbar_position := block.position + {block.border.left, -block.size.y + block.border.bottom + style.scrollbar_size}
            scrollbar_size := [2]f32{block.size.x - block.border.left - block.border.right, style.scrollbar_size}

            if is_overflow_both {
                scrollbar_size.x -= style.scrollbar_size
            }

            track_position := scrollbar_position + {style.scrollbar_padding, -style.scrollbar_padding}
            track_size := scrollbar_size - style.scrollbar_padding * 2

            thumb_length := track_size.x * (inner_size.x / content_size.x)
            thumb_height := track_size.y

            thumb_position := track_position + {scroll_offset / scroll_offset_max * (track_size.x - thumb_length), 0}
            thumb_size := [2]f32{thumb_length, thumb_height}

            is_hover := is_box_mouse_over(thumb_position, thumb_size)
            is_active := scrollbar_state.is_active.x
            action := make_action(is_hover, is_active)

            if is_hover && was_drag_started(.Zero) {
                scrollbar_state.is_active.x = true
                scrollbar_state.offset.x = scroll_offset
            }

            if scrollbar_state.is_active.x {
                delta := get_drag_delta(.Zero).x * (scroll_offset_max / (track_size.x - thumb_length))

                block_state.scroll_offset.x = clamp(scrollbar_state.offset.x + delta, 0, content_size.x - inner_size.x)
            }

            if was_drag_ended(.Zero) {
                scrollbar_state.is_active.x = false
                scrollbar_state.offset.x = 0
            }


            imd.draw_2d_rect_tl(scrollbar_position, scrollbar_size, style.scrollbar_color)
            imd.draw_2d_rect_tl(thumb_position, thumb_size, get_action_color(action, style.thumb_color))
        }

        if is_overflow.y {
            scroll_offset := block_state.scroll_offset.y
            scroll_offset_max := content_size.y - inner_size.y

            scrollbar_position := block.position + {block.size.x - block.border.right - style.scrollbar_size, -block.border.top}
            scrollbar_size := [2]f32{style.scrollbar_size, block.size.y - block.border.top - block.border.bottom}

            if is_overflow_both {
                scrollbar_size.y -= style.scrollbar_size
            }

            track_position := scrollbar_position + {style.scrollbar_padding, -style.scrollbar_padding}
            track_size := scrollbar_size - style.scrollbar_padding * 2

            thumb_width := track_size.x
            thumb_length := track_size.y * (inner_size.y / content_size.y)

            thumb_position := track_position + {0, scroll_offset / scroll_offset_max * (track_size.y - thumb_length)}
            thumb_size := [2]f32{thumb_width, thumb_length}

            if is_box_mouse_over(thumb_position, thumb_size) && was_drag_started(.Zero) {
                scrollbar_state.is_active.y = true
                scrollbar_state.offset.y = scroll_offset
            }

            if is_box_mouse_over(inner_position, inner_size) && io.wheel_delta.y != 0 {
                delta := io.wheel_delta.y * 10

                block_state.scroll_offset.y = clamp(block_state.scroll_offset.y + delta, -content_size.y + inner_size.y, 0)
            }

            if scrollbar_state.is_active.y {
                delta := get_drag_delta(.Zero).y * (scroll_offset_max / (track_size.y - thumb_length))

                block_state.scroll_offset.y = clamp(scrollbar_state.offset.y + delta, -content_size.y + inner_size.y, 0)
            }

            if was_drag_ended(.Zero) {
                scrollbar_state.is_active.y = false
                scrollbar_state.offset.y = 0
            }

            is_hover := is_box_mouse_over(thumb_position, thumb_size)
            is_active := scrollbar_state.is_active.y
            action := make_action(is_hover, is_active)

            imd.draw_2d_rect_tl(scrollbar_position, scrollbar_size, style.scrollbar_color)
            imd.draw_2d_rect_tl(thumb_position, thumb_size, get_action_color(action, style.thumb_color))
        }
    }
}
