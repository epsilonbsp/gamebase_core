package imd

import glm "core:math/linalg/glsl"

draw_2d_line_line :: proc(point0: [2]f32, point1: [2]f32, width: f32, color: u32) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    dir := diff / length
    perp := [2]f32{-dir.y, dir.x} * (width * 0.5)

    point_a := point0 - perp
    point_b := point1 - perp
    point_c := point1 + perp
    point_d := point0 + perp

    add_base_vertex(
        make_color_vertex_2d(point_a, color),
        make_color_vertex_2d(point_b, color),
        make_color_vertex_2d(point_c, color),
        make_color_vertex_2d(point_a, color),
        make_color_vertex_2d(point_c, color),
        make_color_vertex_2d(point_d, color),
    )
}

draw_2d_line_arrow :: proc(point0: [2]f32, point1: [2]f32, width: f32, head_size: [2]f32, color: u32) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    dir := diff / length
    perp := [2]f32{-dir.y, dir.x}

    body_end := point1 - dir * head_size.y
    head_perp := perp * (head_size.x * 0.5)

    #force_inline draw_2d_line_line(point0, body_end, width, color)

    add_base_vertex(
        make_color_vertex_2d(point1, color),
        make_color_vertex_2d(body_end + head_perp, color),
        make_color_vertex_2d(body_end - head_perp, color),
    )
}
