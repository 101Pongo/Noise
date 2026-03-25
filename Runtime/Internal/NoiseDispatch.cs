using UnityEngine;

namespace Atlas.Noise.Runtime.Internal {

    /// <summary>
    /// Stateless GPU dispatch for procedural noise generation.
    /// Wraps all noise types across 2D, 3D, and Cube targets.
    /// 3D noise is baked slice-by-slice to avoid RWTexture3D limitations.
    /// Not intended for direct consumer use — called by noise baker SOs.
    /// </summary>
    internal static class NoiseDispatch {
        private static readonly string[] _typeNames = {
            "Simplex", "Perlin", "Value",
            "WorleyF1", "WorleyF2", "WorleyF2F1",
            "VoronoiCellID", "Curl", "Swiss"
        };

        private static readonly string[] _dimSuffixes = { "2D", "3D", "Cube" };

        private static ComputeShader LoadNoiseShader(ENoiseType type, ENoiseDimension dim) {
            string name = $"{_typeNames[(int)type]}{_dimSuffixes[(int)dim]}";
            return NoiseHelper.LoadShader(name);
        }

        internal static Texture3D Bake3D(
            ENoiseType type,
            Vector3Int resolution,
            NoiseChannelGpu[] channels,
            int seed = 0,
            bool seamless = true) {

            var cs = LoadNoiseShader(type, ENoiseDimension._3D);
            if (cs == null) return null;

            int kernel = cs.FindKernel("CSMain");
            int channelCount = Mathf.Min(channels.Length, 4);

            var padded = new NoiseChannelGpu[4];
            for (int i = 0; i < 4; i++)
                padded[i] = i < channelCount ? channels[i] : NoiseChannelGpu.Default;

            using var buffer = new GraphicsBuffer(
                GraphicsBuffer.Target.Structured, 4, NoiseChannelGpu.STRIDE);
            buffer.SetData(padded);

            var rt = new RenderTexture(resolution.x, resolution.y, 0, RenderTextureFormat.ARGBFloat) {
                enableRandomWrite = true
            };
            rt.Create();

            var slice = new Texture2D(resolution.x, resolution.y, TextureFormat.RGBAFloat, false);
            var colors = new Color[resolution.x * resolution.y * resolution.z];

            cs.SetInt("_Width", resolution.x);
            cs.SetInt("_Height", resolution.y);
            cs.SetInt("_Depth", resolution.z);
            cs.SetInt("_ChannelCount", channelCount);
            cs.SetInt("_Seamless", seamless ? 1 : 0);
            cs.SetInt("_Seed", seed);
            cs.SetBuffer(kernel, "_Channels", buffer);

            int gx = Mathf.CeilToInt(resolution.x / 8f);
            int gy = Mathf.CeilToInt(resolution.y / 8f);

            for (int z = 0; z < resolution.z; z++) {
                cs.SetInt("_Slice", z);
                cs.SetTexture(kernel, "_Result", rt);
                cs.Dispatch(kernel, gx, gy, 1);

                RenderTexture.active = rt;
                slice.ReadPixels(new Rect(0, 0, resolution.x, resolution.y), 0, 0);
                slice.Apply();
                RenderTexture.active = null;

                var sliceColors = slice.GetPixels();
                System.Array.Copy(sliceColors, 0, colors, z * resolution.x * resolution.y, sliceColors.Length);
            }

            var texture = new Texture3D(resolution.x, resolution.y, resolution.z, TextureFormat.RGBAFloat, false) {
                wrapMode = seamless ? TextureWrapMode.Repeat : TextureWrapMode.Clamp,
                filterMode = FilterMode.Trilinear
            };
            texture.SetPixels(colors);
            texture.Apply(false, false);

            Object.DestroyImmediate(slice);
            rt.Release();
            Object.DestroyImmediate(rt);

            return texture;
        }

