package tool

import "core:os"
import "core:strings"

get_vs_install_path :: proc() -> string {
    assert(ODIN_OS == .Windows, "get_vs_install_path() is not supported on your OS")

    state, stdout, stderr, err := os.process_exec(
        {
            command = {
                "C:/Program Files (x86)/Microsoft Visual Studio/Installer/vswhere.exe",
                "-latest",
                "-products", "*",
                "-requires", "Microsoft.VisualStudio.Component.VC.Tools.x86.x64",
                "-property", "installationPath",
            }
        },
        context.allocator
    )

    defer delete(stdout)
    defer delete(stderr)

    path := strings.trim_space(string(stdout))

    if state.exit_code != 0 || err != nil || path == "" {
        return ""
    }

    return clone_string(path)
}

get_vsdevcmd_bat_path :: proc() -> string {
    assert(ODIN_OS == .Windows, "get_vsdevcmd_bat_path() is not supported on your OS")

    vs_dir_path := get_vs_install_path()

    if vs_dir_path == "" {
        return ""
    }

    return join_path(vs_dir_path, "Common7/Tools/vsdevcmd.bat")
}
