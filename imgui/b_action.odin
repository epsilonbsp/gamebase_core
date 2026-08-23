package imgui

import platform "../platform"

Action_State :: enum {
    None,
    Hover,
    Active,
}

get_rect_action_state :: proc(position: [2]f32, size: [2]f32) -> Action_State {
    is_hovered := is_rect_mouse_over(position, size)
    is_active := is_hovered && platform.is_button_held(._1)

    if is_active {
        return .Active
    }

    if is_hovered {
        return .Hover
    }

    return .None
}

get_rect_drag_action_state :: proc(position: [2]f32, size: [2]f32, id: rawptr) -> Action_State {
    hovered := is_rect_mouse_over(position, size)
    active := is_dragging(id)

    if active {
        return .Active
    } else if hovered {
        return .Hover
    }

    return .None
}
