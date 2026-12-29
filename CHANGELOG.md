# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-12-29

### Added
- `LiquidGlassSurface` optics parameters: `tintOpacity` (defaults to `0.18` dark / `0.28` light), `chromaticEdge`, `interactiveGlare`, and `shadows`.
- Dual-bevel specular rim, curved upper meniscus reflection, optional cyan/champagne/violet micro-refraction, and non-blocking pointer glare.
- Widget test coverage for `LiquidGlassSurface` opacity, chromatic edge, pointer glare, and reduced-motion behavior.

### Changed
- Raised default `LiquidGlassSurface.blurSigma` from `18.0` to `22.0` and replaced opaque default fills (`0.78`/`0.82`) with translucent refraction-friendly defaults.
- Rebuilt the `example/` web showcase with a draggable Liquid Glass Lab (live blur, tint, radius, and chromatic rim controls), real-world component cards with `Preview | Code` toggles and clipboard copy, a side-by-side curves & springs stage, and a floating glass navigation dock.
- Regenerated `doc/media/demo-glass-beam.gif` to reflect the translucent Liquid Glass optics.

## [0.1.1] - 2026-12-29

### Added
- Adaptive dark and light SVG header banners and Flutter-rendered animated GIF previews under `doc/media/`.
- Standalone demo frame generator at `tool/generate_demos.dart`.
- Standard repository docs and templates: `CONTRIBUTING.md`, GitHub issue forms, and pull request template.
- `homepage` and `topics` metadata in `pubspec.yaml`.

### Changed
- Rewrote `README.md` around visual previews, design principles, focused usage snippets, and performance/accessibility notes.
- Polished Dartdoc comments across all public APIs in `lib/`.
- Refined `example/lib/main.dart` into a clean product-style interactive playground with dynamic segment metrics and payout queue reordering.

## [0.1.0] - 2026-12-29

### Added
- Initial zero-dependency component suite:
  - `MotionCurves` and `MotionSprings`
  - `SpringPress` and `MotionEnter`
  - `MotionNumberFlow`
  - `LiquidGlassSurface`
  - `BorderBeam`
  - `SpotlightCard`
  - `SlidingPillTrack` and `MorphIcon`
  - `SortableList<T>`
- Widget tests covering core interactions, layout bounds, and reduced-motion behavior.
- Interactive example app with GitHub Actions CI and GitHub Pages deployment workflows.
