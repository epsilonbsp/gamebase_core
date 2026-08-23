package imd

make_grid_vertex_2d :: proc(position: [2]f32, tex_coord: [2]f32, color: u32, cell_size: [2]f32, line_width: f32) -> Base_Vertex {
    return {
        position = {position.x, position.y, 0},
        tex_coord = tex_coord,
        color = color,
        params0 = {cell_size.x, cell_size.y, line_width, 0},
    }
}

draw_2d_grid_p :: proc(position: [2]f32, size: [2]f32, pivot: [2]f32, cell_size: [2]f32, line_width: f32, color: u32) {
    check_command(.Base, base_drawer.grid_shader)

    origin := position - size * pivot
    point_a := origin
    point_b := origin + {size.x, 0}
    point_c := origin + {size.x, size.y}
    point_d := origin + {0, size.y}
    extent := size * 0.5

    add_base_vertex(
        make_grid_vertex_2d(point_a, {-extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_2d(point_b, {extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_2d(point_c, {extent.x, extent.y}, color, cell_size, line_width),
        make_grid_vertex_2d(point_a, {-extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_2d(point_c, {extent.x, extent.y}, color, cell_size, line_width),
        make_grid_vertex_2d(point_d, {-extent.x, extent.y}, color, cell_size, line_width),
    )
}

draw_2d_grid :: proc(position: [2]f32, size: [2]f32, cell_size: [2]f32, line_width: f32, color: u32) {
    #force_inline draw_2d_grid_p(position, size, {0.5, 0.5}, cell_size, line_width, color)
}

draw_2d_grid_tl :: proc(position: [2]f32, size: [2]f32, cell_size: [2]f32, line_width: f32, color: u32) {
    #force_inline draw_2d_grid_p(position, size, {0, 1}, cell_size, line_width, color)
}
