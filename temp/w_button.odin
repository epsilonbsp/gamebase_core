package temp

import imd "../imd"

button :: proc(label: string) -> bool {
    advance_layout()

    text_info := get_text_info(label, style.button_text)
    inset := style.button_padding

    size := get_rect_outer_size(text_info.size, inset)
    position := position_layout(size)

    action := get_rect_action(position, size)

    imd.draw_2d_rect_tl(position, size, get_action_color(action, style.button_color))
    draw_text(get_rect_inner_position(position, inset), label, style.button_text, get_action_color(action, style.button_text_color), text_info)

    return was_action_released(action)
}
