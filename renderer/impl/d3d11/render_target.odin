package renderer_d3d11

import hm "core:container/handle_map"
import d3d11 "vendor:directx/d3d11"
import dxgi "vendor:directx/dxgi"

import renderer "../.."

Render_Target :: struct {
    handle: renderer.Render_Target_Handle,
    color_textures: [dynamic]renderer.Texture_Handle,
    color_rtvs: [dynamic]^d3d11.IRenderTargetView,
    depth_texture: renderer.Texture_Handle,
    depth_dsv: ^d3d11.IDepthStencilView,
}

create_render_target :: proc(desc: renderer.Render_Target_Desc) -> renderer.Render_Target_Handle {
    render_target: Render_Target

    for format, i in desc.color_formats {
        color_texture := create_texture()

        texture, ok := hm.get(&state.textures, color_texture)

        if !ok {
            continue
        }

        dxgi_format, _ := get_texture_format(format)

        texture_desc := d3d11.TEXTURE2D_DESC{
            Width = u32(desc.width),
            Height = u32(desc.height),
            MipLevels = 1,
            ArraySize = 1,
            Format = dxgi_format,
            SampleDesc = {Count = 1, Quality = 0},
            Usage = .DEFAULT,
            BindFlags = {.RENDER_TARGET, .SHADER_RESOURCE},
        }

        state.device->CreateTexture2D(&texture_desc, nil, &texture.id)

        srv_desc := d3d11.SHADER_RESOURCE_VIEW_DESC{
            Format = dxgi_format,
            ViewDimension = .TEXTURE2D,
        }
        srv_desc.Texture2D = {MostDetailedMip = 0, MipLevels = 1}

        state.device->CreateShaderResourceView(texture.id, &srv_desc, &texture.srv)

        rtv_desc := d3d11.RENDER_TARGET_VIEW_DESC{
            Format = dxgi_format,
            ViewDimension = .TEXTURE2D,
        }

        rtv: ^d3d11.IRenderTargetView
        state.device->CreateRenderTargetView(texture.id, &rtv_desc, &rtv)

        append(&render_target.color_textures, color_texture)
        append(&render_target.color_rtvs, rtv)
    }

    if desc.has_depth {
        render_target.depth_texture = create_texture()

        depth_texture, dok := hm.get(&state.textures, render_target.depth_texture)

        if dok {
            depth_format: dxgi.FORMAT = desc.has_stencil ? .D24_UNORM_S8_UINT : .D32_FLOAT

            texture_desc := d3d11.TEXTURE2D_DESC{
                Width = u32(desc.width),
                Height = u32(desc.height),
                MipLevels = 1,
                ArraySize = 1,
                Format = depth_format,
                SampleDesc = {Count = 1, Quality = 0},
                Usage = .DEFAULT,
                BindFlags = {.DEPTH_STENCIL},
            }

            state.device->CreateTexture2D(&texture_desc, nil, &depth_texture.id)

            dsv_desc := d3d11.DEPTH_STENCIL_VIEW_DESC{
                Format = depth_format,
                ViewDimension = .TEXTURE2D,
            }
            dsv_desc.Texture2D = {MipSlice = 0}

            state.device->CreateDepthStencilView(depth_texture.id, &dsv_desc, &render_target.depth_dsv)
        }
    }

    handle, _ := hm.add(&state.render_targets, render_target)

    return handle
}

delete_render_target :: proc(handle: renderer.Render_Target_Handle) {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        return
    }

    for rtv in render_target.color_rtvs {
        rtv->Release()
    }

    delete(render_target.color_rtvs)

    for color_texture in render_target.color_textures {
        delete_texture(color_texture)
    }

    delete(render_target.color_textures)

    if render_target.depth_dsv != nil {
        render_target.depth_dsv->Release()
    }

    if render_target.depth_texture != {} {
        delete_texture(render_target.depth_texture)
    }

    hm.remove(&state.render_targets, handle)
}

bind_render_target :: proc(handle: renderer.Render_Target_Handle) {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        state.current_color_target_count = 0

        if state.back_buffer_rtv != nil {
            state.current_color_targets[0] = state.back_buffer_rtv
            state.current_color_target_count = 1
        }

        state.current_depth_target = state.back_buffer_dsv

        state.device_context->OMSetRenderTargets(1, &state.back_buffer_rtv, state.back_buffer_dsv)

        return
    }

    state.current_color_target_count = u32(len(render_target.color_rtvs))

    for rtv, i in render_target.color_rtvs {
        state.current_color_targets[i] = rtv
    }

    state.current_depth_target = render_target.depth_dsv

    rtvs := raw_data(render_target.color_rtvs)

    state.device_context->OMSetRenderTargets(u32(len(render_target.color_rtvs)), rtvs, render_target.depth_dsv)
}

get_render_target_color_texture :: proc(handle: renderer.Render_Target_Handle, index: i32 = 0) -> renderer.Texture_Handle {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok || index < 0 || int(index) >= len(render_target.color_textures) {
        return {}
    }

    return render_target.color_textures[index]
}

get_render_target_depth_texture :: proc(handle: renderer.Render_Target_Handle) -> renderer.Texture_Handle {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        return {}
    }

    return render_target.depth_texture
}
