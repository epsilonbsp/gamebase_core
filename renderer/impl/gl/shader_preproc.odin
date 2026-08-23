package renderer_gl

import "core:fmt"
import "core:os"
import "core:strings"
import gl "vendor:OpenGL"

Shader_Directive_Type :: enum {
    None,
    Type,
    Include
}

Shader_Directive :: struct {
    type: Shader_Directive_Type,
    value: string,
}

parse_shader_directive :: proc(line: string) -> (directive: Shader_Directive, ok: bool) {
    is_space :: proc(c: byte) -> bool {
        return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\v' || c == '\f'
    }

    is_alpha :: proc(c: byte) -> bool {
        return c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z'
    }

    directive.type = Shader_Directive_Type.None
    value_begin := 0
    value_end := 0

    i := 0
    l := len(line)

    // Skip whitespace
    for i < l && is_space(line[i]) {
        i += 1
    }

    // Check if directive
    (i < l && line[i] == '#') or_return

    i += 1

    // Scan key
    key_begin := i

    for i < l && is_alpha(line[i]) {
        i += 1
    }

    key_end := i

    // Skip whitespace
    for i < l && is_space(line[i]) {
        i += 1
    }

    (key_begin < key_end) or_return

    key := line[key_begin:key_end]

    switch key {
    case "type":
        directive.type = .Type
    case "include":
        directive.type = .Include
    case:
        return
    }

    // Scan value
    if directive.type == .Type {
        value_begin = i

        for i < l && is_alpha(line[i]) {
            i += 1
        }

        value_end = i
    }

    if directive.type == .Include {
        (i < l && line[i] == '<') or_return

        i += 1

        value_begin = i

        for i < l && i != '>' {
            i += 1
        }

        value_end = i - 1
    }

    // Validate value
    (value_begin < value_end) or_return

    directive.value = line[value_begin:value_end]

    if directive.type == Shader_Directive_Type.Type {
        (get_shader_type(directive.value) != .NONE) or_return
    }

    ok = true

    return
}

preprocess_shader :: proc(source_path: string) -> map[gl.Shader_Type]strings.Builder {
    State :: struct {
        type: gl.Shader_Type,
        sources: map[gl.Shader_Type]strings.Builder,
    }

    state: State

    load_shader_file :: proc(path: string, state: ^State) {
        data, err := os.read_entire_file(path, context.allocator)

        if err != nil {
            fmt.printf("ERROR: Failed to open '%s'\n", path)

            return
        }

        defer delete(data, context.allocator)

        input := string(data)

        for line in strings.split_lines_iterator(&input) {
            directive, ok := parse_shader_directive(line)

            if ok {
                #partial switch directive.type {
                case .Type:
                    state.type = get_shader_type(directive.value)
                    state.sources[state.type] = strings.builder_make()
                case .Include:
                    path, _ := os.join_path({os.dir(path), directive.value}, context.allocator)
                    defer delete(path)

                    load_shader_file(path, state)
                }
            } else if state.type != .NONE {
                source := &state.sources[state.type]

                strings.write_string(source, line)
                strings.write_byte(source, '\n')
            }
        }
    }

    load_shader_file(source_path, &state)

    return state.sources
}

preprocess_shader_and_write :: proc(source_path: string, output_dir_path: string) {
    get_shader_file_extension :: proc(type: gl.Shader_Type) -> string {
        #partial switch type {
        case .VERTEX_SHADER:
            return "vs.glsl"
        case .FRAGMENT_SHADER:
            return "fs.glsl"
        case .GEOMETRY_SHADER:
            return "gs.glsl"
        case .COMPUTE_SHADER:
            return "cs.glsl"
        case .TESS_EVALUATION_SHADER:
            return "tes.glsl"
        case .TESS_CONTROL_SHADER:
            return "tec.glsl"
        case:
            return ""
        }
    }

    sources := preprocess_shader(source_path)

    for type, source in sources {
        filename, _ := os.join_filename(os.stem(source_path), get_shader_file_extension(type), context.allocator)
        defer delete(filename)

        path, _ := os.join_path({output_dir_path, os.stem(source_path), filename}, context.allocator)
        defer delete(path)

        os.make_directory_all(os.dir(path))
        _ = os.write_entire_file(path, strings.to_string(source))
    }

    for _, &source in sources {
        strings.builder_destroy(&source)
    }
}
