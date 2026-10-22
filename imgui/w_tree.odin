package temp

begin_tree :: proc(label: string, is_default_open: bool = true) -> bool {
    id := get_id(label)

    is_open := collapsible(
        id,
        get_label_text(label),
        style.tree_head_padding,
        style.tree_head_color,
        style.tree_head_icon_scale,
        style.tree_head_text,
        style.tree_head_text_color,
        is_default_open,
    )

    if is_open {
        push_id(id)

        begin_block(
            padding = style.tree_body_padding,
            cell_gap = style.tree_body_gap,
            mode = .Next_Stride,
            identifier = "#body",
        )
    }

    return is_open
}

// Only call when begin_tree returned true
end_tree :: proc() {
    end_block()
    pop_id()
}
