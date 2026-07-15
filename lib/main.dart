// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、お迎えbotの画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'bot/home_screen.dart';

void main() {
  runApp(const PickupBotApp());
}

class PickupBotApp extends StatelessWidget {
  const PickupBotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'お迎えbot',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      home: const HomeScreen(),
    );
  }
}
