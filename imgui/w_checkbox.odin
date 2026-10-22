package temp

import imd "../imd"

checkbox :: proc(label: string, value: ^bool) -> bool {
    advance_layout()

    id := get_id(label)
    label_text := get_label_text(label)

    cursor: Cursor

    // Checkbox
    checkbox_position := cursor.position
    checkbox_size := style.checkbox_size

    advance_cursor(&cursor, .Horizontal, checkbox_size, style.checkbox_gap)

    text_info := get_text_info(label_text, style.checkbox_text)
    text_position := cursor.position
    text_size := text_info.size

    // Text
    advance_cursor(&cursor, .Horizontal, text_size)

    // Layout
    content_size := cursor.total_size
    position, size := position_layout(content_size)

    align_y(&checkbox_position, .Center, size.y, checkbox_size)
    align_y(&text_position, .Center, size.y, text_size.y)

    // State
    interaction := interact(id, position, size)
    action := interaction.action

    if interaction.was_clicked {
        value^ = !value^
    }

    // Draw
    draw_border_box(
        position + checkbox_position,
        checkbox_size,
        get_action_color(action, style.checkbox_color),
        make_inset(all = style.checkbox_border),
        get_action_color(action, style.checkbox_border_color),
    )

    if value^ {
        imd.draw_2d_rect(position + get_box_center(checkbox_position, checkbox_size), style.checkbox_check_size, get_action_color(action, style.checkbox_check_color))
    }

    draw_text(
        position + text_position,
        label_text,
        style.checkbox_text,
        style.checkbox_text_color,
        text_info,
    )

    return value^
}

radio :: proc(label: string, value: ^i32, option: i32) -> bool {
    advance_layout()

    id := get_id(label)
    label_text := get_label_text(label)

    cursor: Cursor

    // Checkbox
    checkbox_position := cursor.position
    checkbox_size := style.checkbox_size

    advance_cursor(&cursor, .Horizontal, checkbox_size, style.checkbox_gap)

    text_info := get_text_info(label_text, style.checkbox_text)
    text_position := cursor.position
    text_size := text_info.size

    // Text
    advance_cursor(&cursor, .Horizontal, text_size)

    // Layout
    content_size := cursor.total_size
    position, size := position_layout(content_size)

    align_y(&checkbox_position, .Center, size.y, checkbox_size)
    align_y(&text_position, .Center, size.y, text_size.y)

    // State
    interaction := interact(id, position, size)
    action := interaction.action

    if interaction.was_clicked {
        value^ = option
    }

    // Draw
    draw_border_box_round(
        position + checkbox_position,
        checkbox_size,
        get_action_color(action, style.checkbox_color),
        make_inset(all = style.checkbox_border),
        get_action_color(action, style.checkbox_border_color),
        checkbox_size / 2,
    )

    if value^ == option {
        imd.draw_2d_circle(position + get_box_center(checkbox_position, checkbox_size), style.checkbox_check_size / 2, get_action_color(action, style.checkbox_check_color))
    }

    draw_text(
        position + text_position,
        label_text,
        style.checkbox_text,
        style.checkbox_text_color,
        text_info,
    )

    return value^ == option
}
