package temp

import imd "../imd"

button :: proc(label: string) -> bool {
    // Layout
    advance_layout()

    text_info := get_text_info(label, style.button_text)

    content_size := text_info.size
    inset := style.button_padding

    size := size_layout(get_box_outer_size(content_size, inset))
    position := position_layout(size)

    inner_size := get_box_inner_size(size, inset)
    inner_position := get_box_inner_position(position, inset)

    align_x(&inner_position, .Center, inner_size.x, content_size.x)
    align_y(&inner_position, .Center, inner_size.y, content_size.y)

    // Draw
    action := get_box_action(position, size)

    imd.draw_2d_rect_tl(position, size, get_action_color(action, style.button_color))
    draw_text(inner_position, label, style.button_text, get_action_color(action, style.button_text_color), text_info)

    return was_action_released(action)
}
