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
      title: 'flutter_motion_kit',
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

class _SegmentSummary {
  const _SegmentSummary({
    required this.label,
    required this.primaryLabel,
    required this.primaryValue,
    required this.secondaryLabel,
    required this.secondaryValue,
    required this.accent,
  });

  final String label;
  final String primaryLabel;
  final int primaryValue;
  final String secondaryLabel;
  final String secondaryValue;
  final Color accent;
}

class _AccountItem {
  const _AccountItem({
    required this.id,
    required this.name,
    required this.detail,
    required this.amount,
  });

  final String id;
  final String name;
  final String detail;
  final String amount;
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  static const List<_SegmentSummary> _segments = [
    _SegmentSummary(
      label: 'Overview',
      primaryLabel: 'Net inflow',
      primaryValue: 18420,
      secondaryLabel: 'Settlement',
      secondaryValue: 'T+1 · Active',
      accent: Color(0xFFE8C97A),
    ),
    _SegmentSummary(
      label: 'Activity',
      primaryLabel: 'Cleared today',
      primaryValue: 6340,
      secondaryLabel: 'Pending items',
      secondaryValue: '3 queued',
      accent: Color(0xFF34D399),
    ),
    _SegmentSummary(
      label: 'Analytics',
      primaryLabel: 'Avg. ticket',
      primaryValue: 1290,
      secondaryLabel: 'Run rate',
      secondaryValue: '+14.2% MoM',
      accent: Color(0xFF60A5FA),
    ),
  ];

  int _balance = 24850;
  int _segment = 0;
  int _beamTick = 0;
  bool _isSettled = false;

  final List<_AccountItem> _queue = [
    const _AccountItem(
      id: 'checking',
      name: 'Operating Checking',
      detail: 'Ending in 4821',
      amount: '\$14,200',
    ),
    const _AccountItem(
      id: 'reserve',
      name: 'Treasury Reserve',
      detail: 'Ending in 1094',
      amount: '\$8,450',
    ),
    const _AccountItem(
      id: 'card',
      name: 'Corporate Card',
      detail: 'Ending in 7732',
      amount: '\$2,200',
    ),
  ];

  String _formatUsd(int amount) {
    final negative = amount < 0;
    final digits = amount.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(digits[i]);
    }
    return '${negative ? '-' : ''}\$$buf';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final surface = isDark ? const Color(0xFF0E0E12) : Colors.white;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.07);
    final muted = isDark
        ? Colors.white.withValues(alpha: 0.58)
        : Colors.black.withValues(alpha: 0.55);
    final activeSegment = _segments[_segment];

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -140,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFE8C97A).withValues(
                        alpha: isDark ? 0.14 : 0.18,
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 260,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF34D399).withValues(
                        alpha: isDark ? 0.09 : 0.12,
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
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'flutter_motion_kit',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Interactive component playground',
                                style: TextStyle(fontSize: 13, color: muted),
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
                              icon: isDark
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                              stateKey: isDark,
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
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Available balance',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: muted,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: (_isSettled
                                              ? const Color(0xFF34D399)
                                              : const Color(0xFFE8C97A))
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      _isSettled ? 'Settled' : 'Scheduled',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _isSettled
                                            ? const Color(0xFF34D399)
                                            : const Color(0xFFE8C97A),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              MotionNumberFlow(
                                value: _balance,
                                formattedText: _formatUsd(_balance),
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.2,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _ActionButton(
                                    label: '+ \$1,250',
                                    onTap: () => setState(() {
                                      _balance += 1250;
                                      _beamTick++;
                                    }),
                                  ),
                                  _ActionButton(
                                    label: '- \$750',
                                    onTap: () => setState(() {
                                      _balance =
                                          (_balance - 750).clamp(0, 9999999);
                                      _beamTick++;
                                    }),
                                  ),
                                  _ActionButton(
                                    label: _isSettled ? 'Confirmed' : 'Send',
                                    icon: _isSettled
                                        ? Icons.check_circle_rounded
                                        : Icons.arrow_upward_rounded,
                                    iconKey: _isSettled,
                                    accent: _isSettled
                                        ? const Color(0xFF34D399)
                                        : const Color(0xFFE8C97A),
                                    onTap: () => setState(() {
                                      _isSettled = !_isSettled;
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
                        labels: _segments
                            .map((segment) => segment.label)
                            .toList(growable: false),
                        selectedIndex: _segment,
                        onChanged: (i) => setState(() => _segment = i),
                      ),
                    ),
                    const SizedBox(height: 14),
                    MotionEnter(
                      delay: const Duration(milliseconds: 140),
                      child: Row(
                        children: [
                          Expanded(
                            child: SpotlightCard(
                              spotlightColor: activeSegment.accent,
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
                                      activeSegment.primaryLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    MotionNumberFlow(
                                      value: activeSegment.primaryValue,
                                      formattedText: _formatUsd(
                                        activeSegment.primaryValue,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.5,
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
                                      activeSegment.secondaryLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      activeSegment.secondaryValue,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 17,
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
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Payout priority',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'Drag to reorder',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SortableList<_AccountItem>(
                      items: _queue,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemKey: (item) => ValueKey(item.id),
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          final moved = _queue.removeAt(oldIndex);
                          _queue.insert(newIndex, moved);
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.detail,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  item.amount,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ReorderableDragStartListener(
                                  index: index,
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    color: muted,
                                    size: 20,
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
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
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: (accent ?? (isDark ? Colors.white : Colors.black))
                .withValues(alpha: 0.24),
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
