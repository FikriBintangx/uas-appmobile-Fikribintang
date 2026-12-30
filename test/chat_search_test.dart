import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_firebase/models/chat.dart';
import 'package:login_firebase/screens/chat_search.dart';
import 'package:login_firebase/theme/app_theme.dart';

ChatMessage message(int id, String body) => ChatMessage(
  id: id,
  conversationId: 7,
  senderId: 9,
  senderName: 'Demo',
  body: body,
  createdAt: DateTime(2026, 12, 30, 12, 0),
);

MessagePage page(List<ChatMessage> messages, {bool more = false}) =>
    MessagePage(
      messages: messages,
      deliveredUpTo: 0,
      readUpTo: 0,
      hasMore: more,
    );

Widget app(ChatSearchLoader loader, {bool dark = false}) => MaterialApp(
  theme: dark ? AppTheme.dark() : AppTheme.light(),
  home: ChatSearch(7, loader: loader),
);

void main() {
  testWidgets('Results appear while typing with one debounced request', (
    tester,
  ) async {
    final calls = <String>[];
    await tester.pumpWidget(
      app((id, {required search, beforeId}) async {
        expect(id, 7);
        calls.add(search);
        return page([message(9, 'Tes live result')]);
      }),
    );
    await tester.enterText(find.byType(EditableText), 't');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(EditableText), 'te');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(EditableText), 'tes');
    await tester.pump(const Duration(milliseconds: 259));
    expect(calls, isEmpty);
    expect(find.text('Mencari…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(calls, ['tes']);
    expect(find.text('Tes live result'), findsOneWidget);
    expect(find.text('1 hasil'), findsOneWidget);
  });

  testWidgets('Stale network responses never overwrite newer queries', (
    tester,
  ) async {
    final old = Completer<MessagePage>();
    final latest = Completer<MessagePage>();
    await tester.pumpWidget(
      app((_, {required search, beforeId}) {
        return search == 'lama' ? old.future : latest.future;
      }, dark: true),
    );
    await tester.enterText(find.byType(EditableText), 'lama');
    await tester.pump(const Duration(milliseconds: 260));
    await tester.enterText(find.byType(EditableText), 'baru');
    await tester.pump(const Duration(milliseconds: 260));
    latest.complete(page([message(2, 'Hasil terbaru')]));
    await tester.pump();
    old.complete(page([message(1, 'Hasil kedaluwarsa')]));
    await tester.pump();
    expect(find.text('Hasil terbaru'), findsOneWidget);
    expect(find.text('Hasil kedaluwarsa'), findsNothing);
  });

  testWidgets('Clear invalidates pending response and shows empty prompt', (
    tester,
  ) async {
    final pending = Completer<MessagePage>();
    await tester.pumpWidget(
      app((_, {required search, beforeId}) => pending.future),
    );
    await tester.enterText(find.byType(EditableText), 'tes');
    await tester.pump(const Duration(milliseconds: 260));
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();
    pending.complete(page([message(3, 'Jangan muncul')]));
    await tester.pump();
    expect(find.text('Jangan muncul'), findsNothing);
    expect(find.text('Ketik untuk mencari pesan'), findsOneWidget);
  });

  testWidgets('Submit skips debounce; older loads retain latest-first order', (
    tester,
  ) async {
    final cursors = <int?>[];
    await tester.pumpWidget(
      app((_, {required search, beforeId}) async {
        cursors.add(beforeId);
        return beforeId == null
            ? page([
                message(6, 'Tes keenam'),
                message(7, 'Tes ketujuh'),
              ], more: true)
            : page([message(5, 'Tes kelima')]);
      }),
    );
    await tester.enterText(find.byType(EditableText), 'tes');
    await tester.pump();
    await tester.tap(find.byTooltip('Cari sekarang'));
    await tester.pump();
    expect(cursors, [null]);
    expect(find.text('Tes ketujuh'), findsOneWidget);
    expect(find.text('2 hasil dimuat'), findsOneWidget);
    await tester.tap(find.text('Hasil sebelumnya'));
    await tester.pump();
    expect(cursors, [null, 6]);
    expect(find.text('Tes kelima'), findsOneWidget);
    expect(find.text('3 hasil'), findsOneWidget);
  });

  testWidgets('Error can retry and empty result is accurate', (tester) async {
    int calls = 0;
    await tester.pumpWidget(
      app((_, {required search, beforeId}) async {
        if (++calls == 1) throw StateError('network');
        return page([]);
      }),
    );
    await tester.enterText(find.byType(EditableText), 'tidak ada');
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pump();
    expect(find.text('Gagal mencari. Coba lagi'), findsOneWidget);
    await tester.tap(find.text('Gagal mencari. Coba lagi'));
    await tester.pump();
    expect(calls, 2);
    expect(find.text('Pesan tidak ditemukan'), findsOneWidget);
  });
}
