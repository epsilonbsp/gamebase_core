package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Render_Target :: struct {
    handle: renderer.Render_Target_Handle,
    id: gl.Framebuffer,
    color_textures: [dynamic]renderer.Texture_Handle,
    depth_texture: renderer.Texture_Handle,
}

create_render_target :: proc(desc: renderer.Render_Target_Desc) -> renderer.Render_Target_Handle {
    render_target: Render_Target

    render_target.id = gl.CreateFramebuffer()

    gl.BindFramebuffer(gl.FRAMEBUFFER, render_target.id)

    for format, i in desc.color_formats {
        color_texture := create_texture()

        texture, ok := hm.get(&state.textures, color_texture)

        if !ok {
            continue
        }

        internal_format, _, _ := get_texture_format(format)

        gl.BindTexture(gl.TEXTURE_2D, texture.id)
        gl.TexStorage2D(gl.TEXTURE_2D, 1, internal_format, desc.width, desc.height)
        gl.FramebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0 + gl.Enum(i), gl.TEXTURE_2D, texture.id, 0)

        append(&render_target.color_textures, color_texture)
    }

    if desc.has_depth {
        render_target.depth_texture = create_texture()

        depth_texture, dok := hm.get(&state.textures, render_target.depth_texture)

        if dok {
            gl.BindTexture(gl.TEXTURE_2D, depth_texture.id)

            if desc.has_stencil {
                gl.TexStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH24_STENCIL8, desc.width, desc.height)
                gl.FramebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_STENCIL_ATTACHMENT, gl.TEXTURE_2D, depth_texture.id, 0)
            } else {
                gl.TexStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, desc.width, desc.height)
                gl.FramebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, depth_texture.id, 0)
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

    gl.DeleteFramebuffer(render_target.id)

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
        gl.BindFramebuffer(gl.FRAMEBUFFER, {})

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
