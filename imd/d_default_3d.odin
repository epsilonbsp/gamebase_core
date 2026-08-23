package imd

import glm "core:math/linalg/glsl"

make_color_vertex_3d :: proc(position: [3]f32, color: u32) -> Base_Vertex {
    return {
        mode = .Default,
        position = position,
        tex_index = -1,
        color = color,
    }
}

make_texture_vertex_3d :: proc(position: [3]f32, tex_coord: [2]f32, tex_index: i32, color: u32) -> Base_Vertex {
    return {
        mode = .Default,
        position = position,
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
    }
}

draw_3d_triangle :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    add_base_vertex(
        make_color_vertex_3d(point0, color),
        make_color_vertex_3d(point1, color),
        make_color_vertex_3d(point2, color),
    )
}

draw_3d_quad :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, point3: [3]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    add_base_vertex(
        make_color_vertex_3d(point0, color),
        make_color_vertex_3d(point1, color),
        make_color_vertex_3d(point2, color),
        make_color_vertex_3d(point0, color),
        make_color_vertex_3d(point2, color),
        make_color_vertex_3d(point3, color),
    )
}

draw_3d_convex :: proc(points: [][3]f32, color: u32) {
    if len(points) < 3 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    first := points[0]

    for i in 1 ..< len(points) - 1 {
        current := points[i]
        next := points[(i + 1) % len(points)]

        add_base_vertex(
            make_color_vertex_3d(first, color),
            make_color_vertex_3d(current, color),
            make_color_vertex_3d(next, color),
        )
    }
}

draw_3d_rect_p :: proc(position: [3]f32, size: [2]f32, pivot: [2]f32, basis: Basis, color: u32) {
    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))

    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)

    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y

    add_base_vertex(
        make_color_vertex_3d(point_a, color),
        make_color_vertex_3d(point_b, color),
        make_color_vertex_3d(point_c, color),
        make_color_vertex_3d(point_a, color),
        make_color_vertex_3d(point_c, color),
        make_color_vertex_3d(point_d, color),
    )
}

draw_3d_rect :: proc(position: [3]f32, size: [2]f32, basis: Basis, color: u32) {
    #force_inline draw_3d_rect_p(position, size, {0.5, 0.5}, basis, color)
}

draw_3d_rect_tl :: proc(position: [3]f32, size: [2]f32, basis: Basis, color: u32) {
    #force_inline draw_3d_rect_p(position, size, {0, 1}, basis, color)
}

draw_3d_rect_pa :: proc(position: [3]f32, size: [2]f32, point_at: [3]f32, color: u32) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_rect_p(position, size, {0.5, 0.5}, {normal, tangent}, color)
}

draw_3d_rect_bb :: proc(position: [3]f32, size: [2]f32, color: u32) {
    draw_3d_rect_pa(position, size, get_camera_position(), color)
}

draw_3d_sprite_p :: proc(position: [3]f32, size: [2]f32, pivot: [2]f32, basis: Basis, sprite: Sprite, color: u32 = 0xffffffff) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(sprite.texture)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))

    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)

    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y

    add_base_vertex(
        make_texture_vertex_3d(point_a, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_3d(point_b, {sprite.bounds.right, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_3d(point_c, {sprite.bounds.right, sprite.bounds.top}, tex_index, color),
        make_texture_vertex_3d(point_a, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_3d(point_c, {sprite.bounds.right, sprite.bounds.top}, tex_index, color),
        make_texture_vertex_3d(point_d, {sprite.bounds.left, sprite.bounds.top}, tex_index, color),
    )
}

draw_3d_sprite :: proc(position: [3]f32, size: [2]f32, basis: Basis, sprite: Sprite, color: u32 = 0xffffffff) {
    #force_inline draw_3d_sprite_p(position, size, {0.5, 0.5}, basis, sprite, color)
}

draw_3d_sprite_tl :: proc(position: [3]f32, size: [2]f32, basis: Basis, sprite: Sprite, color: u32 = 0xffffffff) {
    #force_inline draw_3d_sprite_p(position, size, {0, 1}, basis, sprite, color)
}

draw_3d_sprite_pa :: proc(position: [3]f32, size: [2]f32, point_at: [3]f32, sprite: Sprite, color: u32 = 0xffffffff) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_sprite_p(position, size, {0.5, 0.5}, {normal, tangent}, sprite, color)
}

draw_3d_sprite_bb :: proc(position: [3]f32, size: [2]f32, sprite: Sprite, color: u32 = 0xffffffff) {
    draw_3d_sprite_pa(position, size, get_camera_position(), sprite, color)
}
