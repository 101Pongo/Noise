#pragma once
// ============================================================================
// Atlas.Noise - Common Hash Functions
// ============================================================================

#ifndef ATLAS_NOISE_NOISE_COMMON_HLSL
#define ATLAS_NOISE_NOISE_COMMON_HLSL

#define TAU 6.28318530718
#define PI 3.14159265359

// ============================================================================
// Seamless Tiling via Toroidal Mapping
// ============================================================================
// For seamless 2D: map UV onto 4D torus, sample 4D noise
// For seamless 3D: XY on 4D torus + Z, or full 6D for XYZ tiling

// Map 2D UV [0,1] to 4D torus coordinates
float4 toTorus2D(float2 uv, float radius) {
    float2 angle = uv * TAU;
    return float4(cos(angle.x), sin(angle.x), cos(angle.y), sin(angle.y)) * radius;
}

// Map 3D UVW [0,1] with XY tiling to 5D (4D torus for XY + Z)
// Use this for 3D textures that tile in XY but not Z
float4 toTorus3D_XY(float3 uvw, float radius) {
    float2 angle = uvw.xy * TAU;
    return float4(cos(angle.x), sin(angle.x), cos(angle.y), sin(angle.y)) * radius;
    // Z is handled separately
}

// 4D hash for toroidal noise
float hash14(float4 p) {
    p = frac(p * float4(0.1031, 0.1030, 0.0973, 0.1099));
    p += dot(p, p.wzxy + 33.33);
    return frac((p.x + p.y) * (p.z + p.w));
}

float4 hash44(float4 p) {
    p = frac(p * float4(0.1031, 0.1030, 0.0973, 0.1099));
    p += dot(p, p.wzxy + 33.33);
    return frac(float4(
        (p.x + p.y) * p.z, (p.y + p.z) * p.w,
        (p.z + p.w) * p.x, (p.w + p.x) * p.y));
}

// 4D gradient
float4 grad4(float4 p) {
    return normalize(hash44(p) * 2.0 - 1.0 + 0.0001);
}

// 4D Perlin noise - correct nested interpolation
float perlinNoise4D(float4 p) {
    float4 i = floor(p);
    float4 f = frac(p);
    float4 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); // quintic
    
    // 16 corners of 4D hypercube
    float n0000 = dot(grad4(i + float4(0,0,0,0)), f - float4(0,0,0,0));
    float n1000 = dot(grad4(i + float4(1,0,0,0)), f - float4(1,0,0,0));
    float n0100 = dot(grad4(i + float4(0,1,0,0)), f - float4(0,1,0,0));
    float n1100 = dot(grad4(i + float4(1,1,0,0)), f - float4(1,1,0,0));
    float n0010 = dot(grad4(i + float4(0,0,1,0)), f - float4(0,0,1,0));
    float n1010 = dot(grad4(i + float4(1,0,1,0)), f - float4(1,0,1,0));
    float n0110 = dot(grad4(i + float4(0,1,1,0)), f - float4(0,1,1,0));
    float n1110 = dot(grad4(i + float4(1,1,1,0)), f - float4(1,1,1,0));
    float n0001 = dot(grad4(i + float4(0,0,0,1)), f - float4(0,0,0,1));
    float n1001 = dot(grad4(i + float4(1,0,0,1)), f - float4(1,0,0,1));
    float n0101 = dot(grad4(i + float4(0,1,0,1)), f - float4(0,1,0,1));
    float n1101 = dot(grad4(i + float4(1,1,0,1)), f - float4(1,1,0,1));
    float n0011 = dot(grad4(i + float4(0,0,1,1)), f - float4(0,0,1,1));
    float n1011 = dot(grad4(i + float4(1,0,1,1)), f - float4(1,0,1,1));
    float n0111 = dot(grad4(i + float4(0,1,1,1)), f - float4(0,1,1,1));
    float n1111 = dot(grad4(i + float4(1,1,1,1)), f - float4(1,1,1,1));
    
    // Proper nested interpolation: x, then y, then z, then w
    float nx000 = lerp(n0000, n1000, u.x);
    float nx100 = lerp(n0100, n1100, u.x);
    float nx010 = lerp(n0010, n1010, u.x);
    float nx110 = lerp(n0110, n1110, u.x);
    float nx001 = lerp(n0001, n1001, u.x);
    float nx101 = lerp(n0101, n1101, u.x);
    float nx011 = lerp(n0011, n1011, u.x);
    float nx111 = lerp(n0111, n1111, u.x);
    
    float nxy00 = lerp(nx000, nx100, u.y);
    float nxy10 = lerp(nx010, nx110, u.y);
    float nxy01 = lerp(nx001, nx101, u.y);
    float nxy11 = lerp(nx011, nx111, u.y);
    
    float nxyz0 = lerp(nxy00, nxy10, u.z);
    float nxyz1 = lerp(nxy01, nxy11, u.z);
    
    return lerp(nxyz0, nxyz1, u.w);
}

