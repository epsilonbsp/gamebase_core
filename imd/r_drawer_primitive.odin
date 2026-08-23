package imd

import glm "core:math/linalg/glsl"
import "core:mem"

import renderer "../renderer"

PRIMITIVE_INSTANCE_CAP :: 1024

PRIMITIVE_LIGHT_DIR :: [3]f32{0.4, 0.8, 0.4}
PRIMITIVE_LIGHT_COLOR :: [3]f32{1, 1, 1}
PRIMITIVE_AMBIENT_STRENGTH :: 0.3
PRIMITIVE_DIFFUSE_STRENGTH :: 0.7
PRIMITIVE_SPECULAR_STRENGTH :: 0.2
PRIMITIVE_SPECULAR_SHINE :: 32.0

Primitive_Instance :: struct {
    translation: [3]f32,
    rotation: quaternion128,
    scale: [3]f32,
    radius: f32,
    color: u32,
    wire_color: u32,
    range: [2]u32,
    shading: b32,
}

Primitive_Vertex :: struct {
    anchor: [3]f32,
    direction: [3]f32,
    normal: [3]f32,
    barycentric: [3]f32,
}

Primitive_Type :: enum {
    Box,
    Cylinder,
    Cone,
    Cone_Frustum,
    Sphere,
    Capsule,
}

Primitive_Range :: struct {
    first: u32,
    count: u32,
}

primitive_drawer: struct {
    instances: [dynamic]Primitive_Instance,
    instances_start: i32,
    instances_end: i32,

    ranges: [Primitive_Type]Primitive_Range,
    vertex_count: u32,

    main_texture: renderer.Texture_Handle,
    main_sampler: renderer.Sampler_Handle,

    instance_buffer: renderer.Buffer_Handle,
    vertex_spec: renderer.Vertex_Spec_Handle,

    shader: renderer.Shader_Handle,
}

