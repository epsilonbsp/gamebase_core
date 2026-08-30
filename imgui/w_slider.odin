package imgui

import "core:fmt"
import "core:math"

import platform "../platform"
import imd "../imd"

slider_element :: proc($T: typeid, position: [2]f32, size: [2]f32, id: rawptr, value: T, vmin: T, vmax: T, step: T, format: string) -> T where T == i32 || T == f32 {
    action_state := get_rect_drag_action_state(position, size, id)

    if action_state == .Hover && was_button_pressed(._1) {
        begin_drag(T, id, value)
    }

    result := value

    if action_state == .Active {
        if platform.is_button_held(._1) {
            t := clamp((get_mouse_position().x - position.x) / size.x, 0, 1)

            when T == i32 {
                span := i64(vmax) - i64(vmin)
                result = T(i64(vmin) + i64(math.round(f64(t) * f64(span))))

                if step > 0 {
                    step_i := i64(step)
                    result = T(i64(vmin) + ((i64(result) - i64(vmin) + step_i / 2) / step_i) * step_i)
                }
            } else {
                result = vmin + t * (vmax - vmin)

                if step > 0 {
                    result = vmin + math.round((result - vmin) / step) * step
                }
            }
        } else {
            end_drag()
        }
    }

    box_color := get_action_color(action_state, style.field_box_color)
    border_color := get_action_color(action_state, style.field_border_color)
    text_color := get_action_color(action_state, style.field_text_color)
    fill_color := get_action_color(action_state, style.slider_color)

    font := get_font(style.field_text.font_weight)
    text_buffer: [32]byte
    text := fmt.bprintf(text_buffer[:], format, result)

    text_info := imd.get_text_info(text, font, style.field_text.font_size, style.field_text.line_height)
    text_position := get_rect_box_center(position, size)

    content_position := get_rect_padding_position(position, style.field_border)
    content_size := get_rect_padding_space(size, style.field_border)
    fill_t := vmax > vmin ? clamp(f32((f64(result) - f64(vmin)) / f64(vmax - vmin)), 0, 1) : 0

    imd.draw_2d_rect_tl(position, size, border_color)
    imd.draw_2d_rect_tl(content_position, content_size, box_color)
    imd.draw_2d_rect_tl(content_position, {content_size.x * fill_t, content_size.y}, fill_color)
    imd.draw_2d_text(text_position, text, font, style.field_text.font_size, style.field_text.line_height, text_color, text_info)

    return result
}

slider_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, vmin: T, vmax: T, step: T, format: string) where T == i32 || T == f32 {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()

    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(cursor, get_box_remaining_width(box^), text_info.size, N)

    for i in 0 ..< N {
        position := input_position + {(input_size.x + style.field_gap.x) * f32(i), 0}

        value[i] = slider_element(T, position, input_size, rawptr(&value[i]), value[i], vmin, vmax, step, format)
    }

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    set_prev_size(row_size)
}

slider_int :: proc(label: string, value: ^i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") {
    slider_n(i32, 1, label, transmute(^[1]i32)value, vmin, vmax, step, format)
}

slider_int2 :: proc(label: string, value: ^[2]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") {
    slider_n(i32, 2, label, value, vmin, vmax, step, format)
}

slider_int3 :: proc(label: string, value: ^[3]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") {
    slider_n(i32, 3, label, value, vmin, vmax, step, format)
}

slider_int4 :: proc(label: string, value: ^[4]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") {
    slider_n(i32, 4, label, value, vmin, vmax, step, format)
}

slider_float :: proc(label: string, value: ^f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") {
    slider_n(f32, 1, label, transmute(^[1]f32)value, vmin, vmax, step, format)
}

slider_float2 :: proc(label: string, value: ^[2]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") {
    slider_n(f32, 2, label, value, vmin, vmax, step, format)
}

slider_float3 :: proc(label: string, value: ^[3]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") {
    slider_n(f32, 3, label, value, vmin, vmax, step, format)
}

slider_float4 :: proc(label: string, value: ^[4]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") {
    slider_n(f32, 4, label, value, vmin, vmax, step, format)
}
