
using UnityEngine;

namespace Atlas.Noise.Runtime {

    /// <summary>
    /// Packs up to 4 source 2D textures into a single output texture.
    /// Per-channel source selection, remapping, and format control.
    /// Create via Assets > Create > Atlas > NoiseMap > Packer 2D.
    /// </summary>
    [CreateAssetMenu(fileName = "Packer2D", menuName = "Atlas/NoiseMap/Packer 2D")]
    public class Packer2DBaker : ScriptableObject {

        [Header("Resolution")]
        [SerializeField]
        private EResolution2D _width = EResolution2D._256;
        [SerializeField]
        private EResolution2D _height = EResolution2D._256;

        [Header("Channels")]
        public PackerChannel2D ChannelR = new();
        public PackerChannel2D ChannelG = new();
        public PackerChannel2D ChannelB = new();
        public PackerChannel2D ChannelA = new();

        [Header("Output Format")]
        [SerializeField]
        private EPackerOutputFormat _outputFormat = EPackerOutputFormat.Rgba8;

        [Header("Output (read-only)")]
        [SerializeField]
        private Texture2D _output;

        public int Width => (int)_width;
        public int Height => (int)_height;
        public EPackerOutputFormat OutputFormat => _outputFormat;
        public Texture2D Output => _output;

        public int ActiveChannelCount {
            get {
                int c = 0;
                if (ChannelR.HasSource) c++;
                if (ChannelG.HasSource) c++;
                if (ChannelB.HasSource) c++;
                if (ChannelA.HasSource) c++;
                return c;
            }
        }

        private PackerChannel ToDispatch(PackerChannel2D ch) => new() {
            Source = ch.Source,
            SourceChannel = (EPackerSourceChannel)(int)ch.Channel,
            RemapMode = (EPackerRemapMode)(int)ch.Remap,
            RemapInMin = ch.RemapInMin,
            RemapInMax = ch.RemapInMax,
            RemapOutMin = ch.RemapOutMin,
            RemapOutMax = ch.RemapOutMax,
            DefaultValue = ch.DefaultValue
        };

#if UNITY_EDITOR
        public void Bake() {
            if (ActiveChannelCount == 0) {
                Debug.LogError("[Packer2D] No source textures assigned.", this);
                return;
            }

            int w = Width, h = Height;
            var rt = new RenderTexture(w, h, 0, RenderTextureFormat.ARGBFloat) {
                enableRandomWrite = true
            };
            rt.Create();

            PackerDispatch.Pack2D(rt, new Vector2Int(w, h),
                ToDispatch(ChannelR), ToDispatch(ChannelG),
                ToDispatch(ChannelB), ToDispatch(ChannelA));

            // Read back
            var readTex = new Texture2D(w, h, TextureFormat.RGBAFloat, false);
            RenderTexture.active = rt;
            readTex.ReadPixels(new Rect(0, 0, w, h), 0, 0);
            readTex.Apply();
            RenderTexture.active = null;
            rt.Release();
            Object.DestroyImmediate(rt);

            // Convert to output format
            var outputFormat = PackerFormatUtility.ToTextureFormat(_outputFormat);
            var finalTex = new Texture2D(w, h, outputFormat, false) {
                filterMode = FilterMode.Bilinear,
                wrapMode = TextureWrapMode.Clamp
            };
            finalTex.SetPixels(readTex.GetPixels());
            finalTex.Apply();
            Object.DestroyImmediate(readTex);

            _output = BakerUtility.ReplaceSubAsset(this, _output, finalTex, $"{name}_Packed");
            UnityEditor.EditorUtility.SetDirty(this);
            UnityEditor.AssetDatabase.SaveAssets();

            Debug.Log($"[Packer2D] Packed {ActiveChannelCount} channels -> {w}x{h} {_outputFormat}.", this);
        }

        public void Export(EExportFormat format) =>
            BakerUtility.ExportTexture2D(_output, $"{name}_Packed", format);
#endif
    }

}
