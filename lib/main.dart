import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PocketPlayApp());
}

class PocketPlayApp extends StatelessWidget {
  const PocketPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '口袋游趣',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6A11CB),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: null, // 使用平台默认字体
      ),
      home: const HomeScreen(),
    );
  }
}
