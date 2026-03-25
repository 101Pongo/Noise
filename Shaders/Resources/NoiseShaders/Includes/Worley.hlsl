#pragma once
// ============================================================================
// Atlas.Noise - Worley (Cellular) Noise
// ============================================================================

#ifndef ATLAS_NOISE_WORLEY_HLSL
#define ATLAS_NOISE_WORLEY_HLSL

#include "NoiseCommon.hlsl"

float2 worleyNoise2D(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    
    float d1 = 8.0, d2 = 8.0;
    
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbor = float2(x, y);
            float2 cellPt = hash22(i + neighbor);
            float2 diff = neighbor + cellPt - f;
            float d = dot(diff, diff);
            if (d < d1) { d2 = d1; d1 = d; }
            else if (d < d2) { d2 = d; }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

float2 worleyNoise3D(float3 p) {
    float3 i = floor(p);
    float3 f = frac(p);
    
    float d1 = 8.0, d2 = 8.0;
    
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                float3 neighbor = float3(x, y, z);
                float3 cellPt = hash33(i + neighbor);
                float3 diff = neighbor + cellPt - f;
                float d = dot(diff, diff);
                if (d < d1) { d2 = d1; d1 = d; }
                else if (d < d2) { d2 = d; }
            }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

float2 worleyNoise2D_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    
    float d1 = 8.0, d2 = 8.0;
    
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbor = float2(x, y);
            float2 cellPt = hash22_p(i + neighbor, period);
            float2 diff = neighbor + cellPt - f;
            float d = dot(diff, diff);
            if (d < d1) { d2 = d1; d1 = d; }
            else if (d < d2) { d2 = d; }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

float2 worleyNoise3D_p(float3 p, float3 period) {
    float3 i = floor(p);
    float3 f = frac(p);
    
    float d1 = 8.0, d2 = 8.0;
    
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                float3 neighbor = float3(x, y, z);
                float3 cellPt = hash33_p(i + neighbor, period);
                float3 diff = neighbor + cellPt - f;
                float d = dot(diff, diff);
                if (d < d1) { d2 = d1; d1 = d; }
                else if (d < d2) { d2 = d; }
            }
        }
    }
    
    return float2(sqrt(d1), sqrt(d2));
}

