package renderer_d3d11

import hm "core:container/handle_map"
import d3d11 "vendor:directx/d3d11"

import renderer "../.."

get_draw_mode :: proc(mode: renderer.Draw_Mode) -> d3d11.PRIMITIVE_TOPOLOGY {
    switch mode {
    case .Point:
        return .POINTLIST
    case .Line:
        return .LINELIST
    case .Triangle:
        return .TRIANGLELIST
    case:
        return .UNDEFINED
    }
}

bind_vertex_spec :: proc(vertex_spec: ^Vertex_Spec, mode: renderer.Draw_Mode) {
    state.device_context->IASetInputLayout(vertex_spec.input_layout)
    state.device_context->IASetPrimitiveTopology(get_draw_mode(mode))

    if len(vertex_spec.vertex_buffer_handles) > 0 {
        vertex_buffer_ids: [16]^d3d11.IBuffer

        for handle, i in vertex_spec.vertex_buffer_handles {
            buffer, ok := hm.get(&state.buffers, handle)

            if ok {
                vertex_buffer_ids[i] = buffer.id
            }
        }

        state.device_context->IASetVertexBuffers(
            0, u32(len(vertex_spec.vertex_buffer_handles)),
            &vertex_buffer_ids[0],
            raw_data(vertex_spec.vertex_buffer_strides),
            raw_data(vertex_spec.vertex_buffer_offsets),
        )
    }

    if vertex_spec.index_buffer_handle != {} {
        index_buffer, ok := hm.get(&state.buffers, vertex_spec.index_buffer_handle)

        if ok {
            state.device_context->IASetIndexBuffer(index_buffer.id, vertex_spec.index_format, 0)
        }
    }

    flush_current_shader_constants()
}

draw_vertex :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    bind_vertex_spec(vertex_spec, mode)

    state.device_context->Draw(u32(count), u32(offset))
}

draw_vertex_instanced :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    bind_vertex_spec(vertex_spec, mode)

    state.device_context->DrawInstanced(u32(count), u32(instance_count), u32(offset), 0)
}

draw_index :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    bind_vertex_spec(vertex_spec, mode)

    state.device_context->DrawIndexed(u32(count), u32(offset), 0)
}

draw_index_instanced :: proc(handle: renderer.Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: renderer.Draw_Mode = .Triangle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    bind_vertex_spec(vertex_spec, mode)

    state.device_context->DrawIndexedInstanced(u32(count), u32(instance_count), u32(offset), 0, 0)
}