primitive_interface :: Buffer_Interface{
    init = proc() {
        init_instance_buffer :: proc() {
            primitive_drawer.instances = make([dynamic]Primitive_Instance, 0, PRIMITIVE_INSTANCE_CAP)

            primitive_drawer.instance_buffer = renderer.create_buffer(.Vertex, .Stream)

            primitive_drawer.vertex_spec = renderer.create_vertex_spec(primitive_drawer.shader, {
                {
                    handle = primitive_drawer.instance_buffer,
                    layout = {
                        attributes = {
                            {.Float_Vec3, u32(offset_of(Primitive_Instance, translation))},
                            {.Float_Vec4, u32(offset_of(Primitive_Instance, rotation))},
                            {.Float_Vec3, u32(offset_of(Primitive_Instance, scale))},
                            {.Float, u32(offset_of(Primitive_Instance, radius))},
                            {.Uint, u32(offset_of(Primitive_Instance, color))},
                            {.Uint, u32(offset_of(Primitive_Instance, wire_color))},
                            {.Uint_Vec2, u32(offset_of(Primitive_Instance, range))},
                            {.Uint, u32(offset_of(Primitive_Instance, shading))},
                        },
                        stride = size_of(Primitive_Instance),
                    },
                    divisor = .Instance,
                }
            })
        }

        init_vertex_buffer :: proc() {
            vertices: [dynamic]Primitive_Vertex
            defer delete(vertices)

            primitive_drawer.ranges[.Box] = generate_box_primitive(&vertices)
            primitive_drawer.ranges[.Sphere] = generate_sphere_primitive(&vertices, 16)
            primitive_drawer.ranges[.Capsule] = generate_capsule_primitive(&vertices, 16)
            primitive_drawer.ranges[.Cylinder] = generate_cylinder_primitive(&vertices, 16)
            primitive_drawer.ranges[.Cone] = generate_cone_primitive(&vertices, 16)
            primitive_drawer.ranges[.Cone_Frustum] = generate_cone_frustum_primitive(&vertices, 16)

            for range in primitive_drawer.ranges {
                primitive_drawer.vertex_count = max(primitive_drawer.vertex_count, range.count)
            }

            texel_count := i32(len(vertices)) * 4
            texture_width := i32(glm.ceil(glm.sqrt(f64(texel_count))))
            texture_height := (texel_count + texture_width - 1) / texture_width

            texels := make([][4]f32, texture_width * texture_height)
            defer delete(texels)

            for vertex, i in vertices {
                texels[i * 4] = {vertex.anchor.x, vertex.anchor.y, vertex.anchor.z, 0}
                texels[i * 4 + 1] = {vertex.direction.x, vertex.direction.y, vertex.direction.z, 0}
                texels[i * 4 + 2] = {vertex.normal.x, vertex.normal.y, vertex.normal.z, 0}
                texels[i * 4 + 3] = {vertex.barycentric.x, vertex.barycentric.y, vertex.barycentric.z, 0}
            }

            primitive_drawer.main_texture = renderer.create_texture()

            renderer.write_texture_data(
                primitive_drawer.main_texture,
                texture_width, texture_height, .RGBA32F,
                mem.byte_slice(raw_data(texels), len(texels) * size_of([4]f32)),
            )

            primitive_drawer.main_sampler = renderer.create_sampler({
                min_filter = .Nearest,
                mag_filter = .Nearest,
                wrap_u = .Clamp,
                wrap_v = .Clamp,
            })
        }

        init_shaders :: proc() {
            primitive_drawer.shader = renderer.load_shader("imd_primitive")
            renderer.set_shader_uniformt(primitive_drawer.shader, "u_texture", i32(0))
        }

        init_shaders()
        init_instance_buffer()
        init_vertex_buffer()
    },

    destroy = proc() {
        delete(primitive_drawer.instances)
    },

    get_range = proc() -> (i32, i32) {
        return primitive_drawer.instances_start, primitive_drawer.instances_end
    },

    reset_range = proc() {
        primitive_drawer.instances_start = i32(len(primitive_drawer.instances))
        primitive_drawer.instances_end = primitive_drawer.instances_start
    },

    write = proc() {
        if len(primitive_drawer.instances) == 0 {
            return
        }

        renderer.write_buffer_data(primitive_drawer.instance_buffer, len(primitive_drawer.instances) * size_of(Primitive_Instance), raw_data(primitive_drawer.instances))
    },

    draw = proc(command: Command) {
        renderer.bind_texture(primitive_drawer.main_texture, 0)
        renderer.bind_sampler(primitive_drawer.main_sampler, 0)

        renderer.bind_shader(primitive_drawer.shader)
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_projection", command.projection)
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_view", command.view)
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_light_dir", glm.normalize(PRIMITIVE_LIGHT_DIR))
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_light_color", PRIMITIVE_LIGHT_COLOR)
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_ambient_strength", f32(PRIMITIVE_AMBIENT_STRENGTH))
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_diffuse_strength", f32(PRIMITIVE_DIFFUSE_STRENGTH))
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_specular_strength", f32(PRIMITIVE_SPECULAR_STRENGTH))
        renderer.set_shader_uniformt(primitive_drawer.shader, "u_specular_shine", f32(PRIMITIVE_SPECULAR_SHINE))

        renderer.set_cull_mode(.Back)
        defer renderer.set_cull_mode(.None)

        renderer.set_depth_mode(.Less_Equal)
        defer renderer.set_depth_mode(.None)

        renderer.draw_vertex_instanced(primitive_drawer.vertex_spec, 0, i32(primitive_drawer.vertex_count), i32(len(primitive_drawer.instances)))
    },

    clear = proc() {
        clear(&primitive_drawer.instances)
        primitive_drawer.instances_start = 0
        primitive_drawer.instances_end = 0
    },
}

push_primitive_instance :: proc(type: Primitive_Type) -> ^Primitive_Instance {
    check_command(.Primitive, primitive_drawer.shader)

    range := primitive_drawer.ranges[type]
    append(&primitive_drawer.instances, Primitive_Instance{range = {range.first, range.count}})
    primitive_drawer.instances_end = i32(len(primitive_drawer.instances))

    return &primitive_drawer.instances[len(primitive_drawer.instances) - 1]
}

