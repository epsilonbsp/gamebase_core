package imd

import "core:image/png"

import renderer "../renderer"

Sprite :: struct {
    width: i32,
    height: i32,
    bounds: Bounds,
    texture: renderer.Texture_Handle,
}

create_sprite_from_bytes :: proc(width: i32, height: i32, data: []u8) -> (sprite: Sprite) {
    sprite.width = width
    sprite.height = height

    sprite.bounds = {
        left = 0,
        right = 1,
        bottom = 1,
        top = 0,
    }

    sprite.texture = renderer.create_texture()
    renderer.write_texture_data(sprite.texture, sprite.width, sprite.height, .RGBA8, data)

    return
}

delete_sprite :: proc(sprite: Sprite) {
    renderer.delete_texture(sprite.texture)
}

load_sprite_from_png_bytes :: proc(png_data: []u8) -> (sprite: Sprite, ok: bool) {
    png_image, png_err := png.load_from_bytes(png_data, {.alpha_add_if_missing})
    defer png.destroy(png_image)

    if png_err != nil {
        return
    }

    sprite = create_sprite_from_bytes(i32(png_image.width), i32(png_image.height), png_image.pixels.buf[:])
    ok = true

    return
}
