package imd

import renderer "../renderer"

import "core:encoding/json"
import "core:fmt"

FONT_LATIN_START :: 32
FONT_LATIN_END :: 255
FONT_LATIN_COUNT :: FONT_LATIN_END - FONT_LATIN_START + 1

FONT_CYRILLIC_START :: 0x400
FONT_CYRILLIC_END :: 0x4FF

Glyph :: struct {
    unicode: i32,
    advance: f32,
    has_shape: bool,
    plane: Bounds,
    uv: Bounds,
}

Font :: struct {
    distance_range: f32,
    distance_range_middle: f32,
    size: f32,
    width: i32,
    height: i32,

    em_size: f32,
    line_height: f32,
    ascender: f32,
    descender: f32,
    underline_y: f32,
    underline_thickness: f32,

    glyphs: [dynamic]Glyph,

    texture: renderer.Texture_Handle,
}

get_glyph_index :: proc(unicode: i32) -> (int, bool) {
    if unicode >= FONT_LATIN_START && unicode <= FONT_LATIN_END {
        return int(unicode - FONT_LATIN_START), true
    }

    if unicode >= FONT_CYRILLIC_START && unicode <= FONT_CYRILLIC_END {
        return int(FONT_LATIN_COUNT + (unicode - FONT_CYRILLIC_START)), true
    }

    return 0, false
}

load_font_spec_from_bytes :: proc(json_data: []u8) -> (font: Font, ok: bool) {
    Atlas_Json :: struct {
        type: string,
        distanceRange: f32,
        distanceRangeMiddle: f32,
        size: f32,
        width: i32,
        height: i32,
    }

    Metrics_Json :: struct {
        emSize: f32,
        lineHeight: f32,
        ascender: f32,
        descender: f32,
        underlineY: f32,
        underlineThickness: f32,
    }

    Bounds_Json :: struct {
        left: f32,
        bottom: f32,
        right: f32,
        top: f32,
    }

    Glyph_Json :: struct {
        unicode: i32,
        advance: f32,
        planeBounds: Bounds_Json,
        atlasBounds: Bounds_Json,
    }

    Font_Json :: struct {
        atlas: Atlas_Json,
        metrics: Metrics_Json,
        glyphs: []Glyph_Json,
    }

    font_json: Font_Json
    font_err := json.unmarshal(json_data, &font_json)

    if font_err != nil {
        return
    }

    defer delete(font_json.glyphs)

    if font_json.atlas.type != "mtsdf" {
        fmt.println("ERROR: Failed to load font, only mtsdf font type is supported")

        return
    }

    font.distance_range = font_json.atlas.distanceRange
    font.distance_range_middle = font_json.atlas.distanceRangeMiddle
    font.size = font_json.atlas.size
    font.width = font_json.atlas.width
    font.height = font_json.atlas.height

    font.em_size = font_json.metrics.emSize
    font.line_height = font_json.metrics.lineHeight
    font.ascender = font_json.metrics.ascender
    font.descender = font_json.metrics.descender
    font.underline_y = font_json.metrics.underlineY
    font.underline_thickness = font_json.metrics.underlineThickness

    glyph_index_max := -1

    for glyph_json in font_json.glyphs {
        glyph_index, glyph_ok := get_glyph_index(glyph_json.unicode)

        if glyph_ok && glyph_index > glyph_index_max {
            glyph_index_max = glyph_index
        }
    }

    resize(&font.glyphs, glyph_index_max + 1)

    for glyph_json in font_json.glyphs {
        glyph_index, glyph_ok := get_glyph_index(glyph_json.unicode)

        if !glyph_ok {
            continue
        }

        glyph: Glyph
        glyph.unicode = glyph_json.unicode
        glyph.advance = glyph_json.advance

        if glyph_json.atlasBounds.right > 0 {
            glyph.has_shape = true

            glyph.plane.left = glyph_json.planeBounds.left
            glyph.plane.right = glyph_json.planeBounds.right
            glyph.plane.top = glyph_json.planeBounds.top
            glyph.plane.bottom = glyph_json.planeBounds.bottom

            glyph.uv.left = glyph_json.atlasBounds.left / f32(font.width)
            glyph.uv.right = glyph_json.atlasBounds.right / f32(font.width)
            glyph.uv.top = 1.0 - glyph_json.atlasBounds.top / f32(font.height)
            glyph.uv.bottom = 1.0 - glyph_json.atlasBounds.bottom / f32(font.height)
        }

        font.glyphs[glyph_index] = glyph
    }

    ok = true

    return
}

load_font_atlas_from_bytes :: proc(png_data: []u8) -> (sprite: Sprite, ok: bool) {
    return load_sprite_from_png_bytes(png_data)
}

load_font_from_bytes :: proc(json_data: []u8, png_data: []u8) -> (font: Font, ok: bool) {
    font, ok = load_font_spec_from_bytes(json_data)

    if !ok {
        return
    }

    sprite: Sprite
    sprite, ok = load_font_atlas_from_bytes(png_data)

    if !ok {
        delete(font.glyphs)
        font = {}

        return
    }

    font.texture = sprite.texture

    return
}

unload_font :: proc(font: ^Font) {
    delete(font.glyphs)
    renderer.delete_texture(font.texture)
}

get_font_glyph :: proc(spec: ^Font, unicode: i32) -> (Glyph, bool) {
    glyph_index, glyph_ok := get_glyph_index(unicode)

    if !glyph_ok {
        return {}, false
    }

    glyph := spec.glyphs[glyph_index]

    if glyph.unicode == 0 {
        return {}, false
    }

    return glyph, true
}
