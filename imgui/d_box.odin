package imgui

import imd "../imd"

Box_Sizing :: enum {
    Content,
    Border,
}

draw_box :: proc(
    position: [2]f32, size: [2]f32, color: Action_Color,
    sizing: Box_Sizing = .Content, padding: Inset = {},
    border: Inset = {}, border_color: Action_Color = {},
) -> (box_size: [2]f32, action_state: Action_State) {
    box_size = sizing == .Content ? get_rect_box_size(size, padding, border) : size
    action_state = get_rect_action_state(position, box_size)

    if border != {} {
        imd.draw_2d_rect_tl(position, box_size, get_action_color(action_state, border_color))
    }

    imd.draw_2d_rect_tl(
        get_rect_padding_position(position, border),
        get_rect_padding_space(box_size, border),
        get_action_color(action_state, color),
    )

    return
}
