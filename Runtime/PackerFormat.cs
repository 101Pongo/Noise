using UnityEngine;
using UnityEngine.Experimental.Rendering;

namespace Atlas.Noise.Runtime {

    public enum EPackerOutputFormat {
        R8, Rg8, Rgba8,
        R16, Rg16, Rgba16,
        R16F, Rg16F, Rgba16F,
        R32F, Rg32F, Rgba32F
    }

    public enum ESourceChannel { Red = 0, Green = 1, Blue = 2, Alpha = 3, Luminance = 4 }
    public enum EChannelRemap { None = 0, Invert = 1, Custom = 2 }

    /// <summary>
    /// Serializable packer channel config for 2D sources.
    /// </summary>
    [System.Serializable]
    public class PackerChannel2D {
        public Texture2D Source;
        public ESourceChannel Channel = ESourceChannel.Red;
        public EChannelRemap Remap = EChannelRemap.None;
        [Range(0f, 1f)] public float RemapInMin = 0f;
        [Range(0f, 1f)] public float RemapInMax = 1f;
        [Range(0f, 1f)] public float RemapOutMin = 0f;
        [Range(0f, 1f)] public float RemapOutMax = 1f;
        [Range(0f, 1f)] public float DefaultValue = 0f;
        public bool HasSource => Source != null;
    }

    /// <summary>
    /// Serializable packer channel config for 3D sources.
    /// </summary>
    [System.Serializable]
    public class PackerChannel3D {
        public Texture3D Source;
        public ESourceChannel Channel = ESourceChannel.Red;
        public EChannelRemap Remap = EChannelRemap.None;
        [Range(0f, 1f)] public float RemapInMin = 0f;
        [Range(0f, 1f)] public float RemapInMax = 1f;
        [Range(0f, 1f)] public float RemapOutMin = 0f;
        [Range(0f, 1f)] public float RemapOutMax = 1f;
        [Range(0f, 1f)] public float DefaultValue = 0f;
        public bool HasSource => Source != null;
    }

    public static class PackerFormatUtility {

        public static GraphicsFormat ToGraphicsFormat(EPackerOutputFormat format) => format switch {
            EPackerOutputFormat.R8 => GraphicsFormat.R8_UNorm,
            EPackerOutputFormat.Rg8 => GraphicsFormat.R8G8_UNorm,
            EPackerOutputFormat.Rgba8 => GraphicsFormat.R8G8B8A8_UNorm,
            EPackerOutputFormat.R16 => GraphicsFormat.R16_UNorm,
            EPackerOutputFormat.Rg16 => GraphicsFormat.R16G16_UNorm,
            EPackerOutputFormat.Rgba16 => GraphicsFormat.R16G16B16A16_UNorm,
            EPackerOutputFormat.R16F => GraphicsFormat.R16_SFloat,
            EPackerOutputFormat.Rg16F => GraphicsFormat.R16G16_SFloat,
            EPackerOutputFormat.Rgba16F => GraphicsFormat.R16G16B16A16_SFloat,
            EPackerOutputFormat.R32F => GraphicsFormat.R32_SFloat,
            EPackerOutputFormat.Rg32F => GraphicsFormat.R32G32_SFloat,
            EPackerOutputFormat.Rgba32F => GraphicsFormat.R32G32B32A32_SFloat,
            _ => GraphicsFormat.R8G8B8A8_UNorm
        };

        public static TextureFormat ToTextureFormat(EPackerOutputFormat format) => format switch {
            EPackerOutputFormat.R8 => TextureFormat.R8,
            EPackerOutputFormat.Rg8 => TextureFormat.RG16,
            EPackerOutputFormat.Rgba8 => TextureFormat.RGBA32,
            EPackerOutputFormat.R16 => TextureFormat.R16,
            EPackerOutputFormat.Rg16 => TextureFormat.RG32,
            EPackerOutputFormat.Rgba16 => TextureFormat.RGBA64,
            EPackerOutputFormat.R16F => TextureFormat.RHalf,
            EPackerOutputFormat.Rg16F => TextureFormat.RGHalf,
            EPackerOutputFormat.Rgba16F => TextureFormat.RGBAHalf,
            EPackerOutputFormat.R32F => TextureFormat.RFloat,
            EPackerOutputFormat.Rg32F => TextureFormat.RGFloat,
            EPackerOutputFormat.Rgba32F => TextureFormat.RGBAFloat,
            _ => TextureFormat.RGBA32
        };

        public static int GetChannelCount(EPackerOutputFormat format) => format switch {
            EPackerOutputFormat.R8 or EPackerOutputFormat.R16 or
            EPackerOutputFormat.R16F or EPackerOutputFormat.R32F => 1,
            EPackerOutputFormat.Rg8 or EPackerOutputFormat.Rg16 or
            EPackerOutputFormat.Rg16F or EPackerOutputFormat.Rg32F => 2,
            _ => 4
        };

        public static int GetBitsPerChannel(EPackerOutputFormat format) => format switch {
            EPackerOutputFormat.R8 or EPackerOutputFormat.Rg8 or EPackerOutputFormat.Rgba8 => 8,
            EPackerOutputFormat.R16 or EPackerOutputFormat.Rg16 or EPackerOutputFormat.Rgba16 or
            EPackerOutputFormat.R16F or EPackerOutputFormat.Rg16F or EPackerOutputFormat.Rgba16F => 16,
            EPackerOutputFormat.R32F or EPackerOutputFormat.Rg32F or EPackerOutputFormat.Rgba32F => 32,
            _ => 8
        };

        public static bool IsFloatFormat(EPackerOutputFormat format) =>
            format is EPackerOutputFormat.R16F or EPackerOutputFormat.Rg16F or EPackerOutputFormat.Rgba16F or
                   EPackerOutputFormat.R32F or EPackerOutputFormat.Rg32F or EPackerOutputFormat.Rgba32F;

        public static bool IsHDRFormat(EPackerOutputFormat format) =>
            GetBitsPerChannel(format) > 8 || IsFloatFormat(format);

        public static int GetBytesPerPixel(EPackerOutputFormat format) =>
            GetBitsPerChannel(format) * GetChannelCount(format) / 8;

        public static string GetFormatDescription(EPackerOutputFormat format) {
            int channels = GetChannelCount(format);
            int bits = GetBitsPerChannel(format);
            string type = IsFloatFormat(format) ? "F" : "";
            return $"{channels}ch x {bits}bit{type}";
        }
    }

}
