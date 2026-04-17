//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 16/04/26.
//

#include <metal_stdlib>
using namespace metal;


kernel void passthrough(
    texture2d<float, access::read> inTexture [[texture(0)]],
    texture2d<float, access::write> outTexture [[texture(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    float4 color = inTexture.read(gid);
    outTexture.write(color, gid);
}
