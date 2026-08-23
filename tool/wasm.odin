package tool

import "core:os"

build_wasm :: proc(source_dir_path: string, output_dir_path: string, exe_base: string, is_debug: bool = false) -> bool {
    when ODIN_OS != .Windows && ODIN_OS != .Linux {
        panic("build_wasm() is not supported on your OS")
    }

    os.copy_file(join_path(output_dir_path, "index.html"), join_path(source_dir_path, "index.html"))
    os.copy_file(join_path(output_dir_path, "index.js"), join_path(source_dir_path, "index.js"))
    os.copy_file(join_path(output_dir_path, "odin.js"), join_path(ODIN_ROOT, "core/sys/wasm/js/odin.js"))

    command: [dynamic]string
    defer delete(command)

    append(&command,
        "odin",
        "build",
        source_dir_path,
        odin_flag("out", join_path(output_dir_path, join_filename(exe_base, "wasm"))),
        odin_flag("target", "js_wasm32"),
        odin_flag("o", "size"),
    )

    if is_debug {
        append(&command,
            odin_flag("debug"),
            odin_flag_define("DEV_MODE", "true")
        )
    }

    return run_command(..command[:])
}
