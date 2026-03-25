
using UnityEngine;

namespace Atlas.Noise.Runtime {

    [CreateAssetMenu(fileName = "Noise3D", menuName = "Atlas/NoiseMap/Noise 3D Baker")]
    public class Noise3DBaker : ScriptableObject {

        [Header("Resolution")]
        [SerializeField]
        private EResolution2D _resolutionX = EResolution2D._64;
        [SerializeField]
        private EResolution2D _resolutionY = EResolution2D._64;
        [SerializeField]
        private EResolution2D _resolutionZ = EResolution2D._64;

        [Header("Channels")]
        public NoiseLayer ChannelR;
        public NoiseLayer ChannelG;
        public NoiseLayer ChannelB;
        public NoiseLayer ChannelA;

        [Header("Settings")]
        public bool Seamless = true;

        [Header("Output (read-only)")]
        [SerializeField]
        private Texture3D _output;

        public Vector3Int Resolution => new((int)_resolutionX, (int)_resolutionY, (int)_resolutionZ);
        public Texture3D Output => _output;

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
            if (ChannelCount == 0) { Debug.LogError("[Noise3D] No channels assigned.", this); return; }
            var res = Resolution;
            var tex = NoiseDispatch.Bake3D(PrimaryNoiseType, res, BuildChannels(), Seed, Seamless);
            if (tex == null) { Debug.LogError("[Noise3D] Bake failed.", this); return; }
            _output = BakerUtility.ReplaceSubAsset(this, _output, tex, $"{name}_Noise3D");
            UnityEditor.EditorUtility.SetDirty(this);
            UnityEditor.AssetDatabase.SaveAssets();
            Debug.Log($"[Noise3D] Baked {res.x}x{res.y}x{res.z} {PrimaryNoiseType}.", this);
        }

        public void Export(EExportFormat format) =>
            BakerUtility.ExportTexture3D(_output, $"{name}_Noise3D", format);
#endif
    }

}