        internal static Texture2D Bake2D(
            ENoiseType type,
            Vector2Int resolution,
            NoiseChannelGpu[] channels,
            int seed = 0,
            bool seamless = true) {

            var cs = LoadNoiseShader(type, ENoiseDimension._2D);
            if (cs == null) return null;

            int kernel = cs.FindKernel("CSMain");
            int channelCount = Mathf.Min(channels.Length, 4);

            var padded = new NoiseChannelGpu[4];
            for (int i = 0; i < 4; i++)
                padded[i] = i < channelCount ? channels[i] : NoiseChannelGpu.Default;

            using var buffer = new GraphicsBuffer(
                GraphicsBuffer.Target.Structured, 4, NoiseChannelGpu.STRIDE);
            buffer.SetData(padded);

            var rt = new RenderTexture(resolution.x, resolution.y, 0, RenderTextureFormat.ARGBFloat) {
                enableRandomWrite = true
            };
            rt.Create();

            cs.SetInt("_Width", resolution.x);
            cs.SetInt("_Height", resolution.y);
            cs.SetInt("_Depth", 1);
            cs.SetInt("_Slice", 0);
            cs.SetInt("_ChannelCount", channelCount);
            cs.SetInt("_Seamless", seamless ? 1 : 0);
            cs.SetInt("_Seed", seed);
            cs.SetBuffer(kernel, "_Channels", buffer);
            cs.SetTexture(kernel, "_Result", rt);

            cs.Dispatch(kernel, Mathf.CeilToInt(resolution.x / 8f), Mathf.CeilToInt(resolution.y / 8f), 1);

            var texture = new Texture2D(resolution.x, resolution.y, TextureFormat.RGBAFloat, false) {
                wrapMode = seamless ? TextureWrapMode.Repeat : TextureWrapMode.Clamp,
                filterMode = FilterMode.Bilinear
            };

            RenderTexture.active = rt;
            texture.ReadPixels(new Rect(0, 0, resolution.x, resolution.y), 0, 0);
            texture.Apply();
            RenderTexture.active = null;

            rt.Release();
            Object.DestroyImmediate(rt);

            return texture;
        }

        internal static Cubemap BakeCube(
            ENoiseType type,
            int resolution,
            NoiseChannelGpu[] channels,
            int seed = 0,
            bool seamless = true) {

            var cs = LoadNoiseShader(type, ENoiseDimension.Cube);
            if (cs == null) return null;

            int kernel = cs.FindKernel("CSMain");
            int channelCount = Mathf.Min(channels.Length, 4);

            var padded = new NoiseChannelGpu[4];
            for (int i = 0; i < 4; i++)
                padded[i] = i < channelCount ? channels[i] : NoiseChannelGpu.Default;

            using var buffer = new GraphicsBuffer(
                GraphicsBuffer.Target.Structured, 4, NoiseChannelGpu.STRIDE);
            buffer.SetData(padded);

            var rt = new RenderTexture(resolution, resolution, 0, RenderTextureFormat.ARGBFloat) {
                enableRandomWrite = true
            };
            rt.Create();

            var cubemap = new Cubemap(resolution, TextureFormat.RGBAFloat, false);
            var readTex = new Texture2D(resolution, resolution, TextureFormat.RGBAFloat, false);

            cs.SetInt("_Size", resolution);
            cs.SetInt("_ChannelCount", channelCount);
            cs.SetInt("_Seamless", seamless ? 1 : 0);
            cs.SetInt("_Seed", seed);
            cs.SetBuffer(kernel, "_Channels", buffer);

            int groups = Mathf.CeilToInt(resolution / 8f);

            for (int face = 0; face < 6; face++) {
                cs.SetInt("_Face", face);
                cs.SetTexture(kernel, "_Result", rt);
                cs.Dispatch(kernel, groups, groups, 1);

                RenderTexture.active = rt;
                readTex.ReadPixels(new Rect(0, 0, resolution, resolution), 0, 0);
                readTex.Apply();
                RenderTexture.active = null;

                cubemap.SetPixels(readTex.GetPixels(), (CubemapFace)face);
            }

            cubemap.Apply(false, false);

            Object.DestroyImmediate(readTex);
            rt.Release();
            Object.DestroyImmediate(rt);

            return cubemap;
        }
    }

}
