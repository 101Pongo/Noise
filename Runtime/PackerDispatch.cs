using Atlas.Noise.Runtime.Internal;
using UnityEngine;

namespace Atlas.Noise.Runtime {

    public enum EPackerSourceChannel { R = 0, G = 1, B = 2, A = 3, Luminance = 4 }
    public enum EPackerRemapMode { None = 0, Invert = 1, Custom = 2 }

    /// <summary>
    /// Per-channel packing configuration.
    /// </summary>
    public struct PackerChannel {
        public Texture Source;
        public EPackerSourceChannel SourceChannel;
        public EPackerRemapMode RemapMode;
        public float RemapInMin, RemapInMax, RemapOutMin, RemapOutMax;
        public float DefaultValue;

        public static PackerChannel Unused(float defaultValue = 0f) => new() {
            DefaultValue = defaultValue
        };
    }

    /// <summary>
    /// Stateless dispatch for texture channel packing.
    /// Combines up to 4 source textures into a single packed output.
    /// Supports per-channel source selection, inversion, and custom remapping.
    /// Works for both 2D and 3D textures.
    /// </summary>
    public static class PackerDispatch {
        private static ComputeShader _shader2D;
        private static ComputeShader _shader3D;
        private static ComputeShader Shader2D => _shader2D ??= NoiseHelper.LoadShader("Pack2D");
        private static ComputeShader Shader3D => _shader3D ??= NoiseHelper.LoadShader("Pack3D");

        // 1x1 dummy textures for unbound slots.
        private static Texture2D _dummy2D;
        private static Texture3D _dummy3D;
        private static Texture2D Dummy2D => _dummy2D != null ? _dummy2D : (_dummy2D = new Texture2D(1, 1));

        private static Texture3D Dummy3D {
            get {
                if (_dummy3D != null) return _dummy3D;
                _dummy3D = new Texture3D(1, 1, 1, TextureFormat.RGBA32, false);
                _dummy3D.SetPixels(new[] { Color.black });
                _dummy3D.Apply();
                return _dummy3D;
            }
        }

        /// <summary>
        /// Pack channels into a 2D RenderTexture.
        /// </summary>
        /// <param name="target">Output RWTexture2D. Caller creates and owns this.</param>
        /// <param name="resolution">Output resolution.</param>
        /// <param name="r">Red channel config.</param>
        /// <param name="g">Green channel config.</param>
        /// <param name="b">Blue channel config.</param>
        /// <param name="a">Alpha channel config.</param>
        public static void Pack2D(
            RenderTexture target,
            Vector2Int resolution,
            PackerChannel r, PackerChannel g, PackerChannel b, PackerChannel a) {

            var cs = Shader2D;
            if (cs == null) return;

            int kernel = cs.FindKernel("CSPack");
            cs.SetInts("_Resolution", resolution.x, resolution.y);
            cs.SetVector("_Defaults", new Vector4(r.DefaultValue, g.DefaultValue, b.DefaultValue, a.DefaultValue));

            SetChannel2D(cs, kernel, "R", r);
            SetChannel2D(cs, kernel, "G", g);
            SetChannel2D(cs, kernel, "B", b);
            SetChannel2D(cs, kernel, "A", a);

            cs.SetTexture(kernel, "_Result", target);
            cs.Dispatch(kernel, Mathf.CeilToInt(resolution.x / 8f), Mathf.CeilToInt(resolution.y / 8f), 1);
        }

        /// <summary>
        /// Pack channels into a 3D RenderTexture.
        /// </summary>
        public static void Pack3D(
            RenderTexture target,
            Vector3Int resolution,
            PackerChannel r, PackerChannel g, PackerChannel b, PackerChannel a) {

            var cs = Shader3D;
            if (cs == null) return;

            int kernel = cs.FindKernel("CSPack");
            cs.SetInts("_Resolution", resolution.x, resolution.y, resolution.z);
            cs.SetVector("_Defaults", new Vector4(r.DefaultValue, g.DefaultValue, b.DefaultValue, a.DefaultValue));

            SetChannel3D(cs, kernel, "R", r);
            SetChannel3D(cs, kernel, "G", g);
            SetChannel3D(cs, kernel, "B", b);
            SetChannel3D(cs, kernel, "A", a);

            cs.SetTexture(kernel, "_Result", target);
            cs.Dispatch(kernel,
                Mathf.CeilToInt(resolution.x / 4f),
                Mathf.CeilToInt(resolution.y / 4f),
                Mathf.CeilToInt(resolution.z / 4f));
        }

        private static void SetChannel2D(ComputeShader cs, int kernel, string ch, PackerChannel config) {
            var src = config.Source as Texture2D;
            bool hasSource = src != null;
            cs.SetTexture(kernel, $"_Source{ch}", hasSource ? src : Dummy2D);
            cs.SetInts($"_SourceRes{ch}", hasSource ? src.width : 1, hasSource ? src.height : 1);
            cs.SetInts($"_Channel{ch}", (int)config.SourceChannel, (int)config.RemapMode, hasSource ? 1 : 0);
            cs.SetVector($"_Remap{ch}", new Vector4(
                config.RemapInMin, config.RemapInMax, config.RemapOutMin, config.RemapOutMax));
        }

        private static void SetChannel3D(ComputeShader cs, int kernel, string ch, PackerChannel config) {
            var src = config.Source as Texture3D;
            bool hasSource = src != null;
            cs.SetTexture(kernel, $"_Source{ch}", hasSource ? src : Dummy3D);
            cs.SetInts($"_SourceRes{ch}", hasSource ? src.width : 1, hasSource ? src.height : 1, hasSource ? src.depth : 1);
            cs.SetInts($"_Channel{ch}", (int)config.SourceChannel, (int)config.RemapMode, hasSource ? 1 : 0);
            cs.SetVector($"_Remap{ch}", new Vector4(
                config.RemapInMin, config.RemapInMax, config.RemapOutMin, config.RemapOutMax));
        }
    }

}
