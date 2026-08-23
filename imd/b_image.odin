package imd

import "core:image/png"

IMAGE_CHANNELS :: 4

Image :: struct {
    width: i32,
    height: i32,
    data: []u8,
}

create_image :: proc(width: i32, height: i32) -> (image: Image) {
    image.width = width
    image.height = height
    image.data = make([]u8, width * height * IMAGE_CHANNELS)

    return
}

delete_image :: proc(image: Image) {
    delete(image.data)
}

load_png_image_from_bytes :: proc(data: []u8) -> (image: Image, ok: bool) {
    png_image, png_err := png.load_from_bytes(data, {.alpha_add_if_missing})
    defer png.destroy(png_image)

    if png_err != nil {
        return
    }

    image.width = i32(png_image.width)
    image.height = i32(png_image.height)

    image.data = make([]u8, len(png_image.pixels.buf))
    copy(image.data, png_image.pixels.buf[:])

    ok = true

    return
}

fill_image_rect :: proc(image: ^Image, x: i32, y: i32, width: i32, height: i32, color: [4]u8) {
    if x < 0 || y < 0 || x + width > image.width || y + height > image.height {
        return
    }

    for row in 0 ..< height {
        for col in 0 ..< width {
            offset := int((y + row) * image.width + (x + col)) * IMAGE_CHANNELS

            image.data[offset + 0] = color[0]
            image.data[offset + 1] = color[1]
            image.data[offset + 2] = color[2]
            image.data[offset + 3] = color[3]
        }
    }
}

blit_image :: proc(
    dest: ^Image, source: Image, x: i32, y: i32,
    source_x: i32 = 0, source_y: i32 = 0,
    source_width: i32 = 0, source_height: i32 = 0,
) {
    width := source_width > 0 ? source_width : source.width
    height := source_height > 0 ? source_height : source.height

    if x < 0 || y < 0 || x + width > dest.width || y + height > dest.height {
        return
    }

    if source_x < 0 || source_y < 0 || source_x + width > source.width || source_y + height > source.height {
        return
    }

    for row in 0 ..< height {
        dest_offset := int((y + row) * dest.width + x) * IMAGE_CHANNELS
        source_offset := int((source_y + row) * source.width + source_x) * IMAGE_CHANNELS
        row_bytes := int(width) * IMAGE_CHANNELS

        copy(dest.data[dest_offset:dest_offset + row_bytes], source.data[source_offset:source_offset + row_bytes])
    }
}
