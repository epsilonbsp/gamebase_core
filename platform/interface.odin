package platform

import "base:runtime"
import hm "core:container/handle_map"

Handle :: hm.Handle64

Scancode :: enum {
    NONE = 0,

    A = 4,
    B = 5,
    C = 6,
    D = 7,
    E = 8,
    F = 9,
    G = 10,
    H = 11,
    I = 12,
    J = 13,
    K = 14,
    L = 15,
    M = 16,
    N = 17,
    O = 18,
    P = 19,
    Q = 20,
    R = 21,
    S = 22,
    T = 23,
    U = 24,
    V = 25,
    W = 26,
    X = 27,
    Y = 28,
    Z = 29,

    _1 = 30,
    _2 = 31,
    _3 = 32,
    _4 = 33,
    _5 = 34,
    _6 = 35,
    _7 = 36,
    _8 = 37,
    _9 = 38,
    _0 = 39,

    RETURN = 40,
    ESCAPE = 41,
    BACKSPACE = 42,
    TAB = 43,
    SPACE = 44,

    MINUS = 45,
    EQUALS = 46,
    LEFT_BRACKET = 47,
    RIGHT_BRACKET = 48,
    BACKSLASH = 49,
    SEMICOLON = 51,
    APOSTROPHE = 52,
    BACKTICK = 53,
    COMMA = 54,
    PERIOD = 55,
    SLASH = 56,

    CAPS_LOCK = 57,

    F1 = 58,
    F2 = 59,
    F3 = 60,
    F4 = 61,
    F5 = 62,
    F6 = 63,
    F7 = 64,
    F8 = 65,
    F9 = 66,
    F10 = 67,
    F11 = 68,
    F12 = 69,

    PRINT_SCREEN = 70,
    SCROLL_LOCK = 71,
    PAUSE = 72,
    INSERT = 73,
    HOME = 74,
    PAGE_UP = 75,
    DELETE = 76,
    END = 77,
    PAGE_DOWN = 78,

    RIGHT_ARROW = 79,
    LEFT_ARROW = 80,
    DOWN_ARROW = 81,
    UP_ARROW = 82,

    NUM_LOCK = 83,

    KP_DIVIDE = 84,
    KP_MULTIPLY = 85,
    KP_MINUS = 86,
    KP_PLUS = 87,
    KP_ENTER = 88,

    KP_1 = 89,
    KP_2 = 90,
    KP_3 = 91,
    KP_4 = 92,
    KP_5 = 93,
    KP_6 = 94,
    KP_7 = 95,
    KP_8 = 96,
    KP_9 = 97,
    KP_0 = 98,

    KP_PERIOD = 99,
    KP_EQUALS = 103,

    F13 = 104,
    F14 = 105,
    F15 = 106,
    F16 = 107,
    F17 = 108,
    F18 = 109,
    F19 = 110,
    F20 = 111,
    F21 = 112,
    F22 = 113,
    F23 = 114,
    F24 = 115,

    KP_TAB = 186,
    KP_BACKSPACE = 187,

    LEFT_CTRL = 224,
    LEFT_SHIFT = 225,
    LEFT_ALT = 226,
    LEFT_GUI = 227,
    RIGHT_CTRL = 228,
    RIGHT_SHIFT = 229,
    RIGHT_ALT = 230,
    RIGHT_GUI = 231,
}

Button :: enum {
    NONE,

    _1,
    _2,
    _3,
    _4,
    _5,
}

Keymod :: struct {
    alt: bool,
    ctrl: bool,
    shift: bool,
}

Cursor_Type :: enum {
    Default,

    Pointer,
    Text,

    Progress,
    Wait,
    Not_Allowed,

    Move,
    Resize_L,
    Resize_R,
    Resize_D,
    Resize_U,
    Resize_LD,
    Resize_LU,
    Resize_RD,
    Resize_RU,
}

Event_Type :: enum {
    Window_Focus_Gained,
    Window_Focus_Lost,
    Window_Resized,
    Window_Quit,

    Key_Down,
    Key_Up,

    Mouse_Move,
    Mouse_Down,
    Mouse_Up,
    Mouse_Wheel,

    Text_Input,
}

Event_Window_Resized :: struct {
    window_size: [2]i32,
}

Event_Key :: struct {
    scancode: Scancode,
    keymod: Keymod,
}

Event_Mouse :: struct {
    mouse_position: [2]f32,
    mouse_relative: [2]f32,
    mouse_wheel: [2]f32,
    button: Button,
    keymod: Keymod,
}

Event_Text_Input :: struct {
    text: string,
}

Event :: struct {
    type: Event_Type,
    data: union {
        Event_Window_Resized,
        Event_Key,
        Event_Mouse,
        Event_Text_Input
    }
}

Sound_Handle :: distinct Handle

get_relative_dir_path: proc() -> string
set_relative_dir_path: proc(path: string)
get_content_dir_path: proc() -> string
set_content_dir_path: proc(path: string)
get_pref_dir_path: proc(name: string) -> string
read_file: proc(path: string, allocator: runtime.Allocator) -> ([]byte, bool)
write_file: proc(path: string, data: []byte) -> bool
read_resource: proc(key: string, allocator: runtime.Allocator) -> ([]byte, bool)
write_resource: proc(key: string, data: []byte) -> bool

get_window_is_focused: proc() -> bool
get_window_is_quit: proc() -> bool
set_window_is_quit: proc(is_quit: bool)
get_window_size: proc() -> [2]i32
set_window_size: proc(size: [2]i32) -> bool
get_window_is_fullscreen: proc() -> bool
set_window_is_fullscreen: proc(is_fullscreen: bool) -> bool

