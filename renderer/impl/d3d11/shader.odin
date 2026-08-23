package renderer_d3d11

import "core:fmt"
import "core:mem"
import "core:slice"
import "core:strings"
import hm "core:container/handle_map"
import win32 "core:sys/windows"
import d3d11 "vendor:directx/d3d11"
import d3dc "vendor:directx/d3d_compiler"

import renderer "../.."

Constant_Info :: struct {
    buffer_index: int,
    offset: u32,
    size: u32,
}

Constant_Buffer :: struct {
    id: ^d3d11.IBuffer,
    slot: u32,
    shadow: []u8,
    dirty: bool,
}

Shader :: struct {
    handle: renderer.Shader_Handle,

    vertex_shader: ^d3d11.IVertexShader,
    pixel_shader: ^d3d11.IPixelShader,
    vertex_bytecode: []u8,

    vertex_constants: map[string]Constant_Info,
    vertex_buffers: []Constant_Buffer,
    vertex_block_bindings: map[string]u32,

    pixel_constants: map[string]Constant_Info,
    pixel_buffers: []Constant_Buffer,
    pixel_block_bindings: map[string]u32,
}

compile_hlsl :: proc(source: string, entry_point: cstring, target: cstring) -> (blob: ^d3dc.ID3DBlob, ok: bool) {
    error_blob: ^d3dc.ID3DBlob

    hr := d3dc.Compile(raw_data(source), uint(len(source)), nil, nil, nil, entry_point, target, 0, 0, &blob, &error_blob)

    if !win32.SUCCEEDED(hr) {
        if error_blob != nil {
            fmt.println("ERROR:", cstring(error_blob->GetBufferPointer()))
            error_blob->Release()
        }

        return nil, false
    }

    return blob, true
}

reflect_constant_buffers :: proc(bytecode: []u8) -> (constants: map[string]Constant_Info, buffers: []Constant_Buffer, block_bindings: map[string]u32) {
    reflector: ^d3d11.IShaderReflection

    hr := d3dc.Reflect(raw_data(bytecode), uint(len(bytecode)), d3d11.ID3D11ShaderReflection_UUID, (^rawptr)(&reflector))

    if !win32.SUCCEEDED(hr) {
        return
    }

    defer reflector->Release()

    desc: d3d11.SHADER_DESC
    reflector->GetDesc(&desc)

    buffers = make([]Constant_Buffer, desc.ConstantBuffers)
    constants = make(map[string]Constant_Info)
    block_bindings = make(map[string]u32)

    for i in 0 ..< int(desc.ConstantBuffers) {
        cbuffer := reflector->GetConstantBufferByIndex(u32(i))

        cbuffer_desc: d3d11.SHADER_BUFFER_DESC
        cbuffer->GetDesc(&cbuffer_desc)

        bind_desc: d3d11.SHADER_INPUT_BIND_DESC
        reflector->GetResourceBindingDescByName(cbuffer_desc.Name, &bind_desc)

        buffer_desc := d3d11.BUFFER_DESC{
            ByteWidth = cbuffer_desc.Size,
            Usage = .DYNAMIC,
            BindFlags = {.CONSTANT_BUFFER},
            CPUAccessFlags = {.WRITE},
        }

        buffers[i].slot = bind_desc.BindPoint
        buffers[i].shadow = make([]u8, cbuffer_desc.Size)
        state.device->CreateBuffer(&buffer_desc, nil, &buffers[i].id)

        block_bindings[strings.clone(string(cbuffer_desc.Name))] = bind_desc.BindPoint

        for j in 0 ..< int(cbuffer_desc.Variables) {
            variable := cbuffer->GetVariableByIndex(u32(j))

            variable_desc: d3d11.SHADER_VARIABLE_DESC
            variable->GetDesc(&variable_desc)

            constants[strings.clone(string(variable_desc.Name))] = Constant_Info{
                buffer_index = i,
                offset = variable_desc.StartOffset,
                size = variable_desc.Size,
            }
        }
    }

    return
}

