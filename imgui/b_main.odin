package imgui

init :: proc() {
    init_style()
    init_font_family()
}

destroy :: proc() {

}

new_frame :: proc() {
    clear_inputs()
    clear_boxes()
}
