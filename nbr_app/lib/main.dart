import 'package:flutter/material.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';

void main() {
  runApp(const NbrApp());
}

class NbrApp extends StatelessWidget {
  const NbrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NBR?',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: SplashScreen(
        homeScreen: const MainScreen(),
      ),
    );
  }
}
