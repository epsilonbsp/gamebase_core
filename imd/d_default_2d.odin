package imd

make_color_vertex_2d :: proc(position: [2]f32, color: u32) -> Base_Vertex {
    return {
        mode = .Default,
        position = {position.x, position.y, 0},
        tex_index = -1,
        color = color,
    }
}

make_texture_vertex_2d :: proc(position: [2]f32, tex_coord: [2]f32, tex_index: i32, color: u32) -> Base_Vertex {
    return {
        mode = .Default,
        position = {position.x, position.y, 0},
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
    }
}

draw_2d_triangle :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    add_base_vertex(
        make_color_vertex_2d(point0, color),
        make_color_vertex_2d(point1, color),
        make_color_vertex_2d(point2, color),
    )
}

draw_2d_quad :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, point3: [2]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    add_base_vertex(
        make_color_vertex_2d(point0, color),
        make_color_vertex_2d(point1, color),
        make_color_vertex_2d(point2, color),
        make_color_vertex_2d(point0, color),
        make_color_vertex_2d(point2, color),
        make_color_vertex_2d(point3, color),
    )
}

draw_2d_convex :: proc(points: [][2]f32, color: u32) {
    if len(points) < 3 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    first := points[0]

    for i in 1 ..< len(points) - 1 {
        current := points[i]
        next := points[(i + 1) % len(points)]

        add_base_vertex(
            make_color_vertex_2d(first, color),
            make_color_vertex_2d(current, color),
            make_color_vertex_2d(next, color),
        )
    }
}

draw_2d_rect_p :: proc(position: [2]f32, size: [2]f32, pivot: [2]f32, color: u32) {
    check_command(.Base, base_drawer.default_shader)

    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}

    add_base_vertex(
        make_color_vertex_2d(point_a, color),
        make_color_vertex_2d(point_b, color),
        make_color_vertex_2d(point_c, color),
        make_color_vertex_2d(point_a, color),
        make_color_vertex_2d(point_c, color),
        make_color_vertex_2d(point_d, color),
    )
}

draw_2d_rect :: proc(position: [2]f32, size: [2]f32, color: u32) {
    #force_inline draw_2d_rect_p(position, size, {0.5, 0.5}, color)
}

draw_2d_rect_tl :: proc(position: [2]f32, size: [2]f32, color: u32) {
    #force_inline draw_2d_rect_p(position, size, {0, 1}, color)
}

draw_2d_sprite_p :: proc(position: [2]f32, size: [2]f32, pivot: [2]f32, sprite: Sprite, color: u32 = 0xffffffff) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(sprite.texture)

    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}

    add_base_vertex(
        make_texture_vertex_2d(point_a, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_2d(point_b, {sprite.bounds.right, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_2d(point_c, {sprite.bounds.right, sprite.bounds.top}, tex_index, color),
        make_texture_vertex_2d(point_a, {sprite.bounds.left, sprite.bounds.bottom}, tex_index, color),
        make_texture_vertex_2d(point_c, {sprite.bounds.right, sprite.bounds.top}, tex_index, color),
        make_texture_vertex_2d(point_d, {sprite.bounds.left, sprite.bounds.top}, tex_index, color),
    )
}

draw_2d_sprite :: proc(position: [2]f32, size: [2]f32, sprite: Sprite, color: u32 = 0xffffffff) {
    #force_inline draw_2d_sprite_p(position, size, {0.5, 0.5}, sprite, color)
}

draw_2d_sprite_tl :: proc(position: [2]f32, size: [2]f32, sprite: Sprite, color: u32 = 0xffffffff) {
    #force_inline draw_2d_sprite_p(position, size, {0, 1}, sprite, color)
}
