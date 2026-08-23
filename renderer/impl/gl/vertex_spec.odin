package renderer_gl

import hm "core:container/handle_map"
import gl "vendor:OpenGL"

import renderer "../.."

Vertex_Spec :: struct {
    handle: renderer.Vertex_Spec_Handle,
    id: u32,
    index_type: u32,
    index_size: u32,
}

get_vertex_attribute_type :: proc(type: renderer.Vertex_Attribute_Type) -> u32 {
    switch type {
    case .Int, .Int_Vec2, .Int_Vec3, .Int_Vec4:
        return gl.INT
    case .Uint, .Uint_Vec2, .Uint_Vec3, .Uint_Vec4:
        return gl.UNSIGNED_INT
    case .Float, .Float_Vec2, .Float_Vec3, .Float_Vec4:
        return gl.FLOAT
    case .Double, .Double_Vec2, .Double_Vec3, .Double_Vec4:
        return gl.DOUBLE
    case:
        return 0
    }
}

get_vertex_attribute_size :: proc(type: renderer.Vertex_Attribute_Type) -> i32 {
    switch type {
    case .Int, .Uint, .Float, .Double:
        return 1
    case .Int_Vec2, .Uint_Vec2, .Float_Vec2, .Double_Vec2:
        return 2
    case .Int_Vec3, .Uint_Vec3, .Float_Vec3, .Double_Vec3:
        return 3
    case .Int_Vec4, .Uint_Vec4, .Float_Vec4, .Double_Vec4:
        return 4
    case:
        return 0
    }
}

get_vertex_divisor :: proc(divisor: renderer.Vertex_Divisor) -> u32 {
    switch divisor {
    case .Vertex:
        return 0
    case .Instance:
        return 1
    case:
        return 0
    }
}

get_index_type :: proc(type: renderer.Index_Type) -> u32 {
    switch type {
    case .U16:
        return gl.UNSIGNED_SHORT
    case .U32:
        return gl.UNSIGNED_INT
    case:
        return 0
    }
}

get_index_size :: proc(type: renderer.Index_Type) -> u32 {
    switch type {
    case .U16:
        return size_of(u16)
    case .U32:
        return size_of(u32)
    case:
        return 0
    }
}

create_vertex_spec :: proc(shader: renderer.Shader_Handle, vertex_buffer_descs: []renderer.Vertex_Buffer_Desc, index_buffer_desc: renderer.Index_Buffer_Desc = {}) -> renderer.Vertex_Spec_Handle {
    if len(vertex_buffer_descs) == 0 {
        return {}
    }

    vertex_spec: Vertex_Spec

    gl.CreateVertexArrays(1, &vertex_spec.id)

    attribute_index: u32

    for vertex_buffer_desc, vertex_buffer_index in vertex_buffer_descs {
        vertex_buffer, ok := hm.get(&state.buffers, vertex_buffer_desc.handle)

        if !ok {
            continue
        }

        gl.VertexArrayVertexBuffer(vertex_spec.id, u32(vertex_buffer_index), vertex_buffer.id, 0, i32(vertex_buffer_desc.layout.stride))
        gl.VertexArrayBindingDivisor(vertex_spec.id, u32(vertex_buffer_index), get_vertex_divisor(vertex_buffer_desc.divisor))

        for attribute in vertex_buffer_desc.layout.attributes {
            type := get_vertex_attribute_type(attribute.type)
            size := get_vertex_attribute_size(attribute.type)

            gl.EnableVertexArrayAttrib(vertex_spec.id, attribute_index)

            switch type {
            case gl.INT, gl.UNSIGNED_INT:
                gl.VertexArrayAttribIFormat(vertex_spec.id, attribute_index, size, type, attribute.offset)
            case gl.FLOAT:
                gl.VertexArrayAttribFormat(vertex_spec.id, attribute_index, size, type, false, attribute.offset)
            case gl.DOUBLE:
                gl.VertexArrayAttribLFormat(vertex_spec.id, attribute_index, size, type, attribute.offset)
            }

            gl.VertexArrayAttribBinding(vertex_spec.id, attribute_index, u32(vertex_buffer_index))

            attribute_index += 1
        }
    }

    index_buffer, ok := hm.get(&state.buffers, index_buffer_desc.handle)

    if ok {
        vertex_spec.index_type = get_index_type(index_buffer_desc.type)
        vertex_spec.index_size = get_index_size(index_buffer_desc.type)

        gl.VertexArrayElementBuffer(vertex_spec.id, index_buffer.id)
    }

    handle, _ := hm.add(&state.vertex_specs, vertex_spec)

    return handle
}

delete_vertex_spec :: proc(handle: renderer.Vertex_Spec_Handle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.DeleteVertexArrays(1, &vertex_spec.id)

    hm.remove(&state.vertex_specs, handle)
}
