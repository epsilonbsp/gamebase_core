package imgui

text :: proc(text: string) {
    advance_cursor()

    text_info := draw_text(get_cursor(), text, style.text, style.text_color)

    set_prev_size(text_info.size)
}
