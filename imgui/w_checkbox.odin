package imgui

import imd "../imd"

draw_checkbox :: proc(
    center: [2]f32, size: f32, border: f32, check_size: f32,
    box_color: Action_Color, border_color: Action_Color, check_color: Action_Color,
    action_state: Action_State, value: bool,
    is_round: bool = false,
) {
    box_color := get_action_color(action_state, box_color)
    border_color := get_action_color(action_state, border_color)
    check_color := get_action_color(action_state, check_color)

    if !is_round {
        imd.draw_2d_rect(center, size, border_color)
        imd.draw_2d_rect(center, get_rect_padding_space(size, make_inset(all = border)), box_color)

        if value {
            imd.draw_2d_rect(center, check_size, check_color)
        }
    } else {
        box_radius := size / 2
        check_radius := check_size / 2

        imd.draw_2d_circle(center, box_radius, border_color)
        imd.draw_2d_circle(center, box_radius - border, box_color)

        if value {
            imd.draw_2d_circle(center, check_radius, check_color)
        }
    }
}

checkbox :: proc(label: string, value: ^bool) -> bool {
    advance_cursor()

    cursor := get_cursor()

    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    checkbox_size := [2]f32{style.checkbox_size + style.label_gap + text_info.size.x, max(style.checkbox_size, text_info.size.y)}
    checkbox_box_position := cursor + {style.checkbox_size / 2, -checkbox_size.y / 2}

    action_state := get_rect_action_state(cursor, checkbox_size)

    draw_checkbox(
        checkbox_box_position, style.checkbox_size, style.checkbox_border, style.checkbox_check_size,
        style.checkbox_box_color, style.checkbox_border_color, style.checkbox_check_color,
        action_state, value^
    )

    if len(label) > 0 {
        label_position := cursor + {style.checkbox_size + style.label_gap, -checkbox_size.y / 2}

        imd.draw_2d_text_ml(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    set_prev_size(checkbox_size)

    changed := action_state != .None && was_button_released(._1)

    if changed {
        value^ = !value^
    }

    return changed
}

radio :: proc(label: string, value: ^int, option: int) -> bool {
    advance_cursor()

    cursor := get_cursor()

    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    radio_size := [2]f32{style.checkbox_size + style.label_gap + text_info.size.x, max(style.checkbox_size, text_info.size.y)}
    radio_box_position := cursor + {style.checkbox_size / 2, -radio_size.y / 2}

    action_state := get_rect_action_state(cursor, radio_size)
    selected := value^ == option

    draw_checkbox(
        radio_box_position, style.checkbox_size, style.checkbox_border, style.checkbox_check_size,
        style.checkbox_box_color, style.checkbox_border_color, style.checkbox_check_color,
        action_state, selected,
        true
    )

    if len(label) > 0 {
        label_position := cursor + {style.checkbox_size + style.label_gap, -radio_size.y / 2}

        imd.draw_2d_text_ml(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    set_prev_size(radio_size)

    changed := !selected && action_state != .None && was_button_released(._1)

    if changed {
        value^ = option
    }

    return changed
}
