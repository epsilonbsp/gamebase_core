package temp

text :: proc(text: string) {
    advance_layout()

    // Text
    text_info := get_text_info(text, style.text)
    text_position: [2]f32

    // Layout
    position, size := position_layout(text_info.size)

    align_x(&text_position, .Center, size.x, text_info.size.x)
    align_y(&text_position, .Center, size.y, text_info.size.y)

    // Draw
    draw_text(position + text_position, text, style.text, style.text_color, text_info)
}
