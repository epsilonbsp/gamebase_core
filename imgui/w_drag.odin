package imgui

import "core:fmt"
import "core:math"

import platform "../platform"
import imd "../imd"

drag_element :: proc($T: typeid, position: [2]f32, size: [2]f32, id: rawptr, value: T, speed: f64, vmin: T, vmax: T, format: string) -> T where T == i32 || T == f32 {
    action_state := get_rect_drag_action_state(position, size, id)

    if action_state == .Hover && was_button_pressed(._1) {
        begin_drag(T, id, value)
    }

    result := value

    if action_state == .Active {
        if platform.is_button_held(._1) {
            when T == i32 {
                delta := i64(math.round(f64(get_mouse_position().x - drag_state.start_mouse.x) * speed))
                raw := drag_state.start_value_i + delta

                if vmax > vmin {
                    raw = clamp(raw, i64(vmin), i64(vmax))
                }

                result = T(raw)
            } else {
                raw := drag_state.start_value_f + f64(get_mouse_position().x - drag_state.start_mouse.x) * speed

                if vmax > vmin {
                    raw = clamp(raw, f64(vmin), f64(vmax))
                }

                result = T(raw)
            }
        } else {
            end_drag()
        }
    }

    box_color := get_action_color(action_state, style.field_box_color)
    border_color := get_action_color(action_state, style.field_border_color)
    text_color := get_action_color(action_state, style.field_text_color)

    font := get_font(style.field_text.font_weight)
    text_buffer: [32]byte
    text := fmt.bprintf(text_buffer[:], format, result)

    text_info := imd.get_text_info(text, font, style.field_text.font_size, style.field_text.line_height)
    text_position := get_rect_box_center(position, size)

    imd.draw_2d_rect_tl(position, size, border_color)
    imd.draw_2d_rect_tl(get_rect_padding_position(position, style.field_border), get_rect_padding_space(size, style.field_border), box_color)
    imd.draw_2d_text(text_position, text, font, style.field_text.font_size, style.field_text.line_height, text_color, text_info)

    return result
}

drag_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, speed: f32, vmin: T, vmax: T, format: string) where T == i32 || T == f32 {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()

    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(cursor, get_box_remaining_width(box^), text_info.size, N)

    for i in 0 ..< N {
        position := input_position + {(input_size.x + style.field_gap.x) * f32(i), 0}

        value[i] = drag_element(T, position, input_size, rawptr(&value[i]), value[i], f64(speed), vmin, vmax, format)
    }

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    set_prev_size(row_size)
}

drag_int :: proc(label: string, value: ^i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") {
    drag_n(i32, 1, label, transmute(^[1]i32)value, speed, vmin, vmax, format)
}

drag_int2 :: proc(label: string, value: ^[2]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") {
    drag_n(i32, 2, label, value, speed, vmin, vmax, format)
}

drag_int3 :: proc(label: string, value: ^[3]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") {
    drag_n(i32, 3, label, value, speed, vmin, vmax, format)
}

drag_int4 :: proc(label: string, value: ^[4]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") {
    drag_n(i32, 4, label, value, speed, vmin, vmax, format)
}

drag_float :: proc(label: string, value: ^f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") {
    drag_n(f32, 1, label, transmute(^[1]f32)value, speed, vmin, vmax, format)
}

drag_float2 :: proc(label: string, value: ^[2]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") {
    drag_n(f32, 2, label, value, speed, vmin, vmax, format)
}

drag_float3 :: proc(label: string, value: ^[3]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") {
    drag_n(f32, 3, label, value, speed, vmin, vmax, format)
}

drag_float4 :: proc(label: string, value: ^[4]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") {
    drag_n(f32, 4, label, value, speed, vmin, vmax, format)
}
