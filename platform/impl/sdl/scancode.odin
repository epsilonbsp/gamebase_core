package platform_sdl

import sdl "vendor:sdl3"

import platform "../.."

get_scancode :: proc(scancode: sdl.Scancode) -> platform.Scancode {
    #partial switch scancode {
    case .A: return .A
    case .B: return .B
    case .C: return .C
    case .D: return .D
    case .E: return .E
    case .F: return .F
    case .G: return .G
    case .H: return .H
    case .I: return .I
    case .J: return .J
    case .K: return .K
    case .L: return .L
    case .M: return .M
    case .N: return .N
    case .O: return .O
    case .P: return .P
    case .Q: return .Q
    case .R: return .R
    case .S: return .S
    case .T: return .T
    case .U: return .U
    case .V: return .V
    case .W: return .W
    case .X: return .X
    case .Y: return .Y
    case .Z: return .Z

    case ._1: return ._1
    case ._2: return ._2
    case ._3: return ._3
    case ._4: return ._4
    case ._5: return ._5
    case ._6: return ._6
    case ._7: return ._7
    case ._8: return ._8
    case ._9: return ._9
    case ._0: return ._0

    case .RETURN: return .RETURN
    case .ESCAPE: return .ESCAPE
    case .BACKSPACE: return .BACKSPACE
    case .TAB: return .TAB
    case .SPACE: return .SPACE

    case .MINUS: return .MINUS
    case .EQUALS: return .EQUALS
    case .LEFTBRACKET: return .LEFT_BRACKET
    case .RIGHTBRACKET: return .RIGHT_BRACKET
    case .BACKSLASH: return .BACKSLASH
    case .SEMICOLON: return .SEMICOLON
    case .APOSTROPHE: return .APOSTROPHE
    case .GRAVE: return .BACKTICK
    case .COMMA: return .COMMA
    case .PERIOD: return .PERIOD
    case .SLASH: return .SLASH

    case .CAPSLOCK: return .CAPS_LOCK

    case .F1: return .F1
    case .F2: return .F2
    case .F3: return .F3
    case .F4: return .F4
    case .F5: return .F5
    case .F6: return .F6
    case .F7: return .F7
    case .F8: return .F8
    case .F9: return .F9
    case .F10: return .F10
    case .F11: return .F11
    case .F12: return .F12

    case .PRINTSCREEN: return .PRINT_SCREEN
    case .SCROLLLOCK: return .SCROLL_LOCK
    case .PAUSE: return .PAUSE
    case .INSERT: return .INSERT
    case .HOME: return .HOME
    case .PAGEUP: return .PAGE_UP
    case .DELETE: return .DELETE
    case .END: return .END
    case .PAGEDOWN: return .PAGE_DOWN

    case .RIGHT: return .RIGHT_ARROW
    case .LEFT: return .LEFT_ARROW
    case .DOWN: return .DOWN_ARROW
    case .UP: return .UP_ARROW

    case .NUMLOCKCLEAR: return .NUM_LOCK

    case .KP_DIVIDE: return .KP_DIVIDE
    case .KP_MULTIPLY: return .KP_MULTIPLY
    case .KP_MINUS: return .KP_MINUS
    case .KP_PLUS: return .KP_PLUS
    case .KP_ENTER: return .KP_ENTER

    case .KP_1: return .KP_1
    case .KP_2: return .KP_2
    case .KP_3: return .KP_3
    case .KP_4: return .KP_4
    case .KP_5: return .KP_5
    case .KP_6: return .KP_6
    case .KP_7: return .KP_7
    case .KP_8: return .KP_8
    case .KP_9: return .KP_9
    case .KP_0: return .KP_0

    case .KP_PERIOD: return .KP_PERIOD
    case .KP_EQUALS: return .KP_EQUALS

    case .F13: return .F13
    case .F14: return .F14
    case .F15: return .F15
    case .F16: return .F16
    case .F17: return .F17
    case .F18: return .F18
    case .F19: return .F19
    case .F20: return .F20
    case .F21: return .F21
    case .F22: return .F22
    case .F23: return .F23
    case .F24: return .F24

    case .KP_TAB: return .KP_TAB
    case .KP_BACKSPACE: return .KP_BACKSPACE

    case .LCTRL: return .LEFT_CTRL
    case .LSHIFT: return .LEFT_SHIFT
    case .LALT: return .LEFT_ALT
    case .LGUI: return .LEFT_GUI
    case .RCTRL: return .RIGHT_CTRL
    case .RSHIFT: return .RIGHT_SHIFT
    case .RALT: return .RIGHT_ALT
    case .RGUI: return .RIGHT_GUI

    case: return .NONE
    }
}

get_button :: proc(button: u8) -> platform.Button {
    switch button {
    case 1: return ._1
    case 2: return ._2
    case 3: return ._3
    case 4: return ._4
    case 5: return ._5

    case: return .NONE
    }
}

get_keymod :: proc(keymod: sdl.Keymod) -> platform.Keymod {
    return {
        alt = .LALT in keymod || .RALT in keymod,
        ctrl = .LCTRL in keymod || .RCTRL in keymod,
        shift = .LSHIFT in keymod || .RSHIFT in keymod,
    }
}
