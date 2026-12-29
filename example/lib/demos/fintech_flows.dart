import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';

import '../theme.dart';
import 'widgets.dart';

const Color _fintechAccent = Color(0xFFFF5A1F);

String _formatInr(num amount) {
  final negative = amount < 0;
  final digits = amount.abs().round().toString();
  if (digits.length <= 3) {
    return '${negative ? '-' : ''}\u20B9$digits';
  }
  final lastThree = digits.substring(digits.length - 3);
  final rest = digits.substring(0, digits.length - 3);
  final buffer = StringBuffer();
  for (var i = 0; i < rest.length; i++) {
    if (i > 0 && (rest.length - i) % 2 == 0) {
      buffer.write(',');
    }
    buffer.write(rest[i]);
  }
  return '${negative ? '-' : ''}\u20B9$buffer,$lastThree';
}

// ---------------------------------------------------------------------------
// Flow 1: Bank Wallet Pocket -> Tactile Keypad -> Transaction Success Stage
// ---------------------------------------------------------------------------

class WalletPocketFlowDemo extends StatefulWidget {
  const WalletPocketFlowDemo({super.key});

  @override
  State<WalletPocketFlowDemo> createState() => _WalletPocketFlowDemoState();
}

class _WalletPocketFlowDemoState extends State<WalletPocketFlowDemo> {
  static const List<WalletPocketCard> _cards = [
    WalletPocketCard(
      id: 'horizon',
      title: 'Horizon Bank',
      subtitle: 'Checking',
      last4: '4821',
      gradientColors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
      badgeLabel: 'Horizon',
      badgeColor: Color(0xFF60A5FA),
      icon: Icons.account_balance_rounded,
    ),
    WalletPocketCard(
      id: 'crest',
      title: 'Crest Reserve',
      subtitle: 'Savings',
      last4: '9034',
      gradientColors: [Color(0xFF0F766E), Color(0xFF134E4A)],
      badgeLabel: 'Crest',
      badgeColor: Color(0xFF34D399),
      icon: Icons.savings_rounded,
    ),
    WalletPocketCard(
      id: 'meridian',
      title: 'Meridian Card',
      subtitle: 'Credit',
      last4: '1172',
      gradientColors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
      badgeLabel: 'Meridian',
      badgeColor: Color(0xFFA78BFA),
      icon: Icons.credit_card_rounded,
    ),
  ];

  int _step = 0; // 0 = Pocket, 1 = Keypad, 2 = Success
  int _selectedCard = 0;
  bool _isLinked = false;
  String _rawInput = '2500';
  String? _pendingOperator;
  double? _pendingOperand;

  double get _currentValue => double.tryParse(_rawInput) ?? 0.0;

  double get _resolvedAmount {
    final rhs = _currentValue;
    if (_pendingOperator == null || _pendingOperand == null) return rhs;
    final lhs = _pendingOperand!;
    return switch (_pendingOperator) {
      '+' => lhs + rhs,
      '-' => (lhs - rhs).clamp(0.0, 9999999.0),
      '\u00D7' => lhs * rhs,
      '\u00F7' => rhs == 0 ? lhs : lhs / rhs,
      _ => rhs,
    };
  }

  String _formatRawDisplay() {
    if (_rawInput.isEmpty) return '0';
    final parts = _rawInput.split('.');
    final wholeNum = int.tryParse(parts[0]) ?? 0;
    final formattedWhole = _formatInr(wholeNum);
    if (parts.length > 1) {
      return '$formattedWhole.${parts[1]}';
    }
    return formattedWhole;
  }