generate_box_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    append(vertices,
        Primitive_Vertex{{-1, -1, -1}, {}, {-1, 0, 0}, {1, 1, 0}},
        Primitive_Vertex{{-1, -1,  1}, {}, {-1, 0, 0}, {0, 2, 0}},
        Primitive_Vertex{{-1,  1,  1}, {}, {-1, 0, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1, -1, -1}, {}, {-1, 0, 0}, {1, 0, 1}},
        Primitive_Vertex{{-1,  1,  1}, {}, {-1, 0, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1,  1, -1}, {}, {-1, 0, 0}, {0, 0, 2}},

        Primitive_Vertex{{ 1, -1,  1}, {}, {1, 0, 0}, {1, 1, 0}},
        Primitive_Vertex{{ 1, -1, -1}, {}, {1, 0, 0}, {0, 2, 0}},
        Primitive_Vertex{{ 1,  1, -1}, {}, {1, 0, 0}, {0, 1, 1}},
        Primitive_Vertex{{ 1, -1,  1}, {}, {1, 0, 0}, {1, 0, 1}},
        Primitive_Vertex{{ 1,  1, -1}, {}, {1, 0, 0}, {0, 1, 1}},
        Primitive_Vertex{{ 1,  1,  1}, {}, {1, 0, 0}, {0, 0, 2}},

        Primitive_Vertex{{-1, -1, -1}, {}, {0, -1, 0}, {1, 1, 0}},
        Primitive_Vertex{{ 1, -1, -1}, {}, {0, -1, 0}, {0, 2, 0}},
        Primitive_Vertex{{ 1, -1,  1}, {}, {0, -1, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1, -1, -1}, {}, {0, -1, 0}, {1, 0, 1}},
        Primitive_Vertex{{ 1, -1,  1}, {}, {0, -1, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1, -1,  1}, {}, {0, -1, 0}, {0, 0, 2}},

        Primitive_Vertex{{-1,  1,  1}, {}, {0, 1, 0}, {1, 1, 0}},
        Primitive_Vertex{{ 1,  1,  1}, {}, {0, 1, 0}, {0, 2, 0}},
        Primitive_Vertex{{ 1,  1, -1}, {}, {0, 1, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1,  1,  1}, {}, {0, 1, 0}, {1, 0, 1}},
        Primitive_Vertex{{ 1,  1, -1}, {}, {0, 1, 0}, {0, 1, 1}},
        Primitive_Vertex{{-1,  1, -1}, {}, {0, 1, 0}, {0, 0, 2}},

        Primitive_Vertex{{-1, -1,  1}, {}, {0, 0, 1}, {1, 1, 0}},
        Primitive_Vertex{{ 1, -1,  1}, {}, {0, 0, 1}, {0, 2, 0}},
        Primitive_Vertex{{ 1,  1,  1}, {}, {0, 0, 1}, {0, 1, 1}},
        Primitive_Vertex{{-1, -1,  1}, {}, {0, 0, 1}, {1, 0, 1}},
        Primitive_Vertex{{ 1,  1,  1}, {}, {0, 0, 1}, {0, 1, 1}},
        Primitive_Vertex{{-1,  1,  1}, {}, {0, 0, 1}, {0, 0, 2}},

        Primitive_Vertex{{ 1, -1, -1}, {}, {0, 0, -1}, {1, 1, 0}},
        Primitive_Vertex{{-1, -1, -1}, {}, {0, 0, -1}, {0, 2, 0}},
        Primitive_Vertex{{-1,  1, -1}, {}, {0, 0, -1}, {0, 1, 1}},
        Primitive_Vertex{{ 1, -1, -1}, {}, {0, 0, -1}, {1, 0, 1}},
        Primitive_Vertex{{-1,  1, -1}, {}, {0, 0, -1}, {0, 1, 1}},
        Primitive_Vertex{{ 1,  1, -1}, {}, {0, 0, -1}, {0, 0, 2}},
    )

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_sphere_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex, segments: i32) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    rings := segments / 2

    for lon in 0 ..< segments {
        theta := glm.PI / f32(rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        phi0 := 2.0 * glm.PI * f32(lon) / f32(segments)
        phi1 := 2.0 * glm.PI * f32(lon + 1) / f32(segments)

        p0 := [3]f32{r * glm.cos(phi0), y, r * glm.sin(phi0)}
        p1 := [3]f32{r * glm.cos(phi1), y, r * glm.sin(phi1)}

        append(vertices,
            Primitive_Vertex{{0, 1, 0}, {}, {0, 1, 0}, {1, 0, 0}},
            Primitive_Vertex{p1, {}, p1, {0, 1, 0}},
            Primitive_Vertex{p0, {}, p0, {0, 0, 1}},
        )
    }

    for lat in 1 ..< rings - 1 {
        theta0 := glm.PI * f32(lat) / f32(rings)
        theta1 := glm.PI * f32(lat + 1) / f32(rings)

        y0, r0 := glm.cos(theta0), glm.sin(theta0)
        y1, r1 := glm.cos(theta1), glm.sin(theta1)

        for lon in 0 ..< segments {
            phi0 := 2.0 * glm.PI * f32(lon) / f32(segments)
            phi1 := 2.0 * glm.PI * f32(lon + 1) / f32(segments)

            p00 := [3]f32{r0 * glm.cos(phi0), y0, r0 * glm.sin(phi0)}
            p01 := [3]f32{r0 * glm.cos(phi1), y0, r0 * glm.sin(phi1)}
            p10 := [3]f32{r1 * glm.cos(phi0), y1, r1 * glm.sin(phi0)}
            p11 := [3]f32{r1 * glm.cos(phi1), y1, r1 * glm.sin(phi1)}

            append(vertices,
                Primitive_Vertex{p00, {}, p00, {1, 1, 0}},
                Primitive_Vertex{p01, {}, p01, {0, 2, 0}},
                Primitive_Vertex{p11, {}, p11, {0, 1, 1}},

                Primitive_Vertex{p00, {}, p00, {1, 0, 1}},
                Primitive_Vertex{p11, {}, p11, {0, 1, 1}},
                Primitive_Vertex{p10, {}, p10, {0, 0, 2}},
            )
        }
    }

    for lon in 0 ..< segments {
        theta := glm.PI * f32(rings - 1) / f32(rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        phi0 := 2.0 * glm.PI * f32(lon) / f32(segments)
        phi1 := 2.0 * glm.PI * f32(lon + 1) / f32(segments)

        p0 := [3]f32{r * glm.cos(phi0), y, r * glm.sin(phi0)}
        p1 := [3]f32{r * glm.cos(phi1), y, r * glm.sin(phi1)}

        append(vertices,
            Primitive_Vertex{{0, -1, 0}, {}, {0, -1, 0}, {1, 0, 0}},
            Primitive_Vertex{p0, {}, p0, {0, 1, 0}},
            Primitive_Vertex{p1, {}, p1, {0, 0, 1}},
        )
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_capsule_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex, segments: i32) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    hemi_rings := segments / 4
    angle := glm.PI * 2 / f32(segments)

    for lon in 0 ..< segments {
        theta := (glm.PI * 0.5) / f32(hemi_rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        phi0 := angle * f32(lon)
        phi1 := angle * f32(lon + 1)

        d0 := [3]f32{r * glm.cos(phi0), y, r * glm.sin(phi0)}
        d1 := [3]f32{r * glm.cos(phi1), y, r * glm.sin(phi1)}

        append(vertices,
            Primitive_Vertex{{0, 1, 0}, {0, 1, 0}, {0, 1, 0}, {1, 0, 0}},
            Primitive_Vertex{{0, 1, 0}, d1, d1, {0, 1, 0}},
            Primitive_Vertex{{0, 1, 0}, d0, d0, {0, 0, 1}},
        )
    }

    for lat in 1 ..< hemi_rings {
        theta0 := (glm.PI * 0.5) * f32(lat) / f32(hemi_rings)
        theta1 := (glm.PI * 0.5) * f32(lat + 1) / f32(hemi_rings)

        y0, r0 := glm.cos(theta0), glm.sin(theta0)
        y1, r1 := glm.cos(theta1), glm.sin(theta1)

        for lon in 0 ..< segments {
            phi0 := angle * f32(lon)
            phi1 := angle * f32(lon + 1)

            d00 := [3]f32{r0 * glm.cos(phi0), y0, r0 * glm.sin(phi0)}
            d01 := [3]f32{r0 * glm.cos(phi1), y0, r0 * glm.sin(phi1)}
            d10 := [3]f32{r1 * glm.cos(phi0), y1, r1 * glm.sin(phi0)}
            d11 := [3]f32{r1 * glm.cos(phi1), y1, r1 * glm.sin(phi1)}

            append(vertices,
                Primitive_Vertex{{0, 1, 0}, d00, d00, {1, 1, 0}},
                Primitive_Vertex{{0, 1, 0}, d01, d01, {0, 2, 0}},
                Primitive_Vertex{{0, 1, 0}, d11, d11, {0, 1, 1}},

                Primitive_Vertex{{0, 1, 0}, d00, d00, {1, 0, 1}},
                Primitive_Vertex{{0, 1, 0}, d11, d11, {0, 1, 1}},
                Primitive_Vertex{{0, 1, 0}, d10, d10, {0, 0, 2}},
            )
        }
    }

    for lon in 0 ..< segments {
        phi0 := angle * f32(lon)
        phi1 := angle * f32(lon + 1)

        dir0 := [3]f32{glm.cos(phi0), 0, glm.sin(phi0)}
        dir1 := [3]f32{glm.cos(phi1), 0, glm.sin(phi1)}

        append(vertices,
            Primitive_Vertex{{0, 1, 0}, dir0, dir0, {1, 1, 0}},
            Primitive_Vertex{{0, 1, 0}, dir1, dir1, {0, 2, 0}},
            Primitive_Vertex{{0, -1, 0}, dir1, dir1, {0, 1, 1}},

            Primitive_Vertex{{0, 1, 0}, dir0, dir0, {1, 0, 1}},
            Primitive_Vertex{{0, -1, 0}, dir1, dir1, {0, 1, 1}},
            Primitive_Vertex{{0, -1, 0}, dir0, dir0, {0, 0, 2}},
        )
    }

    for lat in 1 ..< hemi_rings {
        theta0 := (glm.PI * 0.5) * f32(lat) / f32(hemi_rings)
        theta1 := (glm.PI * 0.5) * f32(lat + 1) / f32(hemi_rings)

        y0, r0 := glm.cos(theta0), glm.sin(theta0)
        y1, r1 := glm.cos(theta1), glm.sin(theta1)

        for lon in 0 ..< segments {
            phi0 := angle * f32(lon)
            phi1 := angle * f32(lon + 1)

            d00 := [3]f32{r0 * glm.cos(phi0), -y0, r0 * glm.sin(phi0)}
            d01 := [3]f32{r0 * glm.cos(phi1), -y0, r0 * glm.sin(phi1)}
            d10 := [3]f32{r1 * glm.cos(phi0), -y1, r1 * glm.sin(phi0)}
            d11 := [3]f32{r1 * glm.cos(phi1), -y1, r1 * glm.sin(phi1)}

            append(vertices,
                Primitive_Vertex{{0, -1, 0}, d00, d00, {1, 1, 0}},
                Primitive_Vertex{{0, -1, 0}, d11, d11, {0, 1, 1}},
                Primitive_Vertex{{0, -1, 0}, d01, d01, {0, 2, 0}},

                Primitive_Vertex{{0, -1, 0}, d00, d00, {1, 0, 1}},
                Primitive_Vertex{{0, -1, 0}, d10, d10, {0, 0, 2}},
                Primitive_Vertex{{0, -1, 0}, d11, d11, {0, 1, 1}},
            )
        }
    }

    for lon in 0 ..< segments {
        theta := (glm.PI * 0.5) / f32(hemi_rings)
        y := glm.cos(theta)
        r := glm.sin(theta)

        phi0 := angle * f32(lon)
        phi1 := angle * f32(lon + 1)

        d0 := [3]f32{r * glm.cos(phi0), -y, r * glm.sin(phi0)}
        d1 := [3]f32{r * glm.cos(phi1), -y, r * glm.sin(phi1)}

        append(vertices,
            Primitive_Vertex{{0, -1, 0}, {0, -1, 0}, {0, -1, 0}, {1, 0, 0}},
            Primitive_Vertex{{0, -1, 0}, d0, d0, {0, 1, 0}},
            Primitive_Vertex{{0, -1, 0}, d1, d1, {0, 0, 1}},
        )
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cylinder_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex, segments: i32) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        n0 := [3]f32{x0, 0, z0}
        n1 := [3]f32{x1, 0, z1}

        bottom0 := [3]f32{x0, -1, z0}
        bottom1 := [3]f32{x1, -1, z1}
        top0 := [3]f32{x0, 1, z0}
        top1 := [3]f32{x1, 1, z1}

        append(vertices,
            Primitive_Vertex{bottom0, {}, n0, {1, 1, 0}},
            Primitive_Vertex{top1,    {}, n1, {0, 1, 1}},
            Primitive_Vertex{bottom1, {}, n1, {0, 2, 0}},

            Primitive_Vertex{bottom0, {}, n0, {1, 0, 1}},
            Primitive_Vertex{top0,    {}, n0, {0, 0, 2}},
            Primitive_Vertex{top1,    {}, n1, {0, 1, 1}},
        )
    }

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        append(vertices,
            Primitive_Vertex{{0, -1, 0}, {}, {0, -1, 0}, {1, 1, 1}},
            Primitive_Vertex{{x0, -1, z0}, {}, {0, -1, 0}, {0, 2, 1}},
            Primitive_Vertex{{x1, -1, z1}, {}, {0, -1, 0}, {0, 1, 2}},
        )
    }

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        append(vertices,
            Primitive_Vertex{{0, 1, 0}, {}, {0, 1, 0}, {1, 1, 1}},
            Primitive_Vertex{{x1, 1, z1}, {}, {0, 1, 0}, {0, 2, 1}},
            Primitive_Vertex{{x0, 1, z0}, {}, {0, 1, 0}, {0, 1, 2}},
        )
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cone_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex, segments: i32) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        n0 := glm.normalize([3]f32{x0, 1, z0})
        n1 := glm.normalize([3]f32{x1, 1, z1})
        n_apex := glm.normalize(n0 + n1)

        append(vertices,
            Primitive_Vertex{{x0, -1, z0}, {}, n0, {1, 0, 0}},
            Primitive_Vertex{{0, 1, 0}, {}, n_apex, {0, 0, 1}},
            Primitive_Vertex{{x1, -1, z1}, {}, n1, {0, 1, 0}},
        )
    }

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        append(vertices,
            Primitive_Vertex{{0, -1, 0}, {}, {0, -1, 0}, {1, 1, 1}},
            Primitive_Vertex{{x0, -1, z0}, {}, {0, -1, 0}, {0, 2, 1}},
            Primitive_Vertex{{x1, -1, z1}, {}, {0, -1, 0}, {0, 1, 2}},
        )
    }

    range.count = u32(len(vertices)) - range.first

    return range
}