// 4D Value noise
float valueNoise4D(float4 p) {
    float4 i = floor(p);
    float4 f = frac(p);
    float4 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    
    float n0000 = hash14(i + float4(0,0,0,0));
    float n1000 = hash14(i + float4(1,0,0,0));
    float n0100 = hash14(i + float4(0,1,0,0));
    float n1100 = hash14(i + float4(1,1,0,0));
    float n0010 = hash14(i + float4(0,0,1,0));
    float n1010 = hash14(i + float4(1,0,1,0));
    float n0110 = hash14(i + float4(0,1,1,0));
    float n1110 = hash14(i + float4(1,1,1,0));
    float n0001 = hash14(i + float4(0,0,0,1));
    float n1001 = hash14(i + float4(1,0,0,1));
    float n0101 = hash14(i + float4(0,1,0,1));
    float n1101 = hash14(i + float4(1,1,0,1));
    float n0011 = hash14(i + float4(0,0,1,1));
    float n1011 = hash14(i + float4(1,0,1,1));
    float n0111 = hash14(i + float4(0,1,1,1));
    float n1111 = hash14(i + float4(1,1,1,1));
    
    float nx000 = lerp(n0000, n1000, u.x);
    float nx100 = lerp(n0100, n1100, u.x);
    float nx010 = lerp(n0010, n1010, u.x);
    float nx110 = lerp(n0110, n1110, u.x);
    float nx001 = lerp(n0001, n1001, u.x);
    float nx101 = lerp(n0101, n1101, u.x);
    float nx011 = lerp(n0011, n1011, u.x);
    float nx111 = lerp(n0111, n1111, u.x);
    
    float nxy00 = lerp(nx000, nx100, u.y);
    float nxy10 = lerp(nx010, nx110, u.y);
    float nxy01 = lerp(nx001, nx101, u.y);
    float nxy11 = lerp(nx011, nx111, u.y);
    
    float nxyz0 = lerp(nxy00, nxy10, u.z);
    float nxyz1 = lerp(nxy01, nxy11, u.z);
    
    return lerp(nxyz0, nxyz1, u.w) * 2.0 - 1.0;
}

// ============================================================================
// 6D noise for seamless 3D textures (3D mapped to 6D torus)
// ============================================================================

// Map 3D UVW [0,1] to 6D torus
void toTorus3D(float3 uvw, float radius, out float3 p1, out float3 p2) {
    float3 angle = uvw * TAU;
    p1 = float3(cos(angle.x), cos(angle.y), cos(angle.z)) * radius;
    p2 = float3(sin(angle.x), sin(angle.y), sin(angle.z)) * radius;
}

// 6D hash
float hash16(float3 p1, float3 p2) {
    float3 pa = frac(p1 * float3(0.1031, 0.1030, 0.0973));
    float3 pb = frac(p2 * float3(0.1099, 0.0987, 0.1117));
    pa += dot(pa, pb.zyx + 33.33);
    pb += dot(pb, pa.yxz + 33.33);
    return frac((pa.x + pb.y) * (pa.z + pb.x));
}

