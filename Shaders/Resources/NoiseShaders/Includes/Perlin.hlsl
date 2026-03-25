#pragma once
// ============================================================================
// Atlas.Noise - Perlin (Gradient) Noise
// ============================================================================

#ifndef ATLAS_NOISE_PERLIN_HLSL
#define ATLAS_NOISE_PERLIN_HLSL

#include "NoiseCommon.hlsl"

float perlinNoise2D(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float n00 = dot(grad2(i + float2(0, 0)), f - float2(0, 0));
    float n10 = dot(grad2(i + float2(1, 0)), f - float2(1, 0));
    float n01 = dot(grad2(i + float2(0, 1)), f - float2(0, 1));
    float n11 = dot(grad2(i + float2(1, 1)), f - float2(1, 1));
    
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float perlinNoise3D(float3 p) {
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

float perlinNoise2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float n00 = dot(grad2_p(i + float2(0, 0), period), f - float2(0, 0));
    float n10 = dot(grad2_p(i + float2(1, 0), period), f - float2(1, 0));
    float n01 = dot(grad2_p(i + float2(0, 1), period), f - float2(0, 1));
    float n11 = dot(grad2_p(i + float2(1, 1), period), f - float2(1, 1));
    
    return lerp(lerp(n00, n10, u.x), lerp(n01, n11, u.x), u.y);
}

float perlinNoise3D_p(float3 p, float3 period) {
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

float fbm2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += perlinNoise2D(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += perlinNoise3D(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += perlinNoise2D_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += perlinNoise3D_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float ridged2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(perlinNoise2D(p * freq))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(perlinNoise3D(p * freq))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(perlinNoise2D(p * freq)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(perlinNoise3D(p * freq)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(perlinNoise2D_p(p * freq, period))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(perlinNoise3D_p(p * freq, period))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(perlinNoise2D_p(p * freq, period)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(perlinNoise3D_p(p * freq, period)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float evalChannel2D(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        // Toroidal mapping for seamless tiling
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) {
            v = ridgedSeamless2D(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else if (ch.fbmType == FBM_BILLOWED) {
            v = billowedSeamless2D(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else if (ch.fbmType == FBM_NONE) {
            float4 p4 = toTorus2D(warpedUV, ch.frequency) + float4(offset.xy, offset.xy);
            v = perlinNoise4D(p4);
        } else {
            v = fbmSeamless2D_perlin(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        // Non-seamless: standard 2D noise
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) v = ridged2D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_BILLOWED) v = billowed2D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_NONE) v = perlinNoise2D(p);
        else v = fbm2D(p, ch.octaves, ch.lacunarity, ch.gain);
    }
    
    return applyRemap(v, ch);
}

float evalChannel3D(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        // 6D toroidal mapping for seamless 3D
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) {
            v = ridgedSeamless3D(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else if (ch.fbmType == FBM_BILLOWED) {
            v = billowedSeamless3D(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else if (ch.fbmType == FBM_NONE) {
            float3 p1, p2;
            toTorus3D(warpedUVW, ch.frequency, p1, p2);
            p1 += offset;
            p2 += offset;
            v = perlinNoise6D(p1, p2);
        } else {
            v = fbmSeamless3D_perlin(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) v = ridged3D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_BILLOWED) v = billowed3D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_NONE) v = perlinNoise3D(p);
        else v = fbm3D(p, ch.octaves, ch.lacunarity, ch.gain);
    }
    
    return applyRemap(v, ch);
}

#endif
