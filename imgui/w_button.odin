package imgui

import imd "../imd"

button :: proc(label: string) -> bool {
    advance_cursor()

    cursor := get_cursor()

    font := get_font(style.button_text.font_weight)
    text_info := imd.get_text_info(label, font, style.button_text.font_size, style.button_text.line_height)
    button_size := get_rect_box_size(text_info.size, style.button_padding)
    text_position := get_rect_content_position(cursor, style.button_padding)

    action_state := get_rect_action_state(cursor, button_size)

    box_color := get_action_color(action_state, style.button_box_color)
    text_color := get_action_color(action_state, style.button_text_color)

    imd.draw_2d_rect_tl(cursor, button_size, box_color)
    imd.draw_2d_text_tl(text_position, label, font, style.button_text.font_size, style.button_text.line_height, text_color, text_info)

    set_prev_size(button_size)

    return action_state != .None && was_button_released(._1)
}
