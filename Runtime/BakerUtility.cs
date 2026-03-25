using UnityEngine;

namespace Atlas.Noise.Runtime {

    /// <summary>
    /// Shared utilities for baker SOs: sub-asset management and texture export.
    /// All editor operations are guarded — methods return safe defaults at runtime.
    /// </summary>
    public static class BakerUtility {

        public static T ReplaceSubAsset<T>(Object owner, T existing, T replacement, string assetName) where T : Object {
#if UNITY_EDITOR
            replacement.name = assetName;
            string path = UnityEditor.AssetDatabase.GetAssetPath(owner);

            if (existing != null) {
                UnityEditor.EditorUtility.CopySerialized(replacement, existing);
                Object.DestroyImmediate(replacement);
                return existing;
            }

            UnityEditor.AssetDatabase.AddObjectToAsset(replacement, path);
            return replacement;
#else
            return replacement;
#endif
        }

        public static string ExportTexture2D(Texture2D tex, string defaultName, EExportFormat format) {
#if UNITY_EDITOR
            if (tex == null) return null;

            string ext = format switch {
                EExportFormat.PNG => "png",
                EExportFormat.EXR => "exr",
                _ => "asset"
            };

            string path = UnityEditor.EditorUtility.SaveFilePanel($"Export {ext.ToUpper()}", "Assets", defaultName, ext);
            if (string.IsNullOrEmpty(path)) return null;

            if (path.StartsWith(Application.dataPath))
                path = "Assets" + path.Substring(Application.dataPath.Length);

            switch (format) {
                case EExportFormat.PNG: {
                    var bytes = tex.EncodeToPNG();
                    System.IO.File.WriteAllBytes(path, bytes);
                    break;
                }
                case EExportFormat.EXR: {
                    var bytes = tex.EncodeToEXR(Texture2D.EXRFlags.CompressZIP);
                    System.IO.File.WriteAllBytes(path, bytes);
                    break;
                }
                case EExportFormat.Asset: {
                    var copy = Object.Instantiate(tex);
                    copy.name = System.IO.Path.GetFileNameWithoutExtension(path);
                    UnityEditor.AssetDatabase.CreateAsset(copy, path);
                    break;
                }
            }

            UnityEditor.AssetDatabase.Refresh();
            Debug.Log($"Exported to {path}");
            return path;
#else
            Debug.LogWarning("[BakerUtility] ExportTexture2D is editor-only.");
            return null;
#endif
        }

        public static string ExportTexture3D(Texture3D tex, string defaultName, EExportFormat format) {
#if UNITY_EDITOR
            if (tex == null) return null;

            string ext = format switch {
                EExportFormat.PNG => "png",
                EExportFormat.EXR => "exr",
                _ => "asset"
            };

            string path = UnityEditor.EditorUtility.SaveFilePanel($"Export {ext.ToUpper()}", "Assets", defaultName, ext);
            if (string.IsNullOrEmpty(path)) return null;

            if (path.StartsWith(Application.dataPath))
                path = "Assets" + path.Substring(Application.dataPath.Length);

            if (format == EExportFormat.Asset) {
                var copy = Object.Instantiate(tex);
                copy.name = System.IO.Path.GetFileNameWithoutExtension(path);
                UnityEditor.AssetDatabase.CreateAsset(copy, path);
            } else {
                var flat = Flatten3DToGrid(tex);
                byte[] bytes = format == EExportFormat.PNG
                    ? flat.EncodeToPNG()
                    : flat.EncodeToEXR(Texture2D.EXRFlags.CompressZIP);
                System.IO.File.WriteAllBytes(path, bytes);
                Object.DestroyImmediate(flat);
            }

            UnityEditor.AssetDatabase.Refresh();
            Debug.Log($"Exported to {path}");
            return path;
#else
            Debug.LogWarning("[BakerUtility] ExportTexture3D is editor-only.");
            return null;
#endif
        }

        public static string ExportCubemap(Cubemap tex, string defaultName, EExportFormat format) {
#if UNITY_EDITOR
            if (tex == null) return null;

            if (format == EExportFormat.Asset) {
                string path = UnityEditor.EditorUtility.SaveFilePanel("Export Asset", "Assets", defaultName, "asset");
                if (string.IsNullOrEmpty(path)) return null;

                if (path.StartsWith(Application.dataPath))
                    path = "Assets" + path.Substring(Application.dataPath.Length);

                var copy = Object.Instantiate(tex);
                copy.name = System.IO.Path.GetFileNameWithoutExtension(path);
                UnityEditor.AssetDatabase.CreateAsset(copy, path);
                UnityEditor.AssetDatabase.Refresh();
                Debug.Log($"Exported to {path}");
                return path;
            }

            string ext = format == EExportFormat.PNG ? "png" : "exr";
            string folder = UnityEditor.EditorUtility.SaveFolderPanel($"Export Cubemap Faces ({ext.ToUpper()})", "Assets", "");
            if (string.IsNullOrEmpty(folder)) return null;

            string[] faceNames = { "PosX", "NegX", "PosY", "NegY", "PosZ", "NegZ" };
            int res = tex.width;

            for (int f = 0; f < 6; f++) {
                var face = new Texture2D(res, res, TextureFormat.RGBAFloat, false);
                face.SetPixels(tex.GetPixels((CubemapFace)f));
                face.Apply();

                byte[] bytes = format == EExportFormat.PNG
                    ? face.EncodeToPNG()
                    : face.EncodeToEXR(Texture2D.EXRFlags.CompressZIP);

                string filePath = $"{folder}/{defaultName}_{faceNames[f]}.{ext}";
                System.IO.File.WriteAllBytes(filePath, bytes);
                Object.DestroyImmediate(face);
            }

            UnityEditor.AssetDatabase.Refresh();
            Debug.Log($"Exported 6 cubemap faces to {folder}");
            return folder;
#else
            Debug.LogWarning("[BakerUtility] ExportCubemap is editor-only.");
            return null;
#endif
        }

        private static Texture2D Flatten3DToGrid(Texture3D tex) {
            int w = tex.width, h = tex.height, d = tex.depth;
            int cols = Mathf.CeilToInt(Mathf.Sqrt(d));
            int rows = Mathf.CeilToInt((float)d / cols);
            var flat = new Texture2D(w * cols, h * rows, TextureFormat.RGBAFloat, false);

            var black = new Color[flat.width * flat.height];
            flat.SetPixels(black);

            var allPixels = tex.GetPixels();
            for (int z = 0; z < d; z++) {
                int col = z % cols;
                int row = rows - 1 - z / cols;
                var slice = new Color[w * h];
                System.Array.Copy(allPixels, z * w * h, slice, 0, w * h);
                flat.SetPixels(col * w, row * h, w, h, slice);
            }

            flat.Apply();
            return flat;
        }
    }

}
