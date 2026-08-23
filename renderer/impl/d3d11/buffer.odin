package renderer_d3d11

import hm "core:container/handle_map"
import mem "core:mem"
import d3d11 "vendor:directx/d3d11"

import renderer "../.."

Buffer :: struct {
    handle: renderer.Buffer_Handle,
    id: ^d3d11.IBuffer,
    type: renderer.Buffer_Type,
    usage: renderer.Buffer_Usage,
    size: i32,
}

get_buffer_usage :: proc(usage: renderer.Buffer_Usage) -> d3d11.USAGE {
    switch usage {
    case .Static:
        return .IMMUTABLE
    case .Dynamic:
        return .DEFAULT
    case .Stream:
        return .DYNAMIC
    case:
        return .DEFAULT
    }
}

get_buffer_cpu_access_flags :: proc(usage: renderer.Buffer_Usage) -> d3d11.CPU_ACCESS_FLAGS {
    switch usage {
    case .Stream:
        return {.WRITE}
    case .Static, .Dynamic:
        return {}
    case:
        return {}
    }
}

get_buffer_bind_flags :: proc(type: renderer.Buffer_Type) -> d3d11.BIND_FLAGS {
    switch type {
    case .Vertex:
        return {.VERTEX_BUFFER}
    case .Index:
        return {.INDEX_BUFFER}
    case .Uniform:
        return {.CONSTANT_BUFFER}
    case .Storage:
        return {.SHADER_RESOURCE, .UNORDERED_ACCESS}
    case:
        return {}
    }
}

create_native_buffer :: proc(type: renderer.Buffer_Type, usage: renderer.Buffer_Usage, size: i32, data: rawptr) -> ^d3d11.IBuffer {
    if size <= 0 {
        return nil
    }

    desc := d3d11.BUFFER_DESC{
        ByteWidth = u32(size),
        Usage = get_buffer_usage(usage),
        BindFlags = get_buffer_bind_flags(type),
        CPUAccessFlags = get_buffer_cpu_access_flags(usage),
    }

    initial_data: d3d11.SUBRESOURCE_DATA
    initial_data_ptr: ^d3d11.SUBRESOURCE_DATA

    if data != nil {
        initial_data.pSysMem = data
        initial_data_ptr = &initial_data
    }

    id: ^d3d11.IBuffer
    state.device->CreateBuffer(&desc, initial_data_ptr, &id)

    return id
}

create_buffer :: proc(type: renderer.Buffer_Type, usage: renderer.Buffer_Usage, size: i32 = 0, data: rawptr = nil) -> renderer.Buffer_Handle {
    buffer: Buffer
    buffer.type = type
    buffer.usage = usage
    buffer.size = size
    buffer.id = create_native_buffer(type, usage, size, data)

    handle, _ := hm.add(&state.buffers, buffer)

    return handle
}

delete_buffer :: proc(handle: renderer.Buffer_Handle) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    if buffer.id != nil {
        buffer.id->Release()
    }

    hm.remove(&state.buffers, handle)
}

write_buffer_data :: proc(handle: renderer.Buffer_Handle, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.usage != .Static, "cannot call write_buffer_data() on a static buffer, recreate it instead")

    if buffer.id != nil {
        buffer.id->Release()
    }

    buffer.size = i32(size)
    buffer.id = create_native_buffer(buffer.type, buffer.usage, buffer.size, data)
}

update_buffer_data :: proc(handle: renderer.Buffer_Handle, offset: int, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.usage != .Static, "cannot call update_buffer_data() on a static buffer, recreate it instead")

    if buffer.usage == .Stream {
        mapped: d3d11.MAPPED_SUBRESOURCE

        state.device_context->Map(buffer.id, 0, .WRITE_NO_OVERWRITE, {}, &mapped)
        mem.copy(rawptr(uintptr(mapped.pData) + uintptr(offset)), data, size)
        state.device_context->Unmap(buffer.id, 0)
    } else {
        box := d3d11.BOX{
            left = u32(offset),
            right = u32(offset + size),
            top = 0,
            bottom = 1,
            front = 0,
            back = 1,
        }

        state.device_context->UpdateSubresource(buffer.id, 0, &box, data, 0, 0)
    }
}

bind_uniform_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.type == .Uniform, "bind_uniform_buffer() can only be called on a uniform buffer")

    buffers := [1]^d3d11.IBuffer{buffer.id}

    state.device_context->VSSetConstantBuffers(binding, 1, &buffers[0])
    state.device_context->PSSetConstantBuffers(binding, 1, &buffers[0])
}

bind_storage_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.type == .Storage, "bind_storage_buffer() can only be called on a storage buffer")

    panic("bind_storage_buffer() is not implemented yet on d3d11")
}
