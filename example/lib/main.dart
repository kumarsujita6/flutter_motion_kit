// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

import 'demos/fintech_flows.dart';
import 'demos/glass_lab.dart';
import 'demos/use_case_gallery.dart';
import 'demos/widgets.dart';
import 'theme.dart';

void main() {
  runApp(const MotionShowcaseApp());
}

class MotionShowcaseApp extends StatefulWidget {
  const MotionShowcaseApp({super.key});

  @override
  State<MotionShowcaseApp> createState() => _MotionShowcaseAppState();
}

class _MotionShowcaseAppState extends State<MotionShowcaseApp> {
  ThemeMode _mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_motion_kit',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF4F5F8),
        colorSchemeSeed: const Color(0xFF9A6B16),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07070A),
        colorSchemeSeed: const Color(0xFFE8C97A),
        useMaterial3: true,
      ),
      home: ShowcaseScreen(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: () {
          setState(() {
            _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          });
        },
      ),
    );
  }
}

class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _installKey = GlobalKey();
  final GlobalKey _glassKey = GlobalKey();
  final GlobalKey _fintechKey = GlobalKey();
  final GlobalKey _countersKey = GlobalKey();
  final GlobalKey _controlsKey = GlobalKey();
  final GlobalKey _physicsKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 520),
      curve: MotionCurves.easeOutQuint,
      alignment: 0.05,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width < 600 ? 16.0 : 28.0;

    return Scaffold(
      backgroundColor: p.canvas,
      body: Stack(
        children: [
          // Subtle layered radial ambient mesh behind the whole studio canvas.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _AmbientMeshPainter(isDark: p.isDark),
              ),
            ),
          ),
          // Scrollable content.
          SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              20,
              horizontalPadding,
              116,
            ),
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Top Studio Bar
                      Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: p.amber,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              'flutter_motion_kit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.amberFill,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: p.amber.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Text(
                              'v0.3.0',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.amber,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          SpringPress(
                            onTap: widget.onToggleTheme,
                            child: LiquidGlassSurface(
                              borderRadius: BorderRadius.circular(999),
                              blurSigma: 18,
                              tintOpacity: p.isDark ? 0.22 : 0.45,
                              chromaticEdge: false,
                              padding: const EdgeInsets.all(9),
                              child: MorphIcon(
                                icon: widget.isDark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                stateKey: widget.isDark,
                                size: 17,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 44),

                      // Hero Section
                      KeyedSubtree(
                        key: _installKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 740),
                              child: Text(
                                'Fluid motion & liquid glass for Flutter.',
                                style: TextStyle(
                                  fontSize: width < 520 ? 34 : 50,
                                  height: 1.06,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: width < 520 ? -1.2 : -1.8,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 640),
                              child: Text(
                                'Zero-dependency physics primitives, rolling counters, and frosted glass surfaces built for 120Hz mobile and web.',
                                style: TextStyle(
                                  fontSize: width < 520 ? 15 : 17,
                                  height: 1.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            const CopyInstallBar(),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                ActionPill(
                                  label: 'Liquid Glass',
                                  icon: Icons.layers_rounded,
                                  background: p.surface,
                                  onTap: () => _scrollTo(_glassKey),
                                ),
                                ActionPill(
                                  label: 'Fintech',
                                  icon: Icons.account_balance_wallet_rounded,
                                  background: p.surface,
                                  onTap: () => _scrollTo(_fintechKey),
                                ),
                                ActionPill(
                                  label: 'Counters',
                                  icon: Icons.pin_rounded,
                                  background: p.surface,
                                  onTap: () => _scrollTo(_countersKey),
                                ),
                                ActionPill(
                                  label: 'Controls',
                                  icon: Icons.touch_app_rounded,
                                  background: p.surface,
                                  onTap: () => _scrollTo(_controlsKey),
                                ),
                                ActionPill(
                                  label: 'Physics',
                                  icon: Icons.waves_rounded,
                                  background: p.surface,
                                  onTap: () => _scrollTo(_physicsKey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 44),

                      // 2. Hero Interactive Demo: Live Liquid Glass Lab
                      KeyedSubtree(
                        key: _glassKey,
                        child: const LiquidGlassLab(),
                      ),
                      const SizedBox(height: 40),

                      // 3. Fintech Motion Flows
                      KeyedSubtree(
                        key: _fintechKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Fintech Motion Flows',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.6,
                                      color: p.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'End-to-end tactile wallet linking, numeric entry, precision scrubbing, and celebration flows.',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: p.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const _ResponsivePair(
                              left: WalletPocketFlowDemo(),
                              right: GoalScrubbingFlowDemo(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),

                      // 4. Real-World Use Case Gallery
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Interactive Component Gallery',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: p.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Toggle between Preview and Code on any card to inspect or copy the exact Dart snippet.',
                              style: TextStyle(
                                fontSize: 14,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      KeyedSubtree(
                        key: _countersKey,
                        child: const _ResponsivePair(
                          left: MetricSwitcherDemo(),
                          right: FloatingDockDemo(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      KeyedSubtree(
                        key: _controlsKey,
                        child: const _ResponsivePair(
                          left: ProPlanSpotlightDemo(),
                          right: MicroInteractionsDemo(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      KeyedSubtree(
                        key: _physicsKey,
                        child: const _ResponsivePair(
                          left: PaymentQueueDemo(),
                          right: PhysicsEasingDemo(),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Minimalist footer line
                      Center(
                        child: Text(
                          'MIT License · Pure Flutter SDK · Built for light & AMOLED dark themes',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: p.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 4. Floating Glass Footer / Sticky Dock
          Positioned(
            left: 12,
            right: 12,
            bottom: 18,
            child: SafeArea(
              top: false,
              child: Center(
                child: LiquidGlassSurface(
                  borderRadius: BorderRadius.circular(999),
                  blurSigma: 24,
                  tintOpacity: p.isDark ? 0.22 : 0.42,
                  chromaticEdge: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _DockLink(
                          label: 'Glass Lab',
                          onTap: () => _scrollTo(_glassKey),
                        ),
                        _DockLink(
                          label: 'Fintech',
                          onTap: () => _scrollTo(_fintechKey),
                        ),
                        _DockLink(
                          label: 'Components',
                          onTap: () => _scrollTo(_countersKey),
                        ),
                        _DockLink(
                          label: 'Physics',
                          onTap: () => _scrollTo(_physicsKey),
                        ),
                        _DockLink(
                          label: 'Install',
                          accent: p.amber,
                          onTap: () => _scrollTo(_installKey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({
    required this.left,
    required this.right,
  });

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 820) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: 20),
              Expanded(child: right),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            left,
            const SizedBox(height: 20),
            right,
          ],
        );
      },
    );
  }
}

class _DockLink extends StatelessWidget {
  const _DockLink({
    required this.label,
    required this.onTap,
    this.accent,
  });

  final String label;
  final VoidCallback onTap;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return SpringPress(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: accent ?? p.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AmbientMeshPainter extends CustomPainter {
  const _AmbientMeshPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final spots = [
      (
        Offset(size.width * 0.85, 60),
        340.0,
        const Color(0xFFE8C97A),
        isDark ? 0.08 : 0.10
      ),
      (
        Offset(size.width * 0.12, 240),
        300.0,
        const Color(0xFF2563EB),
        isDark ? 0.07 : 0.06
      ),
      (
        Offset(size.width * 0.78, size.height * 0.62),
        340.0,
        const Color(0xFF10B981),
        isDark ? 0.06 : 0.05
      ),
      (
        Offset(size.width * 0.22, size.height * 0.88),
        320.0,
        const Color(0xFFF43F5E),
        isDark ? 0.05 : 0.05
      ),
    ];

    for (final (center, radius, color, alpha) in spots) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: alpha),
              Colors.transparent,
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientMeshPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}
