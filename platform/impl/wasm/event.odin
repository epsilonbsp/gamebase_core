package platform_wasm

import "core:sys/wasm/js"

import platform "../.."

add_event :: proc(event: platform.Event) {
    append(&state.events, event)
}

clear_events :: proc() {
    clear(&state.events)
}

get_canvas_size :: proc() -> [2]i32 {
    width := js.get_element_key_f64(CANVAS_ID, "clientWidth")
    height := js.get_element_key_f64(CANVAS_ID, "clientHeight")

    return {i32(width), i32(height)}
}

on_focus :: proc(e: js.Event) {
    state.window_is_focused = true

    add_event({type = .Window_Focus_Gained})
}

on_blur :: proc(e: js.Event) {
    state.window_is_focused = false
    state.keys_held = {}

    add_event({type = .Window_Focus_Lost})
}

on_resize :: proc(e: js.Event) {
    state.window_size = get_canvas_size()

    add_event({
        type = .Window_Resized,
        data = platform.Event_Window_Resized{
            window_size = state.window_size,
        },
    })
}

on_key_down :: proc(e: js.Event) {
    scancode, ok := get_scancode(e.key.code)

    if !ok {
        return
    }

    state.keys_held[scancode] = true

    add_event({
        type = .Key_Down,
        data = platform.Event_Key{
            scancode = scancode,
            keymod = {alt = e.key.alt, ctrl = e.key.ctrl, shift = e.key.shift},
        },
    })
}

on_key_up :: proc(e: js.Event) {
    scancode, ok := get_scancode(e.key.code)

    if !ok {
        return
    }

    state.keys_held[scancode] = false

    add_event({
        type = .Key_Up,
        data = platform.Event_Key{
            scancode = scancode,
            keymod = {alt = e.key.alt, ctrl = e.key.ctrl, shift = e.key.shift},
        },
    })
}

on_key_press :: proc(e: js.Event) {
    if !state.text_input_active {
        return
    }

    if len(e.key.key) != 1 {
        return
    }

    add_event({
        type = .Text_Input,
        data = platform.Event_Text_Input{
            text = e.key.key,
        },
    })
}

on_mouse_move :: proc(e: js.Event) {
    state.mouse_position = {f32(e.mouse.offset.x), f32(e.mouse.offset.y)}

    add_event({
        type = .Mouse_Move,
        data = platform.Event_Mouse{
            mouse_position = state.mouse_position,
            mouse_relative = {f32(e.mouse.movement.x), f32(e.mouse.movement.y)},
        },
    })
}

on_mouse_down :: proc(e: js.Event) {
    button := get_button(e.mouse.button)

    state.buttons_held[button] = true

    add_event({
        type = .Mouse_Down,
        data = platform.Event_Mouse{
            mouse_position = {f32(e.mouse.offset.x), f32(e.mouse.offset.y)},
            button = button,
            keymod = {alt = e.mouse.alt, ctrl = e.mouse.ctrl, shift = e.mouse.shift},
        },
    })
}

on_mouse_up :: proc(e: js.Event) {
    button := get_button(e.mouse.button)

    state.buttons_held[button] = false

    add_event({
        type = .Mouse_Up,
        data = platform.Event_Mouse{
            mouse_position = {f32(e.mouse.offset.x), f32(e.mouse.offset.y)},
            button = button,
            keymod = {alt = e.mouse.alt, ctrl = e.mouse.ctrl, shift = e.mouse.shift},
        },
    })
}

on_wheel :: proc(e: js.Event) {
    add_event({
        type = .Mouse_Wheel,
        data = platform.Event_Mouse{
            mouse_wheel = {f32(e.wheel.delta.x), f32(e.wheel.delta.y)},
        },
    })
}

on_pointer_lock_change :: proc(e: js.Event) {
    state.cursor_is_locked = _is_pointer_locked()
}

register_event_listeners :: proc() {
    js.add_window_event_listener(.Focus, nil, on_focus)
    js.add_window_event_listener(.Blur, nil, on_blur)
    js.add_window_event_listener(.Resize, nil, on_resize)
    js.add_window_event_listener(.Key_Down, nil, on_key_down)
    js.add_window_event_listener(.Key_Up, nil, on_key_up)
    js.add_window_event_listener(.Key_Press, nil, on_key_press)
    js.add_document_event_listener(.Pointer_Lock_Change, nil, on_pointer_lock_change)

    js.add_event_listener(CANVAS_ID, .Mouse_Move, nil, on_mouse_move)
    js.add_event_listener(CANVAS_ID, .Mouse_Down, nil, on_mouse_down)
    js.add_event_listener(CANVAS_ID, .Mouse_Up, nil, on_mouse_up)
    js.add_event_listener(CANVAS_ID, .Wheel, nil, on_wheel)
}
