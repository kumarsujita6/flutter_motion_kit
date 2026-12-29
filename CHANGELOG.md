# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
