import 'dart:io';
import 'dart:ui' as ui;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_test/flutter_test.dart';

const Size _logicalSize = Size(380, 220);
const double _pixelRatio = 1.5;
const Duration _frameStep = Duration(milliseconds: 33);
const Color _obsidian = Color(0xFF09090B);
const Color _amber = Color(0xFFE8C97A);
const Color _emerald = Color(0xFF34D399);
const Color _coral = Color(0xFFF87171);

Future<void> _loadFontIfPresent(
  String family,
  List<String> paths,
) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final path in paths) {
    final file = File(path);
    if (file.existsSync()) {
      final bytes = await file.readAsBytes();
      loader.addFont(
        Future<ByteData>.value(
          ByteData.sublistView(bytes),
        ),
      );
      loaded = true;
    }
  }
  if (loaded) {
    await loader.load();
  }
}

Future<void> _captureFrame(
  WidgetTester tester,
  GlobalKey boundaryKey,
  Directory outputDir,
  int frameIndex,
) async {
  await tester.runAsync(() async {
    final boundary = boundaryKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: _pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw StateError('Failed to encode PNG bytes for frame $frameIndex');
    }
    final name = frameIndex.toString().padLeft(4, '0');
    final file = File('${outputDir.path}/frame_$name.png');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
  });
}

Directory _prepareOutputDir(String demoName) {
  final dir = Directory('build/demo_frames/$demoName');
  if (dir.existsSync()) {
    dir.deleteSync(recursive: true);
  }
  dir.createSync(recursive: true);
  return dir;
}

