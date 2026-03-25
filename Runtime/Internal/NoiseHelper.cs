using UnityEngine;

namespace Atlas.Noise.Runtime.Internal {

    /// <summary>
    /// Minimal compute helper for NoiseMap. Shader loading only.
    /// </summary>
    internal static class NoiseHelper {
        private const string _SHADER_RESOURCE_PATH = "NoiseShaders/";

        public static ComputeShader LoadShader(string name) {
            var shader = Resources.Load<ComputeShader>(_SHADER_RESOURCE_PATH + name);
            if (shader == null)
                Debug.LogError($"[NoiseMap] Compute shader not found: Resources/{_SHADER_RESOURCE_PATH}{name}");
            return shader;
        }
    }

}
