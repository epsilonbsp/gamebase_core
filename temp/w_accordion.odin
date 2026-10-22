package temp

import imd "../imd"

// Full width header with a chevron that toggles open state of id
collapsible :: proc(
    id: u32,
    label: string,
    padding: Inset,
    color: Action_Color,
    icon_scale: f32,
    text: Typography,
    text_color: u32,
    is_default_open: bool,
) -> bool {
    advance_layout()

    // Text
    text_info := get_text_info(label, text)
    text_size := text_info.size

    // Icon
    icon_size := text_size.y * icon_scale
    icon_position: [2]f32

    // Layout
    content_size := [2]f32{icon_size * 2 + text_size.x, text_size.y}
    outer_size := get_box_outer_size(content_size, padding)
    outer_size.x = max(outer_size.x, get_block_inner_size(get_block_pointer()).x)

    position, size := position_layout(outer_size)
    inner_position := get_box_inner_position(position, padding)
    inner_size := get_box_inner_size(size, padding)

    text_position := [2]f32{icon_size * 2, 0}

    align_y(&icon_position, .Center, inner_size.y, icon_size)
    align_y(&text_position, .Center, inner_size.y, text_size.y)

    // State
    interaction := interact(id, position, size)
    is_open := get_open_state(id, is_default_open)

    if interaction.was_clicked {
        is_open = !is_open

        set_open_state(id, is_open)
    }

    // Draw
    imd.draw_2d_rect_tl(position, size, get_action_color(interaction.action, color))
    draw_chevron(inner_position + get_box_center(icon_position, icon_size), icon_size, is_open ? .Down : .Right, text_color)
    draw_text(inner_position + text_position, label, text, text_color, text_info)

    return is_open
}

accordion :: proc(label: string, is_default_open: bool = true) -> bool {
    return collapsible(
        get_id(label),
        get_label_text(label),
        style.accordion_padding,
        style.accordion_color,
        style.accordion_icon_scale,
        style.accordion_text,
        style.accordion_text_color,
        is_default_open,
    )
}
