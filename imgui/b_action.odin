package temp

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

make_action :: proc(is_hovered: bool, is_active: bool) -> Action {
    if is_active {
        return .Active
    }

    if is_hovered {
        return .Hover
    }

    return .Base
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
    case:
        return action_color.base
    }
}
