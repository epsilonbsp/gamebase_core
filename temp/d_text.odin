package temp

import imd "../imd"

draw_text :: proc(position: [2]f32, text: string, typography: Typography, color: u32, text_info: imd.Text_Info = {}, max_x: f32 = 1e30) -> imd.Text_Info {
    font := get_font(typography.font_weight)
    text_info := text_info != {} ? text_info : get_text_info(text, typography)

    imd.draw_2d_text_tl(position, text, font, typography.font_size, typography.line_height, color, text_info, max_x)

    return text_info
}
