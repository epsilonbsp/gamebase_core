package platform_sdl

import hm "core:container/handle_map"
import sdl "vendor:sdl3"

import platform "../.."

state: struct {
    relative_dir_path: string,
    content_dir_path: string,

    window: ^sdl.Window,
    window_is_focused: bool,
    window_is_quit: bool,
    window_size: [2]i32,
    window_is_fullscreen: bool,

    current_ticks: u64,
    last_ticks: u64,
    delta_time: f32,
    elapsed_time: f64,

    events: [dynamic]platform.Event,

    keys_held: #sparse[platform.Scancode]bool,

    mouse_position: [2]f32,
    buttons_held: [platform.Button]bool,

    cursor_types: [platform.Cursor_Type]^sdl.Cursor,

    sounds: hm.Dynamic_Handle_Map(Sound, platform.Sound_Handle),
    effect_volume: f32,
    music_volume: f32,
    current_music_stream: ^sdl.AudioStream,
}

init :: proc(window: ^sdl.Window) {
    set_relative_dir_path("")
    set_content_dir_path("assets")

    state.window = window
    sdl.GetWindowSize(state.window, &state.window_size.x, &state.window_size.y)

    state.cursor_types[.Default] = sdl.CreateSystemCursor(.DEFAULT)
    state.cursor_types[.Pointer] = sdl.CreateSystemCursor(.POINTER)
    state.cursor_types[.Text] = sdl.CreateSystemCursor(.TEXT)
    state.cursor_types[.Progress] = sdl.CreateSystemCursor(.PROGRESS)
    state.cursor_types[.Wait] = sdl.CreateSystemCursor(.WAIT)
    state.cursor_types[.Not_Allowed] = sdl.CreateSystemCursor(.NOT_ALLOWED)
    state.cursor_types[.Move] = sdl.CreateSystemCursor(.MOVE)
    state.cursor_types[.Resize_L] = sdl.CreateSystemCursor(.W_RESIZE)
    state.cursor_types[.Resize_R] = sdl.CreateSystemCursor(.E_RESIZE)
    state.cursor_types[.Resize_D] = sdl.CreateSystemCursor(.S_RESIZE)
    state.cursor_types[.Resize_U] = sdl.CreateSystemCursor(.N_RESIZE)
    state.cursor_types[.Resize_LD] = sdl.CreateSystemCursor(.SW_RESIZE)
    state.cursor_types[.Resize_LU] = sdl.CreateSystemCursor(.NW_RESIZE)
    state.cursor_types[.Resize_RD] = sdl.CreateSystemCursor(.SE_RESIZE)
    state.cursor_types[.Resize_RU] = sdl.CreateSystemCursor(.NE_RESIZE)

    state.effect_volume = 1.0
    state.music_volume = 1.0

    platform.get_relative_dir_path = get_relative_dir_path
    platform.set_relative_dir_path = set_relative_dir_path
    platform.get_content_dir_path = get_content_dir_path
    platform.set_content_dir_path = set_content_dir_path
    platform.get_pref_dir_path = get_pref_dir_path
    platform.read_file = read_file
    platform.write_file = write_file
    platform.read_resource = read_resource
    platform.write_resource = write_resource

    platform.get_window_is_focused = get_window_is_focused
    platform.get_window_is_quit = get_window_is_quit
    platform.set_window_is_quit = set_window_is_quit
    platform.get_window_size = get_window_size
    platform.set_window_size = set_window_size
    platform.get_window_is_fullscreen = get_window_is_fullscreen
    platform.set_window_is_fullscreen = set_window_is_fullscreen

    platform.get_ticks = get_ticks
    platform.get_delta_time = get_delta_time
    platform.get_elapsed_time = get_elapsed_time

    platform.get_events = get_events

    platform.is_key_held = is_key_held

    platform.get_mouse_position = get_mouse_position
    platform.is_button_held = is_button_held

    platform.get_cursor_is_locked = get_cursor_is_locked
    platform.set_cursor_is_locked = set_cursor_is_locked
    platform.set_cursor_type = set_cursor_type

    platform.start_text_input = start_text_input
    platform.stop_text_input = stop_text_input
    platform.get_clipboard = get_clipboard
    platform.set_clipboard = set_clipboard

    platform.load_sound = load_sound
    platform.unload_sound = unload_sound
    platform.play_effect = play_effect
    platform.set_effect_volume = set_effect_volume
    platform.play_music = play_music
    platform.stop_music = stop_music
    platform.set_music_volume = set_music_volume
}

destroy :: proc() {
    delete(state.relative_dir_path)
    delete(state.content_dir_path)

    for cursor_type in state.cursor_types {
        sdl.DestroyCursor(cursor_type)
    }

    {
        it := hm.iterator_make(&state.sounds)

        for _, handle in hm.iterate(&it) {
            unload_sound(handle)
        }

        hm.dynamic_destroy(&state.sounds)
    }
}

update :: proc() {
    state.current_ticks = sdl.GetTicks()

    state.delta_time = f32(state.current_ticks - state.last_ticks) / 1000
    state.elapsed_time = f64(state.current_ticks) / 1000

    state.last_ticks = state.current_ticks

    clear_events()

    event: sdl.Event

    for sdl.PollEvent(&event) {
        process_event(event)
    }
}
