#pragma once
// ============================================================================
// Atlas.Noise - Curl Noise (divergence-free)
// ============================================================================

#ifndef ATLAS_NOISE_CURL_HLSL
#define ATLAS_NOISE_CURL_HLSL

#include "NoiseCommon.hlsl"

// Base simplex for derivatives
float simplex2D(float2 p) {
    const float K1 = 0.366025404;
    const float K2 = 0.211324865;
    
    float2 i = floor(p + (p.x + p.y) * K1);
    float2 a = p - i + (i.x + i.y) * K2;
    float2 o = (a.x > a.y) ? float2(1, 0) : float2(0, 1);
    float2 b = a - o + K2;
    float2 c = a - 1.0 + 2.0 * K2;
    
    float3 h = max(0.5 - float3(dot(a,a), dot(b,b), dot(c,c)), 0.0);
    float3 n = h * h * h * h * float3(dot(a, grad2(i)), dot(b, grad2(i + o)), dot(c, grad2(i + 1.0)));
    
    return dot(n, float3(70.0, 70.0, 70.0));
}

float simplex3D(float3 p) {
    const float K1 = 0.333333333;
    const float K2 = 0.166666667;
    
    float3 i = floor(p + (p.x + p.y + p.z) * K1);
    float3 d0 = p - i + (i.x + i.y + i.z) * K2;
    
    float3 e = step(d0.yzx, d0.xyz);
    float3 i1 = e * (1.0 - e.zxy);
    float3 i2 = 1.0 - e.zxy * (1.0 - e);
    
    float3 d1 = d0 - i1 + K2;
    float3 d2 = d0 - i2 + 2.0 * K2;
    float3 d3 = d0 - 1.0 + 3.0 * K2;
    
    float4 h = max(0.6 - float4(dot(d0,d0), dot(d1,d1), dot(d2,d2), dot(d3,d3)), 0.0);
    float4 n = h * h * h * h * float4(
        dot(d0, grad3(i)),
        dot(d1, grad3(i + i1)),
        dot(d2, grad3(i + i2)),
        dot(d3, grad3(i + 1.0))
    );
    
    return dot(n, float4(32.0, 32.0, 32.0, 32.0));
}

