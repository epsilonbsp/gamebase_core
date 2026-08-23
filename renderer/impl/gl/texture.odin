package renderer_gl

import hm "core:container/handle_map"
import gl "vendor:OpenGL"

import renderer "../.."

Texture :: struct {
    handle: renderer.Texture_Handle,
    id: u32,
}

get_texture_format :: proc(format: renderer.Texture_Format) -> (internal_format: u32, gl_format: u32, type: u32) {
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

get_image_access :: proc(access: renderer.Image_Access) -> u32 {
    switch access {
    case .Read:
        return gl.READ_ONLY
    case .Write:
        return gl.WRITE_ONLY
    case .Read_Write:
        return gl.READ_WRITE
    case:
        return 0
    }
}

create_texture :: proc() -> renderer.Texture_Handle {
    texture: Texture

    gl.CreateTextures(gl.TEXTURE_2D, 1, &texture.id)

    handle, _ := hm.add(&state.textures, texture)

    return handle
}

delete_texture :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.DeleteTextures(1, &texture.id)

    hm.remove(&state.textures, handle)
}

write_texture_data :: proc(handle: renderer.Texture_Handle, width: i32, height: i32, format: renderer.Texture_Format, data: []u8, generate_mipmaps: bool = false) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    internal_format, gl_format, type := get_texture_format(format)

    levels: i32 = generate_mipmaps ? get_mip_level_count(width, height) : 1

    gl.TextureStorage2D(texture.id, levels, internal_format, width, height)

    if len(data) > 0 {
        gl.TextureSubImage2D(texture.id, 0, 0, 0, width, height, gl_format, type, raw_data(data))
    }

    if generate_mipmaps {
        gl.GenerateTextureMipmap(texture.id)
    }
}

update_texture_data :: proc(handle: renderer.Texture_Handle, x: i32, y: i32, width: i32, height: i32, format: renderer.Texture_Format, data: []u8) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    _, gl_format, type := get_texture_format(format)

    gl.TextureSubImage2D(texture.id, 0, x, y, width, height, gl_format, type, raw_data(data))
}

get_texture_data :: proc(handle: renderer.Texture_Handle, size: i32, data: rawptr, format: renderer.Texture_Format, mipmap_level: i32) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    _, gl_format, type := get_texture_format(format)

    gl.GetTextureImage(texture.id, mipmap_level, gl_format, type, size, data);
}

generate_texture_mipmap :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.GenerateTextureMipmap(texture.id)
}

bind_texture :: proc(handle: renderer.Texture_Handle, slot: u32) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    gl.BindTextureUnit(slot, texture.id)
}

bind_image :: proc(handle: renderer.Texture_Handle, unit: u32, access: renderer.Image_Access, format: renderer.Texture_Format) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    internal_format, _, _ := get_texture_format(format)

    gl.BindImageTexture(unit, texture.id, 0, false, 0, get_image_access(access), internal_format)
}
