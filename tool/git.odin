package tool

import "core:fmt"

git_clone :: proc(url: string, path: string = "", log: bool = true) -> bool {
    ok: bool

    if path == "" {
        ok = run_command("git", "clone", url)
    } else {
        ok = run_command("git", "clone", url, path)
    }

    if !ok && log {
        if path == "" {
            fmt.printfln("ERROR: Failed to clone repo from '%s'", url)
        } else {
            fmt.printfln("ERROR: Failed to clone repo from '%s' to '%s'", url, path)
        }
    }

    return ok
}

git_checkout :: proc(branch: string, path: string = ".", log: bool = true) -> bool {
    ok := run_command("git", "-C", path, "checkout", branch)

    if !ok && log {
        fmt.printfln("ERROR: Failed to checkout to branch '%s' in '%s'", branch, path)
    }

    return ok
}
