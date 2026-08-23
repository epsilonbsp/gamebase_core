package imd_shaders_d3d11

import renderer "../../../renderer"

init :: proc() {
    renderer.add_shader_spec("imd_base_default",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_default/base_default.vs.hlsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_default/base_default.ps.hlsl"),
        }
    )

    renderer.add_shader_spec("imd_base_grid",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("base_grid/base_grid.vs.hlsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("base_grid/base_grid.ps.hlsl"),
        }
    )

    renderer.add_shader_spec("imd_primitive",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("primitive/primitive.vs.hlsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("primitive/primitive.ps.hlsl"),
        }
    )

    renderer.add_shader_spec("imd_wire",
        {
            load_type = .Data,
            type = "vertex",
            data = #load("wire/wire.vs.hlsl"),
        },
        {
            load_type = .Data,
            type = "fragment",
            data = #load("wire/wire.ps.hlsl"),
        }
    )
}
