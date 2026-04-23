//
//  File.metal
//  MetalFXKit
//
//  Created by Ayush Bhople on 23/04/26.
//

#include <metal_stdlib>
using namespace metal;

static inline float hash2(uint2 p, uint seed) {
    uint n = p.x * 1619u + p.y * 31337u + seed * 6791u;
    n = (n << 13u) ^ n;
    n = n * (n * n * 15731u + 789221u) + 1376312589u;
    return float(n & 0x7fffffffu) / float(0x7fffffff);
}


kernel void edgeBleedBlur(
    texture2d<float, access::read>  inTex  [[texture(0)]],
    texture2d<float, access::write> outTex [[texture(1)]],
    constant float* params [[buffer(0)]],
    constant int2& pad     [[buffer(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    int outW = outTex.get_width();
    int outH = outTex.get_height();
    if (gid.x >= outW || gid.y >= outH) return;

    float bleedRadius = params[0]; // fraction of min(inW,inH), e.g. 0.15
    float blurRadius  = params[1]; // spray disk radius in pixels, e.g. 40–120

    int inW = inTex.get_width();
    int inH = inTex.get_height();

    int2 inCoord = int2(gid) - pad;

    // --- Lightweight hash for spray scatter ---
//    auto hash = [](uint2 p, uint seed) -> float {
//        uint n = p.x * 1619u + p.y * 31337u + seed * 6791u;
//        n = (n << 13u) ^ n;
//        n = n * (n * n * 15731u + 789221u) + 1376312589u;
//        return float(n & 0x7fffffffu) / float(0x7fffffff);
//    };

    // --- Circular spray sampling ---
    // Fibonacci spiral gives well-distributed disk coverage.
    // Jitter each sample so it feels like spray scatter, not a clean ring.
    const int NUM_SAMPLES = 64;
    const float goldenAngle = 2.39996; // radians

    float4 sprayColor = float4(0.0);
    float  weightSum  = 0.0;

    for (int i = 0; i < NUM_SAMPLES; i++) {
        // Fibonacci spiral point on unit disk
        float r = sqrt(float(i + 0.5) / float(NUM_SAMPLES));
        float theta = float(i) * goldenAngle;

        // Jitter radius and angle for spray scatter feel
        float jitterR     = hash2(gid, uint(i * 2))     * 0.35; // scatter up to 35% extra
        float jitterTheta = hash2(gid, uint(i * 2 + 1)) * 0.8;  // ±angle scatter

        r     = clamp(r + jitterR, 0.0, 1.0);
        theta = theta + jitterTheta;

        float2 offset = float2(cos(theta), sin(theta)) * r * blurRadius;
        int2   sampleCoord = inCoord + int2(offset);

        // Clamp into inTex — this is what bleeds edge colors outward
        int2 sc = int2(
            clamp(sampleCoord.x, 0, inW - 1),
            clamp(sampleCoord.y, 0, inH - 1)
        );

        // Weight: Gaussian falloff so samples near center matter more
        float dist2 = dot(offset, offset);
        float sigma = blurRadius * 0.5;
        float w = exp(-dist2 / (2.0 * sigma * sigma));

        sprayColor += inTex.read(uint2(sc)) * w;
        weightSum  += w;
    }

    sprayColor /= weightSum;

    // --- Blend zone: how far inside the original image boundary ---
    float2 distFromEdge = float2(
        min(float(inCoord.x), float(inW - 1 - inCoord.x)),
        min(float(inCoord.y), float(inH - 1 - inCoord.y))
    );
    float edgeDist = min(distFromEdge.x, distFromEdge.y);
    float bleedPx  = bleedRadius * float(min(inW, inH));

    // Outside image → pure spray. Inside, fade back to original.
    float mask = smoothstep(0.0, bleedPx, edgeDist);

    int2 clamped = int2(clamp(inCoord.x, 0, inW - 1), clamp(inCoord.y, 0, inH - 1));
    float4 original = inTex.read(uint2(clamped));

    outTex.write(mix(sprayColor, original, mask), gid);
}
