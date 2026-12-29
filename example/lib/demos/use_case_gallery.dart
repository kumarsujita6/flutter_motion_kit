import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

import '../theme.dart';
import 'widgets.dart';

// ---------------------------------------------------------------------------
// Use Case A: Portfolio Metric Switcher (MotionNumberFlow + SlidingPillTrack)
// ---------------------------------------------------------------------------

class MetricSwitcherDemo extends StatefulWidget {
  const MetricSwitcherDemo({super.key});

  @override
  State<MetricSwitcherDemo> createState() => _MetricSwitcherDemoState();
}

class _MetricSwitcherDemoState extends State<MetricSwitcherDemo> {
  static const List<(String label, double value, String delta, bool up)>
      _presets = [
    ('1D', 12480.00, '+2.4%', true),
    ('1M', 48920.00, '+14.2%', true),
    ('1Y', 142650.00, '+38.6%', true),
  ];

  int _rangeIndex = 1;
  double _adjustment = 0;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final preset = _presets[_rangeIndex];
    final current = (preset.$2 + _adjustment).clamp(0.0, 9999999.0);
    final isUp = preset.$4 && _adjustment >= 0;

    return ShowcaseCard(
      title: 'Portfolio Metrics',
      description:
          'Directional rolling digits paired with a velocity-continuous range selector.',
      code: '''SlidingPillTrack(
  labels: const ['1D', '1M', '1Y'],
  selectedIndex: selectedRange,
  onChanged: (i) => setState(() => selectedRange = i),
)

MotionNumberFlow(
  value: amount,
  formattedText: formatUsd(amount, decimals: true),
  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
)''',
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlidingPillTrack(
            labels: _presets.map((e) => e.$1).toList(growable: false),
            selectedIndex: _rangeIndex,
            trackColor: p.elevated,
            pillColor: p.surface,
            activeTextColor: p.textPrimary,
            inactiveTextColor: p.textSecondary,
            onChanged: (index) => setState(() {
              _rangeIndex = index;
              _adjustment = 0;
            }),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.elevated,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Total volume',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: p.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isUp
                            ? p.emeraldFill
                            : p.coral.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: (isUp ? p.emerald : p.coral)
                              .withValues(alpha: 0.30),
                        ),
                      ),
                      child: Text(
                        _adjustment == 0
                            ? preset.$3
                            : '${_adjustment > 0 ? '+' : ''}${formatUsd(_adjustment)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isUp ? p.emerald : p.coral,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MotionNumberFlow(
                    value: current,
                    formattedText: formatUsd(current, decimals: true),
                    style: TextStyle(
                      fontSize: 34,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.1,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionPill(
                      label: '+ \$1,250',
                      background: p.surface,
                      onTap: () => setState(() => _adjustment += 1250),
                    ),
                    ActionPill(
                      label: '- \$750',
                      background: p.surface,
                      onTap: () => setState(() => _adjustment -= 750),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Use Case B: Floating Glass Dock Over Scrolling Feed
// ---------------------------------------------------------------------------

class FloatingDockDemo extends StatefulWidget {
  const FloatingDockDemo({super.key});

  @override
  State<FloatingDockDemo> createState() => _FloatingDockDemoState();
}

class _FloatingDockDemoState extends State<FloatingDockDemo> {
  static const List<(IconData icon, String label)> _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.account_balance_wallet_rounded, 'Wallet'),
    (Icons.bar_chart_rounded, 'Stats'),
    (Icons.person_rounded, 'Profile'),
  ];

  static const List<(String title, String subtitle, List<Color> colors)>
      _cards = [
    (
      'Spring Release',
      'Design system update · 4 new cards',
      [Color(0xFF2563EB), Color(0xFF06B6D4)],
    ),
    (
      'Treasury Yield',
      '+4.85% APY · Monthly payout ready',
      [Color(0xFF059669), Color(0xFF34D399)],
    ),
    (
      'Creator Revenue',
      '\$18,420 cleared across 14 payouts',
      [Color(0xFFD97706), Color(0xFFF59E0B)],
    ),
    (
      'Studio Membership',
      'Annual renewal scheduled for Jan 12',
      [Color(0xFFE11D48), Color(0xFFFB7185)],
    ),
    (
      'Cloud Billing',
      'Usage 24% below monthly allocation',
      [Color(0xFF6D28D9), Color(0xFFA78BFA)],
    ),
  ];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return ShowcaseCard(
      title: 'Floating Glass Dock',
      description:
          'Scroll the feed below to watch colorful cards refract through the pinned glass navigation bar.',
      code: '''Stack(
  children: [
    ListView.builder(...),
    Positioned(
      left: 16,
      right: 16,
      bottom: 14,
      child: LiquidGlassSurface(
        borderRadius: BorderRadius.circular(999),
        blurSigma: 22,
        tintOpacity: 0.20,
        child: Row(...), // SpringPress + MorphIcon items
      ),
    ),
  ],
)''',
      preview: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 300,
          decoration: BoxDecoration(
            color: p.isDark ? const Color(0xFF08090D) : const Color(0xFFE9ECF2),
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            children: [
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
                itemCount: _cards.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final card = _cards[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: card.$3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.$1,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_outward_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          card.$2,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: LiquidGlassSurface(
                  borderRadius: BorderRadius.circular(999),
                  blurSigma: 22,
                  tintOpacity: p.isDark ? 0.20 : 0.34,
                  chromaticEdge: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List<Widget>.generate(_items.length, (index) {
                      final item = _items[index];
                      final isActive = index == _selected;
                      final activeColor =
                          p.isDark ? Colors.white : const Color(0xFF0F1117);
                      final idleColor = p.isDark
                          ? Colors.white.withValues(alpha: 0.65)
                          : const Color(0xFF333947);
                      return Expanded(
                        child: SpringPress(
                          onTap: () => setState(() => _selected = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white.withValues(
                                      alpha: p.isDark ? 0.16 : 0.56,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                MorphIcon(
                                  icon: item.$1,
                                  stateKey: '${item.$2}_$isActive',
                                  size: 18,
                                  color: isActive ? activeColor : idleColor,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isActive ? activeColor : idleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Use Case C: Spotlight Feature & Pro Plan Card (BorderBeam + SpotlightCard)
// ---------------------------------------------------------------------------

class ProPlanSpotlightDemo extends StatefulWidget {
  const ProPlanSpotlightDemo({super.key});

  @override
  State<ProPlanSpotlightDemo> createState() => _ProPlanSpotlightDemoState();
}

class _ProPlanSpotlightDemoState extends State<ProPlanSpotlightDemo> {
  int _billing = 1; // 0 = Monthly, 1 = Annual
  int _beamTick = 0;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final price = _billing == 0 ? 39 : 29;

    return ShowcaseCard(
      title: 'Spotlight & Border Beam',
      description:
          'Hover or drag to track the radial glow, and toggle billing to replay a one-shot perimeter sweep.',
      code: '''BorderBeam(
  triggerKey: beamTick,
  borderRadius: BorderRadius.circular(20),
  child: SpotlightCard(
    spotlightColor: accent,
    child: planCardContent,
  ),
)''',
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BorderBeam(
            triggerKey: _beamTick,
            borderRadius: BorderRadius.circular(20),
            beamColor: p.amber,
            strokeWidth: 1.5,
            child: SpotlightCard(
              borderRadius: BorderRadius.circular(20),
              spotlightColor: p.amber,
              maxAlpha: p.isDark ? 0.16 : 0.12,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.elevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.borderStrong),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Pro Studio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: p.amberFill,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: p.amber.withValues(alpha: 0.30),
                            ),
                          ),
                          child: Text(
                            _billing == 1 ? 'Save 25%' : 'Flexible',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: p.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        MotionNumberFlow(
                          value: price,
                          formattedText: '\$$price',
                          style: TextStyle(
                            fontSize: 36,
                            height: 1.05,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1.0,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'per seat / month',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    for (final feature in const [
                      'Unlimited workspaces and collaborators',
                      'Shared glass design tokens & motion specs',
                      'Priority support and quarterly audits',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: p.emerald,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: p.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 170,
                child: SlidingPillTrack(
                  labels: const ['Monthly', 'Annual'],
                  selectedIndex: _billing,
                  height: 36,
                  trackColor: p.elevated,
                  pillColor: p.surface,
                  activeTextColor: p.textPrimary,
                  inactiveTextColor: p.textSecondary,
                  onChanged: (i) => setState(() {
                    _billing = i;
                    _beamTick++;
                  }),
                ),
              ),
              ActionPill(
                label: 'Replay beam',
                icon: Icons.bolt_rounded,
                foreground: p.amber,
                background: p.amberFill,
                borderColor: p.amber.withValues(alpha: 0.35),
                onTap: () => setState(() => _beamTick++),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Use Case D: Checkout & State Micro-Interactions (SpringPress + MorphIcon)
// ---------------------------------------------------------------------------

class MicroInteractionsDemo extends StatefulWidget {
  const MicroInteractionsDemo({super.key});

  @override
  State<MicroInteractionsDemo> createState() => _MicroInteractionsDemoState();
}

class _MicroInteractionsDemoState extends State<MicroInteractionsDemo> {
  bool _sent = false;
  bool _saved = false;
  bool _copied = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  void _triggerCopy() {
    setState(() => _copied = true);
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final sendBg = _sent
        ? (p.isDark ? const Color(0xFF059669) : const Color(0xFF047857))
        : (p.isDark ? const Color(0xFFF5F6FA) : const Color(0xFF0F1117));
    final sendFg = _sent
        ? Colors.white
        : (p.isDark ? const Color(0xFF0B0C10) : Colors.white);

    return ShowcaseCard(
      title: 'Tactile State Controls',
      description:
          'Press-down spring rebound paired with fade, scale, and rotation icon morphs.',
      code: '''SpringPress(
  pressedScale: 0.94,
  onTap: () => setState(() => sent = !sent),
  child: Row(
    children: [
      MorphIcon(
        icon: sent ? Icons.check_circle_rounded : Icons.send_rounded,
        stateKey: sent,
      ),
      Text(sent ? 'Payment Sent' : 'Send Payment'),
    ],
  ),
)''',
      preview: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.elevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invoice #4082',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Northwind Design Co.',
                        style: TextStyle(fontSize: 12, color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$1,250.00',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SpringPress(
              pressedScale: 0.95,
              onTap: () => setState(() => _sent = !_sent),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: sendBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MorphIcon(
                      icon: _sent
                          ? Icons.check_circle_rounded
                          : Icons.arrow_upward_rounded,
                      stateKey: _sent,
                      size: 18,
                      color: sendFg,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _sent ? 'Payment Sent' : 'Send Payment',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: sendFg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ActionPill(
                  label: _saved ? 'Saved' : 'Save',
                  icon: _saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  iconKey: _saved,
                  foreground: _saved ? p.amber : p.textPrimary,
                  background: _saved ? p.amberFill : p.surface,
                  borderColor:
                      _saved ? p.amber.withValues(alpha: 0.35) : p.borderStrong,
                  onTap: () => setState(() => _saved = !_saved),
                ),
                ActionPill(
                  label: _copied ? 'Copied' : 'Copy link',
                  icon: _copied ? Icons.check_rounded : Icons.link_rounded,
                  iconKey: _copied,
                  foreground: _copied ? p.emerald : p.textPrimary,
                  background: _copied ? p.emeraldFill : p.surface,
                  borderColor: _copied
                      ? p.emerald.withValues(alpha: 0.35)
                      : p.borderStrong,
                  onTap: _triggerCopy,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Use Case E: Prioritized Payment Queue (SortableList + MotionEnter)
// ---------------------------------------------------------------------------

class PaymentQueueDemo extends StatefulWidget {
  const PaymentQueueDemo({super.key});

  @override
  State<PaymentQueueDemo> createState() => _PaymentQueueDemoState();
}

class _QueueRow {
  const _QueueRow({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;
  final Color color;
}

class _PaymentQueueDemoState extends State<PaymentQueueDemo> {
  int _entranceSeed = 0;

  final List<_QueueRow> _rows = [
    const _QueueRow(
      id: 'payroll',
      title: 'Team Payroll',
      subtitle: 'Auto-debit · Jan 01',
      amount: '\$18,400',
      icon: Icons.groups_rounded,
      color: Color(0xFF2563EB),
    ),
    const _QueueRow(
      id: 'cloud',
      title: 'Cloud Infrastructure',
      subtitle: 'Invoice due in 3 days',
      amount: '\$2,140',
      icon: Icons.cloud_rounded,
      color: Color(0xFF059669),
    ),
    const _QueueRow(
      id: 'studio',
      title: 'Studio Lease',
      subtitle: 'ACH transfer · Scheduled',
      amount: '\$4,800',
      icon: Icons.apartment_rounded,
      color: Color(0xFFD97706),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return ShowcaseCard(
      title: 'Prioritized Queue',
      description:
          'Drag handles to reorder items with lift scale, rim highlight, and staggered arrival.',
      headerTrailing: ActionPill(
        label: 'Replay',
        icon: Icons.refresh_rounded,
        background: p.elevated,
        onTap: () => setState(() => _entranceSeed++),
      ),
      code: '''SortableList<QueueRow>(
  items: rows,
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemKey: (row) => ValueKey(row.id),
  onReorder: (oldIndex, newIndex) {
    setState(() {
      final moved = rows.removeAt(oldIndex);
      rows.insert(newIndex, moved);
    });
  },
  itemBuilder: (context, row, index) => MotionEnter(
    delay: Duration(milliseconds: index * 60),
    child: QueueTile(row: row, index: index),
  ),
)''',
      preview: SortableList<_QueueRow>(
        key: ValueKey<int>(_entranceSeed),
        items: _rows,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        accentBorderColor: p.amber,
        itemKey: (row) => ValueKey<String>(row.id),
        onReorder: (oldIndex, newIndex) {
          setState(() {
            final moved = _rows.removeAt(oldIndex);
            _rows.insert(newIndex, moved);
          });
        },
        itemBuilder: (context, row, index) {
          return MotionEnter(
            delay: Duration(milliseconds: index * 65),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: p.elevated,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: row.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(row.icon, size: 18, color: row.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            row.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      row.amount,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 10),
                    ReorderableDragStartListener(
                      index: index,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          color: p.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Use Case F: Physics & Easing Stage (MotionCurves + MotionSprings)
// ---------------------------------------------------------------------------

class PhysicsEasingDemo extends StatefulWidget {
  const PhysicsEasingDemo({super.key});

  @override
  State<PhysicsEasingDemo> createState() => _PhysicsEasingDemoState();
}

class _PhysicsEasingDemoState extends State<PhysicsEasingDemo>
    with TickerProviderStateMixin {
  late final AnimationController _curveController;
  late final AnimationController _bubbleController;
  late final AnimationController _crispController;
  late final AnimationController _gentleController;
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _curveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _bubbleController = AnimationController.unbounded(vsync: this, value: 0.0);
    _crispController = AnimationController.unbounded(vsync: this, value: 0.0);
    _gentleController = AnimationController.unbounded(vsync: this, value: 0.0);
  }

  @override
  void dispose() {
    _curveController.dispose();
    _bubbleController.dispose();
    _crispController.dispose();
    _gentleController.dispose();
    super.dispose();
  }

  void _playAll() {
    final target = _atEnd ? 0.0 : 1.0;
    _atEnd = !_atEnd;

    if (MediaQuery.disableAnimationsOf(context)) {
      _curveController.value = target;
      _bubbleController.value = target;
      _crispController.value = target;
      _gentleController.value = target;
      return;
    }

    _curveController.animateTo(target);
    _bubbleController.animateWith(
      SpringSimulation(
        MotionSprings.bubble,
        _bubbleController.value,
        target,
        _bubbleController.velocity,
      ),
    );
    _crispController.animateWith(
      SpringSimulation(
        MotionSprings.crisp,
        _crispController.value,
        target,
        _crispController.velocity,
      ),
    );
    _gentleController.animateWith(
      SpringSimulation(
        MotionSprings.gentle,
        _gentleController.value,
        target,
        _gentleController.velocity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return ShowcaseCard(
      title: 'Curves & Spring Physics',
      description:
          'Compare easing deceleration tails against live underdamped and critically damped springs.',
      headerTrailing: ActionPill(
        label: 'Play all',
        icon: Icons.play_arrow_rounded,
        foreground: p.amber,
        background: p.amberFill,
        borderColor: p.amber.withValues(alpha: 0.35),
        onTap: _playAll,
      ),
      code: '''// Curated easing preset
CurvedAnimation(
  parent: controller,
  curve: MotionCurves.easeOutExpo,
);

// Velocity-continuous spring simulation
controller.animateWith(
  SpringSimulation(MotionSprings.bubble, from, to, velocity),
);''',
      preview: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.elevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TrackLabel(text: 'Curves'),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'easeOutExpo',
              color: p.blue,
              animation: _curveController,
              curve: MotionCurves.easeOutExpo,
            ),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'easeOutQuint',
              color: p.violet,
              animation: _curveController,
              curve: MotionCurves.easeOutQuint,
            ),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'snappyOut',
              color: p.coral,
              animation: _curveController,
              curve: MotionCurves.snappyOut,
            ),
            const SizedBox(height: 16),
            _TrackLabel(text: 'Springs'),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'bubble',
              color: p.amber,
              animation: _bubbleController,
            ),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'crisp',
              color: p.emerald,
              animation: _crispController,
            ),
            const SizedBox(height: 8),
            _MotionTrackRow(
              name: 'gentle',
              color: p.textSecondary,
              animation: _gentleController,
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackLabel extends StatelessWidget {
  const _TrackLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return Text(
      text,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: p.textMuted,
      ),
    );
  }
}

class _MotionTrackRow extends StatelessWidget {
  const _MotionTrackRow({
    required this.name,
    required this.color,
    required this.animation,
    this.curve,
  });

  final String name;
  final Color color;
  final Animation<double> animation;
  final Curve? curve;

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    return Row(
      children: [
        SizedBox(
          width: 92,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: p.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const puckSize = 16.0;
              final travel =
                  (constraints.maxWidth - puckSize).clamp(0.0, 9999.0);
              return Container(
                height: 22,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    final raw = animation.value;
                    final t = curve != null
                        ? curve!.transform(raw.clamp(0.0, 1.0))
                        : raw;
                    final maxLeft = (travel - 6.0).clamp(0.0, 9999.0);
                    final x = (t * maxLeft).clamp(-4.0, maxLeft + 4.0);
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Positioned(
                          left: 3.0 + x.clamp(0.0, maxLeft),
                          child: Container(
                            width: puckSize,
                            height: puckSize,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.35),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
