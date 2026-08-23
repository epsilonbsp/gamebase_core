package imd

import glm "core:math/linalg/glsl"

make_grid_vertex_3d :: proc(position: [3]f32, tex_coord: [2]f32, color: u32, cell_size: [2]f32, line_width: f32) -> Base_Vertex {
    return {
        position = position,
        tex_coord = tex_coord,
        color = color,
        params0 = {cell_size.x, cell_size.y, line_width, 0},
    }
}

draw_3d_grid_p :: proc(position: [3]f32, size: [2]f32, pivot: [2]f32, basis: Basis, cell_size: [2]f32, line_width: f32, color: u32) {
    check_command(.Base, base_drawer.grid_shader)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))
    origin := position - basis.tangent * (size.x * pivot.x) - bitangent * (size.y * pivot.y)
    point_a := origin
    point_b := origin + basis.tangent * size.x
    point_c := origin + basis.tangent * size.x + bitangent * size.y
    point_d := origin + bitangent * size.y
    extent := size * 0.5

    add_base_vertex(
        make_grid_vertex_3d(point_a, {-extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_3d(point_b, {extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_3d(point_c, {extent.x, extent.y}, color, cell_size, line_width),
        make_grid_vertex_3d(point_a, {-extent.x, -extent.y}, color, cell_size, line_width),
        make_grid_vertex_3d(point_c, {extent.x, extent.y}, color, cell_size, line_width),
        make_grid_vertex_3d(point_d, {-extent.x, extent.y}, color, cell_size, line_width),
    )
}

draw_3d_grid :: proc(position: [3]f32, size: [2]f32, basis: Basis, cell_size: [2]f32, line_width: f32, color: u32) {
    #force_inline draw_3d_grid_p(position, size, {0.5, 0.5}, basis, cell_size, line_width, color)
}

draw_3d_grid_tl :: proc(position: [3]f32, size: [2]f32, basis: Basis, cell_size: [2]f32, line_width: f32, color: u32) {
    #force_inline draw_3d_grid_p(position, size, {0, 1}, basis, cell_size, line_width, color)
}

draw_3d_grid_pa :: proc(position: [3]f32, size: [2]f32, point_at: [3]f32, cell_size: [2]f32, line_width: f32, color: u32) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_grid_p(position, size, {0.5, 0.5}, {normal, tangent}, cell_size, line_width, color)
}

draw_3d_grid_bb :: proc(position: [3]f32, size: [2]f32, cell_size: [2]f32, line_width: f32, color: u32) {
    draw_3d_grid_pa(position, size, get_camera_position(), cell_size, line_width, color)
}
