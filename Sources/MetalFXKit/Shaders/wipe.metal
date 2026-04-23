//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 19/04/26.
//

#include <metal_stdlib>
using namespace metal;

struct WipeUniforms {
    float progress;
    float2 direction;
};

kernel void directionalWipe(
    texture2d<float, access::read>  fromTex [[texture(0)]],
    texture2d<float, access::read>  toTex   [[texture(1)]],
    texture2d<float, access::write> outTex  [[texture(2)]],
    constant WipeUniforms &u               [[buffer(0)]],
    uint2 gid                               [[thread_position_in_grid]]
) {
    uint width  = fromTex.get_width();
    uint height = fromTex.get_height();

    if (gid.x >= width || gid.y >= height) return;

    float2 uv = float2(gid) / float2(width, height);

    float4 a = fromTex.read(gid);
    float4 b = toTex.read(gid);
    
    float2 dir = normalize(u.direction);
    
    float t = dot(uv, dir);
    
    float minT = min(0.0, dir.x) + min(0.0, dir.y);
    float maxT = max(0.0, dir.x) + max(0.0, dir.y);
    
    t = (t - minT) / (maxT - minT);
    
//    if (u.direction.x == 1.0) {
//        t = uv.x;
//    } else if (u.direction.x == -1.0) {
//        t = 1.0 - uv.x;
//    } else if (u.direction.y == 1.0) {
//        t = uv.y;
//    } else {
//        t = 1.0 - uv.y;
//    }
    
    
    
    float feather = min(0.05, min(u.progress, 1.0 - u.progress));

    float edgeStart = clamp(u.progress - feather, 0.0, 1.0);
    float edgeEnd   = clamp(u.progress + feather, 0.0, 1.0);

    float mask = smoothstep(edgeStart, edgeEnd, t);
    
    

//    float mask = step(t, u.progress);

    outTex.write(mix(b, a, mask), gid);
}
