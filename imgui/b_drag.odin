package imgui

Drag_State :: struct {
    id: rawptr,
    start_value_i: i64,
    start_value_f: f64,
    start_mouse: [2]f32,
}

drag_state: Drag_State

begin_drag :: proc($T: typeid, id: rawptr, value: T) where T == i32 || T == f32 {
    drag_state.id = id

    when T == i32 {
        drag_state.start_value_i = i64(value)
    } else {
        drag_state.start_value_f = f64(value)
    }

    drag_state.start_mouse = get_mouse_position()
}

end_drag :: proc() {
    drag_state = {}
}

is_dragging :: proc(id: rawptr) -> bool {
    return drag_state.id == id
}