get_ticks: proc() -> u64
get_delta_time: proc() -> f32
get_elapsed_time: proc() -> f64

get_events: proc() -> []Event

is_key_held: proc(key: Scancode) -> bool

get_mouse_position: proc() -> [2]f32
is_button_held: proc(button: Button) -> bool

get_cursor_is_locked: proc() -> bool
set_cursor_is_locked: proc(is_locked: bool) -> bool
set_cursor_type: proc(cursor: Cursor_Type)

start_text_input: proc()
stop_text_input: proc()
get_clipboard: proc() -> string
set_clipboard: proc(text: string)

load_sound: proc(path: string) -> Sound_Handle
unload_sound: proc(handle: Sound_Handle)
play_effect: proc(handle: Sound_Handle)
set_effect_volume: proc(volume: f32)
play_music: proc(handle: Sound_Handle)
stop_music: proc()
set_music_volume: proc(volume: f32)

get_window_size_f32 :: proc() -> [2]f32 {
    window_size := get_window_size()

    return {f32(window_size.x), f32(window_size.y)}
}

get_scancode_name :: proc(scancode: Scancode) -> string {
    switch scancode {
    case .A: return "A"
    case .B: return "B"
    case .C: return "C"
    case .D: return "D"
    case .E: return "E"
    case .F: return "F"
    case .G: return "G"
    case .H: return "H"
    case .I: return "I"
    case .J: return "J"
    case .K: return "K"
    case .L: return "L"
    case .M: return "M"
    case .N: return "N"
    case .O: return "O"
    case .P: return "P"
    case .Q: return "Q"
    case .R: return "R"
    case .S: return "S"
    case .T: return "T"
    case .U: return "U"
    case .V: return "V"
    case .W: return "W"
    case .X: return "X"
    case .Y: return "Y"
    case .Z: return "Z"

    case ._1: return "1"
    case ._2: return "2"
    case ._3: return "3"
    case ._4: return "4"
    case ._5: return "5"
    case ._6: return "6"
    case ._7: return "7"
    case ._8: return "8"
    case ._9: return "9"
    case ._0: return "0"

    case .RETURN: return "Return"
    case .ESCAPE: return "Escape"
    case .BACKSPACE: return "Backspace"
    case .TAB: return "Tab"
    case .SPACE: return "Space"

    case .MINUS: return "Minus"
    case .EQUALS: return "Equals"
    case .LEFT_BRACKET: return "Left Bracket"
    case .RIGHT_BRACKET: return "Right Bracket"
    case .BACKSLASH: return "Backslash"
    case .SEMICOLON: return "Semicolon"
    case .APOSTROPHE: return "Apostrophe"
    case .BACKTICK: return "Backtick"
    case .COMMA: return "Comma"
    case .PERIOD: return "Period"
    case .SLASH: return "Slash"

    case .CAPS_LOCK: return "Caps Lock"

    case .F1: return "F1"
    case .F2: return "F2"
    case .F3: return "F3"
    case .F4: return "F4"
    case .F5: return "F5"
    case .F6: return "F6"
    case .F7: return "F7"
    case .F8: return "F8"
    case .F9: return "F9"
    case .F10: return "F10"
    case .F11: return "F11"
    case .F12: return "F12"

    case .PRINT_SCREEN: return "Print Screen"
    case .SCROLL_LOCK: return "Scroll Lock"
    case .PAUSE: return "Pause"
    case .INSERT: return "Insert"
    case .HOME: return "Home"
    case .PAGE_UP: return "Page Up"
    case .DELETE: return "Delete"
    case .END: return "End"
    case .PAGE_DOWN: return "Page Down"

    case .RIGHT_ARROW: return "Right Arrow"
    case .LEFT_ARROW: return "Left Arrow"
    case .DOWN_ARROW: return "Down Arrow"
    case .UP_ARROW: return "Up Arrow"

    case .NUM_LOCK: return "Num Lock"

    case .KP_DIVIDE: return "Keypad /"
    case .KP_MULTIPLY: return "Keypad *"
    case .KP_MINUS: return "Keypad -"
    case .KP_PLUS: return "Keypad +"
    case .KP_ENTER: return "Keypad Enter"

    case .KP_1: return "Keypad 1"
    case .KP_2: return "Keypad 2"
    case .KP_3: return "Keypad 3"
    case .KP_4: return "Keypad 4"
    case .KP_5: return "Keypad 5"
    case .KP_6: return "Keypad 6"
    case .KP_7: return "Keypad 7"
    case .KP_8: return "Keypad 8"
    case .KP_9: return "Keypad 9"
    case .KP_0: return "Keypad 0"

    case .KP_PERIOD: return "Keypad ."
    case .KP_EQUALS: return "Keypad ="

    case .F13: return "F13"
    case .F14: return "F14"
    case .F15: return "F15"
    case .F16: return "F16"
    case .F17: return "F17"
    case .F18: return "F18"
    case .F19: return "F19"
    case .F20: return "F20"
    case .F21: return "F21"
    case .F22: return "F22"
    case .F23: return "F23"
    case .F24: return "F24"

    case .KP_TAB: return "Keypad Tab"
    case .KP_BACKSPACE: return "Keypad Backspace"

    case .LEFT_CTRL: return "Left Ctrl"
    case .LEFT_SHIFT: return "Left Shift"
    case .LEFT_ALT: return "Left Alt"
    case .LEFT_GUI: return "Left GUI"
    case .RIGHT_CTRL: return "Right Ctrl"
    case .RIGHT_SHIFT: return "Right Shift"
    case .RIGHT_ALT: return "Right Alt"
    case .RIGHT_GUI: return "Right GUI"

    case .NONE: fallthrough
    case: return "None"
    }
}
