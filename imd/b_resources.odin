package imd

resources: struct {
    font_family: Font_Family,
}

init_resources :: proc() {
    load_default_font_family(&resources.font_family)
}

destroy_resources :: proc() {
    unload_font_family(&resources.font_family)
}

load_default_font_family :: proc(family: ^Font_Family) -> bool {
    specs: [Font_Weight]Font
    images: [Font_Weight]Image

    specs[.Light], _ = load_font_spec_from_bytes(#load("assets/fonts/light.json"))
    images[.Light], _ = load_png_image_from_bytes(#load("assets/fonts/light.png"))

    specs[.Regular], _ = load_font_spec_from_bytes(#load("assets/fonts/regular.json"))
    images[.Regular], _ = load_png_image_from_bytes(#load("assets/fonts/regular.png"))

    specs[.Regular_Italic], _ = load_font_spec_from_bytes(#load("assets/fonts/regular_italic.json"))
    images[.Regular_Italic], _ = load_png_image_from_bytes(#load("assets/fonts/regular_italic.png"))

    specs[.Medium], _ = load_font_spec_from_bytes(#load("assets/fonts/medium.json"))
    images[.Medium], _ = load_png_image_from_bytes(#load("assets/fonts/medium.png"))

    specs[.Bold], _ = load_font_spec_from_bytes(#load("assets/fonts/bold.json"))
    images[.Bold], _ = load_png_image_from_bytes(#load("assets/fonts/bold.png"))

    defer for image in images {
        delete_image(image)
    }

    return load_font_family(family, specs, images)
}

get_default_font_family :: proc() -> ^Font_Family {
    return &resources.font_family
}

get_default_font :: proc(weight: Font_Weight) -> ^Font {
    return get_font_family_font(&resources.font_family, weight)
}
