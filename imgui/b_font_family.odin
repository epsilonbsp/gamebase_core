package imgui

import imd "../imd"

Font_Family :: struct {
    light: imd.Font,
    regular: imd.Font,
    regular_italic: imd.Font,
    medium: imd.Font,
    bold: imd.Font,
}

Font_Weight :: enum {
    Light,
    Regular,
    Regular_Italic,
    Medium,
    Bold,
}

get_default_font_family :: proc() -> Font_Family {
    return {
        light = imd.get_base_font(.Light)^,
        regular = imd.get_base_font(.Regular)^,
        regular_italic = imd.get_base_font(.Regular_Italic)^,
        medium = imd.get_base_font(.Medium)^,
        bold = imd.get_base_font(.Bold)^,
    }
}

font_family: Font_Family

init_font_family :: proc() {
    font_family = get_default_font_family()
}

get_font :: proc(font_weigth: Font_Weight) -> ^imd.Font {
    switch font_weigth {
    case .Light:
        return &font_family.light
    case .Regular:
        return &font_family.regular
    case .Regular_Italic:
        return &font_family.regular_italic
    case .Medium:
        return &font_family.medium
    case .Bold:
        return &font_family.bold
    case:
        return &font_family.regular
    }
}
