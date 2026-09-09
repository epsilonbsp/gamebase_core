package temp

text :: proc(text: string) {
    advance_layout()

    text_info := get_text_info(text, style.text)

    position, size := position_layout(text_info.size)

    align_x(&position, .Center, size.x, text_info.size.x)
    align_y(&position, .Center, size.y, text_info.size.y)

    draw_text(position, text, style.text, style.text_color, text_info)
}
