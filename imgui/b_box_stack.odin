package imgui

box_stack: [dynamic]Box

get_box :: proc() -> Box {
    if len(box_stack) == 0 {
        return {}
    }

    return box_stack[len(box_stack) - 1]
}

get_box_pointer :: proc() -> ^Box {
    if len(box_stack) == 0 {
        return nil
    }

    return &box_stack[len(box_stack) - 1]
}

push_box :: proc(box: Box) {
    append(&box_stack, box)
}

pop_box :: proc() {
    if len(box_stack) == 0 {
        return
    }

    box := pop(&box_stack)

    if parent := get_box_pointer(); parent != nil {
        advance_box_cursor(parent, get_box_size_from_content(box))
    }
}

clear_boxes :: proc() {
    clear(&box_stack)
}
