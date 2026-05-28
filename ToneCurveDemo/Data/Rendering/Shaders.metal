//
//  Shaders.metal
//  ToneCurveDemo
//
//  Created by jk on 5/26/26.
//

#include <metal_stdlib>
using namespace metal;

kernel void apply_tone_curve(
    texture2d<float, access::sample> inputTexture [[texture(0)]],
    texture2d<float, access::write> outputTexture [[texture(1)]],
    texture1d<float, access::sample> lut [[texture(2)]],
    uint2 gid [[thread_position_in_grid]]
) {
    if (gid.x >= outputTexture.get_width() || gid.y >= outputTexture.get_height()) {
        return;
    }
    constexpr sampler s(filter::linear, address::clamp_to_edge);
    float2 uv = (float2(gid) + 0.5) /
        float2(outputTexture.get_width(), outputTexture.get_height());
    float4 color = inputTexture.sample(s, uv);
    float r = lut.sample(s, color.r).r;
    float g = lut.sample(s, color.g).g;
    float b = lut.sample(s, color.b).b;
    outputTexture.write(float4(r, g, b, color.a), gid);
}

struct ToneCurveVertexOut {
    float4 position [[position]];
    float2 uv;
};

vertex ToneCurveVertexOut tone_curve_vertex(uint vid [[vertex_id]]) {
    const float2 positions[6] = {
        float2(-1, -1), float2( 1, -1), float2(-1,  1),
        float2(-1,  1), float2( 1, -1), float2( 1,  1)
    };
    const float2 uvs[6] = {
        float2(0, 1), float2(1, 1), float2(0, 0),
        float2(0, 0), float2(1, 1), float2(1, 0)
    };
    ToneCurveVertexOut out;
    out.position = float4(positions[vid], 0, 1);
    out.uv = uvs[vid];
    return out;
}

fragment float4 tone_curve_fragment(
    ToneCurveVertexOut in [[stage_in]],
    texture2d<float, access::sample> inputTexture [[texture(0)]],
    texture1d<float, access::sample> lut [[texture(1)]]
) {
    constexpr sampler s(filter::linear, address::clamp_to_edge);
    float4 color = inputTexture.sample(s, in.uv);
    float r = lut.sample(s, color.r).r;
    float g = lut.sample(s, color.g).g;
    float b = lut.sample(s, color.b).b;
    return float4(r, g, b, color.a);
}
