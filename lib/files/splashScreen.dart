import 'package:flutter/material.dart';
import 'package:trackmyhabit2/files/welcomeScreen.dart';

class SplashScreen extends StatefulWidget {
  final Function() onToggleTheme;
  final ThemeMode currentMode;

  const SplashScreen({
    Key? key,
    required this.onToggleTheme,
    required this.currentMode,
  }) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Delay based on GIF duration
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => WelcomeScreen(
            onToggleTheme: widget.onToggleTheme,
            currentMode: widget.currentMode,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 800), // Fade speed
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image(
          image: AssetImage('lib/icon/animation_logo.gif'),
          width: 200,
          height: 200,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
