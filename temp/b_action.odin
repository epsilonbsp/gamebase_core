package temp

import platform "../platform"

Action :: enum {
    Base,
    Hover,
    Active,
}

Action_Color :: struct {
    base: u32,
    hover: u32,
    active: u32,
}

is_rect_mouse_over :: proc(position: [2]f32, size: [2]f32) -> bool {
    mouse_position := get_mouse_position()

    return mouse_position.x >= position.x && mouse_position.x <= position.x + size.x &&
           mouse_position.y <= position.y && mouse_position.y >= position.y - size.y
}

get_rect_action :: proc(position: [2]f32, size: [2]f32) -> Action {
    is_hovered := is_rect_mouse_over(position, size)
    is_active := is_hovered && platform.is_button_held(._1)

    if is_active {
        return .Active
    }

    if is_hovered {
        return .Hover
    }

    return .Base
}

was_action_pressed :: proc(action_state: Action) -> bool {
    return action_state != .Base && was_button_pressed(._1)
}

was_action_released :: proc(action_state: Action) -> bool {
    return action_state != .Base && was_button_released(._1)
}

make_action_color :: proc(default: u32) -> Action_Color {
    return {
        base = default,
        hover = default,
        active = default,
    }
}

get_action_color :: proc(action: Action, action_color: Action_Color) -> u32 {
    switch action {
    case .Base:
        return action_color.base
    case .Hover:
        return action_color.hover
    case .Active:
        return action_color.active
    }

    return action_color.base
}
