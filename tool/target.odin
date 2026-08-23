package tool

import "core:os"
import "core:fmt"

Target :: enum {
    NONE,
    SDL_GL,
    SDL_D3D11,
    WASM_WEBGL,
}

TARGET_STRING := [Target]string{
    .NONE = "",
    .SDL_GL = "sdl_gl",
    .SDL_D3D11 = "sdl_d3d11",
    .WASM_WEBGL = "wasm_webgl",
}

target_to_string :: proc(target: Target) -> string {
    return TARGET_STRING[target]
}

target_from_string :: proc(target: string) -> Target {
    for i in 0 ..< len(TARGET_STRING) {
        if TARGET_STRING[Target(i)] == target {
            return Target(i)
        }
    }

    return .NONE
}

get_target_source_dir_path :: proc(target: Target) -> string {
    return join_path(TARGET_DIR_PATH, target_to_string(target))
}

get_target_output_dir_path :: proc(target: Target) -> string {
    return join_path(BUILD_OUTPUT_DIR_PATH, target_to_string(target))
}

get_target_exe_path :: proc (target: Target, exe_base: string) -> string {
    when ODIN_OS == .Windows {
        exe_name := join_filename(exe_base, "exe")
    } else {
        exe_name := exe_base
    }

    return join_path(BUILD_OUTPUT_DIR_PATH, target_to_string(target), exe_name)
}

run_target_from_enum :: proc(target: Target, exe_base: string, is_debug: bool = false) {
    if target == .NONE {
        return
    }

    target_output_dir_path := get_target_output_dir_path(target)

    os.make_directory_all(target_output_dir_path)

    #partial switch target {
    case .SDL_GL, .SDL_D3D11:
        build_sdl(SDL_DIR_PATH, SDL_VERSION, target_output_dir_path)
        run_odin(get_target_source_dir_path(target), get_target_exe_path(target, exe_base), is_debug)
    case:
        fmt.printfln("ERROR: '%s' target cannot be run", target_to_string(target))
    }
}

run_target_from_string :: proc(target_string: string, exe_base: string, is_debug: bool = false) {
    target := target_from_string(target_string)

    if target == .NONE {
        fmt.printfln("ERROR: '%s' is not a valid target", target_string)

        return
    }

    run_target_from_enum(target, exe_base, is_debug)
}

run_target :: proc{
    run_target_from_enum,
    run_target_from_string,
}

build_target_from_enum :: proc(target: Target, exe_base: string, is_debug: bool = false) {
    if target == .NONE {
        return
    }

    target_output_dir_path := get_target_output_dir_path(target)

    os.make_directory_all(target_output_dir_path)

    #partial switch target {
    case .SDL_GL, .SDL_D3D11:
        build_sdl(SDL_DIR_PATH, SDL_VERSION, target_output_dir_path)
        build_odin(get_target_source_dir_path(target), get_target_exe_path(target, exe_base), is_debug)
    case .WASM_WEBGL:
        build_wasm(get_target_source_dir_path(target), target_output_dir_path, exe_base, is_debug)
    }
}

build_target_from_string :: proc(target_string: string, exe_base: string, is_debug: bool = false) {
    target := target_from_string(target_string)

    if target == .NONE {
        fmt.printfln("ERROR: '%s' is not a valid target", target_string)

        return
    }

    build_target_from_enum(target, exe_base, is_debug)
}

build_target :: proc{
    build_target_from_enum,
    build_target_from_string,
}
