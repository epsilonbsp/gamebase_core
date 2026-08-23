package renderer_webgl

import hm "core:container/handle_map"
import gl "vendor:wasm/WebGL"

import renderer "../.."

Sampler :: struct {
    handle: renderer.Sampler_Handle,
    id: gl.Sampler,
}

get_filter_mode :: proc(filter: renderer.Filter_Mode) -> i32 {
    switch filter {
    case .Nearest:
        return i32(gl.NEAREST)
    case .Linear:
        return i32(gl.LINEAR)
    case:
        return 0
    }
}

get_min_filter :: proc(min_filter: renderer.Filter_Mode, mip_filter: renderer.Filter_Mode, use_mipmaps: bool) -> i32 {
    if !use_mipmaps {
        return get_filter_mode(min_filter)
    }

    switch min_filter {
    case .Nearest:
        switch mip_filter {
        case .Nearest:
            return i32(gl.NEAREST_MIPMAP_NEAREST)
        case .Linear:
            return i32(gl.NEAREST_MIPMAP_LINEAR)
        case:
            return i32(gl.NEAREST_MIPMAP_LINEAR)
        }
    case .Linear:
        switch mip_filter {
        case .Nearest:
            return i32(gl.LINEAR_MIPMAP_NEAREST)
        case .Linear:
            return i32(gl.LINEAR_MIPMAP_LINEAR)
        case:
            return i32(gl.LINEAR_MIPMAP_LINEAR)
        }
    case:
        return i32(gl.LINEAR_MIPMAP_LINEAR)
    }
}

get_wrap_mode :: proc(wrap: renderer.Wrap_Mode) -> i32 {
    switch wrap {
    case .Repeat:
        return i32(gl.REPEAT)
    case .Clamp:
        return i32(gl.CLAMP_TO_EDGE)
    case .Mirror:
        return i32(gl.MIRRORED_REPEAT)
    case:
        return 0
    }
}

create_sampler :: proc(desc: renderer.Sampler_Desc) -> renderer.Sampler_Handle {
    sampler: Sampler

    sampler.id = gl.CreateSampler()

    gl.SamplerParameteri(sampler.id, gl.TEXTURE_MIN_FILTER, get_min_filter(desc.min_filter, desc.mip_filter, desc.use_mipmaps))
    gl.SamplerParameteri(sampler.id, gl.TEXTURE_MAG_FILTER, get_filter_mode(desc.mag_filter))
    gl.SamplerParameteri(sampler.id, gl.TEXTURE_WRAP_S, get_wrap_mode(desc.wrap_u))
    gl.SamplerParameteri(sampler.id, gl.TEXTURE_WRAP_T, get_wrap_mode(desc.wrap_v))

    handle, _ := hm.add(&state.samplers, sampler)

    return handle
}

delete_sampler :: proc(handle: renderer.Sampler_Handle) {
    sampler, ok := hm.get(&state.samplers, handle)

    if !ok {
        return
    }

    gl.DeleteSampler(sampler.id)

    hm.remove(&state.samplers, handle)
}

bind_sampler :: proc(handle: renderer.Sampler_Handle, slot: u32) {
    sampler, ok := hm.get(&state.samplers, handle)

    if !ok {
        return
    }

    gl.BindSampler(gl.Enum(slot), sampler.id)
}
