# Contributing

Thanks for taking the time to contribute to `flutter_motion_kit`.

## Local Setup

Requires Flutter `>=3.27.0` and Dart `>=3.6.0`.

```bash
flutter pub get
flutter analyze
flutter test -r compact
```

To verify the example app:

```bash
cd example
flutter pub get
flutter analyze
```

## Guidelines

- **Zero runtime dependencies:** Only import from the Dart and Flutter SDKs under `lib/`.
- **Reduced motion:** Every new or modified animation must check `MediaQuery.disableAnimationsOf(context)` and settle immediately when disabled.
- **Formatting & analysis:** Keep `dart format --output=none --set-exit-if-changed lib test example/lib tool` clean and resolve all analyzer issues in both the root package and `example/`.
- **Widget tests:** Include focused tests covering state changes, narrow widths where relevant, and reduced-motion fallback.
- **Package footprint:** Place documentation images or GIFs under `doc/media/`, never inside `assets/`.

## Pull Requests

Keep PRs focused and include a short summary of the behavior change, test results, and screenshots or GIFs for visual adjustments.
