// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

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
      title: 'Flutter Motion Kit',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        colorSchemeSeed: const Color(0xFFE8C97A),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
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
  int _balance = 24850;
  int _segment = 0;
  int _beamTick = 0;
  bool _isPaid = false;
  final List<String> _cards = [
    'Titanium Vault \u00B7 \u2022\u2022 4821',
    'Sapphire Reserve \u00B7 \u2022\u2022 1094',
    'RuPay Everyday \u00B7 \u2022\u2022 7732',
  ];

  String _formatInr(int amount) {
    final negative = amount < 0;
    final digits = amount.abs().toString();
    if (digits.length <= 3) {
      return '${negative ? '-' : ''}\u20B9$digits';
    }
    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final buf = StringBuffer();
    for (var i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) {
        buf.write(',');
      }
      buf.write(rest[i]);
    }
    return '${negative ? '-' : ''}\u20B9$buf,$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    final surface = widget.isDark ? const Color(0xFF101015) : Colors.white;
    final border = widget.isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final muted = widget.isDark
        ? Colors.white.withValues(alpha: 0.6)
        : Colors.black.withValues(alpha: 0.58);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE8C97A).withValues(
                        alpha: widget.isDark ? 0.16 : 0.22,
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FLUTTER MOTION KIT',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1.6,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE8C97A),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Interactive Showcase',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SpringPress(
                          onTap: widget.onToggleTheme,
                          child: LiquidGlassSurface(
                            borderRadius: BorderRadius.circular(999),
                            padding: const EdgeInsets.all(10),
                            child: MorphIcon(
                              icon: widget.isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              stateKey: widget.isDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    MotionEnter(
                      child: BorderBeam(
                        triggerKey: _beamTick,
                        borderRadius: BorderRadius.circular(24),
                        child: LiquidGlassSurface(
                          borderRadius: BorderRadius.circular(24),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NUMBER FLOW + LIQUID GLASS + BORDER BEAM',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1.2,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              MotionNumberFlow(
                                value: _balance,
                                formattedText: _formatInr(_balance),
                                style: const TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.0,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _ActionChipButton(
                                    label: '+ \u20B91,250',
                                    onTap: () => setState(() {
                                      _balance += 1250;
                                      _beamTick++;
                                    }),
                                  ),
                                  _ActionChipButton(
                                    label: '- \u20B9750',
                                    onTap: () => setState(() {
                                      _balance = (_balance - 750).clamp(0, 9999999);
                                      _beamTick++;
                                    }),
                                  ),
                                  _ActionChipButton(
                                    label: _isPaid ? 'Paid' : 'Mark Paid',
                                    icon: _isPaid
                                        ? Icons.check_circle_rounded
                                        : Icons.payments_rounded,
                                    iconKey: _isPaid,
                                    accent: _isPaid
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFFE8C97A),
                                    onTap: () => setState(() {
                                      _isPaid = !_isPaid;
                                      _beamTick++;
                                    }),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    MotionEnter(
                      delay: const Duration(milliseconds: 70),
                      child: SlidingPillTrack(
                        labels: const ['Due', 'Unbilled', 'All'],
                        selectedIndex: _segment,
                        onChanged: (i) => setState(() => _segment = i),
                      ),
                    ),
                    const SizedBox(height: 20),
                    MotionEnter(
                      delay: const Duration(milliseconds: 140),
                      child: Row(
                        children: [
                          Expanded(
                            child: SpotlightCard(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SPOTLIGHT CARD',
                                      style: TextStyle(fontSize: 10, color: muted),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Touch or hover',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SpotlightCard(
                              spotlightColor: const Color(0xFF34D399),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ACTIVE FILTER',
                                      style: TextStyle(fontSize: 10, color: muted),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      const ['Due', 'Unbilled', 'All'][_segment],
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'SORTABLE LIST (DRAG HANDLES)',
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SortableList<String>(
                      items: _cards,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemKey: (item) => ValueKey(item),
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          final moved = _cards.removeAt(oldIndex);
                          _cards.insert(newIndex, moved);
                        });
                      },
                      itemBuilder: (context, item, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    color: muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  const _ActionChipButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.iconKey,
    this.accent,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Object? iconKey;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SpringPress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: (accent ?? (isDark ? Colors.white : Colors.black))
                .withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              MorphIcon(
                icon: icon!,
                stateKey: iconKey ?? label,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
