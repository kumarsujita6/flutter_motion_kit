<p align="center">
  <a href="https://kumarsujita6.github.io/flutter_motion_kit/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="doc/media/banner-dark.svg">
      <source media="(prefers-color-scheme: light)" srcset="doc/media/banner-light.svg">
      <img alt="flutter_motion_kit" src="doc/media/banner-dark.svg" width="100%">
    </picture>
  </a>
</p>

<p align="center">
  <a href="https://github.com/kumarsujita6/flutter_motion_kit/actions/workflows/ci.yml">
    <img alt="CI" src="https://img.shields.io/github/actions/workflow/status/kumarsujita6/flutter_motion_kit/ci.yml?branch=main&amp;style=flat-square&amp;label=CI">
  </a>
<a href="LICENSE">
    <img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue?style=flat-square" />
  </a>
  <a href="https://flutter.dev"><img alt="Flutter 3.27 or newer" src="https://img.shields.io/badge/Flutter-%3E%3D3.27-02569B?style=flat-square&amp;logo=flutter&amp;logoColor=white" /></a>
  <a href="https://kumarsujita6.github.io/flutter_motion_kit/">
    <img alt="Live Demo" src="https://img.shields.io/badge/demo-live-E8C97A?style=flat-square&amp;labelColor=14141A" />
  </a>
</p>
<p align="center">
  Physics-driven motion primitives, directional rolling numeric counters, cached frosted glass surfaces, and tactile controls for Flutter with zero runtime dependencies. Designed for smooth high-refresh-rate rendering, clean light and AMOLED-dark contrast, and reduced-motion accessibility.
</p>

<p align="center">
  <a href="https://kumarsujita6.github.io/flutter_motion_kit/"><strong>Interactive Web Playground &rarr;</strong></a>
</p>

## Previews

<table>
  <tr>
    <td align="center" width="50%">
      <img src="doc/media/demo-number-flow.gif" alt="MotionNumberFlow rolling counter preview" width="100%"><br>
      <sub><code>MotionNumberFlow</code></sub>
    </td>
    <td align="center" width="50%">
      <img src="doc/media/demo-sliding-pill.gif" alt="SlidingPillTrack segmented control preview" width="100%"><br>
      <sub><code>SlidingPillTrack</code></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="doc/media/demo-glass-beam.gif" alt="LiquidGlassSurface with BorderBeam preview" width="100%"><br>
      <sub><code>LiquidGlassSurface</code> + <code>BorderBeam</code></sub>
    </td>
    <td align="center" width="50%">
      <img src="doc/media/demo-spring-morph.gif" alt="SpringPress and MorphIcon preview" width="100%"><br>
      <sub><code>SpringPress</code> + <code>MorphIcon</code></sub>
    </td>
  </tr>
</table>

## Design Principles

- **Zero runtime dependencies:** Built exclusively on the Flutter SDK (`dart:ui`, `physics`, and `widgets`).
- **High-refresh-rate ready:** Hoisted `ImageFilter` instances, `BackdropGroup` batching support, and `SpringSimulation` controllers.
- **Accessible by default:** Respects `MediaQuery.disableAnimationsOf(context)`, exposes semantic labels, and applies `FontFeature.tabularFigures()`.
- **Theme-adaptive:** Tuned out of the box for both light surfaces and true `#000000` AMOLED dark themes.

## Installation

Add the Git dependency to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_motion_kit:
    git:
      url: https://github.com/kumarsujita6/flutter_motion_kit.git
      ref: v0.3.0