float3 hash36(float3 p1, float3 p2) {
    float3 pa = frac(p1 * float3(0.1031, 0.1030, 0.0973));
    float3 pb = frac(p2 * float3(0.1099, 0.0987, 0.1117));
    pa += dot(pa, pb.zyx + 33.33);
    pb += dot(pb, pa.yxz + 33.33);
    return frac(float3(
        (pa.x + pb.y) * pa.z,
        (pa.y + pb.z) * pb.x,
        (pa.z + pb.x) * pa.y
    ));
}

// 6D gradient (returns 6-component, we use two float3s)
void grad6(float3 i1, float3 i2, out float3 g1, out float3 g2) {
    float3 h = hash36(i1, i2);
    g1 = normalize(h * 2.0 - 1.0 + 0.0001);
    h = hash36(i1 + 100.0, i2 + 100.0);
    g2 = normalize(h * 2.0 - 1.0 + 0.0001);
}

// 6D Perlin noise
float perlinNoise6D(float3 p1, float3 p2) {
    float3 i1 = floor(p1);
    float3 i2 = floor(p2);
    float3 f1 = frac(p1);
    float3 f2 = frac(p2);
    float3 u1 = f1 * f1 * f1 * (f1 * (f1 * 6.0 - 15.0) + 10.0);
    float3 u2 = f2 * f2 * f2 * (f2 * (f2 * 6.0 - 15.0) + 10.0);
    
    // 64 corners of 6D hypercube - but we can optimize by doing it in layers
    // For each of 8 corners in p2 space, interpolate 8 corners in p1 space
    float result = 0.0;
    
    for (int w = 0; w <= 1; w++) {
        for (int v = 0; v <= 1; v++) {
            for (int z = 0; z <= 1; z++) {
                float3 o2 = float3(z, v, w);
                float3 g1, g2;
                
                // Interpolate over p1 for this p2 corner
                float n000, n100, n010, n110, n001, n101, n011, n111;
                
                for (int y = 0; y <= 1; y++) {
                    for (int x = 0; x <= 1; x++) {
                        for (int zz = 0; zz <= 1; zz++) {
                            float3 o1 = float3(x, y, zz);
                            grad6(i1 + o1, i2 + o2, g1, g2);
                            float d = dot(g1, f1 - o1) + dot(g2, f2 - o2);
                            
                            if (x == 0 && y == 0 && zz == 0) n000 = d;
                            else if (x == 1 && y == 0 && zz == 0) n100 = d;
                            else if (x == 0 && y == 1 && zz == 0) n010 = d;
                            else if (x == 1 && y == 1 && zz == 0) n110 = d;
                            else if (x == 0 && y == 0 && zz == 1) n001 = d;
                            else if (x == 1 && y == 0 && zz == 1) n101 = d;
                            else if (x == 0 && y == 1 && zz == 1) n011 = d;
                            else n111 = d;
                        }
                    }
                }
                
                // Trilinear interpolate over p1
                float nx00 = lerp(n000, n100, u1.x);
                float nx10 = lerp(n010, n110, u1.x);
                float nx01 = lerp(n001, n101, u1.x);
                float nx11 = lerp(n011, n111, u1.x);
                float nxy0 = lerp(nx00, nx10, u1.y);
                float nxy1 = lerp(nx01, nx11, u1.y);
                float n_p1 = lerp(nxy0, nxy1, u1.z);
                
                // Accumulate with p2 interpolation weight
                float w2 = (z == 0 ? (1.0 - u2.x) : u2.x) *
                           (v == 0 ? (1.0 - u2.y) : u2.y) *
                           (w == 0 ? (1.0 - u2.z) : u2.z);
                result += n_p1 * w2;
            }
        }
    }
    
    return result;
}

