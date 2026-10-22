package temp

import "base:intrinsics"
import "core:math"

import imd "../imd"

slider_element :: proc($T: typeid, id: u32, position: [2]f32, size: [2]f32, value: ^T, vmin: T, vmax: T, step: T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    border := make_inset(all = style.field_border)
    inner_position := get_box_inner_position(position, border)
    inner_size := get_box_inner_size(size, border)

    // State
    interaction := interact(id, position, size)

    if interaction.is_active && vmax > vmin {
        t := clamp((get_mouse_position().x - inner_position.x) / inner_size.x, 0, 1)
        result := f64(vmin) + f64(t) * (f64(vmax) - f64(vmin))

        if step > 0 {
            result = f64(vmin) + math.round((result - f64(vmin)) / f64(step)) * f64(step)
        }

        when T == i32 {
            result = math.round(result)
        }

        result = clamp(result, f64(vmin), f64(vmax))

        is_changed = T(result) != value^
        value^ = T(result)
    }

    fill := vmax > vmin ? clamp(f32((f64(value^) - f64(vmin)) / (f64(vmax) - f64(vmin))), 0, 1) : 0

    // Draw
    draw_field_box(position, size, interaction.action)
    imd.draw_2d_rect_tl(inner_position, {inner_size.x * fill, inner_size.y}, get_action_color(interaction.action, style.slider_fill_color))
    draw_field_value(position, size, value^, format)

    return
}

slider_n :: proc($T: typeid, $N: int, label: string, value: ^[N]T, vmin: T, vmax: T, step: T, format: string) -> (is_changed: bool) where T == i32 || T == f32 {
    field := begin_field(label, N)

    for i in 0 ..< N {
        is_changed |= slider_element(T, get_id(i), get_field_element_position(field, i), field.element_size, &value[i], vmin, vmax, step, format)
    }

    end_field(field)

    return
}

slider_int :: proc(label: string, value: ^i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") -> bool {
    return slider_n(i32, 1, label, (^[1]i32)(value), vmin, vmax, step, format)
}

slider_int2 :: proc(label: string, value: ^[2]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") -> bool {
    return slider_n(i32, 2, label, value, vmin, vmax, step, format)
}

slider_int3 :: proc(label: string, value: ^[3]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") -> bool {
    return slider_n(i32, 3, label, value, vmin, vmax, step, format)
}

slider_int4 :: proc(label: string, value: ^[4]i32, vmin: i32, vmax: i32, step: i32 = 0, format: string = "%d") -> bool {
    return slider_n(i32, 4, label, value, vmin, vmax, step, format)
}

slider_float :: proc(label: string, value: ^f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") -> bool {
    return slider_n(f32, 1, label, (^[1]f32)(value), vmin, vmax, step, format)
}

slider_float2 :: proc(label: string, value: ^[2]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") -> bool {
    return slider_n(f32, 2, label, value, vmin, vmax, step, format)
}

slider_float3 :: proc(label: string, value: ^[3]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") -> bool {
    return slider_n(f32, 3, label, value, vmin, vmax, step, format)
}

slider_float4 :: proc(label: string, value: ^[4]f32, vmin: f32, vmax: f32, step: f32 = 0, format: string = "%.3f") -> bool {
    return slider_n(f32, 4, label, value, vmin, vmax, step, format)
}

slider_enum :: proc(label: string, value: ^$E) -> (is_changed: bool) where intrinsics.type_is_enum(E) {
    field := begin_field(label, 1)

    id := get_id(0)
    position := get_field_element_position(field, 0)
    size := field.element_size

    border := make_inset(all = style.field_border)
    inner_position := get_box_inner_position(position, border)
    inner_size := get_box_inner_size(size, border)

    index_min := int(min(E))
    index_max := int(max(E))

    // State
    interaction := interact(id, position, size)

    if interaction.is_active && index_max > index_min {
        t := clamp((get_mouse_position().x - inner_position.x) / inner_size.x, 0, 1)
        result := E(index_min + int(math.round(t * f32(index_max - index_min))))

        is_changed = result != value^
        value^ = result
    }

    fill := index_max > index_min ? clamp(f32(int(value^) - index_min) / f32(index_max - index_min), 0, 1) : 0

    // Draw
    draw_field_box(position, size, interaction.action)
    imd.draw_2d_rect_tl(inner_position, {inner_size.x * fill, inner_size.y}, get_action_color(interaction.action, style.slider_fill_color))
    draw_field_value(position, size, value^, "%v")

    end_field(field)

    return
}
