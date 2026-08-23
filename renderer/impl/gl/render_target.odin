package renderer_gl

import hm "core:container/handle_map"
import gl "vendor:OpenGL"

import renderer "../.."

Render_Target :: struct {
    handle: renderer.Render_Target_Handle,
    id: u32,
    color_textures: [dynamic]renderer.Texture_Handle,
    depth_texture: renderer.Texture_Handle,
}

create_render_target :: proc(desc: renderer.Render_Target_Desc) -> renderer.Render_Target_Handle {
    render_target: Render_Target

    gl.CreateFramebuffers(1, &render_target.id)

    for format, i in desc.color_formats {
        color_texture := create_texture()

        texture, ok := hm.get(&state.textures, color_texture)

        if !ok {
            continue
        }

        internal_format, _, _ := get_texture_format(format)

        gl.TextureStorage2D(texture.id, 1, internal_format, desc.width, desc.height)
        gl.NamedFramebufferTexture(render_target.id, gl.COLOR_ATTACHMENT0 + u32(i), texture.id, 0)

        append(&render_target.color_textures, color_texture)
    }

    if desc.has_depth {
        render_target.depth_texture = create_texture()

        depth_texture, dok := hm.get(&state.textures, render_target.depth_texture)

        if dok {
            if desc.has_stencil {
                gl.TextureStorage2D(depth_texture.id, 1, gl.DEPTH24_STENCIL8, desc.width, desc.height)
                gl.NamedFramebufferTexture(render_target.id, gl.DEPTH_STENCIL_ATTACHMENT, depth_texture.id, 0)
            } else {
                gl.TextureStorage2D(depth_texture.id, 1, gl.DEPTH_COMPONENT24, desc.width, desc.height)
                gl.NamedFramebufferTexture(render_target.id, gl.DEPTH_ATTACHMENT, depth_texture.id, 0)
            }
        }
    }

    handle, _ := hm.add(&state.render_targets, render_target)

    return handle
}

delete_render_target :: proc(handle: renderer.Render_Target_Handle) {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        return
    }

    gl.DeleteFramebuffers(1, &render_target.id)

    for color_texture in render_target.color_textures {
        delete_texture(color_texture)
    }

    delete(render_target.color_textures)

    if render_target.depth_texture != {} {
        delete_texture(render_target.depth_texture)
    }

    hm.remove(&state.render_targets, handle)
}

bind_render_target :: proc(handle: renderer.Render_Target_Handle) {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        gl.BindFramebuffer(gl.FRAMEBUFFER, 0)

        return
    }

    gl.BindFramebuffer(gl.FRAMEBUFFER, render_target.id)
}

get_render_target_color_texture :: proc(handle: renderer.Render_Target_Handle, index: i32 = 0) -> renderer.Texture_Handle {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok || index < 0 || int(index) >= len(render_target.color_textures) {
        return {}
    }

    return render_target.color_textures[index]
}

get_render_target_depth_texture :: proc(handle: renderer.Render_Target_Handle) -> renderer.Texture_Handle {
    render_target, ok := hm.get(&state.render_targets, handle)

    if !ok {
        return {}
    }

    return render_target.depth_texture
}
