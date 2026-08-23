package renderer_gl

import hm "core:container/handle_map"

import renderer "../.."

GL_VERSION_MAJOR :: 4
GL_VERSION_MINOR :: 6

state: struct {
    buffers: hm.Dynamic_Handle_Map(Buffer, renderer.Buffer_Handle),
    vertex_specs: hm.Dynamic_Handle_Map(Vertex_Spec, renderer.Vertex_Spec_Handle),
    textures: hm.Dynamic_Handle_Map(Texture, renderer.Texture_Handle),
    samplers: hm.Dynamic_Handle_Map(Sampler, renderer.Sampler_Handle),
    render_targets: hm.Dynamic_Handle_Map(Render_Target, renderer.Render_Target_Handle),
    shaders: hm.Dynamic_Handle_Map(Shader, renderer.Shader_Handle),
}

init :: proc() {
    renderer.set_viewport = set_viewport
    renderer.clear = clear

    renderer.set_cull_mode = set_cull_mode

    renderer.set_clip_rect = set_clip_rect

    renderer.set_stencil_test = set_stencil_test
    renderer.set_stencil_func = set_stencil_func
    renderer.set_stencil_op = set_stencil_op

    renderer.set_depth_mode = set_depth_mode
    renderer.set_depth_write = set_depth_write

    renderer.set_blend_mode = set_blend_mode

    renderer.create_buffer = create_buffer
    renderer.delete_buffer = delete_buffer
    renderer.write_buffer_data = write_buffer_data
    renderer.update_buffer_data = update_buffer_data
    renderer.bind_uniform_buffer = bind_uniform_buffer
    renderer.bind_storage_buffer = bind_storage_buffer

    renderer.create_vertex_spec = create_vertex_spec
    renderer.delete_vertex_spec = delete_vertex_spec

    renderer.draw_vertex = draw_vertex
    renderer.draw_vertex_instanced = draw_vertex_instanced
    renderer.draw_index = draw_index
    renderer.draw_index_instanced = draw_index_instanced

    renderer.create_texture = create_texture
    renderer.delete_texture = delete_texture
    renderer.write_texture_data = write_texture_data
    renderer.update_texture_data = update_texture_data
    renderer.get_texture_data = get_texture_data
    renderer.generate_texture_mipmap = generate_texture_mipmap
    renderer.bind_texture = bind_texture
    renderer.bind_image = bind_image

    renderer.create_sampler = create_sampler
    renderer.delete_sampler = delete_sampler
    renderer.bind_sampler = bind_sampler

    renderer.create_render_target = create_render_target
    renderer.delete_render_target = delete_render_target
    renderer.bind_render_target = bind_render_target
    renderer.get_render_target_color_texture = get_render_target_color_texture
    renderer.get_render_target_depth_texture = get_render_target_depth_texture

    renderer.load_shader = load_shader
    renderer.unload_shader = unload_shader
    renderer.bind_shader = bind_shader
    renderer.set_shader_uniform = set_shader_uniform
    renderer.get_shader_uniform_block_binding = get_shader_uniform_block_binding
    renderer.get_shader_storage_block_binding = get_shader_storage_block_binding
    renderer.dispatch_shader_compute = dispatch_shader_compute
}

destroy :: proc() {
    renderer.destroy_shader_map()

    {
        it := hm.iterator_make(&state.buffers)

        for _, h in hm.iterate(&it) {
            delete_buffer(h)
        }

        hm.dynamic_destroy(&state.buffers)
    }

    {
        it := hm.iterator_make(&state.vertex_specs)

        for _, h in hm.iterate(&it) {
            delete_vertex_spec(h)
        }

        hm.dynamic_destroy(&state.vertex_specs)
    }

    {
        it := hm.iterator_make(&state.textures)

        for _, h in hm.iterate(&it) {
            delete_texture(h)
        }

        hm.dynamic_destroy(&state.textures)
    }

    {
        it := hm.iterator_make(&state.samplers)

        for _, h in hm.iterate(&it) {
            delete_sampler(h)
        }

        hm.dynamic_destroy(&state.samplers)
    }

    {
        it := hm.iterator_make(&state.render_targets)

        for _, h in hm.iterate(&it) {
            delete_render_target(h)
        }

        hm.dynamic_destroy(&state.render_targets)
    }

    {
        it := hm.iterator_make(&state.shaders)

        for _, h in hm.iterate(&it) {
            unload_shader(h)
        }

        hm.dynamic_destroy(&state.shaders)
    }
}
