import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:login_firebase/main.dart';
import 'package:login_firebase/models/user_profile.dart';
import 'package:login_firebase/screens/profile_screen.dart';
import 'package:login_firebase/theme/app_theme.dart';
import 'package:login_firebase/widgets/glass_controls.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  final dark = Uri.base.queryParameters['theme'] == 'dark';
  final profile = Uri.base.queryParameters['screen'] == 'profile';
  runApp(
    LiquidGlassWidgets.wrap(
      theme: const GlassThemeData.ios27(),
      brightnessResolver: Theme.maybeBrightnessOf,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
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
}
