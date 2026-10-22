package temp

import glm "core:math/linalg/glsl"

import platform "../platform"

Drag_Threshold :: enum {
    Zero,
    Default,
}

io: struct {
    buttons_pressed: [platform.Button]bool,
    buttons_released: [platform.Button]bool,
    keys_pressed: #sparse[platform.Scancode]bool,
    keys_released: #sparse[platform.Scancode]bool,
    text_buffer: [32]byte,
    text_length: int,

    is_dragging_zero: bool,
    is_dragging_default: bool,
    was_drag_started_zero: bool,
    was_drag_started_default: bool,
    was_drag_ended_zero: bool,
    was_drag_ended_default: bool,
    drag_default_threshold: f32,
    drag_start: [2]f32,
    drag_end: [2]f32,
    drag_delta: [2]f32,
    wheel_delta: [2]f32,
}

init_io :: proc() {
    io.drag_default_threshold = 8
}

process_event :: proc(event: platform.Event) {
    #partial switch event.type {
    case .Mouse_Down:
        data := event.data.(platform.Event_Mouse)

        io.buttons_pressed[data.button] = true
    case .Mouse_Up:
        data := event.data.(platform.Event_Mouse)

        io.buttons_released[data.button] = true
    case .Mouse_Wheel:
        data := event.data.(platform.Event_Mouse)

        io.wheel_delta = data.mouse_wheel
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

process_inputs :: proc() {
    if was_button_pressed(._1) {
        io.is_dragging_zero = true
        io.was_drag_started_zero = true
        io.drag_start = get_mouse_position()
        io.drag_end = io.drag_start
        io.drag_delta = {}
    }

    if io.is_dragging_zero {
        io.drag_end = get_mouse_position()
        io.drag_delta = io.drag_end - io.drag_start

        if !io.is_dragging_default && glm.dot(io.drag_delta, io.drag_delta) > io.drag_default_threshold * io.drag_default_threshold {
            io.is_dragging_default = true
            io.was_drag_started_default = true
        }
    }

    if was_button_released(._1) {
        if io.is_dragging_zero {
            io.is_dragging_zero = false
            io.was_drag_ended_zero = true
        }

        if io.is_dragging_default {
            io.is_dragging_default = false
            io.was_drag_ended_default = true
        }
    }
}

clear_inputs :: proc() {
    io.buttons_pressed = {}
    io.buttons_released = {}
    io.keys_pressed = {}
    io.keys_released = {}
    io.text_length = 0

    io.wheel_delta = {}

    io.was_drag_started_zero = false
    io.was_drag_started_default = false
    io.was_drag_ended_zero = false
    io.was_drag_ended_default = false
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

is_dragging :: proc($threshold: Drag_Threshold) -> bool {
    when threshold == .Zero {
        return io.is_dragging_zero
    } else when threshold == .Default {
        return io.is_dragging_default
    }
}

was_drag_started :: proc($threshold: Drag_Threshold) -> bool {
    when threshold == .Zero {
        return io.was_drag_started_zero
    } else when threshold == .Default {
        return io.was_drag_started_default
    }
}

was_drag_ended :: proc($threshold: Drag_Threshold) -> bool {
    when threshold == .Zero {
        return io.was_drag_ended_zero
    } else when threshold == .Default {
        return io.was_drag_ended_default
    }
}

get_drag_delta :: proc($threshold: Drag_Threshold) -> [2]f32 {
    when threshold == .Zero {
        return io.drag_delta
    } else when threshold == .Default {
        if !io.is_dragging_default {
            return {}
        }

        return io.drag_delta
    }
}
