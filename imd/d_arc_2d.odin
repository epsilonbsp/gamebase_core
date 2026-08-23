package imd

import glm "core:math/linalg/glsl"

eval_arc_point_2d :: proc(center: [2]f32, radius: f32, angle: f32) -> (position: [2]f32, tangent: [2]f32) {
    c := glm.cos(angle)
    s := glm.sin(angle)

    position = center + radius * [2]f32{c, s}
    tangent = {-s, c}

    return
}

draw_2d_arc :: proc(center: [2]f32, radius: f32, angle0: f32, angle1: f32, width: f32, color: u32, segments: i32) {
    check_command(.Base, base_drawer.default_shader)

    half_width := width * 0.5
    prev_pos, prev_tangent := eval_arc_point_2d(center, radius, angle0)
    prev_perp := [2]f32{-prev_tangent.y, prev_tangent.x} * half_width

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        angle := angle0 + (angle1 - angle0) * t
        position, tangent := eval_arc_point_2d(center, radius, angle)
        perp := [2]f32{-tangent.y, tangent.x} * half_width

        point_a := prev_pos - prev_perp
        point_b := position - perp
        point_c := position + perp
        point_d := prev_pos + prev_perp

        add_base_vertex(
            make_color_vertex_2d(point_a, color),
            make_color_vertex_2d(point_b, color),
            make_color_vertex_2d(point_c, color),
            make_color_vertex_2d(point_a, color),
            make_color_vertex_2d(point_c, color),
            make_color_vertex_2d(point_d, color),
        )

        prev_pos = position
        prev_perp = perp
    }
}

draw_2d_ring :: proc(center: [2]f32, radius: f32, width: f32, color: u32, segments: i32) {
    #force_inline draw_2d_arc(center, radius, 0, glm.PI * 2, width, color, segments)
}
