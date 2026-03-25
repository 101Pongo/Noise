using Atlas.Noise.Runtime;
using UnityEditor;
using UnityEngine;

namespace Atlas.Noise.Editor {
    internal static class BakerEditorHelper {

        public static void DrawBakeButton(bool canBake, bool hasOutput, System.Action bake) {
            GUI.enabled = canBake;
            var c = GUI.backgroundColor;
            GUI.backgroundColor = hasOutput ? new Color(0.6f, 0.8f, 0.5f) : new Color(0.9f, 0.7f, 0.3f);
            if (GUILayout.Button("Bake", GUILayout.Height(28))) bake();
            GUI.backgroundColor = c;
            GUI.enabled = true;
        }

        public static void DrawExportButtons(bool hasOutput, System.Action<EExportFormat> export) {
            if (!hasOutput) return;
            EditorGUILayout.Space(2);
            EditorGUILayout.LabelField("Export", EditorStyles.boldLabel);
            EditorGUILayout.BeginHorizontal();
            if (GUILayout.Button("Asset")) EditorApplication.delayCall += () => export(EExportFormat.Asset);
            if (GUILayout.Button("PNG")) EditorApplication.delayCall += () => export(EExportFormat.PNG);
            if (GUILayout.Button("EXR")) EditorApplication.delayCall += () => export(EExportFormat.EXR);
            EditorGUILayout.EndHorizontal();
        }

        public static void DrawInfo(string label, string value) =>
            EditorGUILayout.LabelField(label, value);
    }

    /// <summary>
    /// Base class for baker editors that delegate the inspector preview panel
    /// to Unity's native texture editor. This gives the exact same preview
    /// you see when clicking a texture in the Project window.
    /// </summary>
    public abstract class BakerEditorBase : UnityEditor.Editor {
        private UnityEditor.Editor _texEditor;

        protected abstract Texture GetPreviewTexture();

        private void OnDisable() {
            if (_texEditor != null) { DestroyImmediate(_texEditor); _texEditor = null; }
        }

        private void EnsureEditor(Texture tex) {
            if (tex == null) {
                if (_texEditor != null) { DestroyImmediate(_texEditor); _texEditor = null; }
                return;
            }
            if (_texEditor == null || _texEditor.target != tex) {
                if (_texEditor != null) DestroyImmediate(_texEditor);
                _texEditor = CreateEditor(tex);
            }
        }

        public override bool HasPreviewGUI() => GetPreviewTexture() != null;

        public override GUIContent GetPreviewTitle() {
            var tex = GetPreviewTexture();
            return new GUIContent(tex != null ? tex.name : "Preview");
        }

        public override void OnPreviewSettings() {
            var tex = GetPreviewTexture();
            EnsureEditor(tex);
            _texEditor?.OnPreviewSettings();
        }

        public override void OnPreviewGUI(Rect r, GUIStyle background) {
            var tex = GetPreviewTexture();
            EnsureEditor(tex);
            _texEditor?.OnPreviewGUI(r, background);
        }
    }

    // =========================================================================
    // NOISE BAKERS
    // =========================================================================

    [CustomEditor(typeof(Noise2DBaker))]
    public class Noise2DBakerEditor : BakerEditorBase {
        protected override Texture GetPreviewTexture() => ((Noise2DBaker)target).Output;

        public override void OnInspectorGUI() {
            DrawDefaultInspector();
            var b = (Noise2DBaker)target;
            EditorGUILayout.Space(6);
            BakerEditorHelper.DrawInfo("Channels", b.ChannelCount.ToString());
            BakerEditorHelper.DrawInfo("Type", b.PrimaryNoiseType.ToString());
            EditorGUILayout.Space(4);
            BakerEditorHelper.DrawBakeButton(b.ChannelCount > 0, b.Output != null, () => b.Bake());
            BakerEditorHelper.DrawExportButtons(b.Output != null, f => b.Export(f));
        }
    }

    [CustomEditor(typeof(Noise3DBaker))]
    public class Noise3DBakerEditor : BakerEditorBase {
        protected override Texture GetPreviewTexture() => ((Noise3DBaker)target).Output;

