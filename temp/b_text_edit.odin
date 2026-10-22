package temp

import "core:unicode/utf8"

import imd "../imd"
import platform "../platform"

text_edit: struct {
    id: u32,
    cursor: int,
    selection_start: int,
    is_changed: bool,
    scroll_start: int,
    backup: [dynamic]u8,

    // Scratch buffer for items that edit a formatted value instead of a user buffer
    buffer: [64]u8,
    length: int,
}

destroy_text_edit :: proc() {
    delete(text_edit.backup)
}

// Stop editing when the edited item lost focus, even if it was not submitted this frame
update_text_edit :: proc() {
    if text_edit.id != 0 && !is_focus_id(text_edit.id) {
        end_text_edit()
    }
}

begin_text_edit :: proc(id: u32, text: string) {
    text_edit.id = id
    text_edit.cursor = 0
    text_edit.selection_start = 0
    text_edit.scroll_start = 0

    resize(&text_edit.backup, len(text))
    copy(text_edit.backup[:], text)

    platform.start_text_input()
}

end_text_edit :: proc() {
    text_edit.id = 0

    platform.stop_text_input()
}

is_text_edit :: proc(id: u32) -> bool {
    return text_edit.id == id
}

has_text_selection :: proc() -> bool {
    return text_edit.cursor != text_edit.selection_start
}

get_text_selection :: proc() -> (start: int, end: int) {
    return min(text_edit.cursor, text_edit.selection_start), max(text_edit.cursor, text_edit.selection_start)
}

restore_text_backup :: proc(buffer: []u8, length: ^int) {
    length^ = copy(buffer, text_edit.backup[:])
    text_edit.cursor = length^
    text_edit.selection_start = length^
}

delete_text_range :: proc(buffer: []u8, length: ^int, start: int, end: int) {
    copy(buffer[start:], buffer[end:length^])

    length^ -= end - start
    text_edit.is_changed = true
    text_edit.cursor = start
    text_edit.selection_start = start
}

delete_text_selection :: proc(buffer: []u8, length: ^int) {
    start, end := get_text_selection()

    delete_text_range(buffer, length, start, end)
}

insert_text :: proc(buffer: []u8, length: ^int, text: string) {
    if has_text_selection() {
        delete_text_selection(buffer, length)
    }

    for i in 0 ..< len(text) {
        if text[i] == '\n' || text[i] == '\r' || text[i] == '\t' {
            continue
        }

        if length^ >= len(buffer) {
            break
        }

        copy(buffer[text_edit.cursor + 1:], buffer[text_edit.cursor:length^])

        buffer[text_edit.cursor] = text[i]
        length^ += 1
        text_edit.is_changed = true
        text_edit.cursor += 1
    }

    text_edit.selection_start = text_edit.cursor
}

get_text_cursor_at_x :: proc(text: string, typography: Typography, origin_x: f32, x: f32) -> int {
    font := get_font(typography.font_weight)
    scale := typography.font_size / font.em_size
    glyph_x := origin_x

    for char, i in text {
        glyph, ok := imd.get_font_glyph(font, i32(char))

        if !ok {
            continue
        }

        glyph_width := glyph.advance * scale

        if x < glyph_x + glyph_width / 2 {
            return i
        }

        glyph_x += glyph_width
    }

    return len(text)
}

// Places cursor at mouse x, scrolling back by one character when dragging past the start
place_text_cursor :: proc(buffer: []u8, length: int, typography: Typography, origin_x: f32, is_extend: bool) {
    mouse_x := get_mouse_position().x
    scroll_start := text_edit.scroll_start

    if mouse_x < origin_x && scroll_start > 0 {
        _, width := utf8.decode_last_rune(buffer[:scroll_start])

        text_edit.cursor = scroll_start - width
    } else {
        text_edit.cursor = scroll_start + get_text_cursor_at_x(string(buffer[scroll_start:length]), typography, origin_x, mouse_x)
    }

    if !is_extend {
        text_edit.selection_start = text_edit.cursor
    }
}

handle_text_keys :: proc(buffer: []u8, length: ^int) -> bool {
    text_edit.is_changed = false

    is_ctrl := platform.is_key_held(.LEFT_CTRL) || platform.is_key_held(.RIGHT_CTRL)
    is_shift := platform.is_key_held(.LEFT_SHIFT) || platform.is_key_held(.RIGHT_SHIFT)

    if was_key_pressed(.BACKSPACE) {
        if has_text_selection() {
            delete_text_selection(buffer, length)
        } else if text_edit.cursor > 0 {
            _, width := utf8.decode_last_rune(buffer[:text_edit.cursor])

            delete_text_range(buffer, length, text_edit.cursor - width, text_edit.cursor)
        }
    }

    if was_key_pressed(.DELETE) {
        if has_text_selection() {
            delete_text_selection(buffer, length)
        } else if text_edit.cursor < length^ {
            _, width := utf8.decode_rune(buffer[text_edit.cursor:length^])

            delete_text_range(buffer, length, text_edit.cursor, text_edit.cursor + width)
        }
    }

    if was_key_pressed(.LEFT_ARROW) {
        if has_text_selection() && !is_shift {
            text_edit.cursor, _ = get_text_selection()
        } else if is_ctrl {
            text_edit.cursor = 0
        } else if text_edit.cursor > 0 {
            _, width := utf8.decode_last_rune(buffer[:text_edit.cursor])

            text_edit.cursor -= width
        }

        if !is_shift {
            text_edit.selection_start = text_edit.cursor
        }
    }

    if was_key_pressed(.RIGHT_ARROW) {
        if has_text_selection() && !is_shift {
            _, text_edit.cursor = get_text_selection()
        } else if is_ctrl {
            text_edit.cursor = length^
        } else if text_edit.cursor < length^ {
            _, width := utf8.decode_rune(buffer[text_edit.cursor:length^])

            text_edit.cursor += width
        }

        if !is_shift {
            text_edit.selection_start = text_edit.cursor
        }
    }

    if was_key_pressed(.HOME) {
        text_edit.cursor = 0

        if !is_shift {
            text_edit.selection_start = text_edit.cursor
        }
    }

    if was_key_pressed(.END) {
        text_edit.cursor = length^

        if !is_shift {
            text_edit.selection_start = text_edit.cursor
        }
    }

    if is_ctrl && was_key_pressed(.A) {
        text_edit.selection_start = 0
        text_edit.cursor = length^
    }

    if is_ctrl && (was_key_pressed(.C) || was_key_pressed(.X)) && has_text_selection() {
        start, end := get_text_selection()

        platform.set_clipboard(string(buffer[start:end]))

        if was_key_pressed(.X) {
            delete_text_selection(buffer, length)
        }
    }

    if is_ctrl && was_key_pressed(.V) {
        insert_text(buffer, length, platform.get_clipboard())
    }

    if text := get_text_input(); len(text) > 0 {
        insert_text(buffer, length, text)
    }

    return text_edit.is_changed
}
