
using UnityEngine;
using UnityEngine.Rendering;

namespace Atlas.Noise.Runtime {

    /// <summary>
    /// Packs up to 4 source 3D textures into a single output texture.
    /// Per-channel source selection, remapping, and format control.
    /// Create via Assets > Create > Atlas > NoiseMap > Packer 3D.
    /// </summary>
    [CreateAssetMenu(fileName = "Packer3D", menuName = "Atlas/NoiseMap/Packer 3D")]
    public class Packer3DBaker : ScriptableObject {

        [Header("Resolution")]
        [SerializeField]
        private EResolution2D _resolution = EResolution2D._64;

        [Header("Channels")]
        public PackerChannel3D ChannelR = new();
        public PackerChannel3D ChannelG = new();
        public PackerChannel3D ChannelB = new();
        public PackerChannel3D ChannelA = new();

        [Header("Output Format")]
        [SerializeField]
        private EPackerOutputFormat _outputFormat = EPackerOutputFormat.Rgba8;

        [Header("Output (read-only)")]
        [SerializeField]
        private Texture3D _output;

        public int Resolution => (int)_resolution;
        public Vector3Int ResolutionVec => new(Resolution, Resolution, Resolution);
        public EPackerOutputFormat OutputFormat => _outputFormat;
        public Texture3D Output => _output;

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

        private PackerChannel ToDispatch(PackerChannel3D ch) => new() {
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
                Debug.LogError("[Packer3D] No source textures assigned.", this);
                return;
            }

            int res = Resolution;
            var rt = new RenderTexture(res, res, 0, RenderTextureFormat.ARGBFloat) {
                dimension = TextureDimension.Tex3D,
                volumeDepth = res,
                enableRandomWrite = true
            };
            rt.Create();

            PackerDispatch.Pack3D(rt, new Vector3Int(res, res, res),
                ToDispatch(ChannelR), ToDispatch(ChannelG),
                ToDispatch(ChannelB), ToDispatch(ChannelA));

            // Read back slice by slice
            var colors = new Color[res * res * res];
            var sliceTex = new Texture2D(res, res, TextureFormat.RGBAFloat, false);
            var sliceRT = new RenderTexture(res, res, 0, RenderTextureFormat.ARGBFloat);

            for (int z = 0; z < res; z++) {
                Graphics.CopyTexture(rt, z, 0, sliceRT, 0, 0);
                RenderTexture.active = sliceRT;
                sliceTex.ReadPixels(new Rect(0, 0, res, res), 0, 0);
                sliceTex.Apply();
                RenderTexture.active = null;

                var sliceColors = sliceTex.GetPixels();
                System.Array.Copy(sliceColors, 0, colors, z * res * res, sliceColors.Length);
            }

            Object.DestroyImmediate(sliceTex);
            sliceRT.Release();
            Object.DestroyImmediate(sliceRT);
            rt.Release();
            Object.DestroyImmediate(rt);

            // Convert to output format
            var outputFormat = PackerFormatUtility.ToTextureFormat(_outputFormat);
            var finalTex = new Texture3D(res, res, res, outputFormat, false) {
                filterMode = FilterMode.Trilinear,
                wrapMode = TextureWrapMode.Clamp
            };
            finalTex.SetPixels(colors);
            finalTex.Apply();

            _output = BakerUtility.ReplaceSubAsset(this, _output, finalTex, $"{name}_Packed");
            UnityEditor.EditorUtility.SetDirty(this);
            UnityEditor.AssetDatabase.SaveAssets();

            Debug.Log($"[Packer3D] Packed {ActiveChannelCount} channels -> {res}x{res}x{res} {_outputFormat}.", this);
        }

        public void Export(EExportFormat format) =>
            BakerUtility.ExportTexture3D(_output, $"{name}_Packed", format);
#endif
    }

}
