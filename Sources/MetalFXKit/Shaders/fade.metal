//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 17/04/26.
//

#include <metal_stdlib>
using namespace metal;

struct WipeUniforms {
    float progress;
    float2 direction;
};

kernel void fadeTransition(
    texture2d<float, access::read> inA [[texture(0)]],
    texture2d<float, access::read> inB [[texture(1)]],
    texture2d<float, access::write> outTex [[texture(2)]],
    constant WipeUniforms &u [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    int2 size = int2(inA.get_width(), inA.get_height());
    if (gid.x >= size.x || gid.y >= size.y) return;

    float4 colorA = inA.read(gid);
    float4 colorB = inB.read(gid);

    float4 result = mix(colorA, colorB, u.progress);

    outTex.write(result, gid);
}
