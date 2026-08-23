package platform_sdl

import "base:runtime"
import "core:os"
import "core:strings"
import sdl "vendor:sdl3"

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
    c_name, _ := strings.clone_to_cstring(name)
    defer delete(c_name)

    return string(cstring(sdl.GetPrefPath("", c_name)))
}

read_file :: proc(path: string, allocator: runtime.Allocator) -> ([]byte, bool) {
    data, error := os.read_entire_file_from_path(path, allocator)

    return data, error == nil
}

write_file :: proc(path: string, data: []byte) -> bool {
    return os.write_entire_file(path, data) == nil
}

read_resource :: proc(key: string, allocator: runtime.Allocator) -> ([]byte, bool) {
    path, _ := os.join_path({state.content_dir_path, key}, context.temp_allocator)
    data, error := os.read_entire_file_from_path(path, allocator)

    return data, error == nil
}

write_resource :: proc(key: string, data: []byte) -> bool {
    path, _ := os.join_path({state.content_dir_path, key}, context.temp_allocator)

    return os.write_entire_file(path, data) == nil
}
