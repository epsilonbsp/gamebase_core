package tool

import "core:os"
import "core:strings"

CLI_Option :: struct {
    key: string,
    value: string,
}

cli: struct {
    args: [dynamic]string,
    options: [dynamic]CLI_Option,
}

init_cli :: proc() {
    parse_cli_option :: proc(arg: string) -> (option: CLI_Option, ok: bool) {
        if len(arg) < 3 || arg[0] != '-' || arg[1] != '-' || arg[2] == '-' {
            return
        }

        arg := arg[2:]
        colon_index := strings.index_byte(arg, ':')

        if colon_index < 0 {
            option = {key = arg}
            ok = true

            return
        }

        if colon_index < (len(arg) - 1) {
            option = {key = arg[:colon_index], value = arg[colon_index + 1:]}
            ok = true

            return
        }

        return
    }

    for i in 1 ..< len(os.args) {
        append(&cli.args, os.args[i])
    }

    for arg in cli.args {
        option, ok := parse_cli_option(arg)

        if ok {
            append(&cli.options, option)
        }
    }
}

destroy_cli :: proc() {
    delete(cli.args)
    delete(cli.options)
}

get_cli_arg :: proc(index: int) -> string {
    if index < 0 || index >= len(cli.args) {
        return ""
    }

    return cli.args[index]
}

get_cli_option :: proc(key: string, default_value: string = "") -> string {
    for option in cli.options {
        if option.key == key {
            return option.value
        }
    }

    return default_value
}
