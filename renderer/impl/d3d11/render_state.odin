package renderer_d3d11

import d3d11 "vendor:directx/d3d11"

import renderer "../.."

Rasterizer_Key :: struct {
    cull_mode: renderer.Cull_Mode,
    scissor_enabled: bool,
}

Depth_Stencil_Key :: struct {
    depth_mode: renderer.Depth_Mode,
    depth_write: bool,

    stencil_enabled: bool,
    stencil_func: renderer.Stencil_Func,
    stencil_mask: u8,
    stencil_fail: renderer.Stencil_Op,
    stencil_depth_fail: renderer.Stencil_Op,
    stencil_pass: renderer.Stencil_Op,
}

render_state: struct {
    cull_mode: renderer.Cull_Mode,
    scissor_enabled: bool,

    depth_mode: renderer.Depth_Mode,
    depth_write: bool,

    stencil_enabled: bool,
    stencil_func: renderer.Stencil_Func,
    stencil_ref: u32,
    stencil_mask: u8,
    stencil_fail: renderer.Stencil_Op,
    stencil_depth_fail: renderer.Stencil_Op,
    stencil_pass: renderer.Stencil_Op,

    blend_mode: renderer.Blend_Mode,

    rasterizer_cache: map[Rasterizer_Key]^d3d11.IRasterizerState,
    depth_stencil_cache: map[Depth_Stencil_Key]^d3d11.IDepthStencilState,
    blend_cache: map[renderer.Blend_Mode]^d3d11.IBlendState,
}

get_cull_mode :: proc(mode: renderer.Cull_Mode) -> d3d11.CULL_MODE {
    switch mode {
    case .None:
        return .NONE
    case .Front:
        return .FRONT
    case .Back:
        return .BACK
    case:
        return .NONE
    }
}

get_depth_func :: proc(mode: renderer.Depth_Mode) -> d3d11.COMPARISON_FUNC {
    switch mode {
    case .None:
        return .LESS
    case .Never:
        return .NEVER
    case .Less:
        return .LESS
    case .Equal:
        return .EQUAL
    case .Less_Equal:
        return .LESS_EQUAL
    case .Greater:
        return .GREATER
    case .Not_Equal:
        return .NOT_EQUAL
    case .Greater_Equal:
        return .GREATER_EQUAL
    case .Always:
        return .ALWAYS
    case:
        return .LESS
    }
}

get_stencil_func :: proc(func: renderer.Stencil_Func) -> d3d11.COMPARISON_FUNC {
    switch func {
    case .Never:
        return .NEVER
    case .Less:
        return .LESS
    case .Equal:
        return .EQUAL
    case .Less_Equal:
        return .LESS_EQUAL
    case .Greater:
        return .GREATER
    case .Not_Equal:
        return .NOT_EQUAL
    case .Greater_Equal:
        return .GREATER_EQUAL
    case .Always:
        return .ALWAYS
    case:
        return .LESS
    }
}

get_stencil_op :: proc(op: renderer.Stencil_Op) -> d3d11.STENCIL_OP {
    switch op {
    case .Keep:
        return .KEEP
    case .Zero:
        return .ZERO
    case .Replace:
        return .REPLACE
    case .Increment:
        return .INCR_SAT
    case .Increment_Wrap:
        return .INCR
    case .Decrement:
        return .DECR_SAT
    case .Decrement_Wrap:
        return .DECR
    case .Invert:
        return .INVERT
    case:
        return .KEEP
    }
}

get_blend_factors :: proc(mode: renderer.Blend_Mode) -> (src: d3d11.BLEND, dst: d3d11.BLEND) {
    switch mode {
    case .None:
        return .ONE, .ZERO
    case .Alpha:
        return .SRC_ALPHA, .INV_SRC_ALPHA
    case .Alpha_Premultiplied:
        return .ONE, .INV_SRC_ALPHA
    case .Additive:
        return .SRC_ALPHA, .ONE
    case:
        return .ONE, .ZERO
    }
}

apply_rasterizer_state :: proc() {
    key := Rasterizer_Key{
        cull_mode = render_state.cull_mode,
        scissor_enabled = render_state.scissor_enabled,
    }

    cached, ok := render_state.rasterizer_cache[key]

    if !ok {
        desc := d3d11.RASTERIZER_DESC{
            FillMode = .SOLID,
            CullMode = get_cull_mode(key.cull_mode),
            FrontCounterClockwise = true,
            DepthClipEnable = true,
            ScissorEnable = d3d11.BOOL(key.scissor_enabled),
        }

        state.device->CreateRasterizerState(&desc, &cached)

        render_state.rasterizer_cache[key] = cached
    }

    state.device_context->RSSetState(cached)
}

