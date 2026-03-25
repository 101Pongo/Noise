using Atlas.Noise.Runtime;
using UnityEditor;
using UnityEngine;

namespace Atlas.Noise.Editor {

    [CustomEditor(typeof(NoiseLayer))]
    public class NoiseLayerEditor : UnityEditor.Editor {
        private RenderTexture _rt;
        private Texture2D _preview;
        private int _lastHash;
        private const int _SIZE = 256;

        private void OnDisable() {
            if (_rt) { _rt.Release(); Object.DestroyImmediate(_rt); }
            if (_preview) Object.DestroyImmediate(_preview);
        }

        public override void OnInspectorGUI() {
            EditorGUI.BeginChangeCheck();
            DrawDefaultInspector();
            bool changed = EditorGUI.EndChangeCheck();

            var layer = (NoiseLayer)target;
            int hash = ComputeHash(layer);

            if (changed || hash != _lastHash || _preview == null) {
                GeneratePreview(layer);
                _lastHash = hash;
            }

            EditorGUILayout.Space(10);
            if (_preview != null) {
                EditorGUILayout.LabelField("Preview", EditorStyles.boldLabel);
                var rect = GUILayoutUtility.GetRect(_SIZE, _SIZE, GUILayout.ExpandWidth(false));
                EditorGUI.DrawPreviewTexture(rect, _preview);
            }
        }

        private int ComputeHash(NoiseLayer l) {
            unchecked {
                int h = 17;
                h = h * 31 + (int)l.Type;
                h = h * 31 + (int)l.Fbm;
                h = h * 31 + l.Octaves;
                h = h * 31 + (int)l.Remap;
                h = h * 31 + l.Frequency.GetHashCode();
                h = h * 31 + l.Lacunarity.GetHashCode();
                h = h * 31 + l.Gain.GetHashCode();
                h = h * 31 + l.Amplitude.GetHashCode();
                h = h * 31 + l.Bias.GetHashCode();
                h = h * 31 + l.Offset.GetHashCode();
                h = h * 31 + l.Seed;
                h = h * 31 + (l.Invert ? 1 : 0);
                h = h * 31 + (l.DomainWarp ? 1 : 0);
                h = h * 31 + l.WarpFrequency.GetHashCode();
                h = h * 31 + l.WarpStrength.GetHashCode();
                h = h * 31 + l.WarpOctaves;
                return h;
            }
        }

        private void GeneratePreview(NoiseLayer layer) {
            var gpu = layer.ToGpu();
            var channels = new[] { gpu };

            if (_rt == null) {
                _rt = new RenderTexture(_SIZE, _SIZE, 0, RenderTextureFormat.ARGB32) { enableRandomWrite = true };
                _rt.Create();
            }

            var tex = NoiseDispatch.Bake2D(layer.Type, new Vector2Int(_SIZE, _SIZE), channels, layer.Seed, false);
            if (tex == null) return;

            if (_preview != null) Object.DestroyImmediate(_preview);
            _preview = tex;
        }
    }

}
