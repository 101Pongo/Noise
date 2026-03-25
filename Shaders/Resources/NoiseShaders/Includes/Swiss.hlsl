#pragma once
// ============================================================================
// Atlas.Noise - Swiss Turbulence (erosion-like patterns)
// ============================================================================

#ifndef ATLAS_NOISE_SWISS_HLSL
#define ATLAS_NOISE_SWISS_HLSL

#include "NoiseCommon.hlsl"

// Base gradient noise for Swiss
float gradNoise2D(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float n00 = dot(grad2(i + float2(0, 0)), f - float2(0, 0));
    float n10 = dot(grad2(i + float2(1, 0)), f - float2(1, 0));
    float n01 = dot(grad2(i + float2(0, 1)), f - float2(0, 1));
    float n11 = dot(grad2(i + float2(1, 1)), f - float2(1, 1));
    
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float gradNoise3D(float3 p) {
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

// Periodic versions
float gradNoise2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float n00 = dot(grad2_p(i + float2(0, 0), period), f - float2(0, 0));
    float n10 = dot(grad2_p(i + float2(1, 0), period), f - float2(1, 0));
    float n01 = dot(grad2_p(i + float2(0, 1), period), f - float2(0, 1));
    float n11 = dot(grad2_p(i + float2(1, 1), period), f - float2(1, 1));
    
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float gradNoise3D_p(float3 p, float3 period) {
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

// Gradient derivatives for warp
float2 gradNoise2D_deriv(float2 p) {
    float eps = 0.001;
    float dx = (gradNoise2D(p + float2(eps, 0)) - gradNoise2D(p - float2(eps, 0))) / (2.0 * eps);
    float dy = (gradNoise2D(p + float2(0, eps)) - gradNoise2D(p - float2(0, eps))) / (2.0 * eps);
    return float2(dx, dy);
}

float3 gradNoise3D_deriv(float3 p) {
    float eps = 0.001;
    float dx = (gradNoise3D(p + float3(eps,0,0)) - gradNoise3D(p - float3(eps,0,0))) / (2.0 * eps);
    float dy = (gradNoise3D(p + float3(0,eps,0)) - gradNoise3D(p - float3(0,eps,0))) / (2.0 * eps);
    float dz = (gradNoise3D(p + float3(0,0,eps)) - gradNoise3D(p - float3(0,0,eps))) / (2.0 * eps);
    return float3(dx, dy, dz);
}

float2 gradNoise2D_deriv_p(float2 p, float2 period) {
    float eps = 0.001;
    float dx = (gradNoise2D_p(p + float2(eps, 0), period) - gradNoise2D_p(p - float2(eps, 0), period)) / (2.0 * eps);
    float dy = (gradNoise2D_p(p + float2(0, eps), period) - gradNoise2D_p(p - float2(0, eps), period)) / (2.0 * eps);
    return float2(dx, dy);
}

float3 gradNoise3D_deriv_p(float3 p, float3 period) {
    float eps = 0.001;
    float dx = (gradNoise3D_p(p + float3(eps,0,0), period) - gradNoise3D_p(p - float3(eps,0,0), period)) / (2.0 * eps);
    float dy = (gradNoise3D_p(p + float3(0,eps,0), period) - gradNoise3D_p(p - float3(0,eps,0), period)) / (2.0 * eps);
    float dz = (gradNoise3D_p(p + float3(0,0,eps), period) - gradNoise3D_p(p - float3(0,0,eps), period)) / (2.0 * eps);
    return float3(dx, dy, dz);
}

// Swiss turbulence - derivative feedback creates erosion-like patterns
float swissNoise2D(float2 p, int octaves, float lac, float gain, float warp) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float maxAmp = 0.0;
    float2 dsum = float2(0, 0);
    
    for (int i = 0; i < octaves; i++) {
        float2 pp = p * freq + warp * dsum;
        float n = gradNoise2D(pp);
        float2 d = gradNoise2D_deriv(pp);
        
        sum += amp * (1.0 - abs(n));
        dsum += amp * d * -n;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    
    return sum / maxAmp * 2.0 - 1.0;
}

float swissNoise3D(float3 p, int octaves, float lac, float gain, float warp) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float maxAmp = 0.0;
    float3 dsum = float3(0, 0, 0);
    
    for (int i = 0; i < octaves; i++) {
        float3 pp = p * freq + warp * dsum;
        float n = gradNoise3D(pp);
        float3 d = gradNoise3D_deriv(pp);
        
        sum += amp * (1.0 - abs(n));
        dsum += amp * d * -n;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    
    return sum / maxAmp * 2.0 - 1.0;
}

// Single octave Swiss (just gradient noise with ridged abs)
float swissNoise2D_single(float2 p) {
    return 1.0 - abs(gradNoise2D(p));
}

float swissNoise3D_single(float3 p) {
    return 1.0 - abs(gradNoise3D(p));
}

float swissNoise2D_single_p(float2 p, float2 period) {
    return 1.0 - abs(gradNoise2D_p(p, period));
}

float swissNoise3D_single_p(float3 p, float3 period) {
    return 1.0 - abs(gradNoise3D_p(p, period));
}

// Periodic Swiss turbulence
float swissNoise2D_p(float2 p, float2 period, int octaves, float lac, float gain, float warp) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float maxAmp = 0.0;
    float2 dsum = float2(0, 0);
    
    for (int i = 0; i < octaves; i++) {
        float2 pp = p * freq + warp * dsum;
        float n = gradNoise2D_p(pp, period);
        float2 d = gradNoise2D_deriv_p(pp, period);
        
        sum += amp * (1.0 - abs(n));
        dsum += amp * d * -n;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    
    return sum / maxAmp * 2.0 - 1.0;
}

float swissNoise3D_p(float3 p, float3 period, int octaves, float lac, float gain, float warp) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float maxAmp = 0.0;
    float3 dsum = float3(0, 0, 0);
    
    for (int i = 0; i < octaves; i++) {
        float3 pp = p * freq + warp * dsum;
        float n = gradNoise3D_p(pp, period);
        float3 d = gradNoise3D_deriv_p(pp, period);
        
        sum += amp * (1.0 - abs(n));
        dsum += amp * d * -n;
        maxAmp += amp;
        amp *= gain;
        freq *= lac;
    }
    
    return sum / maxAmp * 2.0 - 1.0;
}

float evalChannel2D(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        // Swiss is essentially ridged noise with derivative feedback
        // For seamless, use ridged 4D Perlin as approximation
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_NONE) {
            float4 p4 = toTorus2D(warpedUV, ch.frequency) + float4(offset.xy, offset.xy);
            v = (1.0 - abs(perlinNoise4D(p4))) * 2.0 - 1.0;
        } else {
            v = ridgedSeamless2D(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        float warp = 0.4;
        if (ch.fbmType == FBM_NONE) v = swissNoise2D_single(p) * 2.0 - 1.0;
        else v = swissNoise2D(p, ch.octaves, ch.lacunarity, ch.gain, warp);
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
        
        // Use ridged 6D Perlin as Swiss approximation for seamless
        if (ch.fbmType == FBM_NONE) {
            float3 p1, p2;
            toTorus3D(warpedUVW, ch.frequency, p1, p2);
            p1 += offset; p2 += offset;
            v = (1.0 - abs(perlinNoise6D(p1, p2))) * 2.0 - 1.0;
        } else {
            v = ridgedSeamless3D(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        float warp = 0.4;
        if (ch.fbmType == FBM_NONE) v = swissNoise3D_single(p) * 2.0 - 1.0;
        else v = swissNoise3D(p, ch.octaves, ch.lacunarity, ch.gain, warp);
    }
    
    return applyRemap(v, ch);
}

#endif
