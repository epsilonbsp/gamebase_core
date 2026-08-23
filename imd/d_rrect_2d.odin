package imd

make_rrect_vertex_2d :: proc(position: [2]f32, color: u32, tex_coord: [2]f32, tex_index: i32, rrect_coord: [2]f32, extent: [2]f32, radius: f32) -> Base_Vertex {
    return {
        mode = .RRect,
        position = {position.x, position.y, 0},
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
        params0 = {rrect_coord.x, rrect_coord.y, extent.x, extent.y},
        params1 = {radius, 0, 0, 0}
    }
}

draw_2d_rrect_p :: proc(position: [2]f32, size: [2]f32, pivot: [2]f32, color: u32, radius: f32 = 0) {
    check_command(.Base, base_drawer.default_shader)

    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}
    extent := size * 0.5

    add_base_vertex(
        make_rrect_vertex_2d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_b, color, {}, -1, {1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_d, color, {}, -1, {-1, 1}, extent, radius),
    )
}

draw_2d_rrect :: proc(position: [2]f32, size: [2]f32, color: u32, radius: f32 = 0) {
    #force_inline draw_2d_rrect_p(position, size, {0.5, 0.5}, color, radius)
}

draw_2d_rrect_tl :: proc(position: [2]f32, size: [2]f32, color: u32, radius: f32 = 0) {
    #force_inline draw_2d_rrect_p(position, size, {0, 1}, color, radius)
}

draw_2d_circle_p :: proc(position: [2]f32, radius: f32, pivot: [2]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    size := [2]f32{radius * 2, radius * 2}
    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}
    extent := [2]f32{radius, radius}

    add_base_vertex(
        make_rrect_vertex_2d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_b, color, {}, -1, {1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_a, color, {}, -1, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {}, -1, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_d, color, {}, -1, {-1, 1}, extent, radius),
    )
}

draw_2d_circle :: proc(position: [2]f32, radius: f32, color: u32) {
    #force_inline draw_2d_circle_p(position, radius, {0.5, 0.5}, color)
}

draw_2d_circle_tl :: proc(position: [2]f32, radius: f32, color: u32) {
    #force_inline draw_2d_circle_p(position, radius, {0, 1}, color)
}

draw_2d_rsprite_p :: proc(position: [2]f32, size: [2]f32, pivot: [2]f32, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(sprite.texture)

    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}
    extent := size * 0.5

    add_base_vertex(
        make_rrect_vertex_2d(point_a, color, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_b, color, {sprite.bounds.right, sprite.bounds.bottom}, tex_index, {1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {sprite.bounds.right, sprite.bounds.top}, tex_index, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_a, color, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, {-1, -1}, extent, radius),
        make_rrect_vertex_2d(point_c, color, {sprite.bounds.right, sprite.bounds.top}, tex_index, {1, 1}, extent, radius),
        make_rrect_vertex_2d(point_d, color, {sprite.bounds.left, sprite.bounds.top}, tex_index, {-1, 1}, extent, radius),
    )
}

draw_2d_rsprite :: proc(position: [2]f32, size: [2]f32, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    #force_inline draw_2d_rsprite_p(position, size, {0.5, 0.5}, sprite, radius, color)
}

draw_2d_rsprite_tl :: proc(position: [2]f32, size: [2]f32, sprite: Sprite, radius: f32 = 0, color: u32 = 0xffffffff) {
    #force_inline draw_2d_rsprite_p(position, size, {0, 1}, sprite, radius, color)
}
