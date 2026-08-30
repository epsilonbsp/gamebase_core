package imgui

import imd "../imd"

get_text_info :: proc(text: string, text_style: Text_Style) -> imd.Text_Info {
    font := get_font(text_style.font_weight)

    return imd.get_text_info(text, font, text_style.font_size, text_style.line_height)
}

draw_text :: proc(position: [2]f32, text: string, text_style: Text_Style, color: u32, text_info: imd.Text_Info = {}) -> imd.Text_Info {
    font := get_font(text_style.font_weight)
    text_info := text_info != {} ? text_info : get_text_info(text, text_style)

    imd.draw_2d_text_tl(position, text, font, text_style.font_size, text_style.line_height, color, text_info)

    return text_info
}
