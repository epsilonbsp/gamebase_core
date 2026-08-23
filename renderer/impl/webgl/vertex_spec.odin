package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Vertex_Spec :: struct {
    handle: renderer.Vertex_Spec_Handle,
    id: gl.VertexArrayObject,
    index_type: gl.Enum,
    index_size: u32,
}

get_vertex_attribute_type :: proc(type: renderer.Vertex_Attribute_Type) -> gl.Enum {
    switch type {
    case .Int, .Int_Vec2, .Int_Vec3, .Int_Vec4:
        return gl.INT
    case .Uint, .Uint_Vec2, .Uint_Vec3, .Uint_Vec4:
        return gl.UNSIGNED_INT
    case .Float, .Float_Vec2, .Float_Vec3, .Float_Vec4:
        return gl.FLOAT
    case .Double, .Double_Vec2, .Double_Vec3, .Double_Vec4:
        panic("double precision vertex attributes are not supported on WebGL")
    case:
        return 0
    }
}

get_vertex_attribute_size :: proc(type: renderer.Vertex_Attribute_Type) -> int {
    switch type {
    case .Int, .Uint, .Float:
        return 1
    case .Int_Vec2, .Uint_Vec2, .Float_Vec2:
        return 2
    case .Int_Vec3, .Uint_Vec3, .Float_Vec3:
        return 3
    case .Int_Vec4, .Uint_Vec4, .Float_Vec4:
        return 4
    case .Double, .Double_Vec2, .Double_Vec3, .Double_Vec4:
        panic("double precision vertex attributes are not supported on WebGL")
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

get_index_type :: proc(type: renderer.Index_Type) -> gl.Enum {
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

    vertex_spec.id = gl.CreateVertexArray()

    gl.BindVertexArray(vertex_spec.id)

    attribute_index: i32

    for vertex_buffer_desc in vertex_buffer_descs {
        vertex_buffer, ok := hm.get(&state.buffers, vertex_buffer_desc.handle)

        if !ok {
            continue
        }

        gl.BindBuffer(gl.ARRAY_BUFFER, vertex_buffer.id)

        divisor := get_vertex_divisor(vertex_buffer_desc.divisor)

        for attribute in vertex_buffer_desc.layout.attributes {
            type := get_vertex_attribute_type(attribute.type)
            size := get_vertex_attribute_size(attribute.type)

            gl.EnableVertexAttribArray(attribute_index)

            switch type {
            case gl.INT, gl.UNSIGNED_INT:
                gl.VertexAttribIPointer(attribute_index, size, type, int(vertex_buffer_desc.layout.stride), uintptr(attribute.offset))
            case gl.FLOAT:
                gl.VertexAttribPointer(attribute_index, size, type, false, int(vertex_buffer_desc.layout.stride), uintptr(attribute.offset))
            case:
                panic("unsupported vertex attribute type on WebGL")
            }

            gl.VertexAttribDivisor(u32(attribute_index), divisor)

            attribute_index += 1
        }
    }

    index_buffer, ok := hm.get(&state.buffers, index_buffer_desc.handle)

    if ok {
        vertex_spec.index_type = get_index_type(index_buffer_desc.type)
        vertex_spec.index_size = get_index_size(index_buffer_desc.type)

        gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, index_buffer.id)
    }

    handle, _ := hm.add(&state.vertex_specs, vertex_spec)

    return handle
}

delete_vertex_spec :: proc(handle: renderer.Vertex_Spec_Handle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    gl.DeleteVertexArray(vertex_spec.id)

    hm.remove(&state.vertex_specs, handle)
}
