// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
      'MotionNumberFlow animates value changes and respects reduced motion',
      (tester) async {
    var amount = 1250;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return _wrap(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MotionNumberFlow(
                  value: amount,
                  formattedText: '\u20B9$amount',
                ),
                TextButton(
                  onPressed: () => setState(() => amount = 2400),
                  child: const Text('Up'),
                ),
              ],
            ),
          );
        },
      ),
    );

    expect(find.bySemanticsLabel('\u20B91250'), findsOneWidget);
    await tester.tap(find.text('Up'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('\u20B92400'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        const MotionNumberFlow(value: 999, formattedText: '\u20B9999'),
        disableAnimations: true,
      ),
    );
    expect(find.text('\u20B9999'), findsOneWidget);
  });

  testWidgets('SlidingPillTrack selects tabs cleanly at 320dp width',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return _wrap(
            SizedBox(
              width: 288,
              child: SlidingPillTrack(
                labels: const ['Due', 'Unbilled', 'All'],
                selectedIndex: selected,
                onChanged: (index) => setState(() => selected = index),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });

  testWidgets('BorderBeam completes one-shot animation under pumpAndSettle',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const BorderBeam(
          child: SizedBox(width: 200, height: 100),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(BorderBeam), findsOneWidget);
  });

  testWidgets(
      'LiquidGlassSurface, SpotlightCard, SpringPress, MotionEnter and MorphIcon render cleanly',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        MotionEnter(
          child: LiquidGlassSurface(
            padding: const EdgeInsets.all(16),
            child: SpotlightCard(
              child: SpringPress(
                onTap: () => tapped = true,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MorphIcon(icon: Icons.check_rounded, stateKey: 'paid'),
                    SizedBox(width: 8),
                    Text('Confirm'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('SortableList builds items cleanly', (tester) async {
    final items = ['Card A', 'Card B', 'Card C'];
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          height: 240,
          child: SortableList<String>(
            items: items,
            itemKey: (item) => ValueKey(item),
            onReorder: (oldIndex, newIndex) {},
            itemBuilder: (context, item, index) => ListTile(
              title: Text(item),
              trailing: ReorderableDragStartListener(
                index: index,
                child: const Icon(Icons.drag_handle_rounded),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Card A'), findsOneWidget);
    expect(find.text('Card C'), findsOneWidget);
  });

  testWidgets(
      'LiquidGlassSurface supports tintOpacity, chromaticEdge, interactiveGlare and reduced motion',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        LiquidGlassSurface(
          blurSigma: 24,
          tintOpacity: 0.14,
          chromaticEdge: true,
          interactiveGlare: true,
          padding: const EdgeInsets.all(20),
          child: GestureDetector(
            onTap: () => tapped = true,
            child: const Text('Lens'),
          ),
        ),
      ),
    );

    // Verify pointer drag drives glare cleanly without throwing.
    final gesture =
        await tester.startGesture(tester.getCenter(find.text('Lens')));
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.moveBy(const Offset(18, 10));
    await tester.pump(const Duration(milliseconds: 120));
    await gesture.up();
    await tester.pumpAndSettle();

    // Verify translucent pointer tracking never blocks tap callbacks.
    await tester.tap(find.text('Lens'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);

    await tester.pumpWidget(
      _wrap(
        const LiquidGlassSurface(
          blurSigma: 0,
          tintOpacity: 0.22,
          chromaticEdge: false,
          interactiveGlare: false,
          shadows: [],
          child: Text('Flat Glass'),
        ),
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Flat Glass'), findsOneWidget);
  });
}
