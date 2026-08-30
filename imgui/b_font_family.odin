package imgui

import imd "../imd"

font_family: ^imd.Font_Family

init_font_family :: proc() {
    font_family = imd.get_default_font_family()
}

get_font :: proc(weight: imd.Font_Weight) -> ^imd.Font {
    return imd.get_font_family_font(font_family, weight)
}
