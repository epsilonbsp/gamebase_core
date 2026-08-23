package renderer_d3d11

import hm "core:container/handle_map"
import d3d11 "vendor:directx/d3d11"

import renderer "../.."

Sampler :: struct {
    handle: renderer.Sampler_Handle,
    id: ^d3d11.ISamplerState,
}

get_filter :: proc(min_filter: renderer.Filter_Mode, mag_filter: renderer.Filter_Mode, mip_filter: renderer.Filter_Mode, use_mipmaps: bool) -> d3d11.FILTER {
    value: i32

    if min_filter == .Linear {
        value += 16
    }

    if mag_filter == .Linear {
        value += 4
    }

    if use_mipmaps && mip_filter == .Linear {
        value += 1
    }

    return d3d11.FILTER(value)
}

get_address_mode :: proc(wrap: renderer.Wrap_Mode) -> d3d11.TEXTURE_ADDRESS_MODE {
    switch wrap {
    case .Repeat:
        return .WRAP
    case .Clamp:
        return .CLAMP
    case .Mirror:
        return .MIRROR
    case:
        return .WRAP
    }
}

create_sampler :: proc(desc: renderer.Sampler_Desc) -> renderer.Sampler_Handle {
    sampler: Sampler

    sampler_desc := d3d11.SAMPLER_DESC{
        Filter = get_filter(desc.min_filter, desc.mag_filter, desc.mip_filter, desc.use_mipmaps),
        AddressU = get_address_mode(desc.wrap_u),
        AddressV = get_address_mode(desc.wrap_v),
        AddressW = .WRAP,
        MaxAnisotropy = 1,
        ComparisonFunc = .NEVER,
        MinLOD = 0,
        MaxLOD = max(f32),
    }

    state.device->CreateSamplerState(&sampler_desc, &sampler.id)

    handle, _ := hm.add(&state.samplers, sampler)

    return handle
}

delete_sampler :: proc(handle: renderer.Sampler_Handle) {
    sampler, ok := hm.get(&state.samplers, handle)

    if !ok {
        return
    }

    sampler.id->Release()

    hm.remove(&state.samplers, handle)
}

bind_sampler :: proc(handle: renderer.Sampler_Handle, slot: u32) {
    sampler, ok := hm.get(&state.samplers, handle)

    if !ok {
        return
    }

    s := sampler.id

    state.device_context->VSSetSamplers(slot, 1, &s)
    state.device_context->PSSetSamplers(slot, 1, &s)
}
