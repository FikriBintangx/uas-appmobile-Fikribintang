import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/glass_controls.dart';

void main() {
  testWidgets(
    'glass fields preserve text and buttons use existing handlers/colors',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final clicked = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                AppGlassTextField(controller: controller),
                AppGlassAction.filled(
                  onPressed: () => clicked.add('filled'),
                  child: const Text('Filled'),
                ),
                AppGlassAction.outlined(
                  onPressed: () => clicked.add('outline'),
                  child: const Text('Outline'),
                ),
                AppGlassAction.text(
                  onPressed: () => clicked.add('text'),
                  child: const Text('Text'),
                ),
                AppGlassAction.icon(
                  onPressed: () => clicked.add('icon'),
                  icon: const Icon(Icons.add),
                ),
                AppGlassAction.elevated(
                  onPressed: () => clicked.add('elevated'),
                  child: const Text('Elevated'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'uji input');
      expect(controller.text, 'uji input');
      expect(find.byType(GlassButton), findsAtLeastNWidgets(5));
      for (final label in ['Filled', 'Outline', 'Text', 'Elevated']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byIcon(Icons.add));
      expect(clicked, ['filled', 'outline', 'text', 'elevated', 'icon']);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('crystal glass holds and stretches without firing on drag', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: AppGlassAction.filled(
              onPressed: () => taps++,
              child: const Text('Jelly'),
            ),
          ),
        ),
      ),
    );
    final finder = find.byType(GlassButton);
    final button = tester.widget<GlassButton>(finder);
    expect(button.style, GlassButtonStyle.clear);
    expect(button.settings!.glassColor.a, 0);
    expect(button.settings!.frost, 0);
    expect(button.settings!.refractiveIndex, greaterThan(1.2));
    expect(button.stretch, greaterThan(.5));
    expect(button.anchorStretchSettings!.bounciness, greaterThan(.2));
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump(const Duration(milliseconds: 450));
    expect(taps, 0);
    await gesture.moveBy(const Offset(40, 10));
    await tester.pump(const Duration(milliseconds: 100));
    expect(taps, 0);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(taps, 0);
    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
