package temp

import imd "../imd"

dropdown :: proc(label: string, options: []string, value: ^int) -> (is_changed: bool) {
    field := begin_field(label, 1)

    id := get_id(0)
    position := get_field_element_position(field, 0)
    size := field.element_size

    inset := get_field_inset()
    inner_position := get_box_inner_position(position, inset)
    inner_size := get_box_inner_size(size, inset)

    // Icon
    icon_size := style.field_text.line_height * style.dropdown_icon_scale
    icon_position := [2]f32{inner_size.x - icon_size, 0}

    align_y(&icon_position, .Center, inner_size.y, icon_size)

    // State
    interaction := interact(id, position, size)

    if interaction.was_pressed {
        if is_popup_open(id) {
            close_popup()
        } else {
            open_popup(id)
        }
    }

    is_open := is_popup_open(id)

    // Draw
    draw_field_box(position, size, is_open ? .Active : interaction.action)

    if value^ >= 0 && value^ < len(options) {
        draw_field_text(inner_position, inner_size, options[value^], inner_position.x + icon_position.x)
    }

    draw_chevron(inner_position + get_box_center(icon_position, icon_size), icon_size, is_open ? .Up : .Down, style.field_text_color)

    if is_open {
        is_changed = dropdown_options(id, position - {0, size.y}, size, options, value)
    }

    end_field(field)

    return
}

// Option list drawn in a popup right below the dropdown
dropdown_options :: proc(id: u32, position: [2]f32, option_size: [2]f32, options: []string, value: ^int) -> (is_changed: bool) {
    begin_popup(id)
    push_id(id)

    border := make_inset(all = style.field_border)

    // Layout
    content_size := [2]f32{option_size.x - get_inset_size(border).x, option_size.y * f32(len(options))}
    size := get_box_outer_size(content_size, border)
    inner_position := get_box_inner_position(position, border)

    // List takes hover so items behind it do not react
    interact(get_id("#list"), position, size)

    // Draw
    draw_field_box(position, size, .Base)

    for option, i in options {
        option_position := inner_position - {0, option_size.y * f32(i)}

        // State
        interaction := interact(get_id(i), option_position, {content_size.x, option_size.y})

        if interaction.was_clicked {
            is_changed = value^ != i
            value^ = i

            close_popup()
        }

        action := value^ == i ? Action.Active : interaction.action
        text_position := get_box_inner_position(option_position, style.field_padding)
        text_size := get_box_inner_size({content_size.x, option_size.y}, style.field_padding)

        // Draw
        if action != .Base {
            imd.draw_2d_rect_tl(option_position, {content_size.x, option_size.y}, get_action_color(action, style.field_color))
        }

        draw_field_text(text_position, text_size, option, option_position.x + content_size.x)
    }

    pop_id()
    end_popup()

    return
}
