package imd

import glm "core:math/linalg/glsl"

Arc_Billboard_Mode :: enum {
    None,
    Segments,
    Whole,
}

eval_arc_point_3d :: proc(center: [3]f32, radius: f32, tangent0: [3]f32, bitangent0: [3]f32, angle: f32) -> (position: [3]f32, tangent: [3]f32) {
    c := glm.cos(angle)
    s := glm.sin(angle)

    position = center + radius * (c * tangent0 + s * bitangent0)
    tangent = -s * tangent0 + c * bitangent0

    return
}

draw_3d_arc_t :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, normal: [3]f32, point_at: [3]f32, color: u32, segments: i32, $MODE: Arc_Billboard_Mode) {
    check_command(.Base, base_drawer.default_shader)

    plane_normal := normal

    when MODE == .Whole {
        plane_normal = glm.normalize(point_at - center)
    }

    tangent0 := glm.normalize(glm.cross(WORLD_UP, plane_normal))
    bitangent0 := glm.cross(plane_normal, tangent0)

    dir := plane_normal

    when MODE == .Segments {
        dir = point_at
    }

    BILLBOARD_SEGMENTS :: MODE == .Segments

    half_width := width * 0.5
    prev_pos, prev_tangent := eval_arc_point_3d(center, radius, tangent0, bitangent0, angle0)
    prev_perp := calc_ribbon_perp(prev_pos, prev_tangent, dir, half_width, BILLBOARD_SEGMENTS)

    for i := 1; i <= int(segments); i += 1 {
        t := f32(i) / f32(segments)
        angle := angle0 + (angle1 - angle0) * t
        position, tangent := eval_arc_point_3d(center, radius, tangent0, bitangent0, angle)
        perp := calc_ribbon_perp(position, tangent, dir, half_width, BILLBOARD_SEGMENTS)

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

draw_3d_arc :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, angle0, angle1, width, normal, {}, color, segments, .None)
}

draw_3d_arc_pa :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, normal: [3]f32, point_at: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, angle0, angle1, width, normal, point_at, color, segments, .Segments)
}

draw_3d_arc_pa2 :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, point_at: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, angle0, angle1, width, {}, point_at, color, segments, .Whole)
}

draw_3d_arc_bb :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    draw_3d_arc_t(center, radius, angle0, angle1, width, normal, get_camera_position(), color, segments, .Segments)
}

draw_3d_arc_bb2 :: proc(center: [3]f32, radius: f32, angle0: f32, angle1: f32, width: f32, color: u32, segments: i32) {
    draw_3d_arc_t(center, radius, angle0, angle1, width, {}, get_camera_position(), color, segments, .Whole)
}

draw_3d_ring :: proc(center: [3]f32, radius: f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, 0, glm.PI * 2, width, normal, {}, color, segments, .None)
}

draw_3d_ring_pa :: proc(center: [3]f32, radius: f32, width: f32, normal: [3]f32, point_at: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, 0, glm.PI * 2, width, normal, point_at, color, segments, .Segments)
}

draw_3d_ring_pa2 :: proc(center: [3]f32, radius: f32, width: f32, point_at: [3]f32, color: u32, segments: i32) {
    #force_inline draw_3d_arc_t(center, radius, 0, glm.PI * 2, width, {}, point_at, color, segments, .Whole)
}

draw_3d_ring_bb :: proc(center: [3]f32, radius: f32, width: f32, normal: [3]f32, color: u32, segments: i32) {
    draw_3d_arc_t(center, radius, 0, glm.PI * 2, width, normal, get_camera_position(), color, segments, .Segments)
}

draw_3d_ring_bb2 :: proc(center: [3]f32, radius: f32, width: f32, color: u32, segments: i32) {
    draw_3d_arc_t(center, radius, 0, glm.PI * 2, width, {}, get_camera_position(), color, segments, .Whole)
}
