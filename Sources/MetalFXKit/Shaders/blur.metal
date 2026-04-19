//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 17/04/26.
//

#include <metal_stdlib>
using namespace metal;


kernel void gaussianBlur(
    texture2d<float, access::read> inTexture [[texture(0)]],
    texture2d<float, access::write> outTexture [[texture(1)]],
    constant float &radius [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    int2 size = int2(inTexture.get_width(), inTexture.get_height());

    if (gid.x >= size.x || gid.y >= size.y) return;

    float4 color = float4(0.0);
    float weightSum = 0.0;

    int r = int(radius);

    for (int x = -r; x <= r; x++) {
        for (int y = -r; y <= r; y++) {

            int2 coord = int2(gid) + int2(x, y);

            if (coord.x < 0 || coord.y < 0 || coord.x >= size.x || coord.y >= size.y) continue;

            float weight = exp(-(x*x + y*y) / (2.0 * radius * radius));

            color += inTexture.read(uint2(coord)) * weight;
            weightSum += weight;
        }
    }

    outTexture.write(color / weightSum, gid);
}
