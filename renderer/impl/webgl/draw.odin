package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

get_draw_mode :: proc(mode: renderer.Draw_Mode) -> gl.Enum {
    switch mode {
    case .Point:
        return gl.POINTS
    case .Line:
        return gl.LINES
    case .Triangle:
        return gl.TRIANGLES
    case:
        return 0
    }
}

draw_vertex :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.BindVertexArray(vertex_spec.id)
    gl.DrawArrays(get_draw_mode(mode), int(offset), int(count))
}

draw_vertex_instanced :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.BindVertexArray(vertex_spec.id)
    gl.DrawArraysInstanced(get_draw_mode(mode), int(offset), int(count), int(instance_count))
}

draw_index :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.BindVertexArray(vertex_spec.id)
    gl.DrawElements(get_draw_mode(mode), int(count), vertex_spec.index_type, rawptr(uintptr(offset) * uintptr(vertex_spec.index_size)))
}

draw_index_instanced :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.BindVertexArray(vertex_spec.id)
    gl.DrawElementsInstanced(get_draw_mode(mode), int(count), vertex_spec.index_type, int(uintptr(offset) * uintptr(vertex_spec.index_size)), int(instance_count))
}
