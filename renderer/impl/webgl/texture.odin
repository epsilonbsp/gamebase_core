package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Texture :: struct {
    handle: renderer.Texture_Handle,
    id: gl.Texture,
}

get_texture_format :: proc(format: renderer.Texture_Format) -> (internal_format: gl.Enum, gl_format: gl.Enum, type: gl.Enum) {
    switch format {
    case .R8:
        return gl.R8, gl.RED, gl.UNSIGNED_BYTE
    case .RGBA8:
        return gl.RGBA8, gl.RGBA, gl.UNSIGNED_BYTE
    case .RGBA32F:
        return gl.RGBA32F, gl.RGBA, gl.FLOAT
    case:
        return
    }
}

get_mip_level_count :: proc(width: i32, height: i32) -> i32 {
    levels: i32 = 1
    w, h := width, height

    for w > 1 || h > 1 {
        w = max(w / 2, 1)
        h = max(h / 2, 1)
        levels += 1
    }

    return levels
}

create_texture :: proc() -> renderer.Texture_Handle {
    texture: Texture

    texture.id = gl.CreateTexture()

    handle, _ := hm.add(&state.textures, texture)

    return handle
}

delete_texture :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.DeleteTexture(texture.id)

    hm.remove(&state.textures, handle)
}

write_texture_data :: proc(handle: renderer.Texture_Handle, width: i32, height: i32, format: renderer.Texture_Format, data: []u8, generate_mipmaps: bool = false) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    internal_format, gl_format, type := get_texture_format(format)

    levels: i32 = generate_mipmaps ? get_mip_level_count(width, height) : 1

    gl.BindTexture(gl.TEXTURE_2D, texture.id)
    gl.TexStorage2D(gl.TEXTURE_2D, levels, internal_format, width, height)

    if len(data) > 0 {
        gl.TexSubImage2DSlice(gl.TEXTURE_2D, 0, 0, 0, width, height, gl_format, type, data)
    }

    if generate_mipmaps {
        gl.GenerateMipmap(gl.TEXTURE_2D)
    }
}

update_texture_data :: proc(handle: renderer.Texture_Handle, x: i32, y: i32, width: i32, height: i32, format: renderer.Texture_Format, data: []u8) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    _, gl_format, type := get_texture_format(format)

    gl.BindTexture(gl.TEXTURE_2D, texture.id)
    gl.TexSubImage2DSlice(gl.TEXTURE_2D, 0, x, y, width, height, gl_format, type, data)
}

get_texture_data :: proc(handle: renderer.Texture_Handle, size: i32, data: rawptr, format: renderer.Texture_Format, mipmap_level: i32) {
    panic("get_texture_data() is not supported on WebGL")
}

generate_texture_mipmap :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.BindTexture(gl.TEXTURE_2D, texture.id)
    gl.GenerateMipmap(gl.TEXTURE_2D)
}

bind_texture :: proc(handle: renderer.Texture_Handle, slot: u32) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.ActiveTexture(gl.TEXTURE0 + gl.Enum(slot))
    gl.BindTexture(gl.TEXTURE_2D, texture.id)
}

bind_image :: proc(handle: renderer.Texture_Handle, unit: u32, access: renderer.Image_Access, format: renderer.Texture_Format) {
    panic("bind_image() is not supported on WebGL")
}
