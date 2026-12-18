import 'package:flutter/material.dart';

void main() {
  runApp(const ScentDeckApp());
}

/// Compiling shell only. Feature screens are not built yet.
class ScentDeckApp extends StatelessWidget {
  const ScentDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScentDeck',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
      ),
      home: const Scaffold(
        backgroundColor: Color(0xFF000000),
        body: Center(
          child: Text(
            'ScentDeck',
            style: TextStyle(
              color: Color(0xFFF5F5F7),
              fontSize: 32,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
