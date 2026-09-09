package temp

Unit_Type :: enum u8 {
    Px,
    Pc,
}

Unit :: struct {
    value: f32,
    type: Unit_Type,
}

make_unit :: proc(value: f32, type: Unit_Type) -> Unit{
    return {
        value = value,
        type = type,
    }
}

px_unit :: proc(value: f32) -> Unit {
    return {
        value = value,
        type = .Px,
    }
}

pc_unit :: proc(value: f32) -> Unit {
    return {
        value = value,
        type = .Pc,
    }
}

get_unit_factor :: proc(unit: Unit) -> f32 {
    return unit.value / 100
}