apply_depth_stencil_state :: proc() {
    key := Depth_Stencil_Key{
        depth_mode = render_state.depth_mode,
        depth_write = render_state.depth_write,
        stencil_enabled = render_state.stencil_enabled,
        stencil_func = render_state.stencil_func,
        stencil_mask = render_state.stencil_mask,
        stencil_fail = render_state.stencil_fail,
        stencil_depth_fail = render_state.stencil_depth_fail,
        stencil_pass = render_state.stencil_pass,
    }

    cached, ok := render_state.depth_stencil_cache[key]

    if !ok {
        stencil_op_desc := d3d11.DEPTH_STENCILOP_DESC{
            StencilFailOp = get_stencil_op(key.stencil_fail),
            StencilDepthFailOp = get_stencil_op(key.stencil_depth_fail),
            StencilPassOp = get_stencil_op(key.stencil_pass),
            StencilFunc = get_stencil_func(key.stencil_func),
        }

        desc := d3d11.DEPTH_STENCIL_DESC{
            DepthEnable = d3d11.BOOL(key.depth_mode != .None),
            DepthWriteMask = key.depth_write ? .ALL : .ZERO,
            DepthFunc = get_depth_func(key.depth_mode),
            StencilEnable = d3d11.BOOL(key.stencil_enabled),
            StencilReadMask = key.stencil_mask,
            StencilWriteMask = 0xFF,
            FrontFace = stencil_op_desc,
            BackFace = stencil_op_desc,
        }

        state.device->CreateDepthStencilState(&desc, &cached)

        render_state.depth_stencil_cache[key] = cached
    }

    state.device_context->OMSetDepthStencilState(cached, render_state.stencil_ref)
}

apply_blend_state :: proc() {
    cached, ok := render_state.blend_cache[render_state.blend_mode]

    if !ok {
        src, dst := get_blend_factors(render_state.blend_mode)

        target_desc := d3d11.RENDER_TARGET_BLEND_DESC{
            BlendEnable = d3d11.BOOL(render_state.blend_mode != .None),
            SrcBlend = src,
            DestBlend = dst,
            BlendOp = .ADD,
            SrcBlendAlpha = src,
            DestBlendAlpha = dst,
            BlendOpAlpha = .ADD,
            RenderTargetWriteMask = u8(d3d11.COLOR_WRITE_ENABLE_ALL),
        }

        desc: d3d11.BLEND_DESC
        desc.RenderTarget[0] = target_desc

        state.device->CreateBlendState(&desc, &cached)

        render_state.blend_cache[render_state.blend_mode] = cached
    }

    state.device_context->OMSetBlendState(cached, nil, 0xFFFFFFFF)
}

set_viewport :: proc(x: i32, y: i32, width: i32, height: i32) {
    viewport := d3d11.VIEWPORT{
        TopLeftX = f32(x),
        TopLeftY = f32(y),
        Width = f32(width),
        Height = f32(height),
        MinDepth = 0,
        MaxDepth = 1,
    }

    state.device_context->RSSetViewports(1, &viewport)
}

clear :: proc(color: Maybe([4]f32) = nil, depth: Maybe(f32) = nil, stencil: Maybe(i32) = nil) {
    if c, ok := color.(([4]f32)); ok {
        color_value := c

        for i in 0 ..< state.current_color_target_count {
            state.device_context->ClearRenderTargetView(state.current_color_targets[i], &color_value)
        }
    }

    if state.current_depth_target != nil {
        clear_flags: d3d11.CLEAR_FLAGS
        depth_value: f32
        stencil_value: u8

        if d, ok := depth.(f32); ok {
            clear_flags |= {.DEPTH}
            depth_value = d
        }

        if s, ok := stencil.(i32); ok {
            clear_flags |= {.STENCIL}
            stencil_value = u8(s)
        }

        if clear_flags != {} {
            state.device_context->ClearDepthStencilView(state.current_depth_target, clear_flags, depth_value, stencil_value)
        }
    }
}

set_cull_mode :: proc(mode: renderer.Cull_Mode) {
    render_state.cull_mode = mode

    apply_rasterizer_state()
}

set_clip_rect :: proc(enabled: bool, x: i32 = 0, y: i32 = 0, width: i32 = 0, height: i32 = 0) {
    render_state.scissor_enabled = enabled

    apply_rasterizer_state()

    if enabled {
        rect := d3d11.RECT{
            left = x,
            top = -y,
            right = x + width,
            bottom = -y + height,
        }

        state.device_context->RSSetScissorRects(1, &rect)
    }
}

set_stencil_test :: proc(enabled: bool) {
    render_state.stencil_enabled = enabled

    apply_depth_stencil_state()
}

set_stencil_func :: proc(func: renderer.Stencil_Func, ref: i32, mask: u32) {
    render_state.stencil_func = func
    render_state.stencil_ref = u32(ref)
    render_state.stencil_mask = u8(mask)

    apply_depth_stencil_state()
}

set_stencil_op :: proc(fail: renderer.Stencil_Op, depth_fail: renderer.Stencil_Op, pass: renderer.Stencil_Op) {
    render_state.stencil_fail = fail
    render_state.stencil_depth_fail = depth_fail
    render_state.stencil_pass = pass

    apply_depth_stencil_state()
}

set_depth_mode :: proc(mode: renderer.Depth_Mode) {
    render_state.depth_mode = mode

    apply_depth_stencil_state()
}

set_depth_write :: proc(enabled: bool) {
    render_state.depth_write = enabled

    apply_depth_stencil_state()
}

set_blend_mode :: proc(mode: renderer.Blend_Mode) {
    render_state.blend_mode = mode

    apply_blend_state()
}
