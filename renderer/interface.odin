package renderer

import hm "core:container/handle_map"

Handle :: hm.Handle64

Cull_Mode :: enum {
    None,
    Front,
    Back,
}

Stencil_Op :: enum {
    Keep,
    Zero,
    Replace,
    Increment,
    Increment_Wrap,
    Decrement,
    Decrement_Wrap,
    Invert,
}

Stencil_Func :: enum {
    Never,
    Less,
    Less_Equal,
    Greater,
    Greater_Equal,
    Equal,
    Not_Equal,
    Always,
}

Depth_Mode :: enum {
    None,
    Never,
    Less,
    Less_Equal,
    Greater,
    Greater_Equal,
    Equal,
    Not_Equal,
    Always,
}

Blend_Mode :: enum {
    None,
    Alpha,
    Alpha_Premultiplied,
    Additive,
}

Buffer_Handle :: distinct Handle

Buffer_Type :: enum {
    Vertex,
    Index,
    Uniform,
    Storage,
}

Buffer_Usage :: enum {
    Static,
    Dynamic,
    Stream,
}

Vertex_Spec_Handle :: distinct Handle

Vertex_Attribute_Type :: enum {
    Int,
    Int_Vec2,
    Int_Vec3,
    Int_Vec4,
    Uint,
    Uint_Vec2,
    Uint_Vec3,
    Uint_Vec4,
    Float,
    Float_Vec2,
    Float_Vec3,
    Float_Vec4,
    Double,
    Double_Vec2,
    Double_Vec3,
    Double_Vec4,
}

Vertex_Attribute :: struct {
    type: Vertex_Attribute_Type,
    offset: u32,
}

Vertex_Layout :: struct {
    attributes: []Vertex_Attribute,
    stride: u32,
}

Vertex_Divisor :: enum {
    Vertex,
    Instance,
}

Vertex_Buffer_Desc :: struct {
    handle: Buffer_Handle,
    layout: Vertex_Layout,
    divisor: Vertex_Divisor,
}

Index_Type :: enum {
    U16,
    U32,
}

Index_Buffer_Desc :: struct {
    handle: Buffer_Handle,
    type: Index_Type,
}

Draw_Mode :: enum {
    Point,
    Line,
    Triangle,
}

Texture_Handle :: distinct Handle

Texture_Format :: enum {
    R8,
    RGBA8,
    RGBA32F,
}

Image_Access :: enum {
    Read,
    Write,
    Read_Write,
}

Sampler_Handle :: distinct Handle

Filter_Mode :: enum {
    Nearest,
    Linear,
}

Wrap_Mode :: enum {
    Repeat,
    Clamp,
    Mirror,
}

Sampler_Desc :: struct {
    min_filter: Filter_Mode,
    mag_filter: Filter_Mode,
    wrap_u: Wrap_Mode,
    wrap_v: Wrap_Mode,
    use_mipmaps: bool,
    mip_filter: Filter_Mode,
}

Render_Target_Handle :: distinct Handle

Render_Target_Desc :: struct {
    width: i32,
    height: i32,
    color_formats: []Texture_Format,
    has_stencil: bool,
    has_depth: bool,
}

Shader_Handle :: distinct Handle

set_viewport: proc(x: i32, y: i32, width: i32, height: i32)
clear: proc(color: Maybe([4]f32) = nil, depth: Maybe(f32) = nil, stencil: Maybe(i32) = nil)

set_cull_mode: proc(mode: Cull_Mode)

set_clip_rect: proc(enabled: bool, x: i32 = 0, y: i32 = 0, width: i32 = 0, height: i32 = 0)

set_stencil_test: proc(enabled: bool)
set_stencil_func: proc(func: Stencil_Func, ref: i32, mask: u32)
set_stencil_op: proc(fail: Stencil_Op, depth_fail: Stencil_Op, pass: Stencil_Op)

set_depth_mode: proc(mode: Depth_Mode)
set_depth_write: proc(enabled: bool)

set_blend_mode: proc(mode: Blend_Mode)

create_buffer: proc(type: Buffer_Type, usage: Buffer_Usage, size: i32 = 0, data: rawptr = nil) -> Buffer_Handle
delete_buffer: proc(handle: Buffer_Handle)
write_buffer_data: proc(handle: Buffer_Handle, size: int, data: rawptr)
update_buffer_data: proc(handle: Buffer_Handle, offset: int, size: int, data: rawptr)
bind_uniform_buffer: proc(handle: Buffer_Handle, binding: u32)
bind_storage_buffer: proc(handle: Buffer_Handle, binding: u32)

create_vertex_spec: proc(shader: Shader_Handle, vertex_buffer_descs: []Vertex_Buffer_Desc, index_buffer_desc: Index_Buffer_Desc = {}) -> Vertex_Spec_Handle
delete_vertex_spec: proc(handle: Vertex_Spec_Handle)

draw_vertex: proc(handle: Vertex_Spec_Handle, offset: i32, count: i32, mode: Draw_Mode = .Triangle)
draw_vertex_instanced: proc(handle: Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: Draw_Mode = .Triangle)
draw_index: proc(handle: Vertex_Spec_Handle, offset: i32, count: i32, mode: Draw_Mode = .Triangle)
draw_index_instanced: proc(handle: Vertex_Spec_Handle, offset: i32, count: i32, instance_count: i32, mode: Draw_Mode = .Triangle)

create_texture: proc() -> Texture_Handle
delete_texture: proc(handle: Texture_Handle)
write_texture_data: proc(handle: Texture_Handle, width: i32, height: i32, format: Texture_Format, data: []u8, generate_mipmaps: bool = false)
update_texture_data: proc(handle: Texture_Handle, x: i32, y: i32, width: i32, height: i32, format: Texture_Format, data: []u8)
get_texture_data: proc(handle: Texture_Handle, size: i32, data: rawptr, format: Texture_Format, mipmap_level: i32)
generate_texture_mipmap: proc(handle: Texture_Handle)
bind_texture: proc(handle: Texture_Handle, slot: u32)
bind_image: proc(handle: Texture_Handle, unit: u32, access: Image_Access, format: Texture_Format)

create_sampler: proc(desc: Sampler_Desc) -> Sampler_Handle
delete_sampler: proc(handle: Sampler_Handle)
bind_sampler: proc(handle: Sampler_Handle, slot: u32)

create_render_target: proc(desc: Render_Target_Desc) -> Render_Target_Handle
delete_render_target: proc(handle: Render_Target_Handle)
bind_render_target: proc(handle: Render_Target_Handle)
get_render_target_color_texture: proc(handle: Render_Target_Handle, index: i32 = 0) -> Texture_Handle
get_render_target_depth_texture: proc(handle: Render_Target_Handle) -> Texture_Handle

load_shader: proc(key: string) -> Shader_Handle
unload_shader: proc(handle: Shader_Handle)
bind_shader: proc(handle: Shader_Handle)
set_shader_uniform: proc(handle: Shader_Handle, name: string, data: rawptr)
get_shader_uniform_block_binding: proc(handle: Shader_Handle, name: string) -> u32
get_shader_storage_block_binding: proc(handle: Shader_Handle, name: string) -> u32
dispatch_shader_compute: proc(group_count_x: i32, group_count_y: i32, group_count_z: i32)

set_shader_uniformt :: proc(handle: Shader_Handle, name: string, data: $T) {
    data := data

    set_shader_uniform(handle, name, &data)
}
