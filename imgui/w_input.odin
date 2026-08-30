package imgui

import "core:fmt"
import "core:strconv"

import imd "../imd"
import platform "../platform"

input_draw :: proc(position: [2]f32, size: [2]f32, is_focused: bool, text: string) {
    hovered := is_rect_mouse_over(position, size)

    action_state := Action_State.None
    if is_focused {
        action_state = .Active
    } else if hovered {
        action_state = .Hover
    }

    box_color := get_action_color(action_state, style.field_box_color)
    border_color := get_action_color(action_state, style.field_border_color)
    text_color := get_action_color(action_state, style.field_text_color)

    font := get_font(style.field_text.font_weight)

    box_position := get_rect_padding_position(position, style.field_border)
    box_size := get_rect_padding_space(size, style.field_border)

    content_position := get_rect_content_position(position, style.field_padding, style.field_border)
    content_size := get_rect_content_space(size, style.field_padding, style.field_border)

    ss := input_state.scroll_start

    if is_focused {
        if input_state.cursor < ss {
            ss = input_state.cursor
        }

        for ss < input_state.cursor && imd.get_text_info(text[ss:input_state.cursor], font, style.field_text.font_size, style.field_text.line_height).size.x > content_size.x {
            ss += 1
        }

        input_state.scroll_start = ss
    }

    imd.draw_2d_rect_tl(position, size, border_color)
    imd.draw_2d_rect_tl(box_position, box_size, box_color)

    if is_focused && input_has_selection() {
        lo := min(input_state.cursor, input_state.selection_start)
        hi := max(input_state.cursor, input_state.selection_start)
        lo_vis := max(lo, ss)
        hi_vis := min(hi, len(text))

        sel_x0 := content_position.x + imd.get_text_info(text[ss:lo_vis], font, style.field_text.font_size, style.field_text.line_height).size.x
        sel_x1 := content_position.x + imd.get_text_info(text[ss:hi_vis], font, style.field_text.font_size, style.field_text.line_height).size.x

        sel_x0 = clamp(sel_x0, content_position.x, position.x + size.x)
        sel_x1 = clamp(sel_x1, content_position.x, position.x + size.x)

        imd.draw_2d_rect_tl({sel_x0, content_position.y}, {sel_x1 - sel_x0, content_size.y}, style.field_border_color.active)
    }

    visible_text := text

    if is_focused {
        visible_text = text[ss:]
    }

    text_info := imd.get_text_info(visible_text, font, style.field_text.font_size, style.field_text.line_height)
    text_position := [2]f32{content_position.x, content_position.y - content_size.y / 2}

    imd.draw_2d_text_ml(text_position, visible_text, font, style.field_text.font_size, style.field_text.line_height, text_color, text_info, position.x + size.x)

    if is_focused {
        caret_text_info := imd.get_text_info(text[ss:input_state.cursor], font, style.field_text.font_size, style.field_text.line_height)
        caret_x := content_position.x + caret_text_info.size.x

        imd.draw_2d_rect_tl({caret_x, content_position.y}, {1, content_size.y}, style.field_text_color.active)
    }
}

input_text :: proc(label: string, buffer: []u8, length: ^int) {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()
    label_font := get_font(style.label_text.font_weight)
    label_text_info := imd.get_text_info(label, label_font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(cursor, get_box_remaining_width(box^), label_text_info.size, 1)

    id := rawptr(raw_data(buffer))
    is_focused, was_just_focused, was_just_unfocused := input_handle_mouse(id, input_position, input_size)

    if was_just_focused {
        resize(&input_state.buffer, len(buffer))

        copy_len := length^

        copy(input_state.buffer[:copy_len], buffer[:copy_len])
        input_state.buffer_len = copy_len

        font := get_font(style.field_text.font_weight)
        text_origin_x := get_rect_content_position(input_position, style.field_padding, style.field_border).x

        input_state.cursor = input_cursor_at_x(string(input_state.buffer[:copy_len]), font, style.field_text.font_size, text_origin_x, get_mouse_position().x)
        input_state.selection_start = input_state.cursor
    }

    if is_focused {
        input_handle_keys()

        if len(get_text_input()) > 0 {
            input_insert_text(get_text_input())
        }

        if was_key_pressed(.RETURN) || was_just_unfocused {
            copy_len := input_state.buffer_len

            copy(buffer[:copy_len], input_state.buffer[:copy_len])
            length^ = copy_len

            if was_key_pressed(.RETURN) {
                unfocus_input()
                is_focused = false
            }
        } else if was_key_pressed(.ESCAPE) {
            unfocus_input()
            is_focused = false
        }
    }

    text := is_focused ? string(input_state.buffer[:input_state.buffer_len]) : string(buffer[:length^])

    input_draw(input_position, input_size, is_focused, text)

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, label_font, style.label_text.font_size, style.label_text.line_height, style.label_color, label_text_info)
    }

    set_prev_size(row_size)
}

