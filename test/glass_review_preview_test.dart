import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/main.dart';
import 'package:login_firebase/models/user_profile.dart';
import 'package:login_firebase/screens/profile_screen.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/glass_controls.dart';

void main() {
  testWidgets(
    'actual login and profile render at compact mobile width in both themes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      for (final dark in [false, true]) {
        for (final profile in [false, true]) {
          await tester.pumpWidget(
            LiquidGlassWidgets.wrap(
              theme: const GlassThemeData.ios27(),
              brightnessResolver: Theme.maybeBrightnessOf,
              child: MaterialApp(
                key: ValueKey('$dark-$profile'),
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                debugShowCheckedModeBanner: false,
                builder: (_, child) =>
                    AppGlassBackdrop(child: child ?? const SizedBox.shrink()),
                home: profile
                    ? const ProfileScreen(
                        profile: UserProfile(
                          id: 1,
                          email: 'uas.demo@example.com',
                          name: 'UAS Demo',
                          nim: '9999000001',
                          prodi: 'Teknik Informatika',
                          angkatan: 2026,
                          role: 'mahasiswa',
                        ),
                      )
                    : const LoginScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(EditableText), findsWidgets);
          expect(find.byType(GlassButton), findsWidgets);
          if (profile) {
            expect(
              find.byWidgetPredicate(
                (w) => w is GlassFieldSurface && w.label == 'Nama lengkap',
              ),
              findsOneWidget,
            );
          }
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
