package renderer_d3d11

import hm "core:container/handle_map"
import d3d11 "vendor:directx/d3d11"
import dxgi "vendor:directx/dxgi"

import renderer "../.."

Vertex_Spec :: struct {
    handle: renderer.Vertex_Spec_Handle,
    input_layout: ^d3d11.IInputLayout,

    vertex_buffer_handles: []renderer.Buffer_Handle,
    vertex_buffer_strides: []u32,
    vertex_buffer_offsets: []u32,

    index_buffer_handle: renderer.Buffer_Handle,
    index_format: dxgi.FORMAT,
}

get_vertex_attribute_format :: proc(type: renderer.Vertex_Attribute_Type) -> dxgi.FORMAT {
    switch type {
    case .Int:
        return .R32_SINT
    case .Int_Vec2:
        return .R32G32_SINT
    case .Int_Vec3:
        return .R32G32B32_SINT
    case .Int_Vec4:
        return .R32G32B32A32_SINT
    case .Uint:
        return .R32_UINT
    case .Uint_Vec2:
        return .R32G32_UINT
    case .Uint_Vec3:
        return .R32G32B32_UINT
    case .Uint_Vec4:
        return .R32G32B32A32_UINT
    case .Float:
        return .R32_FLOAT
    case .Float_Vec2:
        return .R32G32_FLOAT
    case .Float_Vec3:
        return .R32G32B32_FLOAT
    case .Float_Vec4:
        return .R32G32B32A32_FLOAT
    case .Double, .Double_Vec2, .Double_Vec3, .Double_Vec4:
        panic("double precision vertex attributes are not supported on d3d11")
    case:
        return .UNKNOWN
    }
}

get_index_format :: proc(type: renderer.Index_Type) -> dxgi.FORMAT {
    switch type {
    case .U16:
        return .R16_UINT
    case .U32:
        return .R32_UINT
    case:
        return .UNKNOWN
    }
}

get_input_slot_class :: proc(divisor: renderer.Vertex_Divisor) -> d3d11.INPUT_CLASSIFICATION {
    switch divisor {
    case .Vertex:
        return .VERTEX_DATA
    case .Instance:
        return .INSTANCE_DATA
    case:
        return .VERTEX_DATA
    }
}

create_vertex_spec :: proc(shader: renderer.Shader_Handle, vertex_buffer_descs: []renderer.Vertex_Buffer_Desc, index_buffer_desc: renderer.Index_Buffer_Desc = {}) -> renderer.Vertex_Spec_Handle {
    if len(vertex_buffer_descs) == 0 {
        return {}
    }

    shader_data, shader_ok := hm.get(&state.shaders, shader)

    if !shader_ok {
        return {}
    }

    vertex_spec: Vertex_Spec

    vertex_spec.vertex_buffer_handles = make([]renderer.Buffer_Handle, len(vertex_buffer_descs))
    vertex_spec.vertex_buffer_strides = make([]u32, len(vertex_buffer_descs))
    vertex_spec.vertex_buffer_offsets = make([]u32, len(vertex_buffer_descs))

    element_descs := make([dynamic]d3d11.INPUT_ELEMENT_DESC, 0, 8)
    defer delete(element_descs)

    semantic_index: u32

    for vertex_buffer_desc, vertex_buffer_index in vertex_buffer_descs {
        _, ok := hm.get(&state.buffers, vertex_buffer_desc.handle)

        if !ok {
            continue
        }

        vertex_spec.vertex_buffer_handles[vertex_buffer_index] = vertex_buffer_desc.handle
        vertex_spec.vertex_buffer_strides[vertex_buffer_index] = u32(vertex_buffer_desc.layout.stride)

        input_slot_class := get_input_slot_class(vertex_buffer_desc.divisor)

        instance_step_rate: u32 = 0

        if vertex_buffer_desc.divisor == .Instance {
            instance_step_rate = 1
        }

        for attribute in vertex_buffer_desc.layout.attributes {
            append(&element_descs, d3d11.INPUT_ELEMENT_DESC{
                SemanticName = "TEXCOORD",
                SemanticIndex = semantic_index,
                Format = get_vertex_attribute_format(attribute.type),
                InputSlot = u32(vertex_buffer_index),
                AlignedByteOffset = attribute.offset,
                InputSlotClass = input_slot_class,
                InstanceDataStepRate = instance_step_rate,
            })

            semantic_index += 1
        }
    }

    state.device->CreateInputLayout(
        raw_data(element_descs[:]), u32(len(element_descs)),
        raw_data(shader_data.vertex_bytecode), uint(len(shader_data.vertex_bytecode)),
        &vertex_spec.input_layout,
    )

    _, index_ok := hm.get(&state.buffers, index_buffer_desc.handle)

    if index_ok {
        vertex_spec.index_buffer_handle = index_buffer_desc.handle
        vertex_spec.index_format = get_index_format(index_buffer_desc.type)
    }

    handle, _ := hm.add(&state.vertex_specs, vertex_spec)

    return handle
}

delete_vertex_spec :: proc(handle: renderer.Vertex_Spec_Handle) {
    vertex_spec, ok := hm.get(&state.vertex_specs, handle)

    if !ok {
        return
    }

    vertex_spec.input_layout->Release()

    delete(vertex_spec.vertex_buffer_handles)
    delete(vertex_spec.vertex_buffer_strides)
    delete(vertex_spec.vertex_buffer_offsets)

    hm.remove(&state.vertex_specs, handle)
}
