package temp

text :: proc(text: string) {
    advance_layout()

    text_info := get_text_info(text, style.text)
    position, size := position_layout(text_info.size)

    draw_text(position, text, style.text, style.text_color, text_info)
}
