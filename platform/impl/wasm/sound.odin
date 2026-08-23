package platform_wasm

import hm "core:container/handle_map"

import platform "../.."

foreign import wasm_env "env"

@(default_calling_convention = "contextless")
foreign wasm_env {
    _sound_load_bytes :: proc(data_ptr: rawptr, data_len: i32) -> i32 ---
    _sound_unload :: proc(id: i32) ---
    _sound_play_effects :: proc(id: i32) ---
    _sound_play_music :: proc(id: i32) ---
    _sound_stop_music :: proc() ---
    _sound_set_effects_volume :: proc(volume: f32) ---
    _sound_set_music_volume :: proc(volume: f32) ---
}

Sound :: struct {
    handle: platform.Sound_Handle,
    js_id: i32,
}

load_sound :: proc(path: string) -> platform.Sound_Handle {
    data, ok := read_resource(path, context.temp_allocator)

    if !ok {
        return {}
    }

    sound: Sound
    sound.js_id = _sound_load_bytes(raw_data(data), i32(len(data)))

    handle, _ := hm.add(&state.sounds, sound)

    return handle
}

unload_sound :: proc(handle: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, handle)

    if !ok {
        return
    }

    _sound_unload(sound.js_id)

    hm.remove(&state.sounds, handle)
}

play_effect :: proc(handle: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, handle)

    if !ok {
        return
    }

    _sound_play_effects(sound.js_id)
}

set_effect_volume :: proc(volume: f32) {
    state.effect_volume = volume

    _sound_set_effects_volume(volume)
}

play_music :: proc(handle: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, handle)

    if !ok {
        return
    }

    _sound_play_music(sound.js_id)
}

stop_music :: proc() {
    _sound_stop_music()
}

set_music_volume :: proc(volume: f32) {
    state.music_volume = volume

    _sound_set_music_volume(volume)
}