load_shader :: proc(key: string) -> renderer.Shader_Handle {
    shader: Shader

    spec, ok := renderer.get_shader_spec(key)

    if !ok {
        fmt.printfln("ERROR: Failed to get shader spec by key: '%s'", key)

        return {}
    }

    vs_source: string
    ps_source: string

    for source in spec.sources {
        if source.load_type == .Path {
            panic("loading shader source from a file path is not supported on d3d11")
        }

        text := string(source.data)

        switch source.type {
        case "vertex":
            vs_source = text
        case "fragment":
            ps_source = text
        case:
            panic("unsupported shader type on d3d11 (only vertex/fragment are available)")
        }
    }

    if vs_source == "" {
        fmt.println("ERROR: shader spec is missing a vertex source")

        return {}
    }

    if ps_source == "" {
        fmt.println("ERROR: shader spec is missing a fragment source")

        return {}
    }

    vs_blob, vs_ok := compile_hlsl(vs_source, "vs_main", "vs_5_0")

    if !vs_ok {
        fmt.printfln("ERROR: Failed to compile vertex shader: '%s'", key)

        return {}
    }

    defer vs_blob->Release()

    ps_blob, ps_ok := compile_hlsl(ps_source, "ps_main", "ps_5_0")

    if !ps_ok {
        fmt.printfln("ERROR: Failed to compile fragment shader: '%s'", key)

        return {}
    }

    defer ps_blob->Release()

    vs_bytecode := mem.slice_ptr((^u8)(vs_blob->GetBufferPointer()), int(vs_blob->GetBufferSize()))
    ps_bytecode := mem.slice_ptr((^u8)(ps_blob->GetBufferPointer()), int(ps_blob->GetBufferSize()))

    state.device->CreateVertexShader(raw_data(vs_bytecode), uint(len(vs_bytecode)), nil, &shader.vertex_shader)
    state.device->CreatePixelShader(raw_data(ps_bytecode), uint(len(ps_bytecode)), nil, &shader.pixel_shader)

    shader.vertex_bytecode, _ = slice.clone(vs_bytecode)

    shader.vertex_constants, shader.vertex_buffers, shader.vertex_block_bindings = reflect_constant_buffers(vs_bytecode)
    shader.pixel_constants, shader.pixel_buffers, shader.pixel_block_bindings = reflect_constant_buffers(ps_bytecode)

    handle, _ := hm.add(&state.shaders, shader)

    return handle
}

unload_shader :: proc(handle: renderer.Shader_Handle) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    for buffer in shader.vertex_buffers {
        buffer.id->Release()
        delete(buffer.shadow)
    }

    for buffer in shader.pixel_buffers {
        buffer.id->Release()
        delete(buffer.shadow)
    }

    delete(shader.vertex_buffers)
    delete(shader.pixel_buffers)
    delete(shader.vertex_constants)
    delete(shader.pixel_constants)
    delete(shader.vertex_block_bindings)
    delete(shader.pixel_block_bindings)
    delete(shader.vertex_bytecode)

    shader.vertex_shader->Release()
    shader.pixel_shader->Release()

    hm.remove(&state.shaders, handle)
}

bind_shader :: proc(handle: renderer.Shader_Handle) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    state.current_shader = handle

    state.device_context->VSSetShader(shader.vertex_shader, nil, 0)
    state.device_context->PSSetShader(shader.pixel_shader, nil, 0)

    for buffer in shader.vertex_buffers {
        b := buffer.id
        state.device_context->VSSetConstantBuffers(buffer.slot, 1, &b)
    }

    for buffer in shader.pixel_buffers {
        b := buffer.id
        state.device_context->PSSetConstantBuffers(buffer.slot, 1, &b)
    }
}

write_shader_constant :: proc(constants: map[string]Constant_Info, buffers: []Constant_Buffer, name: string, data: rawptr) {
    info, ok := constants[name]

    if !ok {
        return
    }

    buffer := &buffers[info.buffer_index]

    mem.copy(&buffer.shadow[info.offset], data, int(info.size))
    buffer.dirty = true
}

flush_constant_buffers :: proc(buffers: []Constant_Buffer) {
    for &buffer in buffers {
        if !buffer.dirty {
            continue
        }

        mapped: d3d11.MAPPED_SUBRESOURCE

        state.device_context->Map(buffer.id, 0, .WRITE_DISCARD, {}, &mapped)
        mem.copy(mapped.pData, raw_data(buffer.shadow), len(buffer.shadow))
        state.device_context->Unmap(buffer.id, 0)

        buffer.dirty = false
    }
}

flush_current_shader_constants :: proc() {
    shader, ok := hm.get(&state.shaders, state.current_shader)

    if !ok {
        return
    }

    flush_constant_buffers(shader.vertex_buffers)
    flush_constant_buffers(shader.pixel_buffers)
}

set_shader_uniform :: proc(handle: renderer.Shader_Handle, name: string, data: rawptr) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    if data == nil {
        return
    }

    write_shader_constant(shader.vertex_constants, shader.vertex_buffers, name, data)
    write_shader_constant(shader.pixel_constants, shader.pixel_buffers, name, data)
}

get_shader_uniform_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return 0
    }

    if binding, bok := shader.vertex_block_bindings[name]; bok {
        return binding
    }

    if binding, bok := shader.pixel_block_bindings[name]; bok {
        return binding
    }

    return 0
}

get_shader_storage_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    panic("get_shader_storage_block_binding() is not implemented yet on d3d11")
}

dispatch_shader_compute :: proc(group_count_x: i32, group_count_y: i32, group_count_z: i32) {
    panic("dispatch_shader_compute() is not implemented yet on d3d11")
}
