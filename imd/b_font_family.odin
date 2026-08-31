package imd

Font_Weight :: enum {
    Light,
    Regular,
    Regular_Italic,
    Medium,
    Bold,
}

Font_Family :: struct {
    fonts: [Font_Weight]Font,
}

load_font_family :: proc(family: ^Font_Family, specs: [Font_Weight]Font, images: [Font_Weight]Image) -> bool {
    ATLAS_SIZE :: 2048

    atlas_image := create_image(ATLAS_SIZE, ATLAS_SIZE)
    defer delete_image(atlas_image)

    shelf_packer: Shelf_Packer
    init_shelf_packer(&shelf_packer, ATLAS_SIZE, ATLAS_SIZE)

    for weight in Font_Weight {
        family.fonts[weight] = specs[weight]
    }

    for weight in Font_Weight {
        font := &family.fonts[weight]
        image := images[weight]

        rect, ok := pack_shelf_rect(&shelf_packer, image.width, image.height)

        if !ok {
            return false
        }

        blit_image(&atlas_image, image, rect.x, rect.y)

        for &glyph in font.glyphs {
            if !glyph.has_shape {
                continue
            }

            glyph.uv.left = (f32(rect.x) + glyph.uv.left * f32(font.width)) / f32(atlas_image.width)
            glyph.uv.right = (f32(rect.x) + glyph.uv.right * f32(font.width)) / f32(atlas_image.width)
            glyph.uv.top = (f32(rect.y) + glyph.uv.top * f32(font.height)) / f32(atlas_image.height)
            glyph.uv.bottom = (f32(rect.y) + glyph.uv.bottom * f32(font.height)) / f32(atlas_image.height)
        }
    }

    atlas_sprite := create_sprite_from_bytes(atlas_image.width, atlas_image.height, atlas_image.data)

    for &font in family.fonts {
        font.width = ATLAS_SIZE
        font.height = ATLAS_SIZE
        font.texture = atlas_sprite.texture
    }

    return true
}

unload_font_family :: proc(family: ^Font_Family) {
    for &font in family.fonts {
        unload_font(&font)
    }
}

get_font_family_font :: proc(font_family: ^Font_Family, font_weigth: Font_Weight) -> ^Font {
    return &font_family.fonts[font_weigth]
}
