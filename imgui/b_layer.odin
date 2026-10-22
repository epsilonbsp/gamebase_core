package temp

import imd "../imd"

// Bands start above zero so all of ui is drawn over anything submitted to imd on layer 0
Layer_Band :: enum u8 {
    Background = 1,
    Window,
    Popup,
    Tooltip,
}

Layer_Context :: struct {
    layer: u32,
    owner_id: u32,
    clip_base: int,
    previous_layer: u32,
}

// Same key orders draw commands and decides which item is hovered
make_layer :: proc(band: Layer_Band, order: int) -> u32 {
    return u32(band) << 16 | u32(clamp(order, 0, 0xffff))
}

destroy_layers :: proc() {
    delete(state.layer_stack)
    delete(state.window_order)
    delete(state.submitted_window_ids)
}

update_layers :: proc() {
    // Popup closes when clicking outside of it, or when it was not submitted, but not on the frame it was opened
    if state.popup_id != 0 && !state.was_popup_opened {
        if !state.is_popup_submitted || (was_button_pressed(._1) && state.hover_owner_id != state.popup_id) {
            close_popup()
        }
    }

    state.was_popup_opened = false
    state.is_popup_submitted = false

    // Clicking inside a window brings it to the front
    if was_button_pressed(._1) && state.hover_owner_id != 0 {
        for id, i in state.window_order {
            if id == state.hover_owner_id {
                ordered_remove(&state.window_order, i)
                append(&state.window_order, id)

                break
            }
        }
    }

    // Forget windows that were not submitted this frame
    for i := len(state.window_order) - 1; i >= 0; i -= 1 {
        is_submitted := false

        for id in state.submitted_window_ids {
            if id == state.window_order[i] {
                is_submitted = true

                break
            }
        }

        if !is_submitted {
            ordered_remove(&state.window_order, i)
        }
    }

    clear(&state.submitted_window_ids)
    clear(&state.layer_stack)
}

get_window_order :: proc(id: u32) -> int {
    append(&state.submitted_window_ids, id)

    for window_id, i in state.window_order {
        if window_id == id {
            return i
        }
    }

    append(&state.window_order, id)

    return len(state.window_order) - 1
}

get_layer_context :: proc() -> (Layer_Context, bool) {
    if len(state.layer_stack) == 0 {
        return {}, false
    }

    return state.layer_stack[len(state.layer_stack) - 1], true
}

get_layer :: proc() -> u32 {
    layer_context, _ := get_layer_context()

    return layer_context.layer
}

get_layer_owner_id :: proc() -> u32 {
    layer_context, _ := get_layer_context()

    return layer_context.owner_id
}

get_clip_base :: proc() -> int {
    layer_context, _ := get_layer_context()

    return layer_context.clip_base
}

// New layer starts unclipped, clips of the parent layer do not apply inside it
begin_layer :: proc(layer: u32, owner_id: u32) {
    append(&state.layer_stack, Layer_Context{
        layer = layer,
        owner_id = owner_id,
        clip_base = len(state.clip_stack),
        previous_layer = imd.get_layer(),
    })

    imd.set_layer(layer)
    imd.set_clip_rect({})
}

end_layer :: proc() {
    if len(state.layer_stack) == 0 {
        return
    }

    layer_context := pop(&state.layer_stack)

    resize(&state.clip_stack, layer_context.clip_base)

    imd.set_layer(layer_context.previous_layer)
    apply_clip()
}

// Only one popup is open at a time, opening another one closes the current one
open_popup :: proc(id: u32) {
    state.popup_id = id
    state.was_popup_opened = true
}

close_popup :: proc() {
    state.popup_id = 0
}

is_popup_open :: proc(id: u32) -> bool {
    return state.popup_id == id
}

// Only call when is_popup_open returned true
begin_popup :: proc(id: u32) {
    state.is_popup_submitted = true

    begin_layer(make_layer(.Popup, 0), id)
}

end_popup :: proc() {
    end_layer()
}
