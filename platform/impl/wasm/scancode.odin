package platform_wasm

import platform "../.."

get_scancode :: proc(code: string) -> (platform.Scancode, bool) {
    switch code {
    case "KeyA": return .A, true
    case "KeyB": return .B, true
    case "KeyC": return .C, true
    case "KeyD": return .D, true
    case "KeyE": return .E, true
    case "KeyF": return .F, true
    case "KeyG": return .G, true
    case "KeyH": return .H, true
    case "KeyI": return .I, true
    case "KeyJ": return .J, true
    case "KeyK": return .K, true
    case "KeyL": return .L, true
    case "KeyM": return .M, true
    case "KeyN": return .N, true
    case "KeyO": return .O, true
    case "KeyP": return .P, true
    case "KeyQ": return .Q, true
    case "KeyR": return .R, true
    case "KeyS": return .S, true
    case "KeyT": return .T, true
    case "KeyU": return .U, true
    case "KeyV": return .V, true
    case "KeyW": return .W, true
    case "KeyX": return .X, true
    case "KeyY": return .Y, true
    case "KeyZ": return .Z, true

    case "Digit1": return ._1, true
    case "Digit2": return ._2, true
    case "Digit3": return ._3, true
    case "Digit4": return ._4, true
    case "Digit5": return ._5, true
    case "Digit6": return ._6, true
    case "Digit7": return ._7, true
    case "Digit8": return ._8, true
    case "Digit9": return ._9, true
    case "Digit0": return ._0, true

    case "Enter": return .RETURN, true
    case "Escape": return .ESCAPE, true
    case "Backspace": return .BACKSPACE, true
    case "Tab": return .TAB, true
    case "Space": return .SPACE, true

    case "Minus": return .MINUS, true
    case "Equal": return .EQUALS, true
    case "BracketLeft": return .LEFT_BRACKET, true
    case "BracketRight": return .RIGHT_BRACKET, true
    case "Backslash": return .BACKSLASH, true
    case "Semicolon": return .SEMICOLON, true
    case "Quote": return .APOSTROPHE, true
    case "Backquote": return .BACKTICK, true
    case "Comma": return .COMMA, true
    case "Period": return .PERIOD, true
    case "Slash": return .SLASH, true

    case "CapsLock": return .CAPS_LOCK, true

    case "F1": return .F1, true
    case "F2": return .F2, true
    case "F3": return .F3, true
    case "F4": return .F4, true
    case "F5": return .F5, true
    case "F6": return .F6, true
    case "F7": return .F7, true
    case "F8": return .F8, true
    case "F9": return .F9, true
    case "F10": return .F10, true
    case "F11": return .F11, true
    case "F12": return .F12, true

    case "PrintScreen": return .PRINT_SCREEN, true
    case "ScrollLock": return .SCROLL_LOCK, true
    case "Pause": return .PAUSE, true
    case "Insert": return .INSERT, true
    case "Home": return .HOME, true
    case "PageUp": return .PAGE_UP, true
    case "Delete": return .DELETE, true
    case "End": return .END, true
    case "PageDown": return .PAGE_DOWN, true

    case "ArrowRight": return .RIGHT_ARROW, true
    case "ArrowLeft": return .LEFT_ARROW, true
    case "ArrowDown": return .DOWN_ARROW, true
    case "ArrowUp": return .UP_ARROW, true

    case "NumLock": return .NUM_LOCK, true

    case "NumpadDivide": return .KP_DIVIDE, true
    case "NumpadMultiply": return .KP_MULTIPLY, true
    case "NumpadSubtract": return .KP_MINUS, true
    case "NumpadAdd": return .KP_PLUS, true
    case "NumpadEnter": return .KP_ENTER, true

    case "Numpad1": return .KP_1, true
    case "Numpad2": return .KP_2, true
    case "Numpad3": return .KP_3, true
    case "Numpad4": return .KP_4, true
    case "Numpad5": return .KP_5, true
    case "Numpad6": return .KP_6, true
    case "Numpad7": return .KP_7, true
    case "Numpad8": return .KP_8, true
    case "Numpad9": return .KP_9, true
    case "Numpad0": return .KP_0, true

    case "NumpadDecimal": return .KP_PERIOD, true
    case "NumpadEqual": return .KP_EQUALS, true

    case "F13": return .F13, true
    case "F14": return .F14, true
    case "F15": return .F15, true
    case "F16": return .F16, true
    case "F17": return .F17, true
    case "F18": return .F18, true
    case "F19": return .F19, true
    case "F20": return .F20, true
    case "F21": return .F21, true
    case "F22": return .F22, true
    case "F23": return .F23, true
    case "F24": return .F24, true

    case "ControlLeft": return .LEFT_CTRL, true
    case "ShiftLeft": return .LEFT_SHIFT, true
    case "AltLeft": return .LEFT_ALT, true
    case "MetaLeft": return .LEFT_GUI, true
    case "ControlRight": return .RIGHT_CTRL, true
    case "ShiftRight": return .RIGHT_SHIFT, true
    case "AltRight": return .RIGHT_ALT, true
    case "MetaRight": return .RIGHT_GUI, true

    case: return .NONE, false
    }
}

get_button :: proc(button: i16) -> platform.Button {
    switch button {
    case 0: return ._1
    case 1: return ._2
    case 2: return ._3
    case 3: return ._4
    case 4: return ._5

    case: return .NONE
    }
}