// Worley with optional FBM
float evalChannel2D_F1(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless2D_F1(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless2D_F1(warpedUV, offset, ch.frequency);
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                sum += worleyNoise2D(p * freq).x * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            v = worleyNoise2D(p).x;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel3D_F1(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless3D_F1(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless3D_F1(warpedUVW, offset, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                sum += worleyNoise3D(p * freq).x * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            v = worleyNoise3D(p).x;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel2D_F2(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless2D_F2(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless2D_F2(warpedUV, offset, ch.frequency);
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                sum += worleyNoise2D(p * freq).y * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            v = worleyNoise2D(p).y;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel3D_F2(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless3D_F2(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless3D_F2(warpedUVW, offset, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                sum += worleyNoise3D(p * freq).y * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            v = worleyNoise3D(p).y;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel2D_F2F1(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless2D_F2F1(warpedUV, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless2D_F2F1(warpedUV, offset, ch.frequency);
        }
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                float2 w = worleyNoise2D(p * freq);
                sum += (w.y - w.x) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            float2 w = worleyNoise2D(p);
            v = w.y - w.x;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel3D_F2F1(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            v = worleyFbmSeamless3D_F2F1(warpedUVW, offset, ch.octaves, ch.lacunarity, ch.gain, ch.frequency);
        } else {
            v = worleySeamless3D_F2F1(warpedUVW, offset, ch.frequency);
        }
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        if (ch.fbmType != FBM_NONE && ch.octaves > 1) {
            float sum = 0, amp = 1, maxAmp = 0, freq = 1;
            for (int i = 0; i < ch.octaves; i++) {
                float2 w = worleyNoise3D(p * freq);
                sum += (w.y - w.x) * amp;
                maxAmp += amp; amp *= ch.gain; freq *= ch.lacunarity;
            }
            v = sum / maxAmp;
        } else {
            float2 w = worleyNoise3D(p);
            v = w.y - w.x;
        }
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

// Voronoi Cell ID - returns cell hash for masking/coloring
float3 voronoi2D_full(float2 p) {
    float2 i = floor(p);
    float2 f = frac(p);
    
    float d1 = 8.0;
    float2 cellId = float2(0, 0);
    
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbor = float2(x, y);
            float2 cellPt = hash22(i + neighbor);
            float2 diff = neighbor + cellPt - f;
            float d = dot(diff, diff);
            if (d < d1) { d1 = d; cellId = i + neighbor; }
        }
    }
    
    return float3(sqrt(d1), hash12(cellId), hash12(cellId + 100));
}

float3 voronoi3D_full(float3 p) {
    float3 i = floor(p);
    float3 f = frac(p);
    
    float d1 = 8.0;
    float3 cellId = float3(0, 0, 0);
    
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                float3 neighbor = float3(x, y, z);
                float3 cellPt = hash33(i + neighbor);
                float3 diff = neighbor + cellPt - f;
                float d = dot(diff, diff);
                if (d < d1) { d1 = d; cellId = i + neighbor; }
            }
        }
    }
    
    return float3(sqrt(d1), hash13(cellId), hash13(cellId + 100));
}

float3 voronoi2D_full_p(float2 p, float2 period) {
    float2 i = floor(p);
    float2 f = frac(p);
    
    float d1 = 8.0;
    float2 cellId = float2(0, 0);
    
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbor = float2(x, y);
            float2 cellPt = hash22_p(i + neighbor, period);
            float2 diff = neighbor + cellPt - f;
            float d = dot(diff, diff);
            if (d < d1) { d1 = d; cellId = i + neighbor; }
        }
    }
    
    return float3(sqrt(d1), hash12_p(cellId, period), hash12_p(cellId + 100, period));
}

float3 voronoi3D_full_p(float3 p, float3 period) {
    float3 i = floor(p);
    float3 f = frac(p);
    
    float d1 = 8.0;
    float3 cellId = float3(0, 0, 0);
    
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                float3 neighbor = float3(x, y, z);
                float3 cellPt = hash33_p(i + neighbor, period);
                float3 diff = neighbor + cellPt - f;
                float d = dot(diff, diff);
                if (d < d1) { d1 = d; cellId = i + neighbor; }
            }
        }
    }
    
    return float3(sqrt(d1), hash13_p(cellId, period), hash13_p(cellId + 100, period));
}

float evalChannel2D_CellID(ChannelData ch, float2 uv, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, 0);
    float v;
    
    if (seamless) {
        float2 warpedUV = uv;
        if (ch.domainWarp) {
            warpedUV = domainWarpSeamless2D(uv, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        v = voronoiSeamless2D_CellID(warpedUV, offset, ch.frequency);
    } else {
        float2 p = (uv + ch.offset.xy) * ch.frequency + float2(seed * 17.3, seed * 31.7);
        if (ch.domainWarp) {
            p = domainWarp2D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        v = voronoi2D_full(p).y;
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

float evalChannel3D_CellID(ChannelData ch, float3 uvw, int seed, bool seamless) {
    float3 offset = ch.offset + float3(seed * 17.3, seed * 31.7, seed * 47.1);
    float v;
    
    if (seamless) {
        float3 warpedUVW = uvw;
        if (ch.domainWarp) {
            warpedUVW = domainWarpSeamless3D(uvw, offset, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        v = voronoiSeamless3D_CellID(warpedUVW, offset, ch.frequency);
    } else {
        float3 p = (uvw + ch.offset) * ch.frequency + float3(seed * 17.3, seed * 31.7, seed * 47.1);
        if (ch.domainWarp) {
            p = domainWarp3D(p, ch.warpFrequency, ch.warpStrength, ch.warpOctaves);
        }
        v = voronoi3D_full(p).y;
    }
    return applyRemap(v * 2.0 - 1.0, ch);
}

#endif
