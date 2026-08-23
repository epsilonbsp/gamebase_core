package renderer_webgl

import hm "core:container/handle_map"
import "core:fmt"
import "core:mem"
import "core:strings"
import glm "core:math/linalg/glsl"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Uniform_Info :: struct {
    location: i32,
    kind: gl.Enum,
    size: int,
}

Shader :: struct {
    handle: renderer.Shader_Handle,
    id: gl.Program,
    uniforms: map[string]Uniform_Info,
}

get_uniforms_from_program :: proc(program: gl.Program) -> map[string]Uniform_Info {
    uniforms := make(map[string]Uniform_Info)

    count := int(gl.GetProgramParameter(program, gl.ACTIVE_UNIFORMS))
    name_buf: [256]byte

    for i in 0 ..< count {
        info := gl.GetActiveUniform(program, u32(i), name_buf[:])
        name := info.name

        location := gl.GetUniformLocation(program, name)

        if location < 0 {
            continue
        }

        uniforms[strings.clone(name)] = {location = location, kind = info.type, size = info.size}
    }

    return uniforms
}

load_shader_from_spec :: proc(spec: renderer.Shader_Spec) -> (program: gl.Program, ok: bool) {
    vs_source: string
    fs_source: string

    for source in spec.sources {
        if source.load_type == .Path {
            panic("loading shader source from a file path is not supported on WebGL")
        }

        text := string(source.data)

        switch source.type {
        case "vertex":
            vs_source = text
        case "fragment":
            fs_source = text
        case:
            panic("unsupported shader type on WebGL (only vertex/fragment are available)")
        }
    }

    if vs_source == "" {
        fmt.println("ERROR: shader spec is missing a vertex source")

        return {}, false
    }

    if fs_source == "" {
        fmt.println("ERROR: shader spec is missing a fragment source")

        return {}, false
    }

    return gl.CreateProgramFromStrings({vs_source}, {fs_source})
}

load_shader :: proc(key: string) -> renderer.Shader_Handle {
    shader: Shader

    spec, ok := renderer.get_shader_spec(key)

    if !ok {
        fmt.printfln("ERROR: Failed to get shader spec by key: '%s'", key)

        return {}
    }

    shader.id, ok = load_shader_from_spec(spec)

    if !ok {
        fmt.printfln("ERROR: Failed to load shader: '%s'", key)

        return {}
    }

    shader.uniforms = get_uniforms_from_program(shader.id)

    handle, _ := hm.add(&state.shaders, shader)

    return handle
}

unload_shader :: proc(handle: renderer.Shader_Handle) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    delete(shader.uniforms)
    gl.DeleteProgram(shader.id)

    hm.remove(&state.shaders, handle)
}

bind_shader :: proc(handle: renderer.Shader_Handle) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    gl.UseProgram(shader.id)
}

set_shader_uniform :: proc(handle: renderer.Shader_Handle, name: string, data: rawptr) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

    loc, lok := shader.uniforms[name]

    if !lok {
        return
    }

    if data == nil {
        return
    }

    gl.UseProgram(shader.id)

    switch loc.kind {
    case gl.BOOL, gl.INT:
        gl.Uniform1iv(loc.location, mem.slice_ptr((^i32)(data), 1))
    case gl.INT_VEC2:
        gl.Uniform2iv(loc.location, mem.slice_ptr((^glm.ivec2)(data), 1))
    case gl.INT_VEC3:
        gl.Uniform3iv(loc.location, mem.slice_ptr((^glm.ivec3)(data), 1))
    case gl.INT_VEC4:
        gl.Uniform4iv(loc.location, mem.slice_ptr((^glm.ivec4)(data), 1))
    case gl.UNSIGNED_INT:
        gl.Uniform1uiv(loc.location, (^u32)(data)^)
    case gl.UNSIGNED_INT_VEC2:
        gl.Uniform2uiv(loc.location, (^glm.uvec2)(data)^)
    case gl.UNSIGNED_INT_VEC3:
        gl.Uniform3uiv(loc.location, (^glm.uvec3)(data)^)
    case gl.UNSIGNED_INT_VEC4:
        gl.Uniform4uiv(loc.location, (^glm.uvec4)(data)^)
    case gl.FLOAT:
        gl.Uniform1fv(loc.location, mem.slice_ptr((^f32)(data), 1))
    case gl.FLOAT_VEC2:
        gl.Uniform2fv(loc.location, mem.slice_ptr((^glm.vec2)(data), 1))
    case gl.FLOAT_VEC3:
        gl.Uniform3fv(loc.location, mem.slice_ptr((^glm.vec3)(data), 1))
    case gl.FLOAT_VEC4:
        gl.Uniform4fv(loc.location, mem.slice_ptr((^glm.vec4)(data), 1))
    case gl.FLOAT_MAT2:
        gl.UniformMatrix2fv(loc.location, (^glm.mat2)(data)^)
    case gl.FLOAT_MAT3:
        gl.UniformMatrix3fv(loc.location, (^glm.mat3)(data)^)
    case gl.FLOAT_MAT4:
        gl.UniformMatrix4fv(loc.location, (^glm.mat4)(data)^)
    case gl.SAMPLER_2D:
        gl.Uniform1iv(loc.location, mem.slice_ptr((^i32)(data), loc.size))
    }
}

get_shader_uniform_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return 0
    }

    block_index := gl.GetUniformBlockIndex(shader.id, name)

    if block_index < 0 {
        return 0
    }

    binding: i32
    gl.GetActiveUniformBlockParameter(shader.id, block_index, gl.UNIFORM_BLOCK_BINDING, &binding)

    return u32(binding)
}

get_shader_storage_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    panic("get_shader_storage_block_binding() is not supported on WebGL")
}

dispatch_shader_compute :: proc(group_count_x: i32, group_count_y: i32, group_count_z: i32) {
    panic("dispatch_shader_compute() is not supported on WebGL")
}
