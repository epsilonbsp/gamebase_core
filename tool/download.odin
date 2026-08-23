package tool

import "core:fmt"

download_file :: proc(url: string, path: string, log: bool = true) -> bool {
    ok := run_command(
        "curl",
        "-L",
        "-o",
        path,
        url,
    )

    if !ok && log {
        fmt.printfln("ERROR: Failed to download file from '%s' to '%s'", url, path)
    }

    return ok
}

unpack_file :: proc(archive_path: string, unpack_path: string, strip_components: int = 0, log: bool = true) -> bool {
    ok: bool

    if strip_components > 0 {
        strip_components_flag := fmt.tprintf("--strip-components=%d", strip_components)

        ok = run_command("tar", "-xf", archive_path, "-C", unpack_path, strip_components_flag)
    } else {
        ok = run_command("tar", "-xf", archive_path, "-C", unpack_path)
    }

    if !ok && log {
        fmt.printfln("ERROR: Failed to unpack file from '%s' to '%s'", archive_path, unpack_path)
    }

    return ok
}
