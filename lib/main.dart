import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyFlixApp());
}

/// Load the custom theme and start the application on the splash screen
class MyFlixApp extends StatelessWidget {
  const MyFlixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyFlix',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,

      home: const SplashScreen(),
    );
  }
}