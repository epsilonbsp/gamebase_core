package imd

init :: proc() {
    init_resources()
    init_drawer()
}

destroy :: proc() {
    destroy_resources()
    destroy_drawer()
}
