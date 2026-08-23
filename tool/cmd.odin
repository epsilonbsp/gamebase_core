package tool

import "core:fmt"

run_target_cmd :: proc(target_string: string, exe_base: string, is_debug: bool = false) {
    print_target_error(
        run_target(target_from_string(target_string), exe_base, is_debug),
        target_string,
    )
}

build_target_cmd :: proc(target_string: string, exe_base: string, is_debug: bool = false) {
    print_target_error(
        build_target(target_from_string(target_string), exe_base, is_debug),
        target_string,
    )
}

generate_font_cmd :: proc() {
    ttf_url := get_cli_arg(1)
    font_name := get_cli_arg(2)

    if ttf_url == "" || font_name == "" {
        fmt.println("ERROR: Usage: generate-font <ttf_url> <font_name>")

        return
    }

    generate_font(ttf_url, font_name, FONTS_DIR_PATH)
}

handle_cmd :: proc() {
    command := get_cli_arg(0)

    switch command {
    case "generate-font":
        generate_font_cmd()
    case "":
        fmt.println("ERROR: Command was not specfied")
    case:
        fmt.printfln("ERROR: '%s' is not a valid command", command)
    }
}
