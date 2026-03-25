#pragma once
// ============================================================================
// Atlas.Noise - Value Noise
// ============================================================================

#ifndef ATLAS_NOISE_VALUE_HLSL
#define ATLAS_NOISE_VALUE_HLSL

#include "NoiseCommon.hlsl"

float valueNoise2D(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float a = hash12(i + float2(0, 0));
    float b = hash12(i + float2(1, 0));
    float c = hash12(i + float2(0, 1));
    float d = hash12(i + float2(1, 1));
    
    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y) * 2.0 - 1.0;
}

float valueNoise3D(float3 p) {
    float3 i = floor(p);
    float3 f = frac(p);
    float3 u = f * f * (3.0 - 2.0 * f);
    
    float a = hash13(i + float3(0,0,0));
    float b = hash13(i + float3(1,0,0));
    float c = hash13(i + float3(0,1,0));
    float d = hash13(i + float3(1,1,0));
    float e = hash13(i + float3(0,0,1));
    float f1 = hash13(i + float3(1,0,1));
    float g = hash13(i + float3(0,1,1));
    float h = hash13(i + float3(1,1,1));
    
    float x0 = lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
    float x1 = lerp(lerp(e, f1, u.x), lerp(g, h, u.x), u.y);
    
    return lerp(x0, x1, u.z) * 2.0 - 1.0;
}

float valueNoise2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    
    float a = hash12_p(i + float2(0, 0), period);
    float b = hash12_p(i + float2(1, 0), period);
    float c = hash12_p(i + float2(0, 1), period);
    float d = hash12_p(i + float2(1, 1), period);
    
    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y) * 2.0 - 1.0;
}

float valueNoise3D_p(float3 p, float3 period) {
    float3 i = floor(p);
    float3 f = frac(p);
    float3 u = f * f * (3.0 - 2.0 * f);
    
    float a = hash13_p(i + float3(0,0,0), period);
    float b = hash13_p(i + float3(1,0,0), period);
    float c = hash13_p(i + float3(0,1,0), period);
    float d = hash13_p(i + float3(1,1,0), period);
    float e = hash13_p(i + float3(0,0,1), period);
    float f1 = hash13_p(i + float3(1,0,1), period);
    float g = hash13_p(i + float3(0,1,1), period);
    float h = hash13_p(i + float3(1,1,1), period);
    
    float x0 = lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
    float x1 = lerp(lerp(e, f1, u.x), lerp(g, h, u.x), u.y);
    
    return lerp(x0, x1, u.z) * 2.0 - 1.0;
}

float fbm2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += valueNoise2D(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += valueNoise3D(p * freq) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += valueNoise2D_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float fbm3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += valueNoise3D_p(p * freq, period) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp;
}

float ridged2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(valueNoise2D(p * freq))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(valueNoise3D(p * freq))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed2D(float2 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(valueNoise2D(p * freq)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed3D(float3 p, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(valueNoise3D(p * freq)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(valueNoise2D_p(p * freq, period))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float ridged3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += (1.0 - abs(valueNoise3D_p(p * freq, period))) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed2D_p(float2 p, float2 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(valueNoise2D_p(p * freq, period)) * amp;
        maxAmp += amp; amp *= gain; freq *= lac;
    }
    return sum / maxAmp * 2.0 - 1.0;
}

float billowed3D_p(float3 p, float3 period, int octaves, float lac, float gain) {
    float sum = 0, amp = 1, maxAmp = 0, freq = 1;
    for (int i = 0; i < octaves; i++) {
        sum += abs(valueNoise3D_p(p * freq, period)) * amp;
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
        
        // Value noise uses same FBM structure but with valueNoise4D
        if (ch.fbmType == FBM_RIDGED) {
            // Ridged value noise
            float sum = 0, amp = 1, maxAmp = 0, freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float4 p4 = toTorus2D(warpedUV, freq) + float4(offset.xy, offset.xy);
                sum += (1.0 - abs(valueNoise4D(p4))) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp * 2.0 - 1.0;
        } else if (ch.fbmType == FBM_BILLOWED) {
            float sum = 0, amp = 1, maxAmp = 0, freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float4 p4 = toTorus2D(warpedUV, freq) + float4(offset.xy, offset.xy);
                sum += abs(valueNoise4D(p4)) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp * 2.0 - 1.0;
        } else if (ch.fbmType == FBM_NONE) {
            float4 p4 = toTorus2D(warpedUV, ch.frequency) + float4(offset.xy, offset.xy);
            v = valueNoise4D(p4);
        } else {
            v = fbmSeamless2D_value(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) v = ridged2D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_BILLOWED) v = billowed2D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_NONE) v = valueNoise2D(p);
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
        
        if (ch.fbmType == FBM_RIDGED) {
            float sum = 0, amp = 1, maxAmp = 0, freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float3 p1, p2;
                toTorus3D(warpedUVW, freq, p1, p2);
                p1 += offset; p2 += offset;
                sum += (1.0 - abs(valueNoise6D(p1, p2))) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp * 2.0 - 1.0;
        } else if (ch.fbmType == FBM_BILLOWED) {
            float sum = 0, amp = 1, maxAmp = 0, freq = ch.frequency;
            for (int i = 0; i < ch.octaves; i++) {
                float3 p1, p2;
                toTorus3D(warpedUVW, freq, p1, p2);
                p1 += offset; p2 += offset;
                sum += abs(valueNoise6D(p1, p2)) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp * 2.0 - 1.0;
        } else if (ch.fbmType == FBM_NONE) {
            float3 p1, p2;
            toTorus3D(warpedUVW, ch.frequency, p1, p2);
            p1 += offset; p2 += offset;
            v = valueNoise6D(p1, p2);
        } else {
            v = fbmSeamless3D_value(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        
        if (ch.fbmType == FBM_RIDGED) v = ridged3D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_BILLOWED) v = billowed3D(p, ch.octaves, ch.lacunarity, ch.gain);
        else if (ch.fbmType == FBM_NONE) v = valueNoise3D(p);
        else v = fbm3D(p, ch.octaves, ch.lacunarity, ch.gain);
    }
    
    return applyRemap(v, ch);
}

#endif
