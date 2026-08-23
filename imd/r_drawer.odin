package imd

import renderer "../renderer"

TEXTURE_SLOT_CAP :: 4

Buffer_Type :: enum {
    Base,
    Primitive,
    Wire,
}

Buffer_Interface :: struct {
    init: proc(),
    destroy: proc(),
    get_range: proc() -> (i32, i32),
    reset_range: proc(),
    write: proc(),
    draw: proc(command: Command),
    clear: proc(),
}

Command :: struct {
    buffer_type: Buffer_Type,
    buffer_start: i32,
    buffer_end: i32,

    clip_rect: Rect,

    textures: [TEXTURE_SLOT_CAP]renderer.Texture_Handle,
    textures_len: i32,

    shader: renderer.Shader_Handle,
    projection: matrix[4, 4]f32,
    view: matrix[4, 4]f32,
}

drawer: struct {
    buffers: [Buffer_Type]Buffer_Interface,

    commands: [dynamic]Command,
    command: Command,
}

init_drawer :: proc() {
    drawer.buffers[.Base] = base_interface
    drawer.buffers[.Primitive] = primitive_interface
    drawer.buffers[.Wire] = wire_interface

    for buffer in drawer.buffers {
        buffer.init()
    }
}

destroy_drawer :: proc() {
    for buffer in drawer.buffers {
        buffer.destroy()
    }

    delete(drawer.commands)
}

draw_buffers :: proc() {
    for buffer in drawer.buffers {
        buffer.write()
    }

    add_command()

    for command in drawer.commands {
        buffer := drawer.buffers[command.buffer_type]

        buffer.draw(command)
    }

    clear(&drawer.commands)

    for buffer in drawer.buffers {
        buffer.clear()
    }
}

add_command :: proc() {
    buffer := drawer.buffers[drawer.command.buffer_type]
    start, end := buffer.get_range()
    length := end - start

    if length == 0 {
        return
    }

    drawer.command.buffer_start = start
    drawer.command.buffer_end = end
    append(&drawer.commands, drawer.command)

    buffer.reset_range()
    drawer.command.textures_len = 0
}

check_command :: proc(buffer_type: Buffer_Type, shader: renderer.Shader_Handle = {}) {
    if drawer.command.buffer_type != buffer_type || (shader != {} && drawer.command.shader != shader) {
        add_command()
    }

    drawer.command.buffer_type = buffer_type
    drawer.command.shader = shader
}

get_texture_index :: proc(texture: renderer.Texture_Handle) -> (tex_index: i32) {
    if drawer.command.textures_len == 0 {
        drawer.command.textures[0] = texture
        drawer.command.textures_len = 1

        return 0
    }

    for i in 0 ..< drawer.command.textures_len {
        if drawer.command.textures[i] == texture {
            return i
        }
    }

    if drawer.command.textures_len < TEXTURE_SLOT_CAP {
        drawer.command.textures[drawer.command.textures_len] = texture
        drawer.command.textures_len += 1

        return drawer.command.textures_len - 1
    }

    add_command()

    drawer.command.textures[0] = texture
    drawer.command.textures_len = 0

    return
}

set_proj_view :: proc(projection: matrix[4, 4]f32, view: matrix[4, 4]f32) {
    add_command()

    drawer.command.projection = projection
    drawer.command.view = view
}

set_batch_clip_rect :: proc(clip_rect: Rect) {
    if drawer.command.clip_rect != clip_rect {
        add_command()
    }

    drawer.command.clip_rect = clip_rect
}
