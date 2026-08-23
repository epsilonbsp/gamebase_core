package imd

import glm "core:math/linalg/glsl"

eval_bezier_2d :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, t: f32) -> (position: [2]f32, tangent: [2]f32) {
    one_minus_t := 1 - t

    position = one_minus_t * one_minus_t * point0 + 2 * one_minus_t * t * point1 + t * t * point2

    diff := 2 * one_minus_t * (point1 - point0) + 2 * t * (point2 - point1)
    length := glm.length(diff)

    tangent = length > 0 ? diff / length : {1, 0}

    return
}

eval_conic_2d :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, weights: [3]f32, t: f32) -> (position: [2]f32, tangent: [2]f32) {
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

    tangent = length > 0 ? diff / length : {1, 0}

    return
}

draw_2d_bezier :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, width: f32, color: u32, segments: i32) {
    check_command(.Base, base_drawer.default_shader)

    half_width := width * 0.5

    prev_pos, prev_tangent := eval_bezier_2d(point0, point1, point2, 0)
    prev_perp := [2]f32{-prev_tangent.y, prev_tangent.x} * half_width

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        position, tangent := eval_bezier_2d(point0, point1, point2, t)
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

draw_2d_conic :: proc(point0: [2]f32, point1: [2]f32, point2: [2]f32, weights: [3]f32, width: f32, color: u32, segments: i32) {
    check_command(.Base, base_drawer.default_shader)

    half_width := width * 0.5

    prev_pos, prev_tangent := eval_conic_2d(point0, point1, point2, weights, 0)
    prev_perp := [2]f32{-prev_tangent.y, prev_tangent.x} * half_width

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        position, tangent := eval_conic_2d(point0, point1, point2, weights, t)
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
