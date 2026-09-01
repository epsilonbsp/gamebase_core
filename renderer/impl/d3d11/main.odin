package renderer_d3d11

import hm "core:container/handle_map"
import win32 "core:sys/windows"
import d3d11 "vendor:directx/d3d11"
import dxgi "vendor:directx/dxgi"

import renderer "../.."

state: struct {
    hwnd: win32.HWND,
    size: [2]i32,

    device: ^d3d11.IDevice,
    device_context: ^d3d11.IDeviceContext,

    back_buffer_rtv: ^d3d11.IRenderTargetView,
    back_buffer_dsv: ^d3d11.IDepthStencilView,

    current_color_targets: [8]^d3d11.IRenderTargetView,
    current_color_target_count: u32,
    current_depth_target: ^d3d11.IDepthStencilView,

    current_shader: renderer.Shader_Handle,

    buffers: hm.Dynamic_Handle_Map(Buffer, renderer.Buffer_Handle),
    vertex_specs: hm.Dynamic_Handle_Map(Vertex_Spec, renderer.Vertex_Spec_Handle),
    textures: hm.Dynamic_Handle_Map(Texture, renderer.Texture_Handle),
    samplers: hm.Dynamic_Handle_Map(Sampler, renderer.Sampler_Handle),
    shaders: hm.Dynamic_Handle_Map(Shader, renderer.Shader_Handle),
    render_targets: hm.Dynamic_Handle_Map(Render_Target, renderer.Render_Target_Handle),
}

swap_chain: ^dxgi.ISwapChain

create_back_buffer_views :: proc(width: i32, height: i32) {
    back_buffer: ^d3d11.ITexture2D

    swap_chain->GetBuffer(0, d3d11.ITexture2D_UUID, (^rawptr)(&back_buffer))
    defer back_buffer->Release()

    state.device->CreateRenderTargetView(back_buffer, nil, &state.back_buffer_rtv)

    depth_desc := d3d11.TEXTURE2D_DESC{
        Width = u32(width),
        Height = u32(height),
        MipLevels = 1,
        ArraySize = 1,
        Format = .D24_UNORM_S8_UINT,
        SampleDesc = {Count = 1, Quality = 0},
        Usage = .DEFAULT,
        BindFlags = {.DEPTH_STENCIL},
    }

    depth_texture: ^d3d11.ITexture2D

    state.device->CreateTexture2D(&depth_desc, nil, &depth_texture)
    defer depth_texture->Release()

    state.device->CreateDepthStencilView(depth_texture, nil, &state.back_buffer_dsv)
}

get_hwnd_size :: proc(hwnd: win32.HWND) -> (width: i32, height: i32) {
    client_rect: win32.RECT

    win32.GetClientRect(hwnd, &client_rect)

    width = i32(client_rect.right - client_rect.left)
    height = i32(client_rect.bottom - client_rect.top)

    return
}

