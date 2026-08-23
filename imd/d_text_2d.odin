package imd

make_text_vertex_2d :: proc(position: [2]f32, tex_coord: [2]f32, tex_index: i32, color: u32, unit_range: [2]f32) -> Base_Vertex {
    return {
        mode = .Text,
        position = {position.x, position.y, 0},
        tex_coord = tex_coord,
        tex_index = tex_index,
        color = color,
        params0 = {unit_range.x, unit_range.y, 0, 0}
    }
}

draw_2d_text_p :: proc(position: [2]f32, pivot: [2]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    check_command(.Base, base_drawer.default_shader)
    tex_index := get_texture_index(font.texture)

    text_info := text_info != {} ? text_info : get_text_info(text, font, font_size, line_height)

    origin := position - text_info.size * pivot
    scale := font_size / font.em_size
    natural_height := (font.ascender - font.descender) * scale
    half_leading := (text_info.line_height - natural_height) * 0.5

    x := origin.x
    y := origin.y + text_info.line_height * f32(text_info.line_count - 1) - font.descender * scale + half_leading

    unit_range := [2]f32{font.distance_range / f32(font.width), font.distance_range / f32(font.height)}

    for char, i in text {
        if char == '\n' {
            x = origin.x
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

            point_a := [2]f32{quad_left, quad_bottom}
            point_b := [2]f32{quad_right, quad_bottom}
            point_c := [2]f32{quad_right, quad_top}
            point_d := [2]f32{quad_left, quad_top}

            add_base_vertex(
                make_text_vertex_2d(point_a, {glyph.uv.left, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_2d(point_b, {glyph.uv.right, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_2d(point_c, {glyph.uv.right, glyph.uv.top}, tex_index, color, unit_range),
                make_text_vertex_2d(point_a, {glyph.uv.left, glyph.uv.bottom}, tex_index, color, unit_range),
                make_text_vertex_2d(point_c, {glyph.uv.right, glyph.uv.top}, tex_index, color, unit_range),
                make_text_vertex_2d(point_d, {glyph.uv.left, glyph.uv.top}, tex_index, color, unit_range),
            )
        }

        x += glyph.advance * font_size
    }
}

draw_2d_text :: proc(position: [2]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_2d_text_p(position, {0.5, 0.5}, text, font, font_size, line_height, color, text_info, max_x)
}

draw_2d_text_tl :: proc(position: [2]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_2d_text_p(position, {0, 1}, text, font, font_size, line_height, color, text_info, max_x)
}

draw_2d_text_ml :: proc(position: [2]f32, text: string, font: ^Font, font_size: f32, line_height: f32, color: u32, text_info: Text_Info = {}, max_x: f32 = 1e30) {
    #force_inline draw_2d_text_p(position, {0, 0.5}, text, font, font_size, line_height, color, text_info, max_x)
}
