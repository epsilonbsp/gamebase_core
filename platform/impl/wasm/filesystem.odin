package platform_wasm

import "base:runtime"
import "core:strings"

foreign import wasm_env "env"

@(default_calling_convention = "contextless")
foreign wasm_env {
    _ls_read :: proc(key_ptr: rawptr, key_len: i32, out_ptr: rawptr, out_max: i32) -> i32 ---
    _ls_write :: proc(key_ptr: rawptr, key_len: i32, val_ptr: rawptr, val_len: i32) ---
}

resource_map: map[string][]byte

init_resources :: proc() {
    resource_map = make(map[string][]byte)
}

destroy_resources :: proc() {
    delete(resource_map)
}

get_relative_dir_path :: proc() -> string {
    return state.relative_dir_path
}

set_relative_dir_path :: proc(path: string) {
    delete(state.relative_dir_path)
    state.relative_dir_path, _ = strings.clone(path, context.allocator)
}

get_content_dir_path :: proc() -> string {
    return state.content_dir_path
}

set_content_dir_path :: proc(path: string) {
    delete(state.content_dir_path)
    state.content_dir_path, _ = strings.clone(path, context.allocator)
}

get_pref_dir_path :: proc(name: string) -> string {
    return name
}

read_file :: proc(path: string, allocator: runtime.Allocator) -> ([]byte, bool) {
    buf := make([]byte, 64 * 1024, context.temp_allocator)
    n := _ls_read(raw_data(path), i32(len(path)), raw_data(buf), i32(len(buf)))

    if n <= 0 {
        return nil, false
    }

    result := make([]byte, n, allocator)
    copy(result, buf[:n])

    return result, true
}

write_file :: proc(path: string, data: []byte) -> bool {
    _ls_write(raw_data(path), i32(len(path)), raw_data(data), i32(len(data)))

    return true
}

read_resource :: proc(key: string, allocator: runtime.Allocator) -> ([]byte, bool) {
    data, ok := resource_map[key]

    if !ok {
        return nil, false
    }

    result := make([]byte, len(data), allocator)
    copy(result, data)

    return result, true
}

write_resource :: proc(key: string, data: []byte) -> bool {
    return false
}
