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