        public override void OnInspectorGUI() {
            DrawDefaultInspector();
            var b = (Noise3DBaker)target;
            var res = b.Resolution;
            EditorGUILayout.Space(6);
            BakerEditorHelper.DrawInfo("Channels", b.ChannelCount.ToString());
            BakerEditorHelper.DrawInfo("Type", b.PrimaryNoiseType.ToString());
            BakerEditorHelper.DrawInfo("Voxels", $"{(long)res.x * res.y * res.z:N0}");
            EditorGUILayout.Space(4);
            BakerEditorHelper.DrawBakeButton(b.ChannelCount > 0, b.Output != null, () => b.Bake());
            BakerEditorHelper.DrawExportButtons(b.Output != null, f => b.Export(f));
        }
    }

    [CustomEditor(typeof(NoiseCubeBaker))]
    public class NoiseCubeBakerEditor : BakerEditorBase {
        protected override Texture GetPreviewTexture() => ((NoiseCubeBaker)target).Output;

        public override void OnInspectorGUI() {
            DrawDefaultInspector();
            var b = (NoiseCubeBaker)target;
            EditorGUILayout.Space(6);
            BakerEditorHelper.DrawInfo("Channels", b.ChannelCount.ToString());
            BakerEditorHelper.DrawInfo("Type", b.PrimaryNoiseType.ToString());
            BakerEditorHelper.DrawInfo("Faces", $"6 x {b.Resolution}x{b.Resolution}");
            EditorGUILayout.Space(4);
            BakerEditorHelper.DrawBakeButton(b.ChannelCount > 0, b.Output != null, () => b.Bake());
            BakerEditorHelper.DrawExportButtons(b.Output != null, f => b.Export(f));
        }
    }

    // =========================================================================
    // PACKER BAKERS
    // =========================================================================

    [CustomEditor(typeof(Packer2DBaker))]
    public class Packer2DBakerEditor : BakerEditorBase {
        protected override Texture GetPreviewTexture() => ((Packer2DBaker)target).Output;

        public override void OnInspectorGUI() {
            DrawDefaultInspector();
            var b = (Packer2DBaker)target;
            EditorGUILayout.Space(6);
            BakerEditorHelper.DrawInfo("Active Channels", $"{b.ActiveChannelCount} / {PackerFormatUtility.GetChannelCount(b.OutputFormat)}");
            BakerEditorHelper.DrawInfo("Format", PackerFormatUtility.GetFormatDescription(b.OutputFormat));
            if (b.Output != null)
                BakerEditorHelper.DrawInfo("Memory", FormatBytes((long)b.Width * b.Height * PackerFormatUtility.GetBytesPerPixel(b.OutputFormat)));
            EditorGUILayout.Space(4);
            BakerEditorHelper.DrawBakeButton(b.ActiveChannelCount > 0, b.Output != null, () => b.Bake());
            BakerEditorHelper.DrawExportButtons(b.Output != null, f => b.Export(f));
        }

        private static string FormatBytes(long bytes) {
            if (bytes < 1024) return $"{bytes} B";
            if (bytes < 1048576) return $"{bytes / 1024f:F1} KB";
            return $"{bytes / 1048576f:F1} MB";
        }
    }

    [CustomEditor(typeof(Packer3DBaker))]
    public class Packer3DBakerEditor : BakerEditorBase {
        protected override Texture GetPreviewTexture() => ((Packer3DBaker)target).Output;

        public override void OnInspectorGUI() {
            DrawDefaultInspector();
            var b = (Packer3DBaker)target;
            int res = b.Resolution;
            long voxels = (long)res * res * res;
            EditorGUILayout.Space(6);
            BakerEditorHelper.DrawInfo("Voxels", $"{voxels:N0}");
            BakerEditorHelper.DrawInfo("Active Channels", $"{b.ActiveChannelCount} / {PackerFormatUtility.GetChannelCount(b.OutputFormat)}");
            BakerEditorHelper.DrawInfo("Format", PackerFormatUtility.GetFormatDescription(b.OutputFormat));
            if (b.Output != null)
                BakerEditorHelper.DrawInfo("Memory", FormatBytes(voxels * PackerFormatUtility.GetBytesPerPixel(b.OutputFormat)));
            EditorGUILayout.Space(4);
            BakerEditorHelper.DrawBakeButton(b.ActiveChannelCount > 0, b.Output != null, () => b.Bake());
            BakerEditorHelper.DrawExportButtons(b.Output != null, f => b.Export(f));
        }

        private static string FormatBytes(long bytes) {
            if (bytes < 1024) return $"{bytes} B";
            if (bytes < 1048576) return $"{bytes / 1024f:F1} KB";
            return $"{bytes / 1048576f:F1} MB";
        }
    }

}
