package renderer

Shader_Load_Type :: enum {
    Path,
    Data,
}

Shader_Source :: struct {
    load_type: Shader_Load_Type,
    type: string,
    path: string,
    data: []u8,
}

Shader_Spec :: struct {
    sources: [dynamic]Shader_Source,
}

shader_map: map[string]Shader_Spec

destroy_shader_map :: proc() {
    for key, spec in shader_map {
        delete(spec.sources)
    }

    delete(shader_map)
}

add_shader_spec :: proc(key: string, sources: ..Shader_Source) {
    spec: Shader_Spec
    append(&spec.sources, ..sources)

    shader_map[key] = spec
}

get_shader_spec :: proc(key: string) -> (Shader_Spec, bool) {
    return shader_map[key]
}
