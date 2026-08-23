package imgui

import "core:unicode/utf8"

import platform "../platform"
import imd "../imd"

Input_State :: struct {
    id: rawptr,
    buffer: [dynamic]u8,
    buffer_len: int,
    cursor: int,
    selection_start: int,
    scroll_start: int,
    mouse_selecting: bool,
    value_f: f64,
    value_i: i64,
}

input_state: Input_State

unfocus_input :: proc() {
    input_state.id = nil
    platform.stop_text_input()
}

is_input_focused :: proc(id: rawptr) -> bool {
    return input_state.id == id
}

input_has_selection :: proc() -> bool {
    return input_state.cursor != input_state.selection_start
}

input_delete_selection :: proc() {
    lo := min(input_state.cursor, input_state.selection_start)
    hi := max(input_state.cursor, input_state.selection_start)
    count := hi - lo

    for j := lo; j < input_state.buffer_len - count; j += 1 {
        input_state.buffer[j] = input_state.buffer[j + count]
    }

    input_state.buffer_len -= count
    input_state.cursor = lo
    input_state.selection_start = lo
}

input_insert_text :: proc(text: string) {
    if input_has_selection() {
        input_delete_selection()
    }

    for i in 0 ..< len(text) {
        if text[i] == '\n' || text[i] == '\r' || text[i] == '\t' {
            continue
        }

        if input_state.buffer_len >= len(input_state.buffer) {
            break
        }

        c := input_state.cursor

        for j := input_state.buffer_len; j > c; j -= 1 {
            input_state.buffer[j] = input_state.buffer[j - 1]
        }

        input_state.buffer[c] = text[i]
        input_state.buffer_len += 1
        input_state.cursor += 1
    }

    input_state.selection_start = input_state.cursor
}

input_cursor_at_x :: proc(text: string, font: ^imd.Font, font_size: f32, origin_x: f32, click_x: f32) -> int {
    scale := font_size / font.em_size
    x := origin_x

    for char, i in text {
        glyph, ok := imd.get_font_glyph(font, i32(char))

        if !ok {
            continue
        }

        glyph_width := glyph.advance * scale

        if click_x < x + glyph_width / 2 {
            return i
        }

        x += glyph_width
    }

    return len(text)
}

input_handle_mouse :: proc(id: rawptr, position: [2]f32, size: [2]f32) -> (is_focused: bool, was_just_focused: bool, was_just_unfocused: bool) {
    hovered := is_rect_mouse_over(position, size)
    is_focused = is_input_focused(id)

    font := get_font(style.field_text.font_weight)
    text_origin_x := get_rect_content_position(position, style.field_box.padding, style.field_box.border).x
    ss := input_state.scroll_start

    if was_button_pressed(._1) {
        if !hovered && is_focused {
            is_focused = false
            was_just_unfocused = true
            unfocus_input()
        } else if hovered && !is_focused {
            is_focused = true
            was_just_focused = true
            input_state.id = id
            input_state.scroll_start = 0
            input_state.mouse_selecting = true
            platform.start_text_input()
        } else if hovered && is_focused {
            input_state.cursor = ss + input_cursor_at_x(string(input_state.buffer[ss:input_state.buffer_len]), font, style.field_text.font_size, text_origin_x, get_mouse_position().x)

            shift_held := platform.is_key_held(.LEFT_SHIFT) || platform.is_key_held(.RIGHT_SHIFT)

            if !shift_held {
                input_state.selection_start = input_state.cursor
            }

            input_state.mouse_selecting = true
        }
    }

    if !platform.is_button_held(._1) {
        input_state.mouse_selecting = false
    } else if input_state.mouse_selecting && is_focused {
        mouse_x := get_mouse_position().x

        if mouse_x < text_origin_x && ss > 0 {
            input_state.cursor = ss - 1
        } else {
            input_state.cursor = ss + input_cursor_at_x(string(input_state.buffer[ss:input_state.buffer_len]), font, style.field_text.font_size, text_origin_x, mouse_x)
        }
    }

    return
}

input_handle_keys :: proc() {
    ctrl_held := platform.is_key_held(.LEFT_CTRL) || platform.is_key_held(.RIGHT_CTRL)
    shift_held := platform.is_key_held(.LEFT_SHIFT) || platform.is_key_held(.RIGHT_SHIFT)

    if was_key_pressed(.BACKSPACE) {
        if input_has_selection() {
            input_delete_selection()
        } else if input_state.cursor > 0 {
            _, width := utf8.decode_last_rune(input_state.buffer[:input_state.cursor])
            c := input_state.cursor

            for j := c - width; j < input_state.buffer_len - width; j += 1 {
                input_state.buffer[j] = input_state.buffer[j + width]
            }

            input_state.buffer_len -= width
            input_state.cursor -= width
            input_state.selection_start = input_state.cursor
        }
    }

    if was_key_pressed(.DELETE) {
        if input_has_selection() {
            input_delete_selection()
        } else if input_state.cursor < input_state.buffer_len {
            _, width := utf8.decode_rune(input_state.buffer[input_state.cursor:input_state.buffer_len])
            c := input_state.cursor

            for j := c; j < input_state.buffer_len - width; j += 1 {
                input_state.buffer[j] = input_state.buffer[j + width]
            }

            input_state.buffer_len -= width
        }
    }

    if was_key_pressed(.LEFT_ARROW) {
        if input_has_selection() && !shift_held {
            input_state.cursor = min(input_state.cursor, input_state.selection_start)
        } else if ctrl_held {
            input_state.cursor = 0
        } else if input_state.cursor > 0 {
            _, width := utf8.decode_last_rune(input_state.buffer[:input_state.cursor])
            input_state.cursor -= width
        }

        if !shift_held {
            input_state.selection_start = input_state.cursor
        }
    }

    if was_key_pressed(.RIGHT_ARROW) {
        if input_has_selection() && !shift_held {
            input_state.cursor = max(input_state.cursor, input_state.selection_start)
        } else if ctrl_held {
            input_state.cursor = input_state.buffer_len
        } else if input_state.cursor < input_state.buffer_len {
            _, width := utf8.decode_rune(input_state.buffer[input_state.cursor:input_state.buffer_len])
            input_state.cursor += width
        }

        if !shift_held {
            input_state.selection_start = input_state.cursor
        }
    }

    if was_key_pressed(.HOME) {
        input_state.cursor = 0

        if !shift_held {
            input_state.selection_start = 0
        }
    }

    if was_key_pressed(.END) {
        input_state.cursor = input_state.buffer_len

        if !shift_held {
            input_state.selection_start = input_state.buffer_len
        }
    }

    if ctrl_held && was_key_pressed(.A) {
        input_state.selection_start = 0
        input_state.cursor = input_state.buffer_len
    }

    if ctrl_held && was_key_pressed(.C) && input_has_selection() {
        lo := min(input_state.cursor, input_state.selection_start)
        hi := max(input_state.cursor, input_state.selection_start)

        platform.set_clipboard(string(input_state.buffer[lo:hi]))
    }

    if ctrl_held && was_key_pressed(.X) && input_has_selection() {
        lo := min(input_state.cursor, input_state.selection_start)
        hi := max(input_state.cursor, input_state.selection_start)

        platform.set_clipboard(string(input_state.buffer[lo:hi]))
        input_delete_selection()
    }

    if ctrl_held && was_key_pressed(.V) {
        input_insert_text(platform.get_clipboard())
    }
}
