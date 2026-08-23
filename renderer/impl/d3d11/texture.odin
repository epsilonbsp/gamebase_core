package renderer_d3d11

import hm "core:container/handle_map"
import d3d11 "vendor:directx/d3d11"
import dxgi "vendor:directx/dxgi"

import renderer "../.."

Texture :: struct {
    handle: renderer.Texture_Handle,
    id: ^d3d11.ITexture2D,
    srv: ^d3d11.IShaderResourceView,
}

get_texture_format :: proc(format: renderer.Texture_Format) -> (dxgi_format: dxgi.FORMAT, bytes_per_pixel: u32) {
    switch format {
    case .R8:
        return .R8_UNORM, 1
    case .RGBA8:
        return .R8G8B8A8_UNORM, 4
    case .RGBA32F:
        return .R32G32B32A32_FLOAT, 16
    case:
        return .UNKNOWN, 0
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

    handle, _ := hm.add(&state.textures, texture)

    return handle
}

delete_texture :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    if texture.srv != nil {
        texture.srv->Release()
    }

    if texture.id != nil {
        texture.id->Release()
    }

    hm.remove(&state.textures, handle)
}

write_texture_data :: proc(handle: renderer.Texture_Handle, width: i32, height: i32, format: renderer.Texture_Format, data: []u8, generate_mipmaps: bool = false) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    dxgi_format, bytes_per_pixel := get_texture_format(format)

    levels: u32 = 1

    if generate_mipmaps {
        levels = u32(get_mip_level_count(width, height))
    }

    bind_flags: d3d11.BIND_FLAGS = {.SHADER_RESOURCE}
    misc_flags: d3d11.RESOURCE_MISC_FLAGS = {}

    if generate_mipmaps {
        bind_flags = {.SHADER_RESOURCE, .RENDER_TARGET}
        misc_flags = {.GENERATE_MIPS}
    }

    texture_desc := d3d11.TEXTURE2D_DESC{
        Width = u32(width),
        Height = u32(height),
        MipLevels = levels,
        ArraySize = 1,
        Format = dxgi_format,
        SampleDesc = {Count = 1, Quality = 0},
        Usage = .DEFAULT,
        BindFlags = bind_flags,
        MiscFlags = misc_flags,
    }

    state.device->CreateTexture2D(&texture_desc, nil, &texture.id)

    srv_desc := d3d11.SHADER_RESOURCE_VIEW_DESC{
        Format = dxgi_format,
        ViewDimension = .TEXTURE2D,
    }
    srv_desc.Texture2D = {MostDetailedMip = 0, MipLevels = levels}

    state.device->CreateShaderResourceView(texture.id, &srv_desc, &texture.srv)

    if len(data) > 0 {
        row_pitch := u32(width) * bytes_per_pixel

        state.device_context->UpdateSubresource(texture.id, 0, nil, raw_data(data), row_pitch, 0)
    }

    if generate_mipmaps {
        state.device_context->GenerateMips(texture.srv)
    }
}

update_texture_data :: proc(handle: renderer.Texture_Handle, x: i32, y: i32, width: i32, height: i32, format: renderer.Texture_Format, data: []u8) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    _, bytes_per_pixel := get_texture_format(format)

    row_pitch := u32(width) * bytes_per_pixel

    box := d3d11.BOX{
        left = u32(x),
        right = u32(x + width),
        top = u32(y),
        bottom = u32(y + height),
        front = 0,
        back = 1,
    }

    state.device_context->UpdateSubresource(texture.id, 0, &box, raw_data(data), row_pitch, 0)
}

get_texture_data :: proc(handle: renderer.Texture_Handle, size: i32, data: rawptr, format: renderer.Texture_Format, mipmap_level: i32) {
    panic("get_texture_data() is not implemented yet on d3d11")
}

generate_texture_mipmap :: proc(handle: renderer.Texture_Handle) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    state.device_context->GenerateMips(texture.srv)
}

bind_texture :: proc(handle: renderer.Texture_Handle, slot: u32) {
    texture, ok := hm.get(&state.textures, handle)

    if !ok {
        return
    }

    srv := texture.srv

    state.device_context->VSSetShaderResources(slot, 1, &srv)
    state.device_context->PSSetShaderResources(slot, 1, &srv)
}

bind_image :: proc(handle: renderer.Texture_Handle, unit: u32, access: renderer.Image_Access, format: renderer.Texture_Format) {
    panic("bind_image() is not implemented yet on d3d11")
}
