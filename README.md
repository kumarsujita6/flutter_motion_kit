# Flutter Motion Kit

Zero-dependency native Flutter/Dart UI motion & liquid-glass animation components inspired by 8 open-source web animation libraries. Built for 120Hz mobile apps, full light/AMOLED-dark support, tabular figures, and `MediaQuery.disableAnimationsOf(context)` accessibility.

**Live Interactive Demo:** [https://kumarsujita6.github.io/flutter_motion_kit/](https://kumarsujita6.github.io/flutter_motion_kit/)

## Included Components

| Component | Inspired By | Purpose |
|---|---|---|
| `MotionCurves` | `bezier-easing` | Curated `Cubic` easing presets (`easeOutExpo`, `easeOutQuint`, `snappyOut`) |
| `MotionSprings`, `SpringPress`, `MotionEnter` | `motion` | Physics spring presets, tactile tap rebound, and staggered entrance |
| `MotionNumberFlow` | `number-flow` | Per-digit directional rolling odometer with tabular figures & edge fade mask |
| `LiquidGlassSurface` | `liquid-glass-react` | Cached `ImageFilter` blur with directional specular rim & optional `BackdropGroup` batching |
| `BorderBeam` | `magicui` | Hairline luminous sweeping border glint (test-safe one-shot default) |
| `SpotlightCard` | `react-bits` | Non-blocking radial touch/hover spotlight glow |
| `SlidingPillTrack`, `MorphIcon` | `animate-ui` | Velocity-continuous spring segmented control & icon morph transitions |
| `SortableList<T>` | `dnd-kit` | Tactile drag-to-reorder list with lift scale, rim glow, and haptics |

## Installation (Direct from GitHub)

Add this to your app's `pubspec.yaml`:

```yaml
dependencies:
  flutter_motion_kit:
    git:
      url: https://github.com/kumarsujita6/flutter_motion_kit.git
      ref: v0.1.0
```

Then import it anywhere:

```dart
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
```

## Quick Example

```dart
BorderBeam(
  triggerKey: balance,
  child: LiquidGlassSurface(
    padding: const EdgeInsets.all(20),
    child: MotionNumberFlow(
      value: balance,
      formattedText: '\u20B924,850',
      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
    ),
  ),
)
```

## License

MIT License. Pure Dart implementations written from scratch, inspired by `bezier-easing`, `motion`, `number-flow`, `liquid-glass-react`, `magicui`, `react-bits`, `animate-ui`, and `dnd-kit`.
