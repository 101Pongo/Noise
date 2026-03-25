using UnityEngine;

namespace Atlas.Noise.Runtime {

    /// <summary>
    /// Configures a single noise channel. Assign to NoiseBaker channel slots.
    /// </summary>
    [CreateAssetMenu(fileName = "NoiseLayer", menuName = "Atlas/NoiseMap/Noise Layer")]
    public class NoiseLayer : ScriptableObject {

        [Header("Noise Type")]
        public ENoiseType Type = ENoiseType.Simplex;

        [Header("Transform")]
        [Range(0.1f, 50f)]
        public float Frequency = 4f;
        public Vector3 Offset = Vector3.zero;
        public int Seed = 0;

        [Header("Fractal")]
        public EFbmType Fbm = EFbmType.Standard;
        [Range(1, 8)]
        public int Octaves = 4;
        [Range(1f, 4f)]
        public float Lacunarity = 2f;
        [Range(0f, 1f)]
        public float Gain = 0.5f;

        [Header("Domain Warp")]
        public bool DomainWarp = false;
        [Range(0.1f, 20f)]
        public float WarpFrequency = 2f;
        [Range(0f, 2f)]
        public float WarpStrength = 0.5f;
        [Range(1, 4)]
        public int WarpOctaves = 2;

        [Header("Output")]
        public ERemapMode Remap = ERemapMode.ZeroOne;
        public float Amplitude = 1f;
        public float Bias = 0f;
        public bool Invert = false;

        /// <summary>
        /// Convert to GPU struct for dispatch.
        /// </summary>
        public NoiseChannelGpu ToGpu() {
            return new NoiseChannelGpu {
                NoiseType = (int)Type,
                FbmType = (int)Fbm,
                Octaves = Octaves,
                RemapMode = (int)Remap,
                Frequency = Frequency,
                Lacunarity = Lacunarity,
                Gain = Gain,
                Amplitude = Amplitude,
                Offset = Offset,
                Bias = Bias,
                Invert = Invert ? 1 : 0,
                DomainWarp = DomainWarp ? 1 : 0,
                WarpFrequency = WarpFrequency,
                WarpStrength = WarpStrength,
                WarpOctaves = WarpOctaves
            };
        }

        /// <summary>
        /// Returns a default GPU struct (for null/empty channel slots).
        /// </summary>
        public static NoiseChannelGpu DefaultGpu => NoiseChannelGpu.Default;
    }

}
