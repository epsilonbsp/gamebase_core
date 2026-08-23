package renderer_gl

import hm "core:container/handle_map"
import "core:fmt"
import "core:os"
import "core:strings"
import gl "vendor:OpenGL"

import renderer "../.."

Shader :: struct {
    handle: renderer.Shader_Handle,
    id: u32,
    uniforms: gl.Uniforms,
}

get_shader_type :: proc(type: string) -> gl.Shader_Type {
    switch type {
    case "vertex":
        return .VERTEX_SHADER
    case "fragment":
        return .FRAGMENT_SHADER
    case "compute":
        return .COMPUTE_SHADER
    case "geometry":
        return .GEOMETRY_SHADER
    case "tess_control":
        return .TESS_CONTROL_SHADER
    case "tess_evaluation":
        return .TESS_EVALUATION_SHADER
    case:
        return .NONE
    }
}

load_shader_from_spec :: proc(spec: renderer.Shader_Spec) -> (program_id: u32, ok: bool) {
    shader_ids := make([dynamic]u32, 0, len(spec.sources))
    defer delete(shader_ids)

    defer for id in shader_ids {
        gl.DeleteShader(id)
    }

    for source in spec.sources {
        type := get_shader_type(source.type)

        if type == .NONE {
            fmt.println("ERROR: '%s' is not a valid shader type", source.type)

            return
        }

        shader_id: u32

        if source.load_type == .Path {
            data, err := os.read_entire_file(source.path, context.allocator)

            if err != nil {
                fmt.printfln("ERROR: Failed to open shader source: '%s'", source.path)

                return
            }

            defer delete(data)

            shader_id = gl.compile_shader_from_source(string(data), type) or_return
        } else if source.load_type == .Data {
            shader_id = gl.compile_shader_from_source(string(source.data), type) or_return
        }

        append(&shader_ids, shader_id)
    }

    return gl.create_and_link_program(shader_ids[:])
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
        err, _ := gl.get_last_error_message()

        fmt.printfln("ERROR: Failed to load shader: '%s'", key)
        fmt.println(err)

        return {}
    }

    shader.uniforms = gl.get_uniforms_from_program(shader.id)

    handle, _ := hm.add(&state.shaders, shader)

    return handle
}

unload_shader :: proc(handle: renderer.Shader_Handle) {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return
    }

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

    int_pointer := (^i32)(data)
    uint_pointer := (^u32)(data)
    float_pointer := (^f32)(data)
    double_pointer := (^f64)(data)

    #partial switch loc.kind {
    case .BOOL:
        gl.ProgramUniform1iv(shader.id, loc.location, 1, int_pointer)
    case .INT:
        gl.ProgramUniform1iv(shader.id, loc.location, 1, int_pointer)
    case .INT_VEC2:
        gl.ProgramUniform2iv(shader.id, loc.location, 1, int_pointer)
    case .INT_VEC3:
        gl.ProgramUniform3iv(shader.id, loc.location, 1, int_pointer)
    case .INT_VEC4:
        gl.ProgramUniform4iv(shader.id, loc.location, 1, int_pointer)
    case .UNSIGNED_INT:
        gl.ProgramUniform1uiv(shader.id, loc.location, 1, uint_pointer)
    case .UNSIGNED_INT_VEC2:
        gl.ProgramUniform2uiv(shader.id, loc.location, 1, uint_pointer)
    case .UNSIGNED_INT_VEC3:
        gl.ProgramUniform3uiv(shader.id, loc.location, 1, uint_pointer)
    case .UNSIGNED_INT_VEC4:
        gl.ProgramUniform4uiv(shader.id, loc.location, 1, uint_pointer)
    case .FLOAT:
        gl.ProgramUniform1fv(shader.id, loc.location, 1, float_pointer)
    case .FLOAT_VEC2:
        gl.ProgramUniform2fv(shader.id, loc.location, 1, float_pointer)
    case .FLOAT_VEC3:
        gl.ProgramUniform3fv(shader.id, loc.location, 1, float_pointer)
    case .FLOAT_VEC4:
        gl.ProgramUniform4fv(shader.id, loc.location, 1, float_pointer)
    case .FLOAT_MAT2:
        gl.ProgramUniformMatrix2fv(shader.id, loc.location, 1, false, float_pointer)
    case .FLOAT_MAT3:
        gl.ProgramUniformMatrix3fv(shader.id, loc.location, 1, false, float_pointer)
    case .FLOAT_MAT4:
        gl.ProgramUniformMatrix4fv(shader.id, loc.location, 1, false, float_pointer)
    case .DOUBLE:
        gl.ProgramUniform1dv(shader.id, loc.location, 1, double_pointer)
    case .DOUBLE_VEC2:
        gl.ProgramUniform2dv(shader.id, loc.location, 1, double_pointer)
    case .DOUBLE_VEC3:
        gl.ProgramUniform3dv(shader.id, loc.location, 1, double_pointer)
    case .DOUBLE_VEC4:
        gl.ProgramUniform4dv(shader.id, loc.location, 1, double_pointer)
    case .SAMPLER_2D:
        gl.ProgramUniform1iv(shader.id, loc.location, loc.size, int_pointer)
    }
}

get_shader_uniform_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return 0
    }

    cname := strings.clone_to_cstring(name, context.temp_allocator)
    block_index := gl.GetUniformBlockIndex(shader.id, cname)

    if block_index == gl.INVALID_INDEX {
        return 0
    }

    binding: i32
    gl.GetActiveUniformBlockiv(shader.id, block_index, gl.UNIFORM_BLOCK_BINDING, &binding)

    return u32(binding)
}

get_shader_storage_block_binding :: proc(handle: renderer.Shader_Handle, name: string) -> u32 {
    shader, ok := hm.get(&state.shaders, handle)

    if !ok {
        return 0
    }

    cname := strings.clone_to_cstring(name, context.temp_allocator)
    block_index := gl.GetProgramResourceIndex(shader.id, gl.SHADER_STORAGE_BLOCK, cname)

    if block_index == gl.INVALID_INDEX {
        return 0
    }

    props := [1]u32{gl.BUFFER_BINDING}
    binding: i32
    gl.GetProgramResourceiv(shader.id, gl.SHADER_STORAGE_BLOCK, block_index, 1, &props[0], 1, nil, &binding)

    return u32(binding)
}

dispatch_shader_compute :: proc(group_count_x: i32, group_count_y: i32, group_count_z: i32) {
    gl.DispatchCompute(u32(group_count_x), u32(group_count_y), u32(group_count_z))
    gl.MemoryBarrier(gl.ALL_BARRIER_BITS)
}
