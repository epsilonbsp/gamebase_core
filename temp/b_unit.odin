package temp

Unit_Type :: enum u8 {
    Px,
    Pc,
}

Unit :: struct {
    value: f32,
    type: Unit_Type,
}

unit_px :: proc(value: f32) -> Unit {
    return {
        value = value,
        type = .Px,
    }
}

unit_pc :: proc(value: f32) -> Unit {
    return {
        value = value,
        type = .Pc,
    }
}
