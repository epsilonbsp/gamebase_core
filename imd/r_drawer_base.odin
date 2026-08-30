package imd

import renderer "../renderer"

BASE_VERTEX_CAP :: 32768

BASE_ATLAS_SIZE :: 2048
BASE_WHITE_RECT :: 4
BASE_WHITE_UV :: [2]f32{
    f32(BASE_WHITE_RECT) / 2 / f32(BASE_ATLAS_SIZE),
    f32(BASE_WHITE_RECT) / 2 / f32(BASE_ATLAS_SIZE),
}

Base_Mode :: enum u32 {
    Default,
    Text,
    RRect,
    Line,
}

Base_Vertex :: struct {
    mode: Base_Mode,
    position: [3]f32,
    tex_coord: [2]f32,
    tex_index: i32,
    color: u32,
    params0: [4]f32,
    params1: [4]f32,
}

Base_Font :: enum {
    Light,
    Regular,
    Regular_Italic,
    Medium,
    Bold,
}

base_drawer: struct {
    vertices: [dynamic]Base_Vertex,
    vertices_start: i32,
    vertices_end: i32,

    vertex_buffer: renderer.Buffer_Handle,
    vertex_spec: renderer.Vertex_Spec_Handle,

    sampler: renderer.Sampler_Handle,

    default_shader: renderer.Shader_Handle,
    grid_shader: renderer.Shader_Handle,
}

base_interface :: Buffer_Interface{
    init = proc() {
        init_buffers :: proc() {
            base_drawer.vertices = make([dynamic]Base_Vertex, 0, BASE_VERTEX_CAP)

            base_drawer.vertex_buffer = renderer.create_buffer(.Vertex, .Stream)

            base_drawer.vertex_spec = renderer.create_vertex_spec(base_drawer.default_shader, {
                {
                    handle = base_drawer.vertex_buffer,
                    layout = {
                        attributes = {
                            {.Uint, u32(offset_of(Base_Vertex, mode))},
                            {.Float_Vec3, u32(offset_of(Base_Vertex, position))},
                            {.Float_Vec2, u32(offset_of(Base_Vertex, tex_coord))},
                            {.Int, u32(offset_of(Base_Vertex, tex_index))},
                            {.Uint, u32(offset_of(Base_Vertex, color))},
                            {.Float_Vec4, u32(offset_of(Base_Vertex, params0))},
                            {.Float_Vec4, u32(offset_of(Base_Vertex, params1))},
                        },
                        stride = size_of(Base_Vertex),
                    },
                    divisor = .Vertex,
                }
            })
        }

        init_textures :: proc() {
            base_drawer.sampler = renderer.create_sampler({
                min_filter = .Linear,
                mag_filter = .Linear,
                wrap_u = .Clamp,
                wrap_v = .Clamp,
            })
        }

        init_shaders :: proc() {
            texture_units: [TEXTURE_SLOT_CAP]i32

            for i in 0 ..< TEXTURE_SLOT_CAP {
                texture_units[i] = i32(i)
            }

            base_drawer.default_shader = renderer.load_shader("imd_base_default")
            renderer.set_shader_uniform(base_drawer.default_shader, "u_texture[0]", &texture_units[0])

            base_drawer.grid_shader = renderer.load_shader("imd_base_grid")
        }

        init_shaders()
        init_buffers()
        init_textures()
    },

    destroy = proc() {
        delete(base_drawer.vertices)
    },

    get_range = proc() -> (i32, i32) {
        return base_drawer.vertices_start, base_drawer.vertices_end
    },

    reset_range = proc() {
        base_drawer.vertices_start = i32(len(base_drawer.vertices))
        base_drawer.vertices_end = base_drawer.vertices_start
    },

    write = proc() {
        if len(base_drawer.vertices) == 0 {
            return
        }

        renderer.write_buffer_data(base_drawer.vertex_buffer, len(base_drawer.vertices) * size_of(Base_Vertex), raw_data(base_drawer.vertices))
    },

    draw = proc(command: Command) {
        length := command.buffer_end - command.buffer_start

        if length == 0 {
            return
        }

        for i in 0 ..< command.textures_len {
            renderer.bind_texture(command.textures[i], u32(i))
            renderer.bind_sampler(base_drawer.sampler, u32(i))
        }

        renderer.bind_shader(command.shader)
        renderer.set_shader_uniformt(command.shader, "u_projection", command.projection)
        renderer.set_shader_uniformt(command.shader, "u_view", command.view)

        renderer.set_depth_mode(.Less_Equal)
        defer renderer.set_depth_mode(.None)

        renderer.set_blend_mode(.Alpha)
        defer renderer.set_blend_mode(.None)

        if command.clip_rect != {} {
            renderer.set_clip_rect(true, command.clip_rect.x, command.clip_rect.y, command.clip_rect.w, command.clip_rect.h)
        }

        renderer.draw_vertex(base_drawer.vertex_spec, command.buffer_start, length)

        renderer.set_clip_rect(false)
    },

    clear = proc() {
        clear(&base_drawer.vertices)
        base_drawer.vertices_start = 0
        base_drawer.vertices_end = 0
    },
}

add_base_vertex :: proc(vertex: ..Base_Vertex) {
    append(&base_drawer.vertices, ..vertex)
    base_drawer.vertices_end = i32(len(base_drawer.vertices))
}
