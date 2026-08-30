package imd

import glm "core:math/linalg/glsl"
import "core:mem"

import renderer "../renderer"
import platform "../platform"

WIRE_INSTANCE_CAP :: 1024

Wire_Instance :: struct {
    translation: [3]f32,
    rotation: quaternion128,
    scale: [3]f32,
    radius: f32,
    color: u32,
    range: [2]u32,
}

Wire_Vertex :: struct {
    anchor: [3]f32,
    direction: [3]f32,
}

Wire_Type :: enum {
    Box,
    Sphere,
    Capsule,
    Cylinder,
    Cone,
    Cone_Frustum,
}

Wire_Range :: struct {
    first: u32,
    count: u32,
}

wire_drawer: struct {
    instances: [dynamic]Wire_Instance,
    instances_start: i32,
    instances_end: i32,

    ranges: [Wire_Type]Wire_Range,
    vertex_count: u32,

    shader: renderer.Shader_Handle,

    main_texture: renderer.Texture_Handle,
    main_sampler: renderer.Sampler_Handle,

    instance_buffer: renderer.Buffer_Handle,
    vertex_spec: renderer.Vertex_Spec_Handle,
}

wire_interface :: Buffer_Interface{
    init = proc() {
        init_shaders :: proc() {
            wire_drawer.shader = renderer.load_shader("imd_wire")
            renderer.set_shader_uniformt(wire_drawer.shader, "u_texture", i32(0))
        }

        init_instance_buffer :: proc() {
            wire_drawer.instances = make([dynamic]Wire_Instance, 0, WIRE_INSTANCE_CAP)

            wire_drawer.instance_buffer = renderer.create_buffer(.Vertex, .Stream)

            wire_drawer.vertex_spec = renderer.create_vertex_spec(wire_drawer.shader, {
                {
                    handle = wire_drawer.instance_buffer,
                    layout = {
                        attributes = {
                            {.Float_Vec3, u32(offset_of(Wire_Instance, translation))},
                            {.Float_Vec4, u32(offset_of(Wire_Instance, rotation))},
                            {.Float_Vec3, u32(offset_of(Wire_Instance, scale))},
                            {.Float, u32(offset_of(Wire_Instance, radius))},
                            {.Uint, u32(offset_of(Wire_Instance, color))},
                            {.Uint_Vec2, u32(offset_of(Wire_Instance, range))},
                        },
                        stride = size_of(Wire_Instance),
                    },
                    divisor = .Instance,
                }
            })
        }

        init_vertex_buffer :: proc() {
            vertices: [dynamic]Wire_Vertex
            defer delete(vertices)

            wire_drawer.ranges[.Box] = generate_box_wire(&vertices)
            wire_drawer.ranges[.Sphere] = generate_sphere_wire(&vertices, 16)
            wire_drawer.ranges[.Capsule] = generate_capsule_wire(&vertices, 16)
            wire_drawer.ranges[.Cylinder] = generate_cylinder_wire(&vertices, 16)
            wire_drawer.ranges[.Cone] = generate_cone_wire(&vertices, 16)
            wire_drawer.ranges[.Cone_Frustum] = generate_cone_frustum_wire(&vertices, 16)

            for range in wire_drawer.ranges {
                wire_drawer.vertex_count = max(wire_drawer.vertex_count, range.count)
            }

            texel_count := i32(len(vertices)) * 2
            texture_width := i32(glm.ceil(glm.sqrt(f64(texel_count))))
            texture_height := (texel_count + texture_width - 1) / texture_width

            texels := make([][4]f32, texture_width * texture_height)
            defer delete(texels)

            for vertex, i in vertices {
                texels[i * 2] = {vertex.anchor.x, vertex.anchor.y, vertex.anchor.z, 0}
                texels[i * 2 + 1] = {vertex.direction.x, vertex.direction.y, vertex.direction.z, 0}
            }

            wire_drawer.main_texture = renderer.create_texture()

            renderer.write_texture_data(
                wire_drawer.main_texture,
                texture_width, texture_height, .RGBA32F,
                mem.byte_slice(raw_data(texels), len(texels) * size_of([4]f32)),
            )

            wire_drawer.main_sampler = renderer.create_sampler({
                min_filter = .Nearest,
                mag_filter = .Nearest,
                wrap_u = .Clamp,
                wrap_v = .Clamp,
            })
        }

        init_shaders()
        init_instance_buffer()
        init_vertex_buffer()
    },

    destroy = proc() {
        delete(wire_drawer.instances)
    },

    clear = proc() {
        clear(&wire_drawer.instances)
        wire_drawer.instances_start = 0
        wire_drawer.instances_end = 0
    },

    get_range = proc() -> (i32, i32) {
        return wire_drawer.instances_start, wire_drawer.instances_end
    },

    write = proc() {
        if len(wire_drawer.instances) == 0 {
            return
        }

        renderer.write_buffer_data(wire_drawer.instance_buffer, len(wire_drawer.instances) * size_of(Wire_Instance), raw_data(wire_drawer.instances))
    },

    draw = proc(command: Command) {
        renderer.bind_texture(wire_drawer.main_texture, 0)
        renderer.bind_sampler(wire_drawer.main_sampler, 0)

        renderer.bind_shader(wire_drawer.shader)
        renderer.set_shader_uniformt(wire_drawer.shader, "u_projection", command.projection)
        renderer.set_shader_uniformt(wire_drawer.shader, "u_view", command.view)
        renderer.set_shader_uniformt(wire_drawer.shader, "u_viewport", platform.get_window_size())

        renderer.set_depth_mode(.Less_Equal)
        defer renderer.set_depth_mode(.None)

        renderer.set_blend_mode(.Alpha)
        defer renderer.set_blend_mode(.None)

        renderer.draw_vertex_instanced(wire_drawer.vertex_spec, 0, i32(wire_drawer.vertex_count), i32(len(wire_drawer.instances)), .Line)
    },

    reset_range = proc() {
        wire_drawer.instances_start = i32(len(wire_drawer.instances))
        wire_drawer.instances_end = wire_drawer.instances_start
    },
}

