package platform_sdl

import "base:runtime"
import c "core:c"
import hm "core:container/handle_map"
import "core:fmt"
import "core:os"
import "core:strings"
import sdl "vendor:sdl3"

import platform "../.."

Sound :: struct {
    handle: platform.Sound_Handle,
    stream: ^sdl.AudioStream,
    buffer: [^]u8,
    length: u32,
}

load_sound :: proc(path: string) -> platform.Sound_Handle {
    full_path, _ := os.join_path({get_content_dir_path(), path}, context.allocator)
    defer delete(full_path)

    cpath := strings.clone_to_cstring(full_path, context.allocator)
    defer delete(cpath)

    sound: Sound
    spec: sdl.AudioSpec

    if !sdl.LoadWAV(cpath, &spec, &sound.buffer, &sound.length) {
        fmt.printfln("ERROR: Failed to load sound file '%s'", full_path)
        fmt.printfln("SDL ERROR: %s", sdl.GetError())

        return {}
    }

    sound.stream = sdl.OpenAudioDeviceStream(sdl.AUDIO_DEVICE_DEFAULT_PLAYBACK, &spec, nil, nil)

    if sound.stream == nil {
        fmt.printfln("ERROR: Failed to open audio stream for '%s'", full_path)
        fmt.printfln("SDL ERROR: %s", sdl.GetError())

        return {}
    }

    handle, _ := hm.add(&state.sounds, sound)

    return handle
}

unload_sound :: proc(handle: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, handle)

    if !ok {
        return
    }

    if state.current_music_stream == sound.stream {
        state.current_music_stream = nil
    }

    sdl.DestroyAudioStream(sound.stream)
    sdl.free(sound.buffer)

    hm.remove(&state.sounds, handle)
}

play_effect :: proc(sound: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, sound)

    if !ok {
        return
    }

    sdl.ClearAudioStream(sound.stream)
    sdl.SetAudioStreamGain(sound.stream, state.effect_volume)
    sdl.PutAudioStreamData(sound.stream, sound.buffer, i32(sound.length))
    sdl.ResumeAudioStreamDevice(sound.stream)
}

set_effect_volume :: proc(volume: f32) {
    state.effect_volume = volume
}

play_music :: proc(handle: platform.Sound_Handle) {
    sound, ok := hm.get(&state.sounds, handle)

    if !ok {
        return
    }

    music_loop_callback :: proc "c" (userdata: rawptr, stream: ^sdl.AudioStream, additional_amount: c.int, total_amount: c.int) {
        context = runtime.default_context()

        if additional_amount <= 0 {
            return
        }

        sound := cast(^Sound)userdata

        sdl.PutAudioStreamData(stream, sound.buffer, i32(sound.length))
    }

    sdl.SetAudioStreamGetCallback(sound.stream, music_loop_callback, sound)
    sdl.ClearAudioStream(sound.stream)
    sdl.PutAudioStreamData(sound.stream, sound.buffer, i32(sound.length))
    sdl.ResumeAudioStreamDevice(sound.stream)

    state.current_music_stream = sound.stream
}

stop_music :: proc() {
    if state.current_music_stream == nil {
        return
    }

    sdl.SetAudioStreamGetCallback(state.current_music_stream, nil, nil)
    sdl.PauseAudioStreamDevice(state.current_music_stream)

    state.current_music_stream = nil
}

set_music_volume :: proc(volume: f32) {
    state.music_volume = volume

    if state.current_music_stream != nil {
        sdl.SetAudioStreamGain(state.current_music_stream, volume)
    }
}
