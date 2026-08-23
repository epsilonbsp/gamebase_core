package tool

odin_flag :: proc(key: string, value: string = "") -> string {
    if value == "" {
        return concat_string("-", key)
    }

    return concat_string("-", key, ":", value)
}

odin_flag_define :: proc(key: string, value: string) -> string {
    return concat_string("-define:", key, "=", value)
}

run_odin :: proc(source_dir_path: string, exe_path: string, is_debug: bool = false) -> bool {
    command: [dynamic]string
    defer delete(command)

    append(&command,
        "odin",
        "run",
        source_dir_path,
        odin_flag("out", exe_path),
    )

    when ODIN_OS == .Windows {
        if !is_debug {
            append(&command, odin_flag("subsystem", "windows"))
        }
    }

    if is_debug {
        append(&command,
            odin_flag("debug"),
            odin_flag_define("DEV_MODE", "true"),
        )
    }

    return run_command(..command[:])
}

build_odin :: proc(source_dir_path: string, exe_path: string, is_debug: bool = false) -> bool {
    command: [dynamic]string
    defer delete(command)

    append(&command,
        "odin",
        "build",
        source_dir_path,
        odin_flag("out", exe_path),
    )

    when ODIN_OS == .Windows {
        if !is_debug {
            append(&command, odin_flag("subsystem", "windows"))
        }
    }

    if is_debug {
        append(&command,
            odin_flag("debug"),
            odin_flag_define("DEV_MODE", "true"),
        )
    }

    return run_command(..command[:])
}
