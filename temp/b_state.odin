package temp

import "core:strings"
import "core:hash"

state: struct {
    id_stack: [dynamic]u32,
}

get_label_id :: proc(label: string, parent_id: u32 = 0) -> u32 {
    hashed_label := label

    if index := strings.last_index(label, "###"); index != -1 {
        hashed_label = label[index + 3:]
    }

    return hash.crc32(transmute([]byte)hashed_label, parent_id)
}

push_id :: proc(id: u32) {
    append(&state.id_stack, id)
}

pop_id :: proc() -> u32 {
    return pop(&state.id_stack)
}
