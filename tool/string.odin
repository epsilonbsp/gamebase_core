package tool

import "base:runtime"
import "core:os"
import "core:strings"

clone_string :: proc(str: string, allocator: runtime.Allocator = context.temp_allocator) -> string {
    result, _ := strings.clone(str, allocator)

    return result
}

concat_string :: proc(parts: ..string, allocator: runtime.Allocator = context.temp_allocator) -> string {
    result, _ := strings.concatenate(parts, allocator)

    return result
}

quote_string :: proc(str: string) -> string {
    return concat_string(`"`, str, `"`)
}

join_path :: proc(parts: ..string, allocator: runtime.Allocator = context.temp_allocator) -> string {
    result, _ := os.join_path(parts, allocator)

    return result
}

join_filename :: proc(base: string, ext: string, allocator: runtime.Allocator = context.temp_allocator) -> string {
    result, _ := os.join_filename(base, ext, allocator)

    return result
}
