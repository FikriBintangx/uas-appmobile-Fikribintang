import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_firebase/widgets/persistent_slide_pages.dart';

void main() {
  testWidgets('page transition is horizontal only and keeps visited state', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final selected = ValueNotifier(0);
    addTearDown(selected.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: ValueListenableBuilder<int>(
                  valueListenable: selected,
                  builder: (_, index, _) => PersistentSlidePages(
                    index: index,
                    pages: const [
                      _CounterPage('Dashboard'),
                      _CounterPage('Chat'),
                      _CounterPage('Tracker'),
                      _CounterPage('Inbox'),
                    ],
                  ),
                ),
              ),
              const Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: SizedBox(height: 54, key: ValueKey('persistent-dock')),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Dashboard: 0'));
    await tester.pump();
    expect(find.text('Dashboard: 1'), findsOneWidget);
    final dockBefore = tester.getRect(
      find.byKey(const ValueKey('persistent-dock')),
    );
    selected.value = 1;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final outgoingX = tester
        .getCenter(find.text('Dashboard: 1', skipOffstage: false))
        .dx;
    final incomingX = tester.getCenter(find.text('Chat: 0')).dx;
    expect(outgoingX, lessThan(200));
    expect(incomingX, greaterThan(200));
    expect(
      find.descendant(
        of: find.byType(PersistentSlidePages),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('persistent-dock'))),
      dockBefore,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chat: 0'));
    await tester.pump();
    selected.value = 3;
    await tester.pumpAndSettle();
    expect(find.text('Inbox: 0'), findsOneWidget);
    selected.value = 1;
    await tester.pumpAndSettle();
    expect(find.text('Chat: 1'), findsOneWidget);
    selected.value = 0;
    await tester.pumpAndSettle();
    expect(find.text('Dashboard: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _CounterPage extends StatefulWidget {
  const _CounterPage(this.title);
  final String title;
  @override
  State<_CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<_CounterPage> {
  int count = 0;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.white,
    child: Center(
      child: TextButton(
        onPressed: () => setState(() => count++),
        child: Text('${widget.title}: $count'),
      ),
    ),
  );
}
