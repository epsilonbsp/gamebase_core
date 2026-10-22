package temp

import "core:math"

drag_element :: proc($T: typeid, id: u32, position: [2]f32, size: [2]f32, value: ^T, speed: f32, vmin: T, vmax: T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    // State
    interaction := interact(id, position, size)

    if interaction.was_pressed {
        state.active_value = f64(value^)
    }

    if interaction.is_active {
        result := state.active_value + f64(get_drag_delta(.Zero).x) * f64(speed)

        if vmax > vmin {
            result = clamp(result, f64(vmin), f64(vmax))
        }

        when T == i32 {
            result = math.round(result)
        }

        is_changed = T(result) != value^
        value^ = T(result)
    }

    // Draw
    draw_field_box(position, size, interaction.action)
    draw_field_value(position, size, value^, format)

    return
}

drag_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, speed: f32, vmin: T, vmax: T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    field := begin_field(label, N)

    for i in 0 ..< N {
        is_changed |= drag_element(T, get_id(i), get_field_element_position(field, i), field.element_size, &value[i], speed, vmin, vmax, format)
    }

    end_field(field)

    return
}

drag_int :: proc(label: string, value: ^i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") -> bool {
    return drag_n(i32, 1, label, (^[1]i32)(value), speed, vmin, vmax, format)
}

drag_int2 :: proc(label: string, value: ^[2]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") -> bool {
    return drag_n(i32, 2, label, value, speed, vmin, vmax, format)
}

drag_int3 :: proc(label: string, value: ^[3]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") -> bool {
    return drag_n(i32, 3, label, value, speed, vmin, vmax, format)
}

drag_int4 :: proc(label: string, value: ^[4]i32, speed: f32 = 1, vmin: i32 = 0, vmax: i32 = 0, format: string = "%d") -> bool {
    return drag_n(i32, 4, label, value, speed, vmin, vmax, format)
}

drag_float :: proc(label: string, value: ^f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") -> bool {
    return drag_n(f32, 1, label, (^[1]f32)(value), speed, vmin, vmax, format)
}

drag_float2 :: proc(label: string, value: ^[2]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") -> bool {
    return drag_n(f32, 2, label, value, speed, vmin, vmax, format)
}

drag_float3 :: proc(label: string, value: ^[3]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") -> bool {
    return drag_n(f32, 3, label, value, speed, vmin, vmax, format)
}

drag_float4 :: proc(label: string, value: ^[4]f32, speed: f32 = 0.01, vmin: f32 = 0, vmax: f32 = 0, format: string = "%.3f") -> bool {
    return drag_n(f32, 4, label, value, speed, vmin, vmax, format)
}
