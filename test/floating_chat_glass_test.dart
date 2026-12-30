import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/widgets/chat_glass_overlay.dart';
import 'package:login_firebase/widgets/app_glass_segmented.dart';
import 'package:login_firebase/widgets/glass_controls.dart';

void main() {
  testWidgets(
    'composer floats over the whole viewport with measured clearance',
    (tester) async {
      var height = 56.0;
      var observedInset = 0.0;
      late StateSetter resize;
      const viewport = ValueKey('message-viewport');
      const footer = ValueKey('composer');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                resize = setState;
                return ChatGlassOverlay(
                  messages: (inset) {
                    observedInset = inset;
                    return ListView(
                      key: viewport,
                      reverse: true,
                      padding: EdgeInsets.only(bottom: inset),
                      children: const [
                        SizedBox(height: 1500, child: Text('Message')),
                      ],
                    );
                  },
                  composer: SizedBox(
                    key: footer,
                    height: height,
                    child: const Center(child: Text('Input')),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final full = tester.getRect(find.byKey(viewport));
      final compose = tester.getRect(find.byKey(footer));
      expect(compose.bottom, full.bottom);
      expect(compose.top, lessThan(full.bottom));
      expect(observedInset, 56);
      resize(() => height = 110);
      await tester.pumpAndSettle();
      expect(observedInset, 110);
      expect(tester.getRect(find.byKey(viewport)), full);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('icon buttons use exact circles and text buttons capsules', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppGlassAction.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add),
                ),
                AppGlassAction.filled(
                  onPressed: () {},
                  child: const Text('Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final buttons = tester
        .widgetList<GlassButton>(find.byType(GlassButton))
        .toList();
    expect(buttons.first.shape, isA<LiquidOval>());
    expect(buttons.first.width, buttons.first.height);
    expect(buttons.last.shape, isA<LiquidRoundedRectangle>());
    expect((buttons.last.shape as LiquidRoundedRectangle).borderRadius, 9999);
  });

  testWidgets(
    'native segmented glass commits once only after hold then swipe',
    (tester) async {
      final calls = <int>[];
      var selected = 0;
      await tester.pumpWidget(
        LiquidGlassWidgets.wrap(
          theme: const GlassThemeData.ios27(),
          child: MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 300,
                  child: StatefulBuilder(
                    builder: (_, setState) => AppGlassSegmented(
                      labels: const ['Semua', 'Belum dibaca'],
                      selectedIndex: selected,
                      onSelected: (i) {
                        calls.add(i);
                        setState(() => selected = i);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final finder = find.byType(GlassSegmentedControl);
      final bounds = tester.getRect(finder);
      final finger = await tester.startGesture(
        Offset(bounds.left + bounds.width * .25, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 450));
      await finger.moveTo(
        Offset(bounds.left + bounds.width * .48, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await finger.moveTo(
        Offset(bounds.left + bounds.width * .80, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, isEmpty);
      await finger.up();
      await tester.pumpAndSettle();
      expect(calls, [1]);
      expect(tester.widget<GlassSegmentedControl>(finder).selectedIndex, 1);
      await tester.tapAt(
        Offset(bounds.left + bounds.width * .25, bounds.center.dy),
      );
      await tester.pumpAndSettle();
      expect(calls, [1, 0]);
      final cancelled = await tester.startGesture(
        Offset(bounds.left + bounds.width * .25, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 450));
      await cancelled.moveTo(
        Offset(bounds.left + bounds.width * .48, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await cancelled.moveTo(
        Offset(bounds.left + bounds.width * .80, bounds.center.dy),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await cancelled.cancel();
      await tester.pumpAndSettle();
      expect(calls, [1, 0]);
      expect(tester.widget<GlassSegmentedControl>(finder).selectedIndex, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