input_element :: proc($T: typeid, position: [2]f32, size: [2]f32, id: rawptr, value: T, format: string) -> T where T == i32 || T == f32 {
    is_focused, was_just_focused, _ := input_handle_mouse(id, position, size)

    if was_just_focused {
        when T == i32 {
            input_state.value_i = i64(value)
        } else {
            input_state.value_f = f64(value)
        }

        resize(&input_state.buffer, 32)

        buffer_str := fmt.bprintf(input_state.buffer[:], format, value)

        input_state.buffer_len = len(buffer_str)

        font := get_font(style.field_text.font_weight)
        text_origin_x := get_rect_content_position(position, style.field_padding, style.field_border).x

        input_state.cursor = input_cursor_at_x(buffer_str, font, style.field_text.font_size, text_origin_x, get_mouse_position().x)
        input_state.selection_start = input_state.cursor
    }

    result := value

    if is_focused {
        input_handle_keys()

        if len(get_text_input()) > 0 {
            input_insert_text(get_text_input())
        }

        if was_key_pressed(.RETURN) || was_key_pressed(.ESCAPE) {
            if was_key_pressed(.ESCAPE) {
                when T == i32 {
                    result = T(input_state.value_i)
                } else {
                    result = T(input_state.value_f)
                }
            }

            unfocus_input()
            is_focused = false
        } else {
            buffer_str := string(input_state.buffer[:input_state.buffer_len])

            when T == i32 {
                if v, ok := strconv.parse_i64(buffer_str); ok {
                    result = T(v)
                }
            } else {
                if v, ok := strconv.parse_f64(buffer_str); ok {
                    result = T(v)
                }
            }
        }
    }

    text_buffer: [32]byte
    text: string

    if is_focused {
        text = string(input_state.buffer[:input_state.buffer_len])
    } else {
        text = fmt.bprintf(text_buffer[:], format, result)
    }

    input_draw(position, size, is_focused, text)

    return result
}

input_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, format: string) where T == i32 || T == f32 {
    advance_cursor()

    box := get_box()
    cursor := get_cursor()

    font := get_font(style.label_text.font_weight)
    text_info := imd.get_text_info(label, font, style.label_text.font_size, style.label_text.line_height)

    row_size, input_position, input_size, label_position := field_setup(cursor, get_box_remaining_width(box^), text_info.size, N)

    for i in 0 ..< N {
        position := input_position + {(input_size.x + style.field_gap.x) * f32(i), 0}

        value[i] = input_element(T, position, input_size, rawptr(&value[i]), value[i], format)
    }

    if len(label) > 0 {
        imd.draw_2d_text_tl(label_position, label, font, style.label_text.font_size, style.label_text.line_height, style.label_color, text_info)
    }

    set_prev_size(row_size)
}

input_int :: proc(label: string, value: ^i32, format: string = "%d") {
    input_n(i32, 1, label, transmute(^[1]i32)value, format)
}

input_int2 :: proc(label: string, value: ^[2]i32, format: string = "%d") {
    input_n(i32, 2, label, value, format)
}

input_int3 :: proc(label: string, value: ^[3]i32, format: string = "%d") {
    input_n(i32, 3, label, value, format)
}

input_int4 :: proc(label: string, value: ^[4]i32, format: string = "%d") {
    input_n(i32, 4, label, value, format)
}

input_float :: proc(label: string, value: ^f32, format: string = "%.3f") {
    input_n(f32, 1, label, transmute(^[1]f32)value, format)
}

input_float2 :: proc(label: string, value: ^[2]f32, format: string = "%.3f") {
    input_n(f32, 2, label, value, format)
}

input_float3 :: proc(label: string, value: ^[3]f32, format: string = "%.3f") {
    input_n(f32, 3, label, value, format)
}

input_float4 :: proc(label: string, value: ^[4]f32, format: string = "%.3f") {
    input_n(f32, 4, label, value, format)
}
