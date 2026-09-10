package temp

import imd "../imd"

button :: proc(label: string) -> bool {
    advance_layout()

    // Text
    text_info := get_text_info(label, style.button_text)
    text_position: [2]f32
    text_size := text_info.size

    // Layout
    content_size := text_size
    inset := style.button_padding
    position, size := position_layout(get_box_outer_size(content_size, inset))
    inner_position := get_box_inner_position(position, inset)
    inner_size := get_box_inner_size(size, inset)

    align_x(&text_position, .Center, inner_size.x, content_size.x)
    align_y(&text_position, .Center, inner_size.y, content_size.y)

    // State
    action := get_box_action(position, size)

    // Draw
    imd.draw_2d_rect_tl(position, size, get_action_color(action, style.button_color))
    draw_text(inner_position + text_position, label, style.button_text, style.button_text_color, text_info)

    return was_action_released(action)
}
