using System.Runtime.InteropServices;
using UnityEngine;

namespace Atlas.Noise.Runtime {

    /// <summary>Noise algorithm type.</summary>
    public enum ENoiseType {
        Simplex = 0, Perlin = 1, Value = 2,
        WorleyF1 = 3, WorleyF2 = 4, WorleyF2F1 = 5,
        VoronoiCellID = 6, Curl = 7, Swiss = 8
    }

    /// <summary>Fractal brownian motion variant.</summary>
    public enum EFbmType { None = 0, Standard = 1, Ridged = 2, Billowed = 3 }

    /// <summary>Output value remapping mode.</summary>
    public enum ERemapMode { None = 0, ZeroOne = 1, Abs = 2 }

    /// <summary>Target texture dimensionality for noise dispatch.</summary>
    public enum ENoiseDimension { _2D, _3D, Cube }

    /// <summary>
    /// GPU-layout struct for noise channel configuration. Matches HLSL ChannelData.
    /// Build one per channel (R, G, B, A) and pass to a noise baker.
    /// </summary>
    /// <example><code>
    /// var channel = new NoiseChannelGpu {
    ///     NoiseType = (int)NoiseType.Simplex,
    ///     FbmType = (int)FbmType.Standard,
    ///     Octaves = 4,
    ///     Frequency = 4f,
    ///     Lacunarity = 2f,
    ///     Gain = 0.5f,
    ///     Amplitude = 1f,
    ///     RemapMode = (int)RemapMode.ZeroOne
    /// };
    /// </code></example>
    [StructLayout(LayoutKind.Sequential)]
    public struct NoiseChannelGpu {
        public int NoiseType;
        public int FbmType;
        public int Octaves;
        public int RemapMode;
        public float Frequency;
        public float Lacunarity;
        public float Gain;
        public float Amplitude;
        public Vector3 Offset;
        public float Bias;
        public int Invert;
        public int DomainWarp;
        public float WarpFrequency;
        public float WarpStrength;
        public int WarpOctaves;
        private float _pad0;

        public const int STRIDE = 72;

        public static NoiseChannelGpu Default => new() {
            FbmType = 1,
            Octaves = 4,
            RemapMode = 1,
            Frequency = 4f,
            Lacunarity = 2f,
            Gain = 0.5f,
            Amplitude = 1f
        };
    }

}