  void _onDigit(String digit) {
    setState(() {
      if (_rawInput == '0') {
        _rawInput = digit;
      } else if (_rawInput.contains('.')) {
        final decimals = _rawInput.split('.')[1];
        if (decimals.length < 2) {
          _rawInput = '$_rawInput$digit';
        }
      } else if (_rawInput.length < 7) {
        _rawInput = '$_rawInput$digit';
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (!_rawInput.contains('.')) {
        _rawInput = _rawInput.isEmpty ? '0.' : '$_rawInput.';
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_rawInput.length <= 1) {
        _rawInput = '0';
      } else {
        _rawInput = _rawInput.substring(0, _rawInput.length - 1);
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      _pendingOperand = _resolvedAmount;
      _pendingOperator = op;
      _rawInput = '0';
    });
  }

  void _confirmPayment() {
    final finalAmount = _resolvedAmount;
    final display = finalAmount <= 0 ? '2500' : finalAmount.round().toString();
    setState(() {
      _rawInput = display;
      _pendingOperator = null;
      _pendingOperand = null;
      _step = 2;
    });
  }

  void _resetFlow() {
    setState(() {
      _step = 0;
      _isLinked = false;
      _pendingOperator = null;
      _pendingOperand = null;
      _rawInput = '2500';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final activeCard = _cards[_selectedCard];

    return ShowcaseCard(
      title: 'Wallet Pocket & Payment Flow',
      description:
          'Link a card in the stitched pocket, enter an amount on the tactile keypad, and trigger the confirmation burst.',
      padding: const EdgeInsets.all(16),
      code: '''WalletPocketCarousel(
  cards: cards,
  selectedIndex: selectedCard,
  isLinked: isLinked,
  onSelected: (i) => setState(() => selectedCard = i),
)

TactileNumericKeypad(
  onDigit: appendDigit,
  onOperator: applyOperator,
  onDecimal: appendDecimal,
  onBackspace: deleteDigit,
)

TransactionSuccessStage(
  title: 'Transfer complete',
  amountText: formatInr(amount),
  subtitle: 'Funded by \${card.title}',
  progressLabel: 'Goal progress',
  progress: 0.72,
  summaryRows: rows,
  onDone: resetFlow,
)''',
      preview: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SlidingPillTrack(
            labels: const ['Pocket', 'Amount', 'Receipt'],
            selectedIndex: _step,
            height: 36,
            trackColor: p.elevated,
            pillColor: p.surface,
            activeTextColor: p.textPrimary,
            inactiveTextColor: p.textSecondary,
            onChanged: (index) => setState(() => _step = index),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: MotionCurves.easeOutExpo,
            switchOutCurve: MotionCurves.fastExit,
            child: switch (_step) {
              0 => _buildPocketStep(p),
              1 => _buildKeypadStep(p, activeCard),
              _ => _buildSuccessStep(p, activeCard),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPocketStep(ShowcasePalette p) {
    return Container(
      key: const ValueKey<String>('pocket-step'),
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final carousel = ClipRect(
                child: WalletPocketCarousel(
                  cards: _cards,
                  selectedIndex: _selectedCard,
                  isLinked: _isLinked,
                  onSelected: (index) => setState(() {
                    _selectedCard = index;
                    _isLinked = false;
                  }),
                ),
              );
              if (constraints.maxWidth < 292) {
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(width: 292, child: carousel),
                );
              }
              return carousel;
            },
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SpringPress(
                  onTap: () => setState(() => _isLinked = !_isLinked),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: MotionCurves.easeOutExpo,
                    height: 44,
                    decoration: BoxDecoration(
                      color:
                          _isLinked ? const Color(0xFF16A34A) : _fintechAccent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MorphIcon(
                            icon: _isLinked
                                ? Icons.check_rounded
                                : Icons.link_rounded,
                            stateKey: _isLinked,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isLinked ? 'Linked' : 'Link',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SpringPress(
                  onTap: () => setState(() => _step = 1),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.borderStrong),
                    ),
                    child: Center(
                      child: Text(
                        'Enter amount',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeypadStep(ShowcasePalette p, WalletPocketCard activeCard) {
    final resolved = _resolvedAmount;
    final hasExpr = _pendingOperator != null && _pendingOperand != null;

    return Container(
      key: const ValueKey<String>('keypad-step'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      activeCard.icon,
                      size: 13,
                      color: activeCard.badgeColor ?? _fintechAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${activeCard.badgeLabel} \u2022\u2022 ${activeCard.last4}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (hasExpr)
                Text(
                  '${_formatInr(_pendingOperand!)} $_pendingOperator',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _fintechAccent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _formatRawDisplay(),
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.2,
                color: p.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TactileNumericKeypad(
            keyHeight: 46,
            spacing: 8,
            onDigit: _onDigit,
            onDecimal: _onDecimal,
            onBackspace: _onBackspace,
            onOperator: _onOperator,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: SpringPress(
              onTap: _confirmPayment,
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: _fintechAccent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Center(
                  child: Text(
                    'Send ${_formatInr(resolved <= 0 ? 2500 : resolved)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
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

  Widget _buildSuccessStep(ShowcasePalette p, WalletPocketCard activeCard) {
    final amount = _currentValue <= 0 ? 2500.0 : _currentValue;
    final progress = ((amount + 12500) / 25000).clamp(0.0, 1.0);

    return Container(
      key: const ValueKey<String>('success-step'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
      ),
      child: TransactionSuccessStage(
        title: 'Transfer complete',
        amountText: _formatInr(amount),
        subtitle: 'Funded via ${activeCard.title}',
        progressLabel: 'Monthly goal progress',
        progress: progress,
        doneLabel: 'Done',
        summaryRows: [
          ReceiptSummaryRow(
            label: 'Account',
            value: '${activeCard.badgeLabel} \u2022\u2022 ${activeCard.last4}',
          ),
          const ReceiptSummaryRow(label: 'Settlement', value: 'Instant'),
          const ReceiptSummaryRow(label: 'Fee', value: '\u20B90'),
        ],
        onDone: _resetFlow,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Flow 2: Savings & Goal Scrubbing Card (Gauge + Split Amount + Ruler + Dock)
// ---------------------------------------------------------------------------

class GoalScrubbingFlowDemo extends StatefulWidget {
  const GoalScrubbingFlowDemo({super.key});

  @override
  State<GoalScrubbingFlowDemo> createState() => _GoalScrubbingFlowDemoState();
}

class _GoalScrubbingFlowDemoState extends State<GoalScrubbingFlowDemo> {
  static const double _goalTarget = 50000.0;
  static const List<PoppedDockItem> _dockItems = [
    PoppedDockItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    PoppedDockItem(
      icon: Icons.savings_outlined,
      activeIcon: Icons.savings_rounded,
      label: 'Goals',
    ),
    PoppedDockItem(
      icon: Icons.credit_card_outlined,
      activeIcon: Icons.credit_card_rounded,
      label: 'Cards',
    ),
    PoppedDockItem(
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
      label: 'Rules',
    ),
  ];

  double _savedBase = 24850.0;
  double _deposit = 5000.0;
  int _dockIndex = 1;
  bool _justSaved = false;
  Timer? _savedTimer;

  @override
  void dispose() {
    _savedTimer?.cancel();
    super.dispose();
  }

  void _commitSave() {
    setState(() {
      _savedBase = (_savedBase + _deposit).clamp(0.0, _goalTarget);
      if (_savedBase >= _goalTarget) {
        _savedBase = 24850.0;
      }
      _justSaved = true;
    });
    _savedTimer?.cancel();
    _savedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justSaved = false);
    });
  }

  void _quickBoost(double delta) {
    setState(() {
      _deposit = (_deposit + delta).clamp(500.0, 25000.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ShowcasePalette.of(context);
    final projected = (_savedBase + _deposit).clamp(0.0, _goalTarget);
    final progress = (projected / _goalTarget).clamp(0.0, 1.0);
    final tabLabel = _dockItems[_dockIndex].label;

    return ShowcaseCard(
      title: 'Savings & Goal Scrubber',
      description:
          'Drag the precision ruler to update the rolling balance, radial tick gauge, and pill CTA in real time.',
      padding: const EdgeInsets.all(16),
      code: '''RadialTickGauge(
  progress: projected / goalTarget,
  showTipBadge: true,
)

SplitDecimalAmount(
  value: projected,
  wholeFormattedText: formatInr(projected),
  decimalText: '.43',
)

HorizontalRulerSlider(
  min: 500,
  max: 25000,
  step: 250,
  majorStep: 5000,
  value: deposit,
  onChanged: (v) => setState(() => deposit = v),
)

PoppedBottomDock(
  items: dockItems,
  selectedIndex: tabIndex,
  onChanged: (i) => setState(() => tabIndex = i),
)''',
      preview: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.elevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                RadialTickGauge(
                  progress: progress,
                  size: 108,
                  tickCount: 40,
                  tickLength: 11,
                  tickWidth: 2.5,
                  showTipBadge: true,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Emergency Vault \u00B7 $tabLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: SplitDecimalAmount(
                          value: projected,
                          wholeFormattedText: _formatInr(projected),
                          decimalText: '.43',
                          wholeStyle: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.1,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'of ${_formatInr(_goalTarget)} target',
                        style: TextStyle(
                          fontSize: 12,
                          color: p.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            HorizontalRulerSlider(
              min: 500,
              max: 25000,
              step: 250,
              majorStep: 5000,
              tickSpacing: 10,
              value: _deposit,
              labelFormatter: (v) {
                if (v >= 1000) {
                  final k = v / 1000;
                  return k % 1 == 0
                      ? '${k.toStringAsFixed(0)}k'
                      : '${k.toStringAsFixed(1)}k';
                }
                return v.toStringAsFixed(0);
              },
              onChanged: (next) => setState(() => _deposit = next),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TactileActionTile(
                    icon: Icons.bolt_rounded,
                    label: '+2.5k',
                    isPrimary: true,
                    onTap: () => _quickBoost(2500),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TactileActionTile(
                    icon: Icons.remove_rounded,
                    label: '-1k',
                    onTap: () => _quickBoost(-1000),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TactileActionTile(
                    icon: Icons.refresh_rounded,
                    label: 'Reset',
                    onTap: () => setState(() {
                      _savedBase = 24850.0;
                      _deposit = 5000.0;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SpringPress(
              onTap: _commitSave,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 46,
                decoration: BoxDecoration(
                  color: _justSaved ? const Color(0xFF16A34A) : _fintechAccent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MorphIcon(
                        icon: _justSaved
                            ? Icons.check_rounded
                            : Icons.savings_rounded,
                        stateKey: _justSaved,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _justSaved
                            ? 'Saved to vault'
                            : 'Save ${_formatInr(_deposit)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            PoppedBottomDock(
              items: _dockItems,
              selectedIndex: _dockIndex,
              onChanged: (index) => setState(() => _dockIndex = index),
            ),
          ],
        ),
      ),
    );
  }
}
