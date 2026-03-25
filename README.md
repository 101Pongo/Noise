# Noise

A GPU-accelerated noise generation toolkit for Unity. Author procedural noise as ScriptableObject assets, bake to 2D, 3D, and cubemap textures directly in the editor.

## Why I Built This

I kept running into the same problem: I needed noise textures for procedural content — terrain, clouds, surface detail, VFX — and the workflow was always "open Substance Designer, tweak some nodes, export, reimport into Unity, check if it looks right, go back to Substance." For noise that was feeding directly into gameplay or shaders, that round-trip didn't make sense.

I also needed cubemap noise for a disco-ball-like effect where light patterns needed to tile across all six faces seamlessly. I couldn't find any existing tool that generated seamless cubemap noise, so I built one.

The other motivation was referenceability. When noise is authored as a ScriptableObject, other systems can reference the noise configuration directly instead of a raw texture that could get accidentally swapped or deleted. A `NoiseLayer` SO is a named, configurable asset that you can drag into any baker or reference from code.

## What It Does

You create **NoiseLayer** assets that define a single noise channel — type, frequency, octaves, FBM mode, domain warping, remapping. Then you create a **Baker** asset (2D, 3D, or Cubemap) and assign up to four NoiseLayer references to the R, G, B, and A channels. Hit Bake in the inspector and it dispatches compute shaders to generate the texture on the GPU, storing the result as a sub-asset you can use immediately.

Everything is seeded and deterministic. Same settings, same output.

### Noise Types

Nine algorithms, each with 2D, 3D, and cubemap compute shaders:

- **Simplex** and **Perlin** — the standard gradient noises
- **Value** — lattice-based, blockier character
- **Worley F1, F2, F2-F1** — cellular / Voronoi distance fields
- **Voronoi Cell ID** — flat-shaded cell regions, useful for masking
- **Curl** — divergence-free vector field, good for fluid-like motion
- **Swiss** — derivative-feedback turbulence that produces erosion-like ridges

### FBM Modes

Each channel supports four fractal modes: None (single octave), Standard FBM, Ridged, and Billowed. Octave count, lacunarity, and gain are all configurable.

### Seamless Tiling

This was one of the trickier parts. For 2D seamless tiling, the UV coordinates are mapped onto a 4D torus before sampling — so the noise is evaluated in 4D space where wrapping happens naturally. For 3D seamless tiling, it's the same idea but mapped to a 6D torus. This avoids the visible mirroring artifacts you get from simpler tiling approaches. The toroidal mapping is implemented directly in HLSL so it all runs on the GPU.

### Domain Warping

Each channel can optionally warp its input coordinates using additional noise octaves before evaluating the main noise function. This produces the organic, swirling distortions you see in natural phenomena. The warp is also seamless when tiling is enabled.

### Channel Packing

There's also a **Packer** system (2D and 3D) that takes existing textures and repacks their channels into a single output. Per-channel source selection, inversion, and custom min/max remapping. Configurable output format from R8 through RGBA32F. This is useful for combining multiple noise bakes or other textures into the packed format a shader expects.

## Editor Integration

NoiseLayer assets show a live preview in the inspector that updates as you change parameters. Baker assets use Unity's built-in texture preview, so you get the same zoom/pan/channel-view you'd see on any texture. Export to PNG, EXR, or native Unity asset.

## Structure

```
Runtime/
  NoiseLayer.cs           — ScriptableObject defining one noise channel's parameters.
  NoiseData.cs            — Enums, GPU struct layout (mirrors HLSL ChannelData).
  NoiseDispatch.cs        — Public API for baking (delegates to internal dispatch).
  Noise2DBaker.cs         — SO that bakes a 2D noise texture from up to 4 layers.
  Noise3DBaker.cs         — SO that bakes a 3D noise texture from up to 4 layers.
  NoiseCubeBaker.cs       — SO that bakes a cubemap noise texture from up to 4 layers.
  Packer2DBaker.cs        — SO that packs channels from existing 2D textures.
  Packer3DBaker.cs        — SO that packs channels from existing 3D textures.
  PackerDispatch.cs       — Channel packing dispatch and configuration types.
  PackerFormat.cs         — Output format utilities and serializable channel configs.
  BakerUtility.cs         — Sub-asset management and texture export helpers.
  Internal/
    NoiseDispatch.cs      — GPU dispatch implementation (compute shader loading and execution).
    NoiseHelper.cs        — Resource loader for compute shaders.

Editor/
  BakerEditors.cs         — Custom inspectors for all baker types with native texture preview.
  NoiseLayerEditor.cs     — Live noise preview in the NoiseLayer inspector.

Shaders/Resources/NoiseShaders/
  Includes/
    NoiseCommon.hlsl      — Hash functions, toroidal mapping (4D/6D), domain warp, FBM helpers.
    Simplex.hlsl          — Simplex noise with seamless and periodic variants.
    Perlin.hlsl           — Perlin gradient noise with seamless and periodic variants.
    Value.hlsl            — Value noise with seamless and periodic variants.
    Worley.hlsl           — Worley/Voronoi cellular noise (F1, F2, F2-F1, Cell ID).
    Curl.hlsl             — Curl noise (divergence-free) from simplex derivatives.
    Swiss.hlsl            — Swiss turbulence with derivative feedback.
  [Type][Dim].compute     — One compute shader per noise type per target (2D, 3D, Cube).
  Pack2D.compute          — Channel packing for 2D textures.
  Pack3D.compute          — Channel packing for 3D textures.
```

## Dependencies

Unity only — no third-party packages.
