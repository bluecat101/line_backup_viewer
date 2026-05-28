import 'package:flutter/material.dart';
import 'views/home_view.dart';

void main() {
  runApp(const LineBackupViewerApp());
}

class LineBackupViewerApp extends StatelessWidget {
  const LineBackupViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LINEトークビューア',
      theme: ThemeData(
        primaryColor: const Color(0xFF06C755),
        scaffoldBackgroundColor: const Color(0xFF7494C4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF06C755),
          foregroundColor: Colors.white,
          elevation: 1,
        ),
        useMaterial3: true,
      ),
      home: const HomeView(),
    );
  }
}
