import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const DrivingBehaviorApp());
}

class DrivingBehaviorApp extends StatelessWidget {
  const DrivingBehaviorApp({super.key});

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF263B31);
    return MaterialApp(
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
      home: const HomeScreen(),
    );
  }
}
