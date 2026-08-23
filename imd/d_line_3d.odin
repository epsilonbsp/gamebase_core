package imd

import glm "core:math/linalg/glsl"

draw_3d_line :: proc(point0: [3]f32, point1: [3]f32, width: f32, normal: [3]f32, color: u32) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    dir := diff / length
    perp := glm.normalize(glm.cross(normal, dir)) * (width * 0.5)

    point_a := point0 - perp
    point_b := point1 - perp
    point_c := point1 + perp
    point_d := point0 + perp

    add_base_vertex(
        make_color_vertex_3d(point_a, color),
        make_color_vertex_3d(point_b, color),
        make_color_vertex_3d(point_c, color),
        make_color_vertex_3d(point_a, color),
        make_color_vertex_3d(point_c, color),
        make_color_vertex_3d(point_d, color),
    )
}

draw_3d_line_pa :: proc(point0: [3]f32, point1: [3]f32, width: f32, point_at: [3]f32, color: u32) {
    normal := glm.normalize(point_at - (point0 + point1) * 0.5)

    #force_inline draw_3d_line(point0, point1, width, normal, color)
}

draw_3d_line_bb :: proc(point0: [3]f32, point1: [3]f32, width: f32, color: u32) {
    draw_3d_line_pa(point0, point1, width, get_camera_position(), color)
}

draw_3d_line_arrow :: proc(point0: [3]f32, point1: [3]f32, width: f32, head_size: [2]f32, normal: [3]f32, color: u32) {
    diff := point1 - point0
    length := glm.length(diff)

    if length == 0 {
        return
    }

    check_command(.Base, base_drawer.default_shader)

    dir := diff / length
    perp := glm.normalize(glm.cross(normal, dir))

    body_end := point1 - dir * head_size.y
    head_perp := perp * (head_size.x * 0.5)

    #force_inline draw_3d_line(point0, body_end, width, normal, color)

    add_base_vertex(
        make_color_vertex_3d(point1, color),
        make_color_vertex_3d(body_end + head_perp, color),
        make_color_vertex_3d(body_end - head_perp, color),
    )
}

draw_3d_line_arrow_pa :: proc(point0: [3]f32, point1: [3]f32, width: f32, head_size: [2]f32, point_at: [3]f32, color: u32) {
    normal := glm.normalize(point_at - (point0 + point1) * 0.5)

    #force_inline draw_3d_line_arrow(point0, point1, width, head_size, normal, color)
}

draw_3d_line_arrow_bb :: proc(point0: [3]f32, point1: [3]f32, width: f32, head_size: [2]f32, color: u32) {
    draw_3d_line_arrow_pa(point0, point1, width, head_size, get_camera_position(), color)
}
