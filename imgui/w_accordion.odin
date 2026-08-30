package imgui

import imd "../imd"

accordions: map[string]bool

accordion :: proc(title: string) -> bool {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()

    font := get_font(style.accordion_text.font_weight)
    text_info := imd.get_text_info(title, font, style.accordion_text.font_size, style.accordion_text.line_height)

    box_size := [2]f32{get_box_remaining_width(box^), text_info.size.y + style.accordion_padding.bottom + style.accordion_padding.top}
    icon_size := text_info.size.y * 0.5
    icon_center := cursor + {style.accordion_padding.left + icon_size / 2, -box_size.y / 2}
    text_position := icon_center + {icon_size, 0}

    action_state := get_rect_action_state(cursor, box_size)

    if title not_in accordions {
        accordions[title] = true
    }

    open := accordions[title]

    if action_state != .None && was_button_released(._1) {
        open = !open
        accordions[title] = open
    }

    box_color := get_action_color(action_state, style.accordion_box_color)
    text_color := get_action_color(action_state, style.accordion_text_color)

    imd.draw_2d_rect_tl(cursor, box_size, box_color)
    draw_chevron(icon_center, icon_size, open ? .Down : .Right, text_color)
    imd.draw_2d_text_ml(text_position, title, font, style.accordion_text.font_size, style.accordion_text.line_height, text_color, text_info)

    set_prev_size(box_size)

    return open
}
