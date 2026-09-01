package imgui

import imd "../imd"

button :: proc(label: string) -> bool {
    advance_cursor()

    cursor := get_cursor()

    text_info := get_text_info(label, style.button_text)

    size, action_state := draw_box(cursor, text_info.size, style.button_box_color, .Content, style.button_padding, {}, {})

    draw_text(get_rect_content_position(cursor, style.button_padding), label, style.button_text, get_action_color(action_state, style.button_text_color), text_info)

    set_prev_size(size)

    return action_state != .None && was_button_released(._1)
}
