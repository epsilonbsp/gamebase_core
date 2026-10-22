package temp

import imd "../imd"

Typography :: struct {
    font_size: f32,
    line_height: f32,
    font_weight: imd.Font_Weight,
}

get_text_info :: proc(text: string, typography: Typography) -> imd.Text_Info {
    font := get_font(typography.font_weight)

    return imd.get_text_info(text, font, typography.font_size, typography.line_height)
}
