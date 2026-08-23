package renderer_gl

import hm "core:container/handle_map"
import gl "vendor:OpenGL"

import renderer "../.."

Buffer :: struct {
    handle: renderer.Buffer_Handle,
    id: u32,
    type: renderer.Buffer_Type,
    usage: renderer.Buffer_Usage,
    size: i32,
}

get_buffer_usage :: proc(usage: renderer.Buffer_Usage) -> u32 {
    switch usage {
    case .Static:
        return gl.STATIC_DRAW
    case .Dynamic:
        return gl.DYNAMIC_DRAW
    case .Stream:
        return gl.STREAM_DRAW
    case:
        return 0
    }
}

create_buffer :: proc(type: renderer.Buffer_Type, usage: renderer.Buffer_Usage, size: i32 = 0, data: rawptr = nil) -> renderer.Buffer_Handle {
    buffer: Buffer
    buffer.type = type
    buffer.usage = usage
    buffer.size = size

    gl.CreateBuffers(1, &buffer.id)
    gl.NamedBufferData(buffer.id, int(size), data, get_buffer_usage(usage))

    handle, _ := hm.add(&state.buffers, buffer)

    return handle
}

delete_buffer :: proc(handle: renderer.Buffer_Handle) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    gl.DeleteBuffers(1, &buffer.id)

    hm.remove(&state.buffers, handle)
}

write_buffer_data :: proc(handle: renderer.Buffer_Handle, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.usage != .Static, "cannot call write_buffer_data() on a static buffer, recreate it instead")

    buffer.size = i32(size)

    gl.NamedBufferData(buffer.id, size, data, get_buffer_usage(buffer.usage))
}

update_buffer_data :: proc(handle: renderer.Buffer_Handle, offset: int, size: int, data: rawptr) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.usage != .Static, "cannot call update_buffer_data() on a static buffer, recreate it instead")

    gl.NamedBufferSubData(buffer.id, offset, size, data)
}

bind_uniform_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.type == .Uniform, "bind_uniform_buffer() can only be called on a uniform buffer")

    gl.BindBufferBase(gl.UNIFORM_BUFFER, binding, buffer.id)
}

bind_storage_buffer :: proc(handle: renderer.Buffer_Handle, binding: u32) {
    buffer, ok := hm.get(&state.buffers, handle)

    if !ok {
        return
    }

    assert(buffer.type == .Storage, "bind_storage_buffer() can only be called on a storage buffer")

    gl.BindBufferBase(gl.SHADER_STORAGE_BUFFER, binding, buffer.id)
}
