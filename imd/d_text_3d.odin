package imd

import glm "core:math/linalg/glsl"

make_text_vertex_3d :: proc(position: [3]f32, tex_coord: [2]f32, tex_index: i32, color: u32, unit_range: [2]f32) -> Base_Vertex {
    return {
        mode = .Text,
        position = position,
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
        params0 = {unit_range.x, unit_range.y, 0, 0}
    }
}

draw_3d_text_p :: proc(position: [3]f32, pivot: [2]f32, basis: Basis, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(font.texture)

    bitangent := glm.normalize(glm.cross(basis.normal, basis.tangent))

    text_info := text_info != {} ? text_info : get_text_info(text, font, font_size, line_height)

    origin := position - basis.tangent * (text_info.size.x * pivot.x) - bitangent * (text_info.size.y * pivot.y)
    scale := font_size / font.em_size
    natural_height := (font.ascender - font.descender) * scale
    half_leading := (text_info.line_height - natural_height) * 0.5

    x := f32(0)
    y := text_info.line_height * f32(text_info.line_count - 1) - font.descender * scale + half_leading

    unit_range := [2]f32{font.distance_range / f32(font.width), font.distance_range / f32(font.height)}

    for char, i in text {
        if char == '\n' {
            x = 0
            y -= text_info.line_height

            continue
        }

        glyph, ok := get_font_glyph(font, i32(char))

        if !ok {
            continue
        }

        if x + glyph.plane.right * font_size >= max_x {
            if text_info.line_count == 1 {
                break
            }

            x += glyph.advance * font_size

            continue
        }

        if glyph.has_shape {
            quad_left := x + glyph.plane.left * font_size
            quad_right := x + glyph.plane.right * font_size
            quad_top := y + glyph.plane.top * font_size
            quad_bottom := y + glyph.plane.bottom * font_size

            point_a := origin + basis.tangent * quad_left + bitangent * quad_bottom
            point_b := origin + basis.tangent * quad_right + bitangent * quad_bottom
            point_c := origin + basis.tangent * quad_right + bitangent * quad_top
            point_d := origin + basis.tangent * quad_left + bitangent * quad_top

            add_base_vertex(
                make_text_vertex_3d(point_a, {glyph.uv.left, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_3d(point_b, {glyph.uv.right, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_3d(point_c, {glyph.uv.right, glyph.uv.top}, tex_index, color, unit_range),
                make_text_vertex_3d(point_a, {glyph.uv.left, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_3d(point_c, {glyph.uv.right, glyph.uv.top}, tex_index, color, unit_range),
                make_text_vertex_3d(point_d, {glyph.uv.left, glyph.uv.top}, tex_index, color, unit_range),
            )
        }

        x += glyph.advance * font_size
    }
}

draw_3d_text :: proc(position: [3]f32, basis: Basis, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_3d_text_p(position, {0.5, 0.5}, basis, text, font, font_size, line_height, color, text_info, max_x)
}

draw_3d_text_tl :: proc(position: [3]f32, basis: Basis, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_3d_text_p(position, {0, 1}, basis, text, font, font_size, line_height, color, text_info, max_x)
}

draw_3d_text_ml :: proc(position: [3]f32, basis: Basis, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_3d_text_p(position, {0, 0.5}, basis, text, font, font_size, line_height, color, text_info, max_x)
}

draw_3d_text_pa :: proc(position: [3]f32, point_at: [3]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    normal := glm.normalize(point_at - position)
    tangent := glm.normalize(glm.cross(WORLD_UP, normal))

    #force_inline draw_3d_text_p(position, {0.5, 0.5}, {normal, tangent}, text, font, font_size, line_height, color, text_info, max_x)
}

draw_3d_text_bb :: proc(position: [3]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    draw_3d_text_pa(position, get_camera_position(), text, font, font_size, line_height, color, text_info, max_x)
}
