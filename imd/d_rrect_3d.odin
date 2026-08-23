package imd

import glm "core:math/linalg/glsl"

make_rrect_vertex_3d :: proc(position: [3]f32, color: u32, tex_coord: [2]f32, tex_index: i32, rrect_coord: [2]f32, extent: [2]f32, radius: f32) -> Base_Vertex {
    return {
        mode = .RRect,
        position = position,
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
        params0 = {rrect_coord.x, rrect_coord.y, extent.x, extent.y},
        params1 = {radius, 0, 0, 0}
    }
}

draw_3d_rrect_p :: proc(position: [3]f32, size: [2]f32, pivot: [2]f32, basis: Basis, color: u32, radius: f32 = 0) {
    check_command(.Base, base_drawer.default_shader)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))

    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)

    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y
    extent := size * 0.5

    add_base_vertex(
        make_rrect_vertex_3d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_b, color, {}, -1, {1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_d, color, {}, -1, {-1, 1}, extent, radius),
    )
}

draw_3d_rrect :: proc(position: [3]f32, size: [2]f32, basis: Basis, color: u32, radius: f32 = 0) {
    #force_inline draw_3d_rrect_p(position, size, {0.5, 0.5}, basis, color, radius)
}

draw_3d_rrect_tl :: proc(position: [3]f32, size: [2]f32, basis: Basis, color: u32, radius: f32 = 0) {
    #force_inline draw_3d_rrect_p(position, size, {0, 1}, basis, color, radius)
}

draw_3d_rrect_bb :: proc(position: [3]f32, size: [2]f32, point_at: [3]f32, color: u32, radius: f32 = 0) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_rrect_p(position, size, {0.5, 0.5}, {normal, tangent}, color, radius)
}

draw_3d_circle_p :: proc(position: [3]f32, radius: f32, pivot: [2]f32, basis: Basis, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))
    size := [2]f32{radius * 2, radius * 2}

    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)

    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y
    extent := [2]f32{radius, radius}

    add_base_vertex(
        make_rrect_vertex_3d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_b, color, {}, -1, {1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_d, color, {}, -1, {-1, 1}, extent, radius),
    )
}

draw_3d_circle :: proc(position: [3]f32, radius: f32, basis: Basis, color: u32) {
    #force_inline draw_3d_circle_p(position, radius, {0.5, 0.5}, basis, color)
}

draw_3d_circle_tl :: proc(position: [3]f32, radius: f32, basis: Basis, color: u32) {
    #force_inline draw_3d_circle_p(position, radius, {0, 1}, basis, color)
}

draw_3d_circle_bb :: proc(position: [3]f32, radius: f32, point_at: [3]f32, color: u32) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_circle_p(position, radius, {0.5, 0.5}, {normal, tangent}, color)
}

draw_3d_rsprite_p :: proc(position: [3]f32, size: [2]f32, pivot: [2]f32, basis: Basis, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(sprite.texture)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))

    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)

    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y
    extent := size * 0.5

    add_base_vertex(
        make_rrect_vertex_3d(point_a, color, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_b, color, {sprite.bounds.right, sprite.bounds.bottom}, tex_index, {1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {sprite.bounds.right, sprite.bounds.top}, tex_index, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_a, color, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, {-1, -1}, extent, radius),
        make_rrect_vertex_3d(point_c, color, {sprite.bounds.right, sprite.bounds.top}, tex_index, {1, 1}, extent, radius),
        make_rrect_vertex_3d(point_d, color, {sprite.bounds.left, sprite.bounds.top}, tex_index, {-1, 1}, extent, radius),
    )
}

draw_3d_rsprite :: proc(position: [3]f32, size: [2]f32, basis: Basis, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    #force_inline draw_3d_rsprite_p(position, size, {0.5, 0.5}, basis, sprite, radius, color)
}

draw_3d_rsprite_tl :: proc(position: [3]f32, size: [2]f32, basis: Basis, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    #force_inline draw_3d_rsprite_p(position, size, {0, 1}, basis, sprite, radius, color)
}

draw_3d_rsprite_pa :: proc(position: [3]f32, size: [2]f32, point_at: [3]f32, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_rsprite_p(position, size, {0.5, 0.5}, {normal, tangent}, sprite, radius, color)
}

draw_3d_rsprite_bb :: proc(position: [3]f32, size: [2]f32, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    draw_3d_rsprite_pa(position, size, get_camera_position(), sprite, radius, color)
}