// Periodic versions (use gradient noise for seamless tiling)
float simplex2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float n00 = dot(grad2_p(i + float2(0, 0), period), f - float2(0, 0));
    float n10 = dot(grad2_p(i + float2(1, 0), period), f - float2(1, 0));
    float n01 = dot(grad2_p(i + float2(0, 1), period), f - float2(0, 1));
    float n11 = dot(grad2_p(i + float2(1, 1), period), f - float2(1, 1));
    
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float simplex3D_p(float3 p, float3 period) {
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

// 2D curl - returns perpendicular gradient (scalar rotation field)
float2 curlNoise2D(float2 p) {
    float eps = 0.001;
    float n1 = simplex2D(p + float2(eps, 0));
    float n2 = simplex2D(p - float2(eps, 0));
    float n3 = simplex2D(p + float2(0, eps));
    float n4 = simplex2D(p - float2(0, eps));
    
    float dx = (n3 - n4) / (2.0 * eps);
    float dy = -(n1 - n2) / (2.0 * eps);
    
    return float2(dx, dy);
}

// 3D curl - divergence-free vector field
float3 curlNoise3D(float3 p) {
    float eps = 0.001;
    
    float3 dx = float3(
        simplex3D(p + float3(eps,0,0) + 0) - simplex3D(p - float3(eps,0,0) + 0),
        simplex3D(p + float3(eps,0,0) + 100) - simplex3D(p - float3(eps,0,0) + 100),
        simplex3D(p + float3(eps,0,0) + 200) - simplex3D(p - float3(eps,0,0) + 200)
    ) / (2.0 * eps);
    
    float3 dy = float3(
        simplex3D(p + float3(0,eps,0) + 0) - simplex3D(p - float3(0,eps,0) + 0),
        simplex3D(p + float3(0,eps,0) + 100) - simplex3D(p - float3(0,eps,0) + 100),
        simplex3D(p + float3(0,eps,0) + 200) - simplex3D(p - float3(0,eps,0) + 200)
    ) / (2.0 * eps);
    
    float3 dz = float3(
        simplex3D(p + float3(0,0,eps) + 0) - simplex3D(p - float3(0,0,eps) + 0),
        simplex3D(p + float3(0,0,eps) + 100) - simplex3D(p - float3(0,0,eps) + 100),
        simplex3D(p + float3(0,0,eps) + 200) - simplex3D(p - float3(0,0,eps) + 200)
    ) / (2.0 * eps);
    
    return float3(dy.z - dz.y, dz.x - dx.z, dx.y - dy.x);
}

// Periodic versions
float2 curlNoise2D_p(float2 p, float2 period) {
    float eps = 0.001;
    float n1 = simplex2D_p(p + float2(eps, 0), period);
    float n2 = simplex2D_p(p - float2(eps, 0), period);
    float n3 = simplex2D_p(p + float2(0, eps), period);
    float n4 = simplex2D_p(p - float2(0, eps), period);
    
    float dx = (n3 - n4) / (2.0 * eps);
    float dy = -(n1 - n2) / (2.0 * eps);
    
    return float2(dx, dy);
}

float3 curlNoise3D_p(float3 p, float3 period) {
    float eps = 0.001;
    
    float3 dx = float3(
        simplex3D_p(p + float3(eps,0,0) + 0, period) - simplex3D_p(p - float3(eps,0,0) + 0, period),
        simplex3D_p(p + float3(eps,0,0) + 100, period) - simplex3D_p(p - float3(eps,0,0) + 100, period),
        simplex3D_p(p + float3(eps,0,0) + 200, period) - simplex3D_p(p - float3(eps,0,0) + 200, period)
    ) / (2.0 * eps);
    
    float3 dy = float3(
        simplex3D_p(p + float3(0,eps,0) + 0, period) - simplex3D_p(p - float3(0,eps,0) + 0, period),
        simplex3D_p(p + float3(0,eps,0) + 100, period) - simplex3D_p(p - float3(0,eps,0) + 100, period),
        simplex3D_p(p + float3(0,eps,0) + 200, period) - simplex3D_p(p - float3(0,eps,0) + 200, period)
    ) / (2.0 * eps);
    
    float3 dz = float3(
        simplex3D_p(p + float3(0,0,eps) + 0, period) - simplex3D_p(p - float3(0,0,eps) + 0, period),
        simplex3D_p(p + float3(0,0,eps) + 100, period) - simplex3D_p(p - float3(0,0,eps) + 100, period),
        simplex3D_p(p + float3(0,0,eps) + 200, period) - simplex3D_p(p - float3(0,0,eps) + 200, period)
    ) / (2.0 * eps);
    
    return float3(dy.z - dz.y, dz.x - dx.z, dx.y - dy.x);
}

// Scalar output (magnitude with sign)
float curlNoise2D_scalar(float2 p) {
    float2 c = curlNoise2D(p);
    return atan2(c.y, c.x) / 3.14159;
}

float curlNoise3D_scalar(float3 p) {
    float3 c = curlNoise3D(p);
    return (c.x + c.y + c.z) * 0.577;
}

float curlNoise2D_scalar_p(float2 p, float2 period) {
    float2 c = curlNoise2D_p(p, period);
    return atan2(c.y, c.x) / 3.14159;
}

float curlNoise3D_scalar_p(float3 p, float3 period) {
    float3 c = curlNoise3D_p(p, period);
    return (c.x + c.y + c.z) * 0.577;
}

// FBM variants
float fbm2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += curlNoise2D_scalar(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += curlNoise3D_scalar(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += curlNoise2D_scalar_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += curlNoise3D_scalar_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

// 4D curl for seamless 2D - compute curl of 4D noise
float curlNoise4D_scalar(float4 p) {
    float eps = 0.001;
    // Sample noise at offset points to compute gradient
    float n_px = perlinNoise4D(p + float4(eps, 0, 0, 0));
    float n_mx = perlinNoise4D(p - float4(eps, 0, 0, 0));
    float n_py = perlinNoise4D(p + float4(0, eps, 0, 0));
    float n_my = perlinNoise4D(p - float4(0, eps, 0, 0));
    
    // 2D curl from first two dimensions
    float dx = (n_py - n_my) / (2.0 * eps);
    float dy = -(n_px - n_mx) / (2.0 * eps);
    
    return atan2(dy, dx) / PI;
}

float evalChannel2D(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_NONE) {
            float4 p4 = toTorus2D(warpedUV, ch.frequency) + float4(offset.xy, offset.xy);
            v = curlNoise4D_scalar(p4);
        } else {
            // FBM curl
            float sum = 0, amp = 1, maxAmp = 0;
            float freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float4 p4 = toTorus2D(warpedUV, freq) + float4(offset.xy, offset.xy);
                sum += curlNoise4D_scalar(p4) * amp;
                maxAmp += amp;
                amp *= ch.gain;
                freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_NONE) v = curlNoise2D_scalar(p);
        else v = fbm2D(p, ch.octaves, ch.lacunarity, ch.gain);
    }
    return applyRemap(v, ch);
}

float evalChannel3D(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        // Curl via finite differences on 6D noise
        float eps = 0.001;
        if (ch.fbmType == FBM_NONE) {
            float3 p1, p2;
            toTorus3D(warpedUVW, ch.frequency, p1, p2);
            p1 += offset; p2 += offset;
            
            float nx = perlinNoise6D(p1 + float3(eps,0,0), p2) - perlinNoise6D(p1 - float3(eps,0,0), p2);
            float ny = perlinNoise6D(p1 + float3(0,eps,0), p2) - perlinNoise6D(p1 - float3(0,eps,0), p2);
            float nz = perlinNoise6D(p1 + float3(0,0,eps), p2) - perlinNoise6D(p1 - float3(0,0,eps), p2);
            
            v = (nx + ny + nz) * 0.577 / (2.0 * eps);
        } else {
            // FBM curl
            float sum = 0, amp = 1, maxAmp = 0;
            float freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float3 p1, p2;
                toTorus3D(warpedUVW, freq, p1, p2);
                p1 += offset; p2 += offset;
                
                float nx = perlinNoise6D(p1 + float3(eps,0,0), p2) - perlinNoise6D(p1 - float3(eps,0,0), p2);
                float ny = perlinNoise6D(p1 + float3(0,eps,0), p2) - perlinNoise6D(p1 - float3(0,eps,0), p2);
                float nz = perlinNoise6D(p1 + float3(0,0,eps), p2) - perlinNoise6D(p1 - float3(0,0,eps), p2);
                
                sum += ((nx + ny + nz) * 0.577 / (2.0 * eps)) * amp;
                maxAmp += amp;
                amp *= ch.gain;
                freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_NONE) v = curlNoise3D_scalar(p);
        else v = fbm3D(p, ch.octaves, ch.lacunarity, ch.gain);
    }
    
    return applyRemap(v, ch);
}

#endif
