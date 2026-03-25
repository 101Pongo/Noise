
using UnityEngine;

namespace Atlas.Noise.Runtime {

    [CreateAssetMenu(fileName = "Noise2D", menuName = "Atlas/NoiseMap/Noise 2D Baker")]
    public class Noise2DBaker : ScriptableObject {

        [Header("Resolution")]
        [SerializeField]
        private EResolution2D _width = EResolution2D._256;
        [SerializeField]
        private EResolution2D _height = EResolution2D._256;

        [Header("Channels")]
        public NoiseLayer ChannelR;
        public NoiseLayer ChannelG;
        public NoiseLayer ChannelB;
        public NoiseLayer ChannelA;

        [Header("Settings")]
        public bool Seamless = true;

        [Header("Output (read-only)")]
        [SerializeField]
        private Texture2D _output;

        public int Width => (int)_width;
        public int Height => (int)_height;
        public Texture2D Output => _output;

        public int ChannelCount {
            get {
                if (ChannelA) return 4;
                if (ChannelB) return 3;
                if (ChannelG) return 2;
                if (ChannelR) return 1;
                return 0;
            }
        }

        public ENoiseType PrimaryNoiseType => ChannelR != null ? ChannelR.Type : ENoiseType.Simplex;
        public int Seed => ChannelR != null ? ChannelR.Seed : 0;

        private NoiseChannelGpu[] BuildChannels() {
            int count = ChannelCount;
            var channels = new NoiseChannelGpu[count];
            if (count > 0) channels[0] = ChannelR.ToGpu();
            if (count > 1) channels[1] = ChannelG.ToGpu();
            if (count > 2) channels[2] = ChannelB.ToGpu();
            if (count > 3) channels[3] = ChannelA.ToGpu();
            return channels;
        }

#if UNITY_EDITOR
        public void Bake() {
            if (ChannelCount == 0) { Debug.LogError("[Noise2D] No channels assigned.", this); return; }
            var res = new Vector2Int(Width, Height);
            var tex = NoiseDispatch.Bake2D(PrimaryNoiseType, res, BuildChannels(), Seed, Seamless);
            if (tex == null) { Debug.LogError("[Noise2D] Bake failed.", this); return; }
            _output = BakerUtility.ReplaceSubAsset(this, _output, tex, $"{name}_Noise2D");
            UnityEditor.EditorUtility.SetDirty(this);
            UnityEditor.AssetDatabase.SaveAssets();
            Debug.Log($"[Noise2D] Baked {res.x}x{res.y} {PrimaryNoiseType}.", this);
        }

        public void Export(EExportFormat format) =>
            BakerUtility.ExportTexture2D(_output, $"{name}_Noise2D", format);
#endif
    }

}
