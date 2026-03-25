using UnityEngine;

namespace Atlas.Noise.Runtime {

    /// <summary>
    /// GPU-accelerated procedural noise generation.
    /// Bakes noise textures across 2D, 3D, and Cubemap targets using compute shaders.
    /// </summary>
    /// <example><code>
    /// // Bake a single-channel 2D simplex noise texture:
    /// var channel = NoiseChannelGpu.Default;
    /// var tex = NoiseDispatch.Bake2D(NoiseType.Simplex, new Vector2Int(256, 256),
    ///     new[] { channel }, seed: 42);
    /// </code></example>
    public static class NoiseDispatch {

        /// <summary>
        /// Bake a 2D noise texture.
        /// </summary>
        /// <param name="type">Noise algorithm.</param>
        /// <param name="resolution">Output resolution.</param>
        /// <param name="channels">1–4 channel configs (R, G, B, A).</param>
        /// <param name="seed">Random seed.</param>
        /// <param name="seamless">Tile seamlessly via toroidal mapping.</param>
        /// <returns>Texture2D (RGBAFloat). Caller owns lifetime.</returns>
        public static Texture2D Bake2D(
            ENoiseType type, Vector2Int resolution, NoiseChannelGpu[] channels,
            int seed = 0, bool seamless = true)
            => Internal.NoiseDispatch.Bake2D(type, resolution, channels, seed, seamless);

        /// <summary>
        /// Bake a 3D noise texture. Dispatched slice-by-slice to avoid RWTexture3D limitations.
        /// </summary>
        /// <param name="type">Noise algorithm.</param>
        /// <param name="resolution">XYZ resolution.</param>
        /// <param name="channels">1–4 channel configs (R, G, B, A).</param>
        /// <param name="seed">Random seed.</param>
        /// <param name="seamless">Tile seamlessly via toroidal mapping.</param>
        /// <returns>Texture3D (RGBAFloat). Caller owns lifetime.</returns>
        public static Texture3D Bake3D(
            ENoiseType type, Vector3Int resolution, NoiseChannelGpu[] channels,
            int seed = 0, bool seamless = true)
            => Internal.NoiseDispatch.Bake3D(type, resolution, channels, seed, seamless);

        /// <summary>
        /// Bake a cubemap noise texture (6 faces).
        /// </summary>
        /// <param name="type">Noise algorithm.</param>
        /// <param name="resolution">Per-face resolution.</param>
        /// <param name="channels">1–4 channel configs (R, G, B, A).</param>
        /// <param name="seed">Random seed.</param>
        /// <param name="seamless">Tile seamlessly.</param>
        /// <returns>Cubemap (RGBAFloat). Caller owns lifetime.</returns>
        public static Cubemap BakeCube(
            ENoiseType type, int resolution, NoiseChannelGpu[] channels,
            int seed = 0, bool seamless = true)
            => Internal.NoiseDispatch.BakeCube(type, resolution, channels, seed, seamless);
    }

}
