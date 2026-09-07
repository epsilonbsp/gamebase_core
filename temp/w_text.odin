package temp

text :: proc(text: string) {
    advance_layout()

    text_info := get_text_info(text, style.text)

    draw_text(position_layout(text_info.size), text, style.text, style.text_color, text_info)
}
