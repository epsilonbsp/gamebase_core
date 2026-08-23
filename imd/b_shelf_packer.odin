package imd

Shelf_Packer :: struct {
    width: i32,
    height: i32,
    cursor_x: i32,
    cursor_y: i32,
    row_height: i32,
}

init_shelf_packer :: proc(packer: ^Shelf_Packer, width: i32, height: i32) {
    packer^ = {}
    packer.width = width
    packer.height = height
}

reset_shelf_packer :: proc(packer: ^Shelf_Packer) {
    packer.cursor_x = 0
    packer.cursor_y = 0
    packer.row_height = 0
}

pack_shelf_rect :: proc(packer: ^Shelf_Packer, width: i32, height: i32) -> (Rect, bool) {
    if packer.cursor_x + width > packer.width {
        packer.cursor_x = 0
        packer.cursor_y += packer.row_height
        packer.row_height = 0
    }

    if packer.cursor_y + height > packer.height {
        return {}, false
    }

    rect := Rect{
        x = packer.cursor_x,
        y = packer.cursor_y,
        w = width,
        h = height,
    }

    packer.cursor_x += width
    packer.row_height = max(packer.row_height, height)

    return rect, true
}
