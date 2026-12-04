import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';

final themePreference = ValueNotifier<ThemeMode>(ThemeMode.system);

Future<void> setThemePreference(ThemeMode mode) async {
  themePreference.value = mode;
  final preferences = await SharedPreferences.getInstance();
  await preferences.setString('theme_mode', mode.name);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.getInstance().then((prefs) {
    final saved = prefs.getString('theme_mode');
    themePreference.value = ThemeMode.values.where((mode) => mode.name == saved).firstOrNull ?? ThemeMode.system;
  });
  runApp(const DrivingBehaviorApp());
}

class DrivingBehaviorApp extends StatelessWidget {
  const DrivingBehaviorApp({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF263B31);
    return ValueListenableBuilder<ThemeMode>(valueListenable: themePreference, builder: (context, mode, _) => MaterialApp(
      title: 'Driving Behavior Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: darkGreen,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF82AF92), brightness: Brightness.dark), scaffoldBackgroundColor: const Color(0xFF18231E), cardColor: const Color(0xFF26352E), useMaterial3: true),
      themeMode: mode,
      home: const HomeScreen(),
    ));
  }
}
