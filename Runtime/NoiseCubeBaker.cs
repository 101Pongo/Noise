
using UnityEngine;

namespace Atlas.Noise.Runtime {

    [CreateAssetMenu(fileName = "NoiseCube", menuName = "Atlas/NoiseMap/Noise Cubemap Baker")]
    public class NoiseCubeBaker : ScriptableObject {

        [Header("Resolution")]
        [SerializeField]
        private EResolution2D _resolution = EResolution2D._256;

        [Header("Channels")]
        public NoiseLayer ChannelR;
        public NoiseLayer ChannelG;
        public NoiseLayer ChannelB;
        public NoiseLayer ChannelA;

        [Header("Settings")]
        public bool Seamless = true;

        [Header("Output (read-only)")]
        [SerializeField]
        private Cubemap _output;

        public int Resolution => (int)_resolution;
        public Cubemap Output => _output;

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
            if (ChannelCount == 0) { Debug.LogError("[NoiseCube] No channels assigned.", this); return; }
            var tex = NoiseDispatch.BakeCube(PrimaryNoiseType, Resolution, BuildChannels(), Seed, Seamless);
            if (tex == null) { Debug.LogError("[NoiseCube] Bake failed.", this); return; }
            _output = BakerUtility.ReplaceSubAsset(this, _output, tex, $"{name}_NoiseCube");
            UnityEditor.EditorUtility.SetDirty(this);
            UnityEditor.AssetDatabase.SaveAssets();
            Debug.Log($"[NoiseCube] Baked {Resolution}x{Resolution} {PrimaryNoiseType} cubemap.", this);
        }

        public void Export(EExportFormat format) =>
            BakerUtility.ExportCubemap(_output, $"{name}_NoiseCube", format);
#endif
    }

}
