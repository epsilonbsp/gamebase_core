package temp

import imd "../imd"
import platform "../platform"

Window_Edge :: enum u8 {
    Left,
    Right,
    Bottom,
    Top,
}

Window_Edges :: bit_set[Window_Edge]

Window_State :: struct {
    position: [2]f32,
    size: [2]f32,
    is_collapsed: bool,

    // Rect and edges at the moment dragging or resizing started
    start_position: [2]f32,
    start_size: [2]f32,
    resize_edges: Window_Edges,
}

get_window_state_pointer :: proc(id: u32, default_position: [2]f32, default_size: [2]f32) -> ^Window_State {
    if id not_in state.window_states {
        state.window_states[id] = {
            position = default_position,
            size = default_size,
        }
    }

    return &state.window_states[id]
}

get_window_head_height :: proc() -> f32 {
    return style.window_title_text.line_height
}

get_window_frame_size :: proc(window: ^Window_State) -> [2]f32 {
    if window.is_collapsed {
        return {window.size.x, get_window_head_height() + get_inset_size(style.window_border).y}
    }

    return window.size
}

// Edges within resize size of the mouse, measured both inside and outside of the window
get_window_resize_edges :: proc(position: [2]f32, size: [2]f32) -> (edges: Window_Edges) {
    resize_size := style.window_resize_size

    if !is_box_mouse_over(position + {-resize_size, resize_size}, size + resize_size * 2) {
        return
    }

    mouse_position := get_mouse_position()

    if mouse_position.x < position.x + resize_size {
        edges += {.Left}
    } else if mouse_position.x > position.x + size.x - resize_size {
        edges += {.Right}
    }

    if mouse_position.y > position.y - resize_size {
        edges += {.Top}
    } else if mouse_position.y < position.y - size.y + resize_size {
        edges += {.Bottom}
    }

    return
}

get_window_resize_cursor_type :: proc(edges: Window_Edges) -> platform.Cursor_Type {
    switch {
    case edges == {.Left, .Top}:
        return .Resize_LU
    case edges == {.Left, .Bottom}:
        return .Resize_LD
    case edges == {.Right, .Top}:
        return .Resize_RU
    case edges == {.Right, .Bottom}:
        return .Resize_RD
    case .Left in edges:
        return .Resize_L
    case .Right in edges:
        return .Resize_R
    case .Top in edges:
        return .Resize_U
    case .Bottom in edges:
        return .Resize_D
    }

    return .Default
}

// Opposite edges stay in place while resizing
resize_window :: proc(window: ^Window_State, delta: [2]f32) {
    min_size := [2]f32{style.window_min_size.x, max(style.window_min_size.y, get_window_head_height() + get_inset_size(style.window_border).y)}
    size := window.start_size

    if .Left in window.resize_edges {
        size.x -= delta.x
    } else if .Right in window.resize_edges {
        size.x += delta.x
    }

    if .Top in window.resize_edges {
        size.y += delta.y
    } else if .Bottom in window.resize_edges {
        size.y -= delta.y
    }

    window.size = {max(size.x, min_size.x), max(size.y, min_size.y)}
    window.position = window.start_position

    if .Left in window.resize_edges {
        window.position.x = window.start_position.x + window.start_size.x - window.size.x
    }

    if .Top in window.resize_edges {
        window.position.y = window.start_position.y - window.start_size.y + window.size.y
    }
}

// Keeps at least the head of the window on screen
clamp_window :: proc(window: ^Window_State) {
    viewport_size := platform.get_window_size_f32()
    head_height := get_window_head_height()

    window.position.x = clamp(window.position.x, head_height - window.size.x, viewport_size.x - head_height)
    window.position.y = clamp(window.position.y, head_height - viewport_size.y, 0)
}

// Always call end_window, content is only submitted when this returns true
begin_window :: proc(title: string, default_position: [2]f32, default_size: [2]f32) -> bool {
    id := get_id(title)
    window := get_window_state_pointer(id, default_position, default_size)

    begin_layer(make_layer(.Window, get_window_order(id)), id)
    push_id(id)

    head_height := get_window_head_height()
    head_position := window.position + get_inset_offset(style.window_border)
    head_size := [2]f32{window.size.x - get_inset_size(style.window_border).x, head_height}

    // Body takes hover so items of windows behind it do not react
    interact(id, window.position, get_window_frame_size(window))

    // Title
    title_interaction := interact(get_id("#title"), head_position, head_size)

    if title_interaction.was_pressed {
        window.start_position = window.position
    }

    if title_interaction.is_active {
        window.position = window.start_position + get_drag_delta(.Zero)

        set_cursor_type(.Move)
    }

    // Collapse
    collapse_interaction := interact(get_id("#collapse"), head_position, head_height)

    if collapse_interaction.was_clicked {
        window.is_collapsed = !window.is_collapsed
    }

    // Resize
    if !window.is_collapsed {
        resize_id := get_id("#resize")
        resize_edges := is_active_id(resize_id) ? window.resize_edges : get_window_resize_edges(window.position, window.size)

        if resize_edges != {} {
            resize_size := style.window_resize_size
            resize_interaction := interact(resize_id, window.position + {-resize_size, resize_size}, window.size + resize_size * 2)

            if resize_interaction.was_pressed {
                window.start_position = window.position
                window.start_size = window.size
                window.resize_edges = resize_edges
            }

            if resize_interaction.is_active {
                resize_window(window, get_drag_delta(.Zero))
            }

            if resize_interaction.is_hovered || resize_interaction.is_active {
                set_cursor_type(get_window_resize_cursor_type(resize_edges))
            }
        }
    }

    clamp_window(window)

    pop_id()

    // Layout
    head_position = window.position + get_inset_offset(style.window_border)
    head_size.x = window.size.x - get_inset_size(style.window_border).x

    title_text := get_label_text(title)
    title_info := get_text_info(title_text, style.window_title_text)
    title_position := [2]f32{head_height + style.window_title_padding, 0}

    align_y(&title_position, .Center, head_size.y, title_info.size.y)

    icon_size := head_height * style.window_collapse_icon_scale
    icon_position: [2]f32

    align_x(&icon_position, .Center, head_height, icon_size)
    align_y(&icon_position, .Center, head_height, icon_size)

    // Draw
    draw_border_box(window.position, get_window_frame_size(window), style.window_body_color, style.window_border, style.window_border_color.base)
    imd.draw_2d_rect_tl(head_position, head_size, get_action_color(title_interaction.action, style.window_head_color))
    draw_chevron(head_position + get_box_center(icon_position, icon_size), icon_size, window.is_collapsed ? .Right : .Down, style.window_title_color)
    draw_text(head_position + title_position, title_text, style.window_title_text, style.window_title_color, title_info, head_position.x + head_size.x)

    if window.is_collapsed {
        return false
    }

    // Content
    item_position(window.position)
    item_size(window.size)

    begin_block(
        padding = style.window_padding,
        border = style.window_border,
        cell_gap = 2,
        overflow_x = .Scroll,
        overflow_y = .Scroll,
        identifier = title,
        is_auto_wrap = true
    )

    block := get_block_pointer()
    block.border.top += head_height

    scrollbar()

    begin_block_content()

    return true
}

end_window :: proc() {
    if window, ok := state.window_states[get_layer_owner_id()]; ok && !window.is_collapsed {
        end_block()

        // Windows float, they do not take space in the parent layout
        layout.last_cell_size = {}
    }

    end_layer()
}
