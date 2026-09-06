package temp

import imd "../imd"

get_text_info :: proc(text: string, typography: Typography) -> imd.Text_Info {
    font := get_font(typography.font_weight)

    return imd.get_text_info(text, font, typography.font_size, typography.line_height)
}

draw_text :: proc(position: [2]f32, text: string, typography: Typography, color: u32, text_info: imd.Text_Info = {}) -> imd.Text_Info {
    font := get_font(typography.font_weight)
    text_info := text_info != {} ? text_info : get_text_info(text, typography)

    imd.draw_2d_text_tl(position, text, font, typography.font_size, typography.line_height, color, text_info)

    return text_info
}
