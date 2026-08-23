package tool

import "core:os"

run_command :: proc(command: ..string) -> bool {
    process, err := os.process_start({
        command = command,
        stdin = os.stdin,
        stdout = os.stdout,
        stderr = os.stderr,
    })

    if err != nil {
        return false
    }

    state: os.Process_State
    state, err = os.process_wait(process)

    return state.exit_code == 0 && err == nil
}

run_script :: proc(script: string) -> bool {
    command: []string

    when ODIN_OS == .Windows {
        SCRIPT_FILENAME :: "script.bat"

        command = {
            "cmd.exe",
            "/c",
            SCRIPT_FILENAME
        }
    } else when Odin_OS == .Linux {
        SCRIPT_FILENAME :: "script.sh"

        command = {
            "./" + SCRIPT_FILENAME
        }
    } else {
        panic("run_script() is not supported on your OS")
    }

    err := os.write_entire_file(SCRIPT_FILENAME, script)

    if err != nil {
        return false
    }

    defer os.remove(SCRIPT_FILENAME)

    when ODIN_OS == .Linux {
        os.chmod(SCRIPT_FILENAME, 0o755)
    }

    return run_command(..command)
}
