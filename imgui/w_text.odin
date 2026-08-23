package imgui

import imd "../imd"

text :: proc(text: string) {
    box := get_box()
    font := get_font(style.text.font_weight)
    text_info := imd.get_text_info(text, font, style.text.font_size, style.text.line_height)

    imd.draw_2d_text_tl(box.cursor, text, font, style.text.font_size, style.text.line_height, style.text_color, text_info)

    advance_cursor(text_info.size)
}
