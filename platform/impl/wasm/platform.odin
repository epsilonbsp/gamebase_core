package platform_wasm

import "core:sys/wasm/js"

import platform "../.."

foreign import wasm_env "env"

@(default_calling_convention = "contextless")
foreign wasm_env {
    _is_pointer_locked :: proc() -> bool ---
    _clipboard_write :: proc(text_ptr: rawptr, text_len: i32) ---
}

get_window_is_focused :: proc() -> bool {
    return state.window_is_focused
}

get_window_is_quit :: proc() -> bool {
    return state.window_is_quit
}

set_window_is_quit :: proc(is_quit: bool) {
    state.window_is_quit = is_quit
}

get_window_size :: proc() -> [2]i32 {
    return state.window_size
}

set_window_size :: proc(size: [2]i32) -> bool {
    return false
}

get_window_is_fullscreen :: proc() -> bool {
     return false
}

set_window_is_fullscreen :: proc(is_fullscreen: bool) -> bool {
    return false
}

get_ticks :: proc() -> u64 {
    return state.current_ticks
}

get_delta_time :: proc() -> f32 {
    return state.delta_time
}

get_elapsed_time :: proc() -> f64 {
    return state.elapsed_time
}

get_events :: proc() -> []platform.Event {
    return state.events[:]
}

is_key_held :: proc(key: platform.Scancode) -> bool {
    return state.keys_held[key]
}

get_mouse_position :: proc() -> [2]f32 {
    return state.mouse_position
}

is_button_held :: proc(button: platform.Button) -> bool {
    return state.buttons_held[button]
}

get_cursor_is_locked :: proc() -> bool {
    return state.cursor_is_locked
}

set_cursor_is_locked :: proc(is_locked: bool) -> bool {
    if is_locked {
        js.evaluate("document.getElementById('" + CANVAS_ID + "').requestPointerLock()")
    } else {
        js.evaluate("document.exitPointerLock()")
    }

    return true
}

set_cursor_type :: proc(type: platform.Cursor_Type) {
    js.set_element_style(CANVAS_ID, "cursor", state.cursor_types[type])
}

start_text_input :: proc() {
    state.text_input_active = true
}

stop_text_input :: proc() {
    state.text_input_active = false
}

get_clipboard :: proc() -> string {
    panic("get_clipboard() is not supported on web (no synchronous clipboard read API)")
}

set_clipboard :: proc(text: string) {
    _clipboard_write(raw_data(text), i32(len(text)))
}
