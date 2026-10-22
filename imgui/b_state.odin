package temp

import "core:strings"
import "core:hash"

import imd "../imd"
import platform "../platform"

Interaction :: struct {
    action: Action,
    is_hovered: bool,
    is_active: bool,
    is_focused: bool,
    was_pressed: bool,
    was_released: bool,
    was_clicked: bool,
}

state: struct {
    id_stack: [dynamic]u32,

    // Hover is resolved one frame late, item under the mouse on the highest layer wins, then the last submitted
    hover_id: u32,
    hover_owner_id: u32,
    next_hover_id: u32,
    next_hover_owner_id: u32,
    next_hover_layer: u32,

    // Active item owns the mouse from press until release
    active_id: u32,
    active_value: f64,
    is_active_id_alive: bool,
    was_active_id_set: bool,

    // Focused item receives keyboard input
    focus_id: u32,

    clip_stack: [dynamic]Clip,

    layer_stack: [dynamic]Layer_Context,
    window_order: [dynamic]u32,
    submitted_window_ids: [dynamic]u32,

    popup_id: u32,
    was_popup_opened: bool,
    is_popup_submitted: bool,

    open_states: map[u32]bool,
    window_states: map[u32]Window_State,

    // Cursor requested this frame, applied to platform at the end of the frame
    cursor_type: platform.Cursor_Type,
    applied_cursor_type: platform.Cursor_Type,
}

Clip :: struct {
    position: [2]f32,
    size: [2]f32,
}

destroy_state :: proc() {
    delete(state.id_stack)
    delete(state.clip_stack)
    delete(state.open_states)
    delete(state.window_states)

    destroy_layers()
}

update_state :: proc() {
    state.hover_id = state.next_hover_id
    state.hover_owner_id = state.next_hover_owner_id
    state.next_hover_id = 0
    state.next_hover_owner_id = 0
    state.next_hover_layer = 0

    update_layers()

    if state.cursor_type != state.applied_cursor_type {
        platform.set_cursor_type(state.cursor_type)

        state.applied_cursor_type = state.cursor_type
    }

    state.cursor_type = .Default

    // Item that owned the mouse was not submitted this frame
    if !state.is_active_id_alive {
        state.active_id = 0
    }

    // Clicking on nothing removes focus
    if was_button_pressed(._1) && !state.was_active_id_set {
        state.focus_id = 0
    }

    state.is_active_id_alive = false
    state.was_active_id_set = false

    clear(&state.id_stack)
    clear(&state.clip_stack)
}

// Text after "###" replaces the label as the hashed part, so "Name###id" keeps id stable while label changes
get_label_id :: proc(label: string, parent_id: u32 = 0) -> u32 {
    hashed_label := label

    if index := strings.last_index(label, "###"); index != -1 {
        hashed_label = label[index + 3:]
    }

    return hash.crc32(transmute([]byte)hashed_label, parent_id)
}

// Text after "##" is only part of the id and is not displayed
get_label_text :: proc(label: string) -> string {
    if index := strings.index(label, "##"); index != -1 {
        return label[:index]
    }

    return label
}

get_parent_id :: proc() -> u32 {
    if len(state.id_stack) == 0 {
        return 0
    }

    return state.id_stack[len(state.id_stack) - 1]
}

get_id_label :: proc(label: string) -> u32 {
    return get_label_id(label, get_parent_id())
}

get_id_index :: proc(index: int) -> u32 {
    index := index

    return hash.crc32(([^]byte)(&index)[:size_of(index)], get_parent_id())
}

get_id :: proc {
    get_id_label,
    get_id_index,
}

push_id_value :: proc(id: u32) {
    append(&state.id_stack, id)
}

push_id_label :: proc(label: string) {
    push_id_value(get_id_label(label))
}

push_id_index :: proc(index: int) {
    push_id_value(get_id_index(index))
}

push_id :: proc {
    push_id_value,
    push_id_label,
    push_id_index,
}

pop_id :: proc() -> u32 {
    if len(state.id_stack) == 0 {
        return 0
    }

    return pop(&state.id_stack)
}

set_active_id :: proc(id: u32) {
    state.active_id = id
    state.is_active_id_alive = true
    state.was_active_id_set = true
}

clear_active_id :: proc() {
    state.active_id = 0
}

is_active_id :: proc(id: u32) -> bool {
    return state.active_id == id
}

set_focus_id :: proc(id: u32) {
    state.focus_id = id
}

clear_focus_id :: proc() {
    state.focus_id = 0
}

is_focus_id :: proc(id: u32) -> bool {
    return state.focus_id == id
}

get_clip :: proc() -> (Clip, bool) {
    if len(state.clip_stack) <= get_clip_base() {
        return {}, false
    }

    return state.clip_stack[len(state.clip_stack) - 1], true
}

apply_clip :: proc() {
    if clip, ok := get_clip(); ok {
        imd.set_clip_rect(clip.position, clip.size)
    } else {
        imd.set_clip_rect({})
    }
}

// Nested clips within the same layer are intersected with their parent
push_clip :: proc(position: [2]f32, size: [2]f32) {
    clip := Clip{position, size}

    if parent, ok := get_clip(); ok {

        left := max(clip.position.x, parent.position.x)
        right := min(clip.position.x + clip.size.x, parent.position.x + parent.size.x)
        top := min(clip.position.y, parent.position.y)
        bottom := max(clip.position.y - clip.size.y, parent.position.y - parent.size.y)

        clip.position = {left, top}
        clip.size = {max(right - left, 0), max(top - bottom, 0)}
    }

    append(&state.clip_stack, clip)

    apply_clip()
}

pop_clip :: proc() {
    if len(state.clip_stack) <= get_clip_base() {
        return
    }

    pop(&state.clip_stack)

    apply_clip()
}

is_clip_mouse_over :: proc() -> bool {
    clip, ok := get_clip()

    return !ok || is_box_mouse_over(clip.position, clip.size)
}

get_open_state :: proc(id: u32, default: bool = false) -> bool {
    if open, ok := state.open_states[id]; ok {
        return open
    }

    return default
}

set_open_state :: proc(id: u32, open: bool) {
    state.open_states[id] = open
}

interact :: proc(id: u32, position: [2]f32, size: [2]f32) -> (interaction: Interaction) {
    if layer := get_layer(); layer >= state.next_hover_layer && is_box_mouse_over(position, size) && is_clip_mouse_over() {
        state.next_hover_id = id
        state.next_hover_owner_id = get_layer_owner_id()
        state.next_hover_layer = layer
    }

    interaction.is_hovered = state.hover_id == id && (state.active_id == 0 || state.active_id == id)

    if interaction.is_hovered && was_button_pressed(._1) {
        set_active_id(id)
        set_focus_id(id)

        interaction.was_pressed = true
    }

    if state.active_id == id {
        state.is_active_id_alive = true

        if was_button_released(._1) {
            clear_active_id()

            interaction.was_released = true
            interaction.was_clicked = interaction.is_hovered
        }
    }

    interaction.is_active = state.active_id == id
    interaction.is_focused = state.focus_id == id
    interaction.action = make_action(interaction.is_hovered, interaction.is_active)

    return
}

set_cursor_type :: proc(type: platform.Cursor_Type) {
    state.cursor_type = type
}
