import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trackmyhabit2/files/splashScreen.dart';
import 'package:trackmyhabit2/theme/app_theme.dart';
import 'package:trackmyhabit2/theme/theme_change.dart';
import 'files/welcomeScreen.dart';

import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeChange(),
      child: const MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeChange>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme:lightTheme,
      darkTheme:darkTheme,
      themeMode: themeNotifier.currentThemeMode,
      home: SplashScreen(
        onToggleTheme: themeNotifier.toggleTheme,
        currentMode: themeNotifier.currentThemeMode,
      ),
    );
  }
}
