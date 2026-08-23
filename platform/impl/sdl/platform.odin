package platform_sdl

import "core:strings"
import sdl "vendor:sdl3"

import platform "../.."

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

get_window_is_fullscreen :: proc() -> bool {
     return state.window_is_fullscreen
}

set_window_is_fullscreen :: proc(is_fullscreen: bool) -> bool {
    state.window_is_fullscreen = is_fullscreen

    return sdl.SetWindowFullscreen(state.window, is_fullscreen)
}

set_window_size :: proc(size: [2]i32) -> bool {
    return sdl.SetWindowSize(state.window, size.x, size.y)
}

get_ticks :: proc() -> u64 {
    return sdl.GetTicks()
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
    return sdl.GetWindowRelativeMouseMode(state.window)
}

set_cursor_is_locked :: proc(is_locked: bool) -> bool {
    return sdl.SetWindowRelativeMouseMode(state.window, is_locked)
}

set_cursor_type :: proc(type: platform.Cursor_Type) {
    _ = sdl.SetCursor(state.cursor_types[type])
}

start_text_input :: proc() {
    _ = sdl.StartTextInput(state.window)
}

stop_text_input :: proc() {
    _ = sdl.StopTextInput(state.window)
}

get_clipboard :: proc() -> string {
    return string(cast(cstring)sdl.GetClipboardText())
}

set_clipboard :: proc(text: string) {
    sdl.SetClipboardText(strings.clone_to_cstring(text, context.temp_allocator))
}
