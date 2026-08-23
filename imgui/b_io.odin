package imgui

import platform "../platform"

io: struct {
    buttons_pressed: [platform.Button]bool,
    buttons_released: [platform.Button]bool,
    keys_pressed: #sparse[platform.Scancode]bool,
    keys_released: #sparse[platform.Scancode]bool,
    text_buffer: [32]byte,
    text_length: int,
}

clear_inputs :: proc() {
    io.buttons_pressed = {}
    io.buttons_released = {}
    io.keys_pressed = {}
    io.keys_released = {}
    io.text_length = 0
}

process_event :: proc(event: platform.Event) {
    #partial switch event.type {
    case .Mouse_Down:
        data := event.data.(platform.Event_Mouse)

        io.buttons_pressed[data.button] = true
    case .Mouse_Up:
        data := event.data.(platform.Event_Mouse)

        io.buttons_released[data.button] = true
    case .Key_Down:
        data := event.data.(platform.Event_Key)

        io.keys_pressed[data.scancode] = true
    case .Key_Up:
        data := event.data.(platform.Event_Key)

        io.keys_released[data.scancode] = true
    case .Text_Input:
        data := event.data.(platform.Event_Text_Input)

        io.text_length += copy(io.text_buffer[io.text_length:], data.text)
    }
}

get_mouse_position :: proc() -> [2]f32 {
    mouse_position := platform.get_mouse_position()

    return {mouse_position.x, -mouse_position.y}
}

was_button_pressed :: proc(button: platform.Button) -> bool {
    return io.buttons_pressed[button]
}

was_button_released :: proc(button: platform.Button) -> bool {
    return io.buttons_released[button]
}

was_key_pressed :: proc(key: platform.Scancode) -> bool {
    return io.keys_pressed[key]
}

was_key_released :: proc(key: platform.Scancode) -> bool {
    return io.keys_released[key]
}

get_text_input :: proc() -> string {
    return string(io.text_buffer[:io.text_length])
}
