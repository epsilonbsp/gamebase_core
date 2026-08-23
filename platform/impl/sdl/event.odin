package platform_sdl

import sdl "vendor:sdl3"

import platform "../.."

add_event :: proc(event: platform.Event) {
    append(&state.events, event)
}

clear_events :: proc() {
    clear(&state.events)
}

process_event :: proc(event: sdl.Event) {
    #partial switch event.type {
    case .WINDOW_FOCUS_GAINED:
        state.window_is_focused = true

        add_event({type = .Window_Focus_Gained})
    case .WINDOW_FOCUS_LOST:
        state.window_is_focused = false

        add_event({type = .Window_Focus_Lost})
    case .WINDOW_RESIZED:
        state.window_size = {event.window.data1, event.window.data2}

        add_event({
            type = .Window_Resized,
            data = platform.Event_Window_Resized{
                window_size = state.window_size
            }
        })
    case .QUIT:
        add_event({type = .Window_Quit})
    case .KEY_DOWN:
        scancode := get_scancode(event.key.scancode)
        keymod := get_keymod(event.key.mod)

        state.keys_held[scancode] = true

        add_event({
            type = .Key_Down,
            data = platform.Event_Key{
                scancode = scancode,
                keymod = keymod
            }
        })
    case .KEY_UP:
        scancode := get_scancode(event.key.scancode)
        keymod := get_keymod(event.key.mod)

        state.keys_held[scancode] = false

        add_event({
            type = .Key_Up,
            data = platform.Event_Key{
                scancode = scancode,
                keymod = keymod
            }
        })
    case .MOUSE_MOTION:
        state.mouse_position = {f32(event.motion.x), f32(event.motion.y)}

        add_event({
            type = .Mouse_Move,
            data = platform.Event_Mouse{
                mouse_position = state.mouse_position,
                mouse_relative = {f32(event.motion.xrel), f32(event.motion.yrel)},
            }
        })
    case .MOUSE_BUTTON_DOWN:
        button := get_button(event.button.button)
        keymod := get_keymod(sdl.GetModState())

        state.buttons_held[button] = true

        add_event({
            type = .Mouse_Down,
            data = platform.Event_Mouse{
                mouse_position = {f32(event.button.x), f32(event.button.y)},
                button = button,
                keymod = keymod,
            }
        })
    case .MOUSE_BUTTON_UP:
        button := get_button(event.button.button)
        keymod := get_keymod(sdl.GetModState())

        state.buttons_held[button] = false

        add_event({
            type = .Mouse_Up,
            data = platform.Event_Mouse{
                mouse_position = {f32(event.button.x), f32(event.button.y)},
                button = button,
                keymod = keymod
            }
        })
    case .MOUSE_WHEEL:
        keymod := get_keymod(sdl.GetModState())

        add_event({
            type = .Mouse_Wheel,
            data = platform.Event_Mouse{
                mouse_wheel = {f32(event.wheel.x), f32(event.wheel.y)},
                keymod = keymod
            }
        })
    case .TEXT_INPUT:
        add_event({
            type = .Text_Input,
            data = platform.Event_Text_Input{
                text = string(event.text.text)
            }
        })
    }
}
