package imgui

begin_column :: proc(width: f32) {
    box := get_box()

    push_box(make_box(
        box.cursor,
        {width, 0},
    ))
}

end_column :: proc() {
    pop_box()
}

get_column_width :: proc(division: int) -> f32 {
    box := get_box()

    return get_box_remaining_width(box^) / f32(division)
}
