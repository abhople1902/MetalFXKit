//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 19/04/26.
//

#include <metal_stdlib>
using namespace metal;

kernel void directionalWipe(
    texture2d<float, access::read>  fromTex [[texture(0)]],
    texture2d<float, access::read>  toTex   [[texture(1)]],
    texture2d<float, access::write> outTex  [[texture(2)]],
    constant float &progress                [[buffer(0)]],
    uint2 gid                               [[thread_position_in_grid]]
) {
    if (gid.x >= outTex.get_width() || gid.y >= outTex.get_height()) {
        return;
    }

    float2 uv = float2(gid) / float2(outTex.get_width(), outTex.get_height());

    float4 fromColor = fromTex.read(gid);
    float4 toColor   = toTex.read(gid);

    float mask = step(uv.x, progress);

    float4 result = mix(fromColor, toColor, mask);

    outTex.write(result, gid);
}