```

Import the package:

```dart
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
```

## Components

| Export | Description |
|---|---|
| `MotionCurves` | Curated cubic-bezier easing presets (`easeOutExpo`, `easeOutQuint`, `easeInOutQuart`, `snappyOut`, `fastExit`). |
| `MotionSprings` | Reusable `SpringDescription` presets (`bubble`, `crisp`, `gentle`). |
| `SpringPress` | Tactile press-down wrapper that rebounds via `MotionSprings.bubble` with optional haptics. |
| `MotionEnter` | Staggered entrance combining opacity, vertical lift, and scale settling. |
| `MotionNumberFlow` | Per-digit directional rolling numeric counter with tabular figures and edge fade mask. |
| `LiquidGlassSurface` | Translucent frosted glass surface with cached `ImageFilter` blur, dual-bevel specular rim, optional `chromaticEdge` micro-refraction, `interactiveGlare`, and `shadows`. |
| `BorderBeam` | Hairline luminous sweep around a rounded border; defaults to a one-shot pass per trigger. |
| `SpotlightCard` | Non-blocking radial highlight tracking touch and hover coordinates via a translucent `Listener`. |
| `SlidingPillTrack` | Velocity-continuous spring segmented control with semantic button states. |
| `MorphIcon` | Icon cross-transition combining fade, scale, and subtle rotation. |
| `SortableList<T>` | Drag-to-reorder list with lift scale, accent rim glow, adjusted indices, and haptics. |
| `RadialTickGauge` | Segmented radial tick-mark progress gauge with clockwise easing, tabular `%` readout, and optional active-tip glow. |
| `HorizontalRulerSlider` | Precision horizontal ruler slider with major/minor ticks, spring snap-to-step physics, center needle, and haptics. |
| `WalletPocketCarousel` | Card-in-wallet pocket selector with stitched pocket, tuck-in linked animation, morphing clasp badge, and chip strip. |
| `TactileNumericKeypad` | Soft-tile numeric and math-operator keypad with spring press rebound and haptics. |
| `TransactionSuccessStage` | Celebratory confirmation layout with curved header wash, one-shot confetti burst, progress bar, receipt rows, and pill CTA. |
| `SplitDecimalAmount` | Rolling currency readout with bold whole digits and muted fractional suffix in tabular figures. |
| `TactileActionTile` | Squircle quick-action tile (primary accented or soft neutral) with spring rebound. |
| `PoppedBottomDock` | Rounded navigation dock whose active tab springs into an elevated circular accent badge. |

## Usage

### Rolling Counter (`MotionNumberFlow`)

Pass both the raw numeric `value` (for roll direction) and the pre-formatted display string:

```dart
MotionNumberFlow(
  value: balance,
  formattedText: '\$12,480',
  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
)
```

### Frosted Surface & Border Sweep (`LiquidGlassSurface` + `BorderBeam`)

Increment `triggerKey` to replay a single one-shot sweep without keeping an idle animation running:

```dart
BorderBeam(
  triggerKey: lastUpdatedTick,
  borderRadius: BorderRadius.circular(24),
  child: const LiquidGlassSurface(
    blurSigma: 22,
    tintOpacity: 0.18,
    chromaticEdge: true,
    interactiveGlare: true,
    padding: EdgeInsets.all(20),
    child: Text('Operating account · \$24,850'),
  ),
)
```

### Spring Segmented Control (`SlidingPillTrack`)

```dart
SlidingPillTrack(
  labels: const ['Overview', 'Activity', 'Analytics'],
  selectedIndex: selectedTab,
  onChanged: (index) => setState(() => selectedTab = index),
)
```

## Performance & Accessibility

- **Batching sibling glass surfaces:** When multiple `LiquidGlassSurface` cards sit over the same backdrop, wrap them in a `BackdropGroup` and pass `grouped: true` so Flutter shares a single blur pass instead of allocating separate backdrop reads.
- **Locale-safe formatting:** `MotionNumberFlow` animates digits in place from any string you supply—including USD (`$12,480.50`), Indian numbering (`₹1,53,120`), or European separators (`12.480,50 €`)—while exposing one clean semantic label for screen readers.
- **Reduced motion:** Every animated primitive checks `MediaQuery.disableAnimationsOf(context)`. Rolling counters, tab pills, icon swaps, and entrance wrappers jump directly to their settled state; `BorderBeam` and `SpotlightCard` skip decorative overlays; `SortableList<T>` omits the drag lift proxy decoration.
- **Demo assets:** All README banners and GIFs live under `doc/media/` rather than `assets/`, so consuming apps never bundle preview media.

## Contributing & License

Contributions are welcome—see [CONTRIBUTING.md](CONTRIBUTING.md) for local checks and pull request guidelines, and [CHANGELOG.md](CHANGELOG.md) for release notes.

Licensed under the [MIT License](LICENSE).