init :: proc(hwnd: win32.HWND) {
    state.hwnd = hwnd

    width, height := get_hwnd_size(hwnd)

    state.size = {width, height}

    feature_levels := [1]d3d11.FEATURE_LEVEL{._11_0}
    feature_level: d3d11.FEATURE_LEVEL

    swap_chain_desc := dxgi.SWAP_CHAIN_DESC{
        BufferDesc = {
            Width = u32(width),
            Height = u32(height),
            RefreshRate = {Numerator = 60, Denominator = 1},
            Format = .R8G8B8A8_UNORM,
        },
        SampleDesc = {Count = 1, Quality = 0},
        BufferUsage = {.RENDER_TARGET_OUTPUT},
        BufferCount = 2,
        OutputWindow = hwnd,
        Windowed = true,
        SwapEffect = .DISCARD,
    }

    d3d11.CreateDeviceAndSwapChain(
        nil, .HARDWARE, nil, {},
        &feature_levels[0], 1, 7,
        &swap_chain_desc, &swap_chain,
        &state.device, &feature_level, &state.device_context,
    )

    create_back_buffer_views(width, height)

    render_state.depth_write = true

    renderer.set_viewport = set_viewport
    renderer.clear = clear

    renderer.set_cull_mode = set_cull_mode

    renderer.set_clip_rect = set_clip_rect

    renderer.set_stencil_test = set_stencil_test
    renderer.set_stencil_func = set_stencil_func
    renderer.set_stencil_op = set_stencil_op

    renderer.set_depth_mode = set_depth_mode
    renderer.set_depth_write = set_depth_write

    renderer.set_blend_mode = set_blend_mode

    renderer.create_buffer = create_buffer
    renderer.delete_buffer = delete_buffer
    renderer.write_buffer_data = write_buffer_data
    renderer.update_buffer_data = update_buffer_data
    renderer.bind_uniform_buffer = bind_uniform_buffer
    renderer.bind_storage_buffer = bind_storage_buffer

    renderer.create_vertex_spec = create_vertex_spec
    renderer.delete_vertex_spec = delete_vertex_spec

    renderer.draw_vertex = draw_vertex
    renderer.draw_vertex_instanced = draw_vertex_instanced
    renderer.draw_index = draw_index
    renderer.draw_index_instanced = draw_index_instanced

    renderer.create_texture = create_texture
    renderer.delete_texture = delete_texture
    renderer.write_texture_data = write_texture_data
    renderer.update_texture_data = update_texture_data
    renderer.get_texture_data = get_texture_data
    renderer.generate_texture_mipmap = generate_texture_mipmap
    renderer.bind_texture = bind_texture
    renderer.bind_image = bind_image

    renderer.create_sampler = create_sampler
    renderer.delete_sampler = delete_sampler
    renderer.bind_sampler = bind_sampler

    renderer.create_render_target = create_render_target
    renderer.delete_render_target = delete_render_target
    renderer.bind_render_target = bind_render_target
    renderer.get_render_target_color_texture = get_render_target_color_texture
    renderer.get_render_target_depth_texture = get_render_target_depth_texture

    renderer.load_shader = load_shader
    renderer.unload_shader = unload_shader
    renderer.bind_shader = bind_shader
    renderer.set_shader_uniform = set_shader_uniform
    renderer.get_shader_uniform_block_binding = get_shader_uniform_block_binding
    renderer.get_shader_storage_block_binding = get_shader_storage_block_binding
    renderer.dispatch_shader_compute = dispatch_shader_compute

    bind_render_target({})
}

present :: proc() {
    check_resize()

    swap_chain->Present(1, {})
}

check_resize :: proc() {
    width, height := get_hwnd_size(state.hwnd)

    if width == state.size.x && height == state.size.y {
        return
    }

    resize(width, height)
}

resize :: proc(width: i32, height: i32) {
    if width <= 0 || height <= 0 {
        return
    }

    state.size = {width, height}

    state.device_context->OMSetRenderTargets(0, nil, nil)

    state.back_buffer_rtv->Release()
    state.back_buffer_dsv->Release()

    state.back_buffer_rtv = nil
    state.back_buffer_dsv = nil

    swap_chain->ResizeBuffers(0, u32(width), u32(height), .UNKNOWN, {})

    create_back_buffer_views(width, height)

    bind_render_target({})
}

destroy :: proc() {
    state.device_context->ClearState()
    state.device_context->Flush()

    renderer.destroy_shader_map()

    {
        it := hm.iterator_make(&state.buffers)

        for _, h in hm.iterate(&it) {
            delete_buffer(h)
        }

        hm.dynamic_destroy(&state.buffers)
    }

    {
        it := hm.iterator_make(&state.vertex_specs)

        for _, h in hm.iterate(&it) {
            delete_vertex_spec(h)
        }

        hm.dynamic_destroy(&state.vertex_specs)
    }

    {
        it := hm.iterator_make(&state.textures)

        for _, h in hm.iterate(&it) {
            delete_texture(h)
        }

        hm.dynamic_destroy(&state.textures)
    }

    {
        it := hm.iterator_make(&state.samplers)

        for _, h in hm.iterate(&it) {
            delete_sampler(h)
        }

        hm.dynamic_destroy(&state.samplers)
    }

    {
        it := hm.iterator_make(&state.render_targets)

        for _, h in hm.iterate(&it) {
            delete_render_target(h)
        }

        hm.dynamic_destroy(&state.render_targets)
    }

    {
        it := hm.iterator_make(&state.shaders)

        for _, h in hm.iterate(&it) {
            unload_shader(h)
        }

        hm.dynamic_destroy(&state.shaders)
    }

    for _, cached in render_state.rasterizer_cache {
        cached->Release()
    }

    delete(render_state.rasterizer_cache)

    for _, cached in render_state.depth_stencil_cache {
        cached->Release()
    }

    delete(render_state.depth_stencil_cache)

    for _, cached in render_state.blend_cache {
        cached->Release()
    }

    delete(render_state.blend_cache)

    state.back_buffer_rtv->Release()
    state.back_buffer_dsv->Release()

    swap_chain->Release()
    state.device_context->Release()
    state.device->Release()
}
