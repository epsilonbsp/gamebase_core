package temp

import "core:fmt"
import "core:strconv"
import "core:unicode/utf8"

import imd "../imd"
import platform "../platform"

get_text_width :: proc(text: string, typography: Typography) -> f32 {
    return get_text_info(text, typography).size.x
}

draw_text_field :: proc(position: [2]f32, size: [2]f32, action: Action, text: string, is_editing: bool) {
    inset := get_field_inset()
    inner_position := get_box_inner_position(position, inset)
    inner_size := get_box_inner_size(size, inset)

    visible_text := text
    text_position: [2]f32

    align_y(&text_position, .Center, inner_size.y, style.field_text.line_height)

    draw_field_box(position, size, action)

    if is_editing {
        // Scroll so caret stays visible
        text_edit.scroll_start = min(text_edit.scroll_start, text_edit.cursor)

        for text_edit.scroll_start < text_edit.cursor && get_text_width(text[text_edit.scroll_start:text_edit.cursor], style.field_text) > inner_size.x {
            _, width := utf8.decode_rune(text[text_edit.scroll_start:])

            text_edit.scroll_start += width
        }

        visible_text = text[text_edit.scroll_start:]

        if has_text_selection() {
            start, end := get_text_selection()
            start_x := get_text_width(text[text_edit.scroll_start:max(start, text_edit.scroll_start)], style.field_text)
            end_x := get_text_width(text[text_edit.scroll_start:max(end, text_edit.scroll_start)], style.field_text)

            start_x = min(start_x, inner_size.x)
            end_x = min(end_x, inner_size.x)

            imd.draw_2d_rect_tl(inner_position + {start_x, 0}, {end_x - start_x, inner_size.y}, style.field_selection_color)
        }
    }

    draw_text(inner_position + text_position, visible_text, style.field_text, style.field_text_color, {}, inner_position.x + inner_size.x)

    if is_editing {
        caret_x := get_text_width(text[text_edit.scroll_start:text_edit.cursor], style.field_text)

        imd.draw_2d_rect_tl(inner_position + {caret_x, 0}, {1, inner_size.y}, style.field_caret_color)
    }
}

// Edits buffer in place while the item is focused, escape restores text from before editing
input_text_element :: proc(id: u32, position: [2]f32, size: [2]f32, buffer: []u8, length: ^int, interaction: Interaction) -> (is_changed: bool) {
    origin_x := get_box_inner_position(position, get_field_inset()).x
    is_shift := platform.is_key_held(.LEFT_SHIFT) || platform.is_key_held(.RIGHT_SHIFT)

    // State
    if interaction.was_pressed {
        is_begin := !is_text_edit(id)

        if is_begin {
            begin_text_edit(id, string(buffer[:length^]))
        }

        place_text_cursor(buffer, length^, style.field_text, origin_x, !is_begin && is_shift)
    } else if interaction.is_active && is_text_edit(id) {
        place_text_cursor(buffer, length^, style.field_text, origin_x, true)
    }

    if is_text_edit(id) {
        if was_key_pressed(.ESCAPE) {
            restore_text_backup(buffer, length)
            clear_focus_id()
            end_text_edit()

            is_changed = true
        } else if was_key_pressed(.RETURN) {
            clear_focus_id()
            end_text_edit()
        } else {
            is_changed = handle_text_keys(buffer, length)
        }
    }

    // Draw
    is_editing := is_text_edit(id)

    draw_text_field(position, size, is_editing ? .Active : interaction.action, string(buffer[:length^]), is_editing)

    return
}

input_element :: proc($T: typeid, id: u32, position: [2]f32, size: [2]f32, value: ^T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    // State
    interaction := interact(id, position, size)

    if interaction.was_pressed && !is_text_edit(id) {
        text_edit.length = len(fmt.bprintf(text_edit.buffer[:], format, value^))
    }

    if !is_text_edit(id) && !interaction.was_pressed {
        text_buffer: [64]byte

        // Draw
        draw_text_field(position, size, interaction.action, fmt.bprintf(text_buffer[:], format, value^), false)

        return
    }

    if input_text_element(id, position, size, text_edit.buffer[:], &text_edit.length, interaction) {
        text := string(text_edit.buffer[:text_edit.length])

        when T == i32 {
            result, ok := strconv.parse_i64(text)
        } else {
            result, ok := strconv.parse_f64(text)
        }

        if ok {
            is_changed = T(result) != value^
            value^ = T(result)
        }
    }

    return
}

input_text :: proc(label: string, buffer: []u8, length: ^int) -> (is_changed: bool) {
    field := begin_field(label, 1)

    id := get_id(0)
    position := get_field_element_position(field, 0)
    interaction := interact(id, position, field.element_size)

    is_changed = input_text_element(id, position, field.element_size, buffer, length, interaction)

    end_field(field)

    return
}

input_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    field := begin_field(label, N)

    for i in 0 ..< N {
        is_changed |= input_element(T, get_id(i), get_field_element_position(field, i), field.element_size, &value[i], format)
    }

    end_field(field)

    return
}

input_int :: proc(label: string, value: ^i32, format: string = "%d") -> bool {
    return input_n(i32, 1, label, (^[1]i32)(value), format)
}

input_int2 :: proc(label: string, value: ^[2]i32, format: string = "%d") -> bool {
    return input_n(i32, 2, label, value, format)
}

input_int3 :: proc(label: string, value: ^[3]i32, format: string = "%d") -> bool {
    return input_n(i32, 3, label, value, format)
}

input_int4 :: proc(label: string, value: ^[4]i32, format: string = "%d") -> bool {
    return input_n(i32, 4, label, value, format)
}

input_float :: proc(label: string, value: ^f32, format: string = "%.3f") -> bool {
    return input_n(f32, 1, label, (^[1]f32)(value), format)
}

input_float2 :: proc(label: string, value: ^[2]f32, format: string = "%.3f") -> bool {
    return input_n(f32, 2, label, value, format)
}

input_float3 :: proc(label: string, value: ^[3]f32, format: string = "%.3f") -> bool {
    return input_n(f32, 3, label, value, format)
}

input_float4 :: proc(label: string, value: ^[4]f32, format: string = "%.3f") -> bool {
    return input_n(f32, 4, label, value, format)
}