push_wire_instance :: proc(type: Wire_Type) -> ^Wire_Instance {
    check_command(.Wire, wire_drawer.shader)

    range := wire_drawer.ranges[type]
    append(&wire_drawer.instances, Wire_Instance{range = {range.first, range.count}})
    wire_drawer.instances_end = i32(len(wire_drawer.instances))

    return &wire_drawer.instances[len(wire_drawer.instances) - 1]
}

generate_box_wire :: proc(vertices: ^[dynamic]Wire_Vertex) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    p := [8]Wire_Vertex{
        {{-1, -1,  1}, {}},
        {{ 1, -1,  1}, {}},
        {{ 1,  1,  1}, {}},
        {{-1,  1,  1}, {}},
        {{ 1, -1, -1}, {}},
        {{-1, -1, -1}, {}},
        {{-1,  1, -1}, {}},
        {{ 1,  1, -1}, {}},
    }

    append(vertices,
        p[0], p[1], p[1], p[2], p[2], p[3], p[3], p[0],
        p[4], p[5], p[5], p[6], p[6], p[7], p[7], p[4],
        p[5], p[0], p[6], p[3], p[1], p[4], p[2], p[7],
    )

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_sphere_wire :: proc(vertices: ^[dynamic]Wire_Vertex, segments: i32) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    rings := segments / 2
    top_pole := Wire_Vertex{{}, {0, 1, 0}}
    bottom_pole := Wire_Vertex{{}, {0, -1, 0}}

    num_mid_rings := max(0, rings - 1)

    mid_rings := make([][]Wire_Vertex, num_mid_rings)
    defer delete(mid_rings)

    defer for row in mid_rings {
        delete(row)
    }

    for lat in 0 ..< num_mid_rings {
        theta := glm.PI * f32(lat + 1) / f32(rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        row := make([]Wire_Vertex, segments)

        for lon in 0 ..< segments {
            phi := 2.0 * glm.PI * f32(lon) / f32(segments)
            row[lon] = {{}, {r * glm.cos(phi), y, r * glm.sin(phi)}}
        }

        mid_rings[lat] = row
    }

    for row in mid_rings {
        for lon in 0 ..< segments {
            next_lon := (lon + 1) % segments
            append(vertices, row[lon], row[next_lon])
        }
    }

    if num_mid_rings > 0 {
        for lon in 0 ..< segments {
            append(vertices, top_pole, mid_rings[0][lon])
        }
    }

    if num_mid_rings >= 2 {
        for lat in 0 ..< num_mid_rings - 1 {
            for lon in 0 ..< segments {
                append(vertices, mid_rings[lat][lon], mid_rings[lat + 1][lon])
            }
        }
    }

    if num_mid_rings > 0 {
        last_ring := mid_rings[num_mid_rings - 1]

        for lon in 0 ..< segments {
            append(vertices, last_ring[lon], bottom_pole)
        }
    } else {
        append(vertices, top_pole, bottom_pole)
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_capsule_wire :: proc(vertices: ^[dynamic]Wire_Vertex, segments: i32) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    hemi_rings := segments / 4

    top_pole := Wire_Vertex{{0, 1, 0}, {0, 1, 0}}
    bottom_pole := Wire_Vertex{{0, -1, 0}, {0, -1, 0}}

    top_ring := make([][]Wire_Vertex, hemi_rings)
    defer delete(top_ring)

    defer for row in top_ring {
        delete(row)
    }

    bottom_ring := make([][]Wire_Vertex, hemi_rings)
    defer delete(bottom_ring)

    defer for row in bottom_ring {
        delete(row)
    }

    for lat in 0 ..< hemi_rings {
        theta := (glm.PI * 0.5) * f32(lat + 1) / f32(hemi_rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        top_row := make([]Wire_Vertex, segments)
        bottom_row := make([]Wire_Vertex, segments)

        for lon in 0 ..< segments {
            phi := 2.0 * glm.PI * f32(lon) / f32(segments)
            x, z := r * glm.cos(phi), r * glm.sin(phi)

            top_row[lon] = {{0, 1, 0}, {x, y, z}}
            bottom_row[lon] = {{0, -1, 0}, {x, -y, z}}
        }

        top_ring[lat] = top_row
        bottom_ring[lat] = bottom_row
    }

    for lon in 0 ..< segments {
        append(vertices, top_pole, top_ring[0][lon])
        append(vertices, bottom_pole, bottom_ring[0][lon])
    }

    for hemi in 0 ..< 2 {
        ring := hemi == 0 ? top_ring : bottom_ring

        for lat in 0 ..< hemi_rings {
            row := ring[lat]

            for lon in 0 ..< segments {
                next_lon := (lon + 1) % segments
                append(vertices, row[lon], row[next_lon])
            }
        }

        for lat in 0 ..< hemi_rings - 1 {
            row0 := ring[lat]
            row1 := ring[lat + 1]

            for lon in 0 ..< segments {
                append(vertices, row0[lon], row1[lon])
            }
        }
    }

    for lon in 0 ..< segments {
        append(vertices, top_ring[hemi_rings - 1][lon], bottom_ring[hemi_rings - 1][lon])
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cylinder_wire :: proc(vertices: ^[dynamic]Wire_Vertex, segments: i32) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)

    bottom := make([]Wire_Vertex, segments)
    defer delete(bottom)

    top := make([]Wire_Vertex, segments)
    defer delete(top)

    for i in 0 ..< segments {
        x, z := glm.cos(angle * f32(i)), glm.sin(angle * f32(i))
        bottom[i] = {{x, -1, z}, {}}
        top[i] = {{x, 1, z}, {}}
    }

    for i in 0 ..< segments {
        j := (i + 1) % segments

        append(vertices, bottom[i], bottom[j], top[i], top[j], bottom[i], top[i])
    }

    half := segments / 2
    quarter := segments / 4

    append(vertices, bottom[0], bottom[half], bottom[quarter], bottom[quarter + half], top[0], top[half], top[quarter], top[quarter + half])

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cone_wire :: proc(vertices: ^[dynamic]Wire_Vertex, segments: i32) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)
    apex := Wire_Vertex{{0, 1, 0}, {}}

    bottom := make([]Wire_Vertex, segments)
    defer delete(bottom)

    for i in 0 ..< segments {
        x, z := glm.cos(angle * f32(i)), glm.sin(angle * f32(i))
        bottom[i] = {{x, -1, z}, {}}
    }

    for i in 0 ..< segments {
        j := (i + 1) % segments

        append(vertices, bottom[i], bottom[j], bottom[i], apex)
    }

    half := segments / 2
    quarter := segments / 4

    append(vertices, bottom[0], bottom[half], bottom[quarter], bottom[quarter + half])

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cone_frustum_wire :: proc(vertices: ^[dynamic]Wire_Vertex, segments: i32) -> (range: Wire_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)

    bottom := make([]Wire_Vertex, segments)
    defer delete(bottom)
    top := make([]Wire_Vertex, segments)
    defer delete(top)

    for i in 0 ..< segments {
        x, z := glm.cos(angle * f32(i)), glm.sin(angle * f32(i))
        bottom[i] = {{x, -1, z}, {}}
        top[i] = {{0, 1, 0}, {x, 0, z}}
    }

    for i in 0 ..< segments {
        j := (i + 1) % segments

        append(vertices, bottom[i], bottom[j], top[i], top[j], bottom[i], top[i])
    }

    half := segments / 2
    quarter := segments / 4

    append(vertices, bottom[0], bottom[half], bottom[quarter], bottom[quarter + half], top[0], top[half], top[quarter], top[quarter + half])

    range.count = u32(len(vertices)) - range.first

    return range
}
