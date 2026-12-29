// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_motion_kit/flutter_motion_kit.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {bool disableAnimations = false}) {
  return MaterialApp(
    theme: ThemeData.dark(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(320, 640),
        disableAnimations: disableAnimations,
      ),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets(
      'RadialTickGauge renders semantic percentage and handles reduced motion',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const RadialTickGauge(
          progress: 0.73,
          showTipBadge: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('73 percent'), findsOneWidget);
    expect(find.text('73%'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        const RadialTickGauge(
          progress: 0.42,
          showTipBadge: true,
        ),
        disableAnimations: true,
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('42 percent'), findsOneWidget);
    expect(find.text('42%'), findsOneWidget);
  });

  testWidgets(
      'HorizontalRulerSlider updates on drag and semantics actions at 320dp',
      (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      var value = 100.0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return _wrap(
              SizedBox(
                width: 320,
                child: HorizontalRulerSlider(
                  min: 0,
                  max: 300,
                  step: 10,
                  majorStep: 50,
                  value: value,
                  enableHaptics: false,
                  onChanged: (next) => setState(() => value = next),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Drag left to increase value.
      await tester.drag(
        find.byType(HorizontalRulerSlider),
        const Offset(-60, 0),
      );
      await tester.pumpAndSettle();
      expect(value, greaterThan(100.0));

      final afterDrag = value;
      final node = tester.getSemantics(find.byType(HorizontalRulerSlider));
      final semanticsOwner = node.owner!;
      semanticsOwner.performAction(node.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(value, afterDrag + 10.0);

      final afterIncrease = value;
      semanticsOwner.performAction(node.id, SemanticsAction.decrease);
      await tester.pumpAndSettle();
      expect(value, afterIncrease - 10.0);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets(
      'WalletPocketCarousel switches card via bank chips and toggles linked state',
      (tester) async {
    const cards = [
      WalletPocketCard(
        id: 'atlas',
        title: 'Atlas Bank',
        subtitle: 'Checking',
        last4: '4821',
        gradientColors: [Color(0xFF2563EB), Color(0xFF1E3A8A)],
        badgeLabel: 'Atlas',
        icon: Icons.account_balance_rounded,
      ),
      WalletPocketCard(
        id: 'nova',
        title: 'Nova Reserve',
        subtitle: 'Savings',
        last4: '9034',
        gradientColors: [Color(0xFF0F766E), Color(0xFF134E4A)],
        badgeLabel: 'Nova',
        icon: Icons.savings_rounded,
      ),
      WalletPocketCard(
        id: 'pulse',
        title: 'Pulse Card',
        subtitle: 'Credit',
        last4: '1172',
        gradientColors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
        badgeLabel: 'Pulse',
        icon: Icons.credit_card_rounded,
      ),
    ];

    var selectedIndex = 0;
    var isLinked = false;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return _wrap(
            SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  WalletPocketCarousel(
                    cards: cards,
                    selectedIndex: selectedIndex,
                    isLinked: isLinked,
                    onSelected: (i) => setState(() => selectedIndex = i),
                  ),
                  TextButton(
                    onPressed: () => setState(() => isLinked = !isLinked),
                    child: const Text('Toggle Link'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atlas Bank'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.credit_card_rounded).last);
    await tester.pumpAndSettle();
    expect(selectedIndex, 2);
    expect(find.text('Pulse Card'), findsOneWidget);

    await tester.tap(find.text('Toggle Link'));
    await tester.pumpAndSettle();
    expect(find.text('Pulse Card linked'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets(
      'TactileNumericKeypad invokes onDigit, onOperator, onDecimal, and onBackspace',
      (tester) async {
    final digits = <String>[];
    final operators = <String>[];
    var decimals = 0;
    var backspaces = 0;

    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 300,
          child: TactileNumericKeypad(
            onDigit: digits.add,
            onOperator: operators.add,
            onDecimal: () => decimals++,
            onBackspace: () => backspaces++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('5'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('.'));
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();

    expect(digits, ['5']);
    expect(operators, ['+']);
    expect(decimals, 1);
    expect(backspaces, 1);
  });

  testWidgets('TransactionSuccessStage completes burst and invokes onDone',
      (tester) async {
    var doneCalls = 0;

    await tester.pumpWidget(
      _wrap(
        SingleChildScrollView(
          child: SizedBox(
            width: 320,
            child: TransactionSuccessStage(
              title: 'Transfer complete',
              amountText: '\u20B92,500',
              subtitle: 'Added to Travel Goal',
              progressLabel: 'Goal progress',
              progress: 0.68,
              summaryRows: const [
                ReceiptSummaryRow(label: 'Source', value: 'Atlas •• 4821'),
                ReceiptSummaryRow(label: 'Fee', value: '\u20B90'),
              ],
              onDone: () => doneCalls++,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('Transfer complete'), findsOneWidget);
    expect(find.text('\u20B92,500'), findsOneWidget);
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Atlas •• 4821'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(doneCalls, 1);
  });

  testWidgets(
      'SplitDecimalAmount, TactileActionTile, and PoppedBottomDock render at 320dp',
      (tester) async {
    var actionTapped = 0;
    var tabIndex = 0;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return _wrap(
            SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SplitDecimalAmount(
                    value: 24850,
                    wholeFormattedText: '\u20B924,850',
                    decimalText: '.43',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TactileActionTile(
                          icon: Icons.send_rounded,
                          label: 'Send',
                          isPrimary: true,
                          onTap: () => actionTapped++,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TactileActionTile(
                          icon: Icons.add_rounded,
                          label: 'Top up',
                          onTap: () => actionTapped++,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PoppedBottomDock(
                    selectedIndex: tabIndex,
                    onChanged: (i) => setState(() => tabIndex = i),
                    items: const [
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
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('\u20B924,850'), findsOneWidget);
    expect(find.text('.43'), findsOneWidget);

    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(actionTapped, 1);

    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    expect(tabIndex, 1);
  });
}