generate_cone_frustum_primitive :: proc(vertices: ^[dynamic]Primitive_Vertex, segments: i32) -> (range: Primitive_Range) {
    range.first = u32(len(vertices))

    angle := glm.PI * 2 / f32(segments)

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        n0 := [3]f32{x0, 0, z0}
        n1 := [3]f32{x1, 0, z1}

        bottom0 := [3]f32{x0, -1, z0}
        bottom1 := [3]f32{x1, -1, z1}

        append(vertices,
            Primitive_Vertex{bottom0, {}, n0, {1, 1, 0}},
            Primitive_Vertex{{0, 1, 0}, n1, n1, {0, 1, 1}},
            Primitive_Vertex{bottom1, {}, n1, {0, 2, 0}},

            Primitive_Vertex{bottom0, {}, n0, {1, 0, 1}},
            Primitive_Vertex{{0, 1, 0}, n0, n0, {0, 0, 2}},
            Primitive_Vertex{{0, 1, 0}, n1, n1, {0, 1, 1}},
        )
    }

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        append(vertices,
            Primitive_Vertex{{0, -1, 0}, {}, {0, -1, 0}, {1, 1, 1}},
            Primitive_Vertex{{x0, -1, z0}, {}, {0, -1, 0}, {0, 2, 1}},
            Primitive_Vertex{{x1, -1, z1}, {}, {0, -1, 0}, {0, 1, 2}},
        )
    }

    for i in 0 ..< segments {
        a0 := angle * f32(i)
        a1 := angle * f32(i + 1)

        x0, z0 := glm.cos(a0), glm.sin(a0)
        x1, z1 := glm.cos(a1), glm.sin(a1)

        append(vertices,
            Primitive_Vertex{{0, 1, 0}, {}, {0, 1, 0}, {1, 1, 1}},
            Primitive_Vertex{{0, 1, 0}, {x1, 0, z1}, {0, 1, 0}, {0, 2, 1}},
            Primitive_Vertex{{0, 1, 0}, {x0, 0, z0}, {0, 1, 0}, {0, 1, 2}},
        )
    }

    range.count = u32(len(vertices)) - range.first

    return range
}