Widget _demoShell({
  required GlobalKey boundaryKey,
  required Widget child,
  Offset amberOffset = const Offset(72, -52),
  Offset emeraldOffset = const Offset(-84, 62),
  double amberAlpha = 0.22,
  double emeraldAlpha = 0.16,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'DemoSans',
      scaffoldBackgroundColor: _obsidian,
      useMaterial3: true,
    ),
    home: Scaffold(
      backgroundColor: _obsidian,
      body: Center(
        child: RepaintBoundary(
          key: boundaryKey,
          child: SizedBox(
            width: _logicalSize.width,
            height: _logicalSize.height,
            child: DecoratedBox(
              decoration: const BoxDecoration(color: _obsidian),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _AmbientBackdropPainter(
                        amberOffset: amberOffset,
                        emeraldOffset: emeraldOffset,
                        amberAlpha: amberAlpha,
                        emeraldAlpha: emeraldAlpha,
                      ),
                    ),
                  ),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _AmbientBackdropPainter extends CustomPainter {
  const _AmbientBackdropPainter({
    required this.amberOffset,
    required this.emeraldOffset,
    required this.amberAlpha,
    required this.emeraldAlpha,
  });

  final Offset amberOffset;
  final Offset emeraldOffset;
  final double amberAlpha;
  final double emeraldAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final amberCenter = center + amberOffset;
    final amberRect = Rect.fromCircle(center: amberCenter, radius: 135);
    canvas.drawCircle(
      amberCenter,
      135,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _amber.withValues(alpha: amberAlpha),
            Colors.transparent,
          ],
        ).createShader(amberRect),
    );

    final emeraldCenter = center + emeraldOffset;
    final emeraldRect = Rect.fromCircle(center: emeraldCenter, radius: 120);
    canvas.drawCircle(
      emeraldCenter,
      120,
      Paint()
        ..shader = RadialGradient(
          colors: [
            _emerald.withValues(alpha: emeraldAlpha),
            Colors.transparent,
          ],
        ).createShader(emeraldRect),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientBackdropPainter oldDelegate) {
    return oldDelegate.amberOffset != amberOffset ||
        oldDelegate.emeraldOffset != emeraldOffset ||
        oldDelegate.amberAlpha != amberAlpha ||
        oldDelegate.emeraldAlpha != emeraldAlpha;
  }
}

String _formatUsd(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '\$$buffer';
}

void main() {
  setUpAll(() async {
    final hasSegoeRegular = File(r'C:\Windows\Fonts\segoeui.ttf').existsSync();
    if (hasSegoeRegular) {
      await _loadFontIfPresent('DemoSans', const [
        r'C:\Windows\Fonts\segoeui.ttf',
        r'C:\Windows\Fonts\segoeuib.ttf',
      ]);
    } else {
      await _loadFontIfPresent('DemoSans', const [
        r'C:\Windows\Fonts\arial.ttf',
        r'C:\Windows\Fonts\arialbd.ttf',
      ]);
    }

    await _loadFontIfPresent('MaterialIcons', const [
      r'C:\src\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
    ]);
  });

  testWidgets('render demo-number-flow', (tester) async {
    tester.view.physicalSize = Size(
      _logicalSize.width * _pixelRatio,
      _logicalSize.height * _pixelRatio,
    );
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final outputDir = _prepareOutputDir('number-flow');
    final valueNotifier = ValueNotifier<int>(12480);
    final deltaNotifier = ValueNotifier<(String, Color)>(
      ('+\$1,130', _emerald),
    );
    addTearDown(valueNotifier.dispose);
    addTearDown(deltaNotifier.dispose);

    await tester.pumpWidget(
      _demoShell(
        boundaryKey: boundaryKey,
        amberOffset: const Offset(92, -46),
        emeraldOffset: const Offset(-96, 54),
        child: SizedBox(
          width: 308,
          child: LiquidGlassSurface(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Treasury balance',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.62),
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<(String, Color)>(
                      valueListenable: deltaNotifier,
                      builder: (context, delta, _) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: delta.$2.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: delta.$2.withValues(alpha: 0.28),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            delta.$1,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: delta.$2,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<int>(
                  valueListenable: valueNotifier,
                  builder: (context, amount, _) {
                    return MotionNumberFlow(
                      value: amount,
                      formattedText: _formatUsd(amount),
                      style: const TextStyle(
                        fontSize: 42,
                        height: 1.08,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.4,
                        color: Color(0xFFF4F4F5),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'USD  ·  Live ledger',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    const totalFrames = 60;
    for (var i = 0; i < totalFrames; i++) {
      if (i == 5) {
        valueNotifier.value = 14920;
        deltaNotifier.value = ('+\$2,440', _emerald);
      } else if (i == 24) {
        valueNotifier.value = 11350;
        deltaNotifier.value = ('-\$3,570', _coral);
      } else if (i == 43) {
        valueNotifier.value = 12480;
        deltaNotifier.value = ('+\$1,130', _emerald);
      }
      await tester.pump(_frameStep);
      await _captureFrame(tester, boundaryKey, outputDir, i);
    }
  });

  testWidgets('render demo-sliding-pill', (tester) async {
    tester.view.physicalSize = Size(
      _logicalSize.width * _pixelRatio,
      _logicalSize.height * _pixelRatio,
    );
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final outputDir = _prepareOutputDir('sliding-pill');
    final indexNotifier = ValueNotifier<int>(0);
    addTearDown(indexNotifier.dispose);

    const labels = ['Overview', 'Activity', 'Analytics'];
    const titles = ['Net inflow', 'Cleared today', 'Avg. ticket'];
    const values = [18420, 6340, 1290];
    const metas = ['T+1 · Active', '14 transfers', '+14.2% MoM'];
    const accents = [_amber, _emerald, Color(0xFF60A5FA)];

    await tester.pumpWidget(
      _demoShell(
        boundaryKey: boundaryKey,
        amberOffset: const Offset(-78, -56),
        emeraldOffset: const Offset(92, 58),
        amberAlpha: 0.16,
        emeraldAlpha: 0.14,
        child: SizedBox(
          width: 316,
          child: ValueListenableBuilder<int>(
            valueListenable: indexNotifier,
            builder: (context, selected, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SlidingPillTrack(
                    labels: labels,
                    selectedIndex: selected,
                    onChanged: (next) => indexNotifier.value = next,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111116).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titles[selected],
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.58),
                                ),
                              ),
                              const SizedBox(height: 6),
                              MotionNumberFlow(
                                value: values[selected],
                                formattedText: _formatUsd(values[selected]),
                                style: const TextStyle(
                                  fontSize: 28,
                                  height: 1.08,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.8,
                                  color: Color(0xFFF4F4F5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: accents[selected],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              metas[selected],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.72),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    const totalFrames = 60;
    for (var i = 0; i < totalFrames; i++) {
      if (i == 5) {
        indexNotifier.value = 1;
      } else if (i == 23) {
        indexNotifier.value = 2;
      } else if (i == 41) {
        indexNotifier.value = 0;
      }
      await tester.pump(_frameStep);
      await _captureFrame(tester, boundaryKey, outputDir, i);
    }
  });

  testWidgets('render demo-glass-beam', (tester) async {
    tester.view.physicalSize = Size(
      _logicalSize.width * _pixelRatio,
      _logicalSize.height * _pixelRatio,
    );
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final outputDir = _prepareOutputDir('glass-beam');
    const totalFrames = 54;
    const beamDuration = Duration(milliseconds: 54 * 33);

    await tester.pumpWidget(
      _demoShell(
        boundaryKey: boundaryKey,
        amberOffset: const Offset(90, -52),
        emeraldOffset: const Offset(-90, 56),
        amberAlpha: 0.42,
        emeraldAlpha: 0.36,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Extra vivid orbs behind the glass to showcase true translucency.
            Positioned(
              left: 34,
              top: 26,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF2563EB).withValues(alpha: 0.56),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 36,
              bottom: 20,
              child: Container(
                width: 102,
                height: 102,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFF43F5E).withValues(alpha: 0.42),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 304,
              child: BorderBeam(
                loop: true,
                duration: beamDuration,
                strokeWidth: 1.5,
                borderRadius: BorderRadius.circular(24),
                child: LiquidGlassSurface(
                  borderRadius: BorderRadius.circular(24),
                  blurSigma: 22,
                  tintOpacity: 0.18,
                  chromaticEdge: true,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: _amber,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Operating account',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.80),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '•• 4821',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.68),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        '\$24,850.00',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.0,
                          color: Color(0xFFF4F4F5),
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: _emerald,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Instant settlement enabled',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    for (var i = 0; i < totalFrames; i++) {
      await tester.pump(_frameStep);
      await _captureFrame(tester, boundaryKey, outputDir, i);
    }
  });

  testWidgets('render demo-spring-morph', (tester) async {
    tester.view.physicalSize = Size(
      _logicalSize.width * _pixelRatio,
      _logicalSize.height * _pixelRatio,
    );
    tester.view.devicePixelRatio = _pixelRatio;
    addTearDown(tester.view.reset);

    final boundaryKey = GlobalKey();
    final buttonKey = GlobalKey();
    final outputDir = _prepareOutputDir('spring-morph');
    final confirmedNotifier = ValueNotifier<bool>(false);
    final pressingNotifier = ValueNotifier<bool>(false);
    addTearDown(confirmedNotifier.dispose);
    addTearDown(pressingNotifier.dispose);

    await tester.pumpWidget(
      _demoShell(
        boundaryKey: boundaryKey,
        amberOffset: const Offset(-64, -50),
        emeraldOffset: const Offset(82, 54),
        amberAlpha: 0.18,
        emeraldAlpha: 0.20,
        child: SizedBox(
          width: 288,
          child: LiquidGlassSurface(
            borderRadius: BorderRadius.circular(22),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: ValueListenableBuilder<bool>(
              valueListenable: confirmedNotifier,
              builder: (context, confirmed, _) {
                final accent = confirmed ? _emerald : _amber;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SpringPress(
                          key: buttonKey,
                          pressedScale: 0.91,
                          enableHaptics: false,
                          onTap: () => confirmedNotifier.value = !confirmed,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.45),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MorphIcon(
                                  icon: confirmed
                                      ? Icons.check_circle_rounded
                                      : Icons.arrow_upward_rounded,
                                  stateKey: confirmed,
                                  size: 18,
                                  color: accent,
                                ),
                                const SizedBox(width: 9),
                                Text(
                                  confirmed ? 'Confirmed' : 'Send transfer',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IgnorePointer(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: pressingNotifier,
                            builder: (context, pressing, _) {
                              return AnimatedOpacity(
                                duration: const Duration(milliseconds: 110),
                                opacity: pressing ? 1.0 : 0.0,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.14),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.35),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      confirmed
                          ? 'Settlement verified · \$1,250'
                          : 'Ready to send · \$1,250',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.58),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    TestGesture? activeGesture;
    const totalFrames = 58;
    for (var i = 0; i < totalFrames; i++) {
      if (i == 5 || i == 30) {
        pressingNotifier.value = true;
        activeGesture = await tester.startGesture(
          tester.getCenter(find.byKey(buttonKey)),
        );
      } else if (i == 9 || i == 34) {
        pressingNotifier.value = false;
        await activeGesture?.up();
        activeGesture = null;
      }
      await tester.pump(_frameStep);
      await _captureFrame(tester, boundaryKey, outputDir, i);
    }
  });
}
