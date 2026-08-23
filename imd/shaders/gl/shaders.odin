package imd_shaders_gl

import renderer "../../../renderer"

init :: proc() {
    renderer.add_shader_spec("imd_base_default",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_default/base_default.vs.glsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_default/base_default.fs.glsl"),
        }
    )

    renderer.add_shader_spec("imd_base_grid",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_grid/base_grid.vs.glsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_grid/base_grid.fs.glsl"),
        }
    )

    renderer.add_shader_spec("imd_primitive",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("primitive/primitive.vs.glsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("primitive/primitive.fs.glsl"),
        }
    )

    renderer.add_shader_spec("imd_wire",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("wire/wire.vs.glsl"),
        },
        {
            load_type = .Data,
            type = "geometry",
            data = #load("wire/wire.gs.glsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("wire/wire.fs.glsl"),
        }
    )
}
