import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/dashboard_glass_dock.dart';

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('dock centered, readable and actionable in ${mode.name}', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final actions = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: DashboardGlassDock(
                  quality: GlassQuality.minimal,
                  unreadChats: 4,
                  unreadInbox: 102,
                  onChat: () => actions.add('chat'),
                  onTracker: () => actions.add('tracker'),
                  onInbox: () => actions.add('inbox'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.directions_run_rounded), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(
        tester.getCenter(find.byIcon(Icons.directions_run_rounded)).dx,
        closeTo(160, .5),
      );
      for (final label in ['Chat', 'Tracker', 'Kotak Masuk']) {
        await tester.tap(find.byKey(ValueKey('dock-$label')));
        await tester.pumpAndSettle();
      }
      expect(actions, ['chat', 'tracker', 'inbox']);
      expect(tester.takeException(), isNull);
    });
  }
}
