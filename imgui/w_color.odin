package temp

import "core:math"

// Packs 0..1 channels into 0xRRGGBBAA
pack_color :: proc(value: [$N]f32) -> (color: u32) where N == 3 || N == 4 {
    channels := [4]f32{1, 1, 1, 1}

    for i in 0 ..< N {
        channels[i] = value[i]
    }

    for channel, i in channels {
        color |= u32(math.round(clamp(channel, 0, 1) * 255)) << u32(24 - i * 8)
    }

    return
}

// Channels are edited as 0..255 integers
color_edit_n :: proc($N: int, label: string, value: ^[N]f32) -> (is_changed: bool) where N == 3 || N == 4 {
    swatch_size := get_field_height()
    field := begin_field(label, N, swatch_size)

    for i in 0 ..< N {
        channel := i32(math.round(clamp(value[i], 0, 1) * 255))

        if drag_element(i32, get_id(i), get_field_element_position(field, i), field.element_size, &channel, 1, 0, 255, "%d") {
            value[i] = f32(channel) / 255
            is_changed = true
        }
    }

    swatch_position := get_field_element_position(field, N)

    // Draw
    draw_border_box(
        swatch_position,
        swatch_size,
        pack_color(value^),
        make_inset(all = style.field_border),
        style.field_border_color.base,
    )

    end_field(field)

    return
}

color_edit3 :: proc(label: string, value: ^[3]f32) -> bool {
    return color_edit_n(3, label, value)
}

color_edit4 :: proc(label: string, value: ^[4]f32) -> bool {
    return color_edit_n(4, label, value)
}
