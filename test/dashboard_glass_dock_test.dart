import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/dashboard_glass_dock.dart';

Future<void> renderDock(
  WidgetTester tester,
  ThemeMode mode,
  List<String> actions,
) async {
  await tester.binding.setSurfaceSize(const Size(320, 680));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: DashboardGlassDock(
            quality: GlassQuality.minimal,
            unreadChats: 4,
            unreadInbox: 102,
            onChat: () async {
              actions.add('chat');
            },
            onTracker: () async {
              actions.add('tracker');
            },
            onInbox: () async {
              actions.add('inbox');
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('AlergiQ tab bar centered and actionable in ${mode.name}', (
      tester,
    ) async {
      final actions = <String>[];
      await renderDock(tester, mode, actions);
      final bar = find.byKey(const ValueKey('dashboard-glass-tab-bar'));
      expect(tester.widget<GlassTabBar>(bar).selectedIndex, 1);
      final rect = tester.getRect(bar);
      expect(rect.center.dx, closeTo(160, .5));
      expect(find.text('4'), findsWidgets);
      expect(find.text('99+'), findsWidgets);
      for (final fraction in [.2, .5, .8]) {
        await tester.tapAt(
          Offset(rect.left + rect.width * fraction, rect.center.dy),
        );
        await tester.pumpAndSettle();
      }
      expect(actions, ['chat', 'tracker', 'inbox']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'hold then slide changes preview and opens one route on release',
    (tester) async {
      final actions = <String>[];
      await renderDock(tester, ThemeMode.light, actions);
      final bar = find.byKey(const ValueKey('dashboard-glass-tab-bar'));
      final r = tester.getRect(bar);
      final finger = await tester.startGesture(r.center);
      await tester.pump(const Duration(milliseconds: 450));
      expect(actions, isEmpty, reason: 'hold must not navigate');
      await finger.moveTo(Offset(r.left + r.width * .63, r.center.dy));
      await tester.pump(const Duration(milliseconds: 150));
      await finger.moveTo(Offset(r.left + r.width * .83, r.center.dy));
      await tester.pump(const Duration(milliseconds: 350));
      expect(actions, isEmpty, reason: 'drag must not navigate before release');
      await finger.up();
      await tester.pumpAndSettle();
      expect(actions, ['inbox']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelled hold never opens a route', (tester) async {
    final actions = <String>[];
    await renderDock(tester, ThemeMode.dark, actions);
    final r = tester.getRect(
      find.byKey(const ValueKey('dashboard-glass-tab-bar')),
    );
    final finger = await tester.startGesture(
      Offset(r.left + r.width * .2, r.center.dy),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(actions, isEmpty);
    await finger.cancel();
    await tester.pumpAndSettle();
    expect(actions, isEmpty);
  });
}
