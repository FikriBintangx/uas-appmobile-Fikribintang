import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_firebase/models/chat.dart';
import 'package:login_firebase/screens/group_settings_screen.dart';
import 'package:login_firebase/theme/app_theme.dart';

void main() {
  for (final role in ['owner', 'admin', 'member']) {
    testWidgets('Group controls enforce UI visibility for $role', (
      tester,
    ) async {
      final canManage = role != 'member';
      final group = GroupDetails(
        id: 1,
        title: 'Grup Test',
        myRole: role,
        canRename: canManage,
        canDisband: role == 'owner',
        members: [
          const GroupMember(
            id: 1,
            name: 'Pembuat',
            role: 'owner',
            canKick: false,
            canSetAdmin: false,
          ),
          GroupMember(
            id: 2,
            name: 'Anggota QA',
            role: 'member',
            canKick: canManage,
            canSetAdmin: role == 'owner',
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: GroupSettingsScreen(chatId: 1, loader: (_) async => group),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Grup Test'), findsOneWidget);
      expect(find.text('2 anggota'), findsOneWidget);
      expect(
        find.text('Ubah nama grup'),
        canManage ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Bubarkan grup'),
        role == 'owner' ? findsOneWidget : findsNothing,
      );
      if (canManage) {
        await tester.tap(find.byTooltip('Kelola Anggota QA'));
        await tester.pumpAndSettle();
        expect(find.text('Keluarkan anggota'), findsOneWidget);
        expect(
          find.text('Jadikan admin'),
          role == 'owner' ? findsOneWidget : findsNothing,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }
}