// Simpler 6D value noise
float valueNoise6D(float3 p1, float3 p2) {
    float3 i1 = floor(p1);
    float3 i2 = floor(p2);
    float3 f1 = frac(p1);
    float3 f2 = frac(p2);
    float3 u1 = f1 * f1 * f1 * (f1 * (f1 * 6.0 - 15.0) + 10.0);
    float3 u2 = f2 * f2 * f2 * (f2 * (f2 * 6.0 - 15.0) + 10.0);
    
    float result = 0.0;
    
    for (int w = 0; w <= 1; w++) {
        for (int v = 0; v <= 1; v++) {
            for (int z = 0; z <= 1; z++) {
                float3 o2 = float3(z, v, w);
                
                float n000 = hash16(i1 + float3(0,0,0), i2 + o2);
                float n100 = hash16(i1 + float3(1,0,0), i2 + o2);
                float n010 = hash16(i1 + float3(0,1,0), i2 + o2);
                float n110 = hash16(i1 + float3(1,1,0), i2 + o2);
                float n001 = hash16(i1 + float3(0,0,1), i2 + o2);
                float n101 = hash16(i1 + float3(1,0,1), i2 + o2);
                float n011 = hash16(i1 + float3(0,1,1), i2 + o2);
                float n111 = hash16(i1 + float3(1,1,1), i2 + o2);
                
                float nx00 = lerp(n000, n100, u1.x);
                float nx10 = lerp(n010, n110, u1.x);
                float nx01 = lerp(n001, n101, u1.x);
                float nx11 = lerp(n011, n111, u1.x);
                float nxy0 = lerp(nx00, nx10, u1.y);
                float nxy1 = lerp(nx01, nx11, u1.y);
                float n_p1 = lerp(nxy0, nxy1, u1.z);
                
                float w2 = (z == 0 ? (1.0 - u2.x) : u2.x) *
                           (v == 0 ? (1.0 - u2.y) : u2.y) *
                           (w == 0 ? (1.0 - u2.z) : u2.z);
                result += n_p1 * w2;
            }
        }
    }
    
    return result * 2.0 - 1.0;
}

float hash11(float p) {
    p = frac(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return frac(p);
}

float hash12(float2 p) {
    float3 p3 = frac(float3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.x + p3.y) * p3.z);
}

float hash13(float3 p) {
    p = frac(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return frac((p.x + p.y) * p.z);
}

float2 hash22(float2 p) {
    float3 p3 = frac(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.xx + p3.yz) * p3.zy);
}

float3 hash33(float3 p) {
    p = frac(p * float3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yxz + 33.33);
    return frac((p.xxy + p.yxx) * p.zyx);
}

// Periodic versions
float2 hash22_p(float2 p, float2 period) {
    p = p - floor(p / period) * period;
    float3 p3 = frac(float3(p.xyx) * float3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.xx + p3.yz) * p3.zy);
}

float3 hash33_p(float3 p, float3 period) {
    p = p - floor(p / period) * period;
    p = frac(p * float3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yxz + 33.33);
    return frac((p.xxy + p.yxx) * p.zyx);
}

float hash12_p(float2 p, float2 period) { return hash22_p(p, period).x; }
float hash13_p(float3 p, float3 period) { return hash33_p(p, period).x; }

// Gradient helpers
float2 grad2(float2 p) {
    float h = hash12(p) * TAU;
    return float2(cos(h), sin(h));
}

float3 grad3(float3 p) {
    return normalize(hash33(p) * 2.0 - 1.0);
}

float2 grad2_p(float2 p, float2 period) {
    float h = hash12_p(p, period) * TAU;
    return float2(cos(h), sin(h));
}

float3 grad3_p(float3 p, float3 period) {
    return normalize(hash33_p(p, period) * 2.0 - 1.0 + 0.0001);
}

// Channel data struct
struct ChannelData {
    int noiseType;
    int fbmType;
    int octaves;
    int remapMode;
    float frequency;
    float lacunarity;
    float gain;
    float amplitude;
    float3 offset;
    float bias;
    int invert;
    int domainWarp;
    float warpFrequency;
    float warpStrength;
    int warpOctaves;
    float _pad0;
};

#define FBM_NONE 0
#define FBM_STANDARD 1
#define FBM_RIDGED 2
#define FBM_BILLOWED 3

#define REMAP_NONE 0
#define REMAP_ZERO_ONE 1
#define REMAP_ABS 2

