package imd

import glm "core:math/linalg/glsl"

eval_bezier_3d :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, t: f32) -> (position: [3]f32, tangent: [3]f32) {
    one_minus_t := 1 - t

    position = one_minus_t * one_minus_t * point0 + 2 * one_minus_t * t * point1 + t * t * point2

    diff := 2 * one_minus_t * (point1 - point0) + 2 * t * (point2 - point1)
    length := glm.length(diff)

    tangent = length > 0 ? diff / length : {1, 0, 0}

    return
}

eval_conic_3d :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, weights: [3]f32, t: f32) -> (position: [3]f32, tangent: [3]f32) {
    one_minus_t := 1 - t

    b0 := one_minus_t * one_minus_t * weights.x
    b1 := 2 * one_minus_t * t * weights.y
    b2 := t * t * weights.z
    denom := b0 + b1 + b2

    numer := b0 * point0 + b1 * point1 + b2 * point2
    position = numer / denom

    db0 := -2 * one_minus_t * weights.x
    db1 := 2 * weights.y * (1 - 2 * t)
    db2 := 2 * t * weights.z
    ddenom := db0 + db1 + db2

    dnumer := db0 * point0 + db1 * point1 + db2 * point2

    diff := dnumer * denom - numer * ddenom
    length := glm.length(diff)

    tangent = length > 0 ? diff / length : {1, 0, 0}

    return
}

draw_3d_bezier_t :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, width: f32, normal: [3]f32, color: u32, segments: i32, $BILLBOARD: bool) {
    check_command(.Base, base_drawer.default_shader)

    half_width := width * 0.5

    prev_pos, prev_tangent := eval_bezier_3d(point0, point1, point2, 0)
    prev_perp := calc_ribbon_perp(prev_pos, prev_tangent, normal, half_width, BILLBOARD)

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        position, tangent := eval_bezier_3d(point0, point1, point2, t)
        perp := calc_ribbon_perp(position, tangent, normal, half_width, BILLBOARD)

        point_a := prev_pos - prev_perp
        point_b := position - perp
        point_c := position + perp
        point_d := prev_pos + prev_perp

        add_base_vertex(
            make_color_vertex_3d(point_a, color),
            make_color_vertex_3d(point_b, color),
            make_color_vertex_3d(point_c, color),
            make_color_vertex_3d(point_a, color),
            make_color_vertex_3d(point_c, color),
            make_color_vertex_3d(point_d, color),
        )

        prev_pos = position
        prev_perp = perp
    }
}

draw_3d_bezier :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    check_command(.Base, base_drawer.default_shader)

    #force_inline draw_3d_bezier_t(point0, point1, point2, width, normal, color, segments, false)
}

draw_3d_bezier_pa :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, width: f32, point_at: [3]f32, color: u32, segments: i32) {
    check_command(.Base, base_drawer.default_shader)

    #force_inline draw_3d_bezier_t(point0, point1, point2, width, point_at, color, segments, true)
}

draw_3d_bezier_bb :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, width: f32, color: u32, segments: i32) {
    draw_3d_bezier_t(point0, point1, point2, width, get_camera_position(), color, segments, true)
}

draw_3d_conic_t :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, weights: [3]f32, width: f32, normal: [3]f32, color: u32, segments: i32, $BILLBOARD: bool) {
    check_command(.Base, base_drawer.default_shader)

    half_width := width * 0.5

    prev_pos, prev_tangent := eval_conic_3d(point0, point1, point2, weights, 0)
    prev_perp := calc_ribbon_perp(prev_pos, prev_tangent, normal, half_width, BILLBOARD)

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        position, tangent := eval_conic_3d(point0, point1, point2, weights, t)
        perp := calc_ribbon_perp(position, tangent, normal, half_width, BILLBOARD)

        point_a := prev_pos - prev_perp
        point_b := position - perp
        point_c := position + perp
        point_d := prev_pos + prev_perp

        add_base_vertex(
            make_color_vertex_3d(point_a, color),
            make_color_vertex_3d(point_b, color),
            make_color_vertex_3d(point_c, color),
            make_color_vertex_3d(point_a, color),
            make_color_vertex_3d(point_c, color),
            make_color_vertex_3d(point_d, color),
        )

        prev_pos = position
        prev_perp = perp
    }
}

draw_3d_conic :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, weights: [3]f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_conic_t(point0, point1, point2, weights, width, normal, color, segments, false)
}

draw_3d_conic_pa :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, weights: [3]f32, width: f32, point_at: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_conic_t(point0, point1, point2, weights, width, point_at, color, segments, true)
}

draw_3d_conic_bb :: proc(point0: [3]f32, point1: [3]f32, point2: [3]f32, weights: [3]f32, width: f32, color: u32, segments: i32) {
    draw_3d_conic_t(point0, point1, point2, weights, width, get_camera_position(), color, segments, true)
}
