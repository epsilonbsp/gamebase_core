package renderer_webgl

import gl "vendor:wasm/WebGL"

import renderer "../.."

get_stencil_op :: proc(op: renderer.Stencil_Op) -> gl.Enum {
    switch op {
    case .Keep:
        return gl.KEEP
    case .Zero:
        return gl.ZERO
    case .Replace:
        return gl.REPLACE
    case .Increment:
        return gl.INCR
    case .Increment_Wrap:
        return gl.INCR_WRAP
    case .Decrement:
        return gl.DECR
    case .Decrement_Wrap:
        return gl.DECR_WRAP
    case .Invert:
        return gl.INVERT
    case:
        return gl.KEEP
    }
}

get_stencil_func :: proc(func: renderer.Stencil_Func) -> gl.Enum {
    switch func {
    case .Never:
        return gl.NEVER
    case .Less:
        return gl.LESS
    case .Equal:
        return gl.EQUAL
    case .Less_Equal:
        return gl.LEQUAL
    case .Greater:
        return gl.GREATER
    case .Not_Equal:
        return gl.NOTEQUAL
    case .Greater_Equal:
        return gl.GEQUAL
    case .Always:
        return gl.ALWAYS
    case:
        return gl.LESS
    }
}

set_viewport :: proc(x: i32, y: i32, width: i32, height: i32) {
    gl.Viewport(x, y, width, height)
}

clear :: proc(color: Maybe([4]f32) = nil, depth: Maybe(f32) = nil, stencil: Maybe(i32) = nil) {
    bits: u32

    if c, ok := color.(([4]f32)); ok {
        gl.ClearColor(c.x, c.y, c.z, c.w)
        bits |= u32(gl.COLOR_BUFFER_BIT)
    }

    if d, ok := depth.(f32); ok {
        gl.ClearDepth(d)
        bits |= u32(gl.DEPTH_BUFFER_BIT)
    }

    if s, ok := stencil.(i32); ok {
        gl.ClearStencil(s)
        bits |= u32(gl.STENCIL_BUFFER_BIT)
    }

    if bits != 0 {
        gl.Clear(bits)
    }
}

set_cull_mode :: proc(mode: renderer.Cull_Mode) {
    switch mode {
    case .None:
        gl.Disable(gl.CULL_FACE)
    case .Front:
        gl.Enable(gl.CULL_FACE)
        gl.CullFace(gl.FRONT)
    case .Back:
        gl.Enable(gl.CULL_FACE)
        gl.CullFace(gl.BACK)
    }
}

set_clip_rect :: proc(enabled: bool, x: i32 = 0, y: i32 = 0, width: i32 = 0, height: i32 = 0) {
    if enabled {
        viewport: [4]i32
        gl.GetParameter4i(gl.VIEWPORT, &viewport.x, &viewport.y, &viewport.z, &viewport.w)

        gl.Enable(gl.SCISSOR_TEST)
        gl.Scissor(x, -y - height + viewport.w, width, height)
    } else {
        gl.Disable(gl.SCISSOR_TEST)
    }
}

set_stencil_test :: proc(enabled: bool) {
    if enabled {
        gl.Enable(gl.STENCIL_TEST)
    } else {
        gl.Disable(gl.STENCIL_TEST)
    }
}

set_stencil_func :: proc(func: renderer.Stencil_Func, ref: i32, mask: u32) {
    gl.StencilFunc(get_stencil_func(func), ref, mask)
}

set_stencil_op :: proc(fail: renderer.Stencil_Op, depth_fail: renderer.Stencil_Op, pass: renderer.Stencil_Op) {
    gl.StencilOp(get_stencil_op(fail), get_stencil_op(depth_fail), get_stencil_op(pass))
}

set_depth_mode :: proc(mode: renderer.Depth_Mode) {
    if mode != .None {
        gl.Enable(gl.DEPTH_TEST)
    } else {
        gl.Disable(gl.DEPTH_TEST)
    }

    switch mode {
    case .None:
        gl.DepthFunc(gl.LESS)
    case .Never:
        gl.DepthFunc(gl.NEVER)
    case .Less:
        gl.DepthFunc(gl.LESS)
    case .Equal:
        gl.DepthFunc(gl.EQUAL)
    case .Less_Equal:
        gl.DepthFunc(gl.LEQUAL)
    case .Greater:
        gl.DepthFunc(gl.GREATER)
    case .Not_Equal:
        gl.DepthFunc(gl.NOTEQUAL)
    case .Greater_Equal:
        gl.DepthFunc(gl.GEQUAL)
    case .Always:
        gl.DepthFunc(gl.ALWAYS)
    }
}

set_depth_write :: proc(enabled: bool) {
    gl.DepthMask(enabled)
}

set_blend_mode :: proc(mode: renderer.Blend_Mode) {
    if mode != .None {
        gl.Enable(gl.BLEND)
    } else {
        gl.Disable(gl.BLEND)
    }

    switch mode {
    case .None:
        gl.BlendFunc(gl.ONE, gl.ZERO)
    case .Alpha:
        gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)
    case .Alpha_Premultiplied:
        gl.BlendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA)
    case .Additive:
        gl.BlendFunc(gl.SRC_ALPHA, gl.ONE)
    }
}