float applyRemap(float value, ChannelData ch) {
    if (ch.remapMode == REMAP_ZERO_ONE) value = value * 0.5 + 0.5;
    else if (ch.remapMode == REMAP_ABS) value = abs(value);
    value = value * ch.amplitude + ch.bias;
    if (ch.invert) value = 1.0 - value;
    return saturate(value);
}

// Domain warp using simplex-based offsets
float warpNoise2D(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    float n00 = dot(grad2(i + float2(0, 0)), f - float2(0, 0));
    float n10 = dot(grad2(i + float2(1, 0)), f - float2(1, 0));
    float n01 = dot(grad2(i + float2(0, 1)), f - float2(0, 1));
    float n11 = dot(grad2(i + float2(1, 1)), f - float2(1, 1));
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float warpNoise3D(float3 p) {
    float3 i = floor(p);
    float3 f = frac(p);
    float3 u = f * f * (3.0 - 2.0 * f);
    float n000 = dot(grad3(i + float3(0,0,0)), f - float3(0,0,0));
    float n100 = dot(grad3(i + float3(1,0,0)), f - float3(1,0,0));
    float n010 = dot(grad3(i + float3(0,1,0)), f - float3(0,1,0));
    float n110 = dot(grad3(i + float3(1,1,0)), f - float3(1,1,0));
    float n001 = dot(grad3(i + float3(0,0,1)), f - float3(0,0,1));
    float n101 = dot(grad3(i + float3(1,0,1)), f - float3(1,0,1));
    float n011 = dot(grad3(i + float3(0,1,1)), f - float3(0,1,1));
    float n111 = dot(grad3(i + float3(1,1,1)), f - float3(1,1,1));
    float nx00 = lerp(n000, n100, u.x);
    float nx10 = lerp(n010, n110, u.x);
    float nx01 = lerp(n001, n101, u.x);
    float nx11 = lerp(n011, n111, u.x);
    return lerp(lerp(nx00, nx10, u.y), lerp(nx01, nx11, u.y), u.z);
}

float2 domainWarp2D(float2 p, float warpFreq, float strength, int octaves) {
    float2 offset = float2(0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    for (int i = 0; i < octaves; i++) {
        offset.x += warpNoise2D(p * freq + float2(0, 100)) * amp;
        offset.y += warpNoise2D(p * freq + float2(100, 0)) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return p + offset * strength;
}

float3 domainWarp3D(float3 p, float warpFreq, float strength, int octaves) {
    float3 offset = float3(0, 0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    for (int i = 0; i < octaves; i++) {
        offset.x += warpNoise3D(p * freq + float3(0, 100, 200)) * amp;
        offset.y += warpNoise3D(p * freq + float3(100, 0, 300)) * amp;
        offset.z += warpNoise3D(p * freq + float3(200, 300, 0)) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return p + offset * strength;
}

// Seamless domain warp
float warpNoise2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    float n00 = dot(grad2_p(i + float2(0, 0), period), f - float2(0, 0));
    float n10 = dot(grad2_p(i + float2(1, 0), period), f - float2(1, 0));
    float n01 = dot(grad2_p(i + float2(0, 1), period), f - float2(0, 1));
    float n11 = dot(grad2_p(i + float2(1, 1), period), f - float2(1, 1));
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float warpNoise3D_p(float3 p, float3 period) {
    float3 i = floor(p);
    float3 f = frac(p);
    float3 u = f * f * (3.0 - 2.0 * f);
    float n000 = dot(grad3_p(i + float3(0,0,0), period), f - float3(0,0,0));
    float n100 = dot(grad3_p(i + float3(1,0,0), period), f - float3(1,0,0));
    float n010 = dot(grad3_p(i + float3(0,1,0), period), f - float3(0,1,0));
    float n110 = dot(grad3_p(i + float3(1,1,0), period), f - float3(1,1,0));
    float n001 = dot(grad3_p(i + float3(0,0,1), period), f - float3(0,0,1));
    float n101 = dot(grad3_p(i + float3(1,0,1), period), f - float3(1,0,1));
    float n011 = dot(grad3_p(i + float3(0,1,1), period), f - float3(0,1,1));
    float n111 = dot(grad3_p(i + float3(1,1,1), period), f - float3(1,1,1));
    float nx00 = lerp(n000, n100, u.x);
    float nx10 = lerp(n010, n110, u.x);
    float nx01 = lerp(n001, n101, u.x);
    float nx11 = lerp(n011, n111, u.x);
    return lerp(lerp(nx00, nx10, u.y), lerp(nx01, nx11, u.y), u.z);
}

float2 domainWarp2D_p(float2 p, float2 period, float warpFreq, float strength, int octaves) {
    float2 offset = float2(0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    for (int i = 0; i < octaves; i++) {
        offset.x += warpNoise2D_p(p * freq + float2(0, 100), period) * amp;
        offset.y += warpNoise2D_p(p * freq + float2(100, 0), period) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return p + offset * strength;
}

float3 domainWarp3D_p(float3 p, float3 period, float warpFreq, float strength, int octaves) {
    float3 offset = float3(0, 0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    for (int i = 0; i < octaves; i++) {
        offset.x += warpNoise3D_p(p * freq + float3(0, 100, 200), period) * amp;
        offset.y += warpNoise3D_p(p * freq + float3(100, 0, 300), period) * amp;
        offset.z += warpNoise3D_p(p * freq + float3(200, 300, 0), period) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return p + offset * strength;
}

// ============================================================================
// 4D Worley noise for seamless 2D
// ============================================================================
float2 worleyNoise4D(float4 p) {
    float4 i = floor(p);
    float4 f = frac(p);
    
    float d1 = 8.0, d2 = 8.0;
    
    // 3^4 = 81 neighbors, but we can optimize by checking fewer
    for (int w = -1; w <= 1; w++) {
        for (int z = -1; z <= 1; z++) {
            for (int y = -1; y <= 1; y++) {
                for (int x = -1; x <= 1; x++) {
                    float4 neighbor = float4(x, y, z, w);
                    float4 cellPt = hash44(i + neighbor);
                    float4 diff = neighbor + cellPt - f;
                    float d = dot(diff, diff);
                    if (d < d1) { d2 = d1; d1 = d; }
                    else if (d < d2) { d2 = d; }
                }
            }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

// ============================================================================
// Seamless FBM using 4D toroidal mapping
// ============================================================================
float fbmSeamless2D_perlin(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += perlinNoise4D(p4) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float fbmSeamless2D_value(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += valueNoise4D(p4) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float ridgedSeamless2D(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += (1.0 - abs(perlinNoise4D(p4))) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowedSeamless2D(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += abs(perlinNoise4D(p4)) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

// Seamless Worley - single octave
float worleySeamless2D_F1(float2 uv, float3 offset, float freq) {
    float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
    return worleyNoise4D(p4).x;
}

float worleySeamless2D_F2(float2 uv, float3 offset, float freq) {
    float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
    return worleyNoise4D(p4).y;
}

float worleySeamless2D_F2F1(float2 uv, float3 offset, float freq) {
    float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
    float2 w = worleyNoise4D(p4);
    return w.y - w.x;
}

// Seamless Worley FBM - 2D
float worleyFbmSeamless2D_F1(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += worleyNoise4D(p4).x * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float worleyFbmSeamless2D_F2(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        sum += worleyNoise4D(p4).y * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float worleyFbmSeamless2D_F2F1(float2 uv, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
        float2 w = worleyNoise4D(p4);
        sum += (w.y - w.x) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

// 4D Voronoi with Cell ID for seamless 2D
float2 voronoiNoise4D_CellID(float4 p) {
    float4 i = floor(p);
    float4 f = frac(p);
    
    float d1 = 8.0;
    float4 cellId = float4(0,0,0,0);
    
    for (int w = -1; w <= 1; w++) {
        for (int z = -1; z <= 1; z++) {
            for (int y = -1; y <= 1; y++) {
                for (int x = -1; x <= 1; x++) {
                    float4 neighbor = float4(x, y, z, w);
                    float4 cellPt = hash44(i + neighbor);
                    float4 diff = neighbor + cellPt - f;
                    float d = dot(diff, diff);
                    if (d < d1) { d1 = d; cellId = i + neighbor; }
                }
            }
        }
    }
    
    return float2(sqrt(d1), hash14(cellId));
}

float voronoiSeamless2D_CellID(float2 uv, float3 offset, float freq) {
    float4 p4 = toTorus2D(uv, freq) + float4(offset.xy, offset.xy);
    return voronoiNoise4D_CellID(p4).y;
}

// Seamless domain warp for 2D
float2 domainWarpSeamless2D(float2 uv, float3 offset, float warpFreq, float strength, int octaves) {
    float2 warpOffset = float2(0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    
    for (int i = 0; i < octaves; i++) {
        float4 p4x = toTorus2D(uv, freq) + float4(offset.xy + float2(0, 100), offset.xy + float2(0, 100));
        float4 p4y = toTorus2D(uv, freq) + float4(offset.xy + float2(100, 0), offset.xy + float2(100, 0));
        warpOffset.x += perlinNoise4D(p4x) * amp;
        warpOffset.y += perlinNoise4D(p4y) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return uv + warpOffset * strength;
}

// ============================================================================
// Seamless 3D using 6D toroidal mapping
// ============================================================================

float fbmSeamless3D_perlin(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += perlinNoise6D(p1, p2) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float fbmSeamless3D_value(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += valueNoise6D(p1, p2) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float ridgedSeamless3D(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += (1.0 - abs(perlinNoise6D(p1, p2))) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowedSeamless3D(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += abs(perlinNoise6D(p1, p2)) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

// 6D Worley for seamless 3D
float2 worleyNoise6D(float3 p1, float3 p2) {
    float3 i1 = floor(p1);
    float3 i2 = floor(p2);
    float3 f1 = frac(p1);
    float3 f2 = frac(p2);
    
    float d1 = 8.0, d2 = 8.0;
    
    // Search 3^6 = 729 neighbors, but optimize by only checking nearby
    // Actually for Worley we need to check all 3^3 * 3^3 combinations
    for (int w = -1; w <= 1; w++) {
        for (int v = -1; v <= 1; v++) {
            for (int uz = -1; uz <= 1; uz++) {
                float3 o2 = float3(uz, v, w);
                for (int z = -1; z <= 1; z++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int x = -1; x <= 1; x++) {
                            float3 o1 = float3(x, y, z);
                            float3 cellPt1 = hash36(i1 + o1, i2 + o2);
                            float3 cellPt2 = hash36(i1 + o1 + 100.0, i2 + o2 + 100.0);
                            float3 diff1 = o1 + cellPt1 - f1;
                            float3 diff2 = o2 + cellPt2 - f2;
                            float d = dot(diff1, diff1) + dot(diff2, diff2);
                            if (d < d1) { d2 = d1; d1 = d; }
                            else if (d < d2) { d2 = d; }
                        }
                    }
                }
            }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

float worleySeamless3D_F1(float3 uvw, float3 offset, float freq) {
    float3 p1, p2;
    toTorus3D(uvw, freq, p1, p2);
    p1 += offset;
    p2 += offset;
    return worleyNoise6D(p1, p2).x;
}

float worleySeamless3D_F2(float3 uvw, float3 offset, float freq) {
    float3 p1, p2;
    toTorus3D(uvw, freq, p1, p2);
    p1 += offset;
    p2 += offset;
    return worleyNoise6D(p1, p2).y;
}

float worleySeamless3D_F2F1(float3 uvw, float3 offset, float freq) {
    float3 p1, p2;
    toTorus3D(uvw, freq, p1, p2);
    p1 += offset;
    p2 += offset;
    float2 w = worleyNoise6D(p1, p2);
    return w.y - w.x;
}

// Seamless Worley FBM - 3D
float worleyFbmSeamless3D_F1(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += worleyNoise6D(p1, p2).x * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float worleyFbmSeamless3D_F2(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        sum += worleyNoise6D(p1, p2).y * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

float worleyFbmSeamless3D_F2F1(float3 uvw, float3 offset, int octaves, float lac, float gain, float baseFreq) {
    float sum = 0, amp = 1, maxAmp = 0;
    float freq = baseFreq;
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        p1 += offset;
        p2 += offset;
        float2 w = worleyNoise6D(p1, p2);
        sum += (w.y - w.x) * amp;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    return sum / maxAmp;
}

// 6D Voronoi with Cell ID for seamless 3D
float2 voronoiNoise6D_CellID(float3 p1, float3 p2) {
    float3 i1 = floor(p1);
    float3 i2 = floor(p2);
    float3 f1 = frac(p1);
    float3 f2 = frac(p2);
    
    float d1 = 8.0;
    float3 cellId1 = float3(0,0,0);
    float3 cellId2 = float3(0,0,0);
    
    for (int w = -1; w <= 1; w++) {
        for (int v = -1; v <= 1; v++) {
            for (int uz = -1; uz <= 1; uz++) {
                float3 o2 = float3(uz, v, w);
                for (int z = -1; z <= 1; z++) {
                    for (int y = -1; y <= 1; y++) {
                        for (int x = -1; x <= 1; x++) {
                            float3 o1 = float3(x, y, z);
                            float3 cellPt1 = hash36(i1 + o1, i2 + o2);
                            float3 cellPt2 = hash36(i1 + o1 + 100.0, i2 + o2 + 100.0);
                            float3 diff1 = o1 + cellPt1 - f1;
                            float3 diff2 = o2 + cellPt2 - f2;
                            float d = dot(diff1, diff1) + dot(diff2, diff2);
                            if (d < d1) { 
                                d1 = d; 
                                cellId1 = i1 + o1; 
                                cellId2 = i2 + o2; 
                            }
                        }
                    }
                }
            }
        }
    }
    
    return float2(sqrt(d1), hash16(cellId1, cellId2));
}

float voronoiSeamless3D_CellID(float3 uvw, float3 offset, float freq) {
    float3 p1, p2;
    toTorus3D(uvw, freq, p1, p2);
    p1 += offset;
    p2 += offset;
    return voronoiNoise6D_CellID(p1, p2).y;
}

// Seamless domain warp for 3D
float3 domainWarpSeamless3D(float3 uvw, float3 offset, float warpFreq, float strength, int octaves) {
    float3 warpOffset = float3(0, 0, 0);
    float amp = 1.0;
    float freq = warpFreq;
    
    for (int i = 0; i < octaves; i++) {
        float3 p1, p2;
        toTorus3D(uvw, freq, p1, p2);
        
        float3 p1x = p1 + offset + float3(0, 100, 200);
        float3 p2x = p2 + offset + float3(0, 100, 200);
        float3 p1y = p1 + offset + float3(100, 0, 300);
        float3 p2y = p2 + offset + float3(100, 0, 300);
        float3 p1z = p1 + offset + float3(200, 300, 0);
        float3 p2z = p2 + offset + float3(200, 300, 0);
        
        warpOffset.x += perlinNoise6D(p1x, p2x) * amp;
        warpOffset.y += perlinNoise6D(p1y, p2y) * amp;
        warpOffset.z += perlinNoise6D(p1z, p2z) * amp;
        amp *= 0.5;
        freq *= 2.0;
    }
    return uvw + warpOffset * strength;
}

#endif

float3 CubeFaceToDir(float2 uv, int face) {
    float2 ndc = uv * 2.0 - 1.0;
    if (face == 0) return normalize(float3( 1, -ndc.y, -ndc.x)); // +X
    if (face == 1) return normalize(float3(-1, -ndc.y,  ndc.x)); // -X
    if (face == 2) return normalize(float3( ndc.x,  1,  ndc.y)); // +Y
    if (face == 3) return normalize(float3( ndc.x, -1, -ndc.y)); // -Y
    if (face == 4) return normalize(float3( ndc.x, -ndc.y,  1)); // +Z
    return normalize(float3(-ndc.x, -ndc.y, -1));                 // -Z
}
