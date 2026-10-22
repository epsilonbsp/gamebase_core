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
    is_active: [Scrollbar_Axis]bool,
    offset: [Scrollbar_Axis]f32,
}

// Local space has both axes growing positive (right, down), world space is y-up
local_to_world :: proc(origin: [2]f32, local: [2]f32) -> [2]f32 {
    return origin + {local.x, -local.y}
}

scrollbar_axis :: proc(
    block: ^Block,
    block_state: ^Block_State,
    $axis: Scrollbar_Axis,
    placement: [Scrollbar_Axis]Scrollbar_Placement,
    is_overflow: [Scrollbar_Axis]bool,
) {
    I :: int(axis)
    J :: 1 - I
    OTHER :: Scrollbar_Axis(J)
    // Sign of scroll_offset relative to local space (y offset is negative when scrolled down)
    SIGN :: f32(1 - 2 * I)

    inner_size := get_block_inner_size(block)
    content_size := block_state.content_size
    padding_position := get_block_padding_position(block)
    padding_size := get_block_padding_size(block)
    size := style.scrollbar_size

    scroll_max := content_size[I] - inner_size[I]
    scroll := SIGN * block_state.scroll_offset[I]

    bar_position: [2]f32
    bar_size: [2]f32

    bar_position[J] = placement[axis] == .Start ? 0 : padding_size[J] - size
    bar_size[J] = size
    bar_size[I] = padding_size[I]

    // Leave the corner free for the other scrollbar
    if is_overflow[OTHER] {
        bar_size[I] -= size

        if placement[OTHER] == .Start {
            bar_position[I] = size
        }
    }

    track_position := bar_position + style.scrollbar_padding
    track_size := bar_size - style.scrollbar_padding * 2

    thumb_size: [2]f32
    thumb_size[I] = track_size[I] * (inner_size[I] / content_size[I])
    thumb_size[J] = track_size[J]
    thumb_free := track_size[I] - thumb_size[I]

    thumb_position := track_position
    thumb_position[I] += scroll / scroll_max * thumb_free

    world_bar_position := local_to_world(padding_position, bar_position)
    world_thumb_position := local_to_world(padding_position, thumb_position)

    is_hover := is_box_mouse_over(world_thumb_position, thumb_size)

    if is_hover && was_drag_started(.Zero) {
        scrollbar_state.is_active[axis] = true
        scrollbar_state.offset[axis] = scroll
    }

    if scrollbar_state.is_active[axis] {
        delta := SIGN * get_drag_delta(.Zero)[I] * (scroll_max / thumb_free)

        scroll = clamp(scrollbar_state.offset[axis] + delta, 0, scroll_max)
    } else if io.wheel_delta[I] != 0 && is_box_mouse_over(get_block_inner_position(block), inner_size) {
        scroll = clamp(scroll + SIGN * io.wheel_delta[I] * 10, 0, scroll_max)
    }

    if was_drag_ended(.Zero) {
        scrollbar_state.is_active[axis] = false
        scrollbar_state.offset[axis] = 0
    }

    block_state.scroll_offset[I] = SIGN * scroll

    action := make_action(is_hover, scrollbar_state.is_active[axis])

    imd.draw_2d_rect_tl(world_bar_position, bar_size, style.scrollbar_color)
    imd.draw_2d_rect_tl(world_thumb_position, thumb_size, get_action_color(action, style.thumb_color))
}

scrollbar :: proc(x_placement := Scrollbar_Placement.End, y_placement := Scrollbar_Placement.End) {
    block := get_block_pointer()
    block_state, block_state_ok := get_block_state_pointer(block.identifier)

    if !block_state_ok {
        return
    }

    inner_size := get_block_inner_size(block)
    content_size := block_state.content_size

    placement := [Scrollbar_Axis]Scrollbar_Placement{
        .X = x_placement,
        .Y = y_placement,
    }

    is_overflow := [Scrollbar_Axis]bool{
        .X = block.overflow_x == .Scroll && content_size.x > inner_size.x,
        .Y = block.overflow_y == .Scroll && content_size.y > inner_size.y,
    }

    // Reserve space for scrollbars so content does not go underneath them
    if is_overflow[.X] {
        switch placement[.X] {
        case .Start: block.padding.top += style.scrollbar_size
        case .End: block.padding.bottom += style.scrollbar_size
        }
    }

    if is_overflow[.Y] {
        switch placement[.Y] {
        case .Start: block.padding.left += style.scrollbar_size
        case .End: block.padding.right += style.scrollbar_size
        }
    }

    if is_overflow[.X] {
        scrollbar_axis(block, block_state, .X, placement, is_overflow)
    }

    if is_overflow[.Y] {
        scrollbar_axis(block, block_state, .Y, placement, is_overflow)
    }
}
