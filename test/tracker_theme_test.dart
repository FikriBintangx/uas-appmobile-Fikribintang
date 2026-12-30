import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_firebase/screens/tracker_screen.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/glass_controls.dart';

void main() {
  testWidgets('Gradasi tracker dan angka mengikuti perubahan tema', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          themeAnimationDuration: Duration.zero,
          home: const TrackerScreen(uid: 'theme-test'),
        ),
      );
      await tester.pump();
      final shades = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.gradient)
          .whereType<LinearGradient>()
          .where((g) => g.begin == Alignment.topCenter && g.colors.length == 4);
      final colors = shades.single.colors;
      expect(colors.first.a, 0);
      expect(colors[1].a, closeTo(.20, .01));
      expect(colors[2].a, closeTo(.52, .01));
      expect(colors.last.a, closeTo(.78, .01));
      expect(colors.last.withAlpha(255), dark ? Colors.black : Colors.white);
      final label = tester.element(find.text('0,00'));
      expect(
        DefaultTextStyle.of(label).style.color,
        dark ? Colors.white : Colors.black,
      );
    }
  });

  testWidgets(
    'Shade reaches bottom beneath floating dock without hiding controls',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 850));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const TrackerScreen(
            uid: 'dock-theme-test',
            bottomClearance: 96,
          ),
        ),
      );
      await tester.pump();
      final shade = tester.getRect(
        find.byKey(const ValueKey('tracker-map-shade')),
      );
      final page = tester.getRect(find.byType(Scaffold));
      expect(shade.bottom, closeTo(page.bottom, 1));
      final button = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is AppGlassAction && w.kind == GlassActionKind.filled,
        ),
      );
      expect(button.bottom, lessThanOrEqualTo(page.bottom - 96));
      final gradient = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.gradient)
          .whereType<LinearGradient>()
          .singleWhere(
            (g) => g.begin == Alignment.topCenter && g.colors.length == 4,
          );
      expect(gradient.colors.last.a, closeTo(.78, .01));
      expect(gradient.stops!.last, lessThan(1));
      expect(tester.takeException(), isNull);
    },
  );
}
