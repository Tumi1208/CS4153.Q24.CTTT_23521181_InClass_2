import 'package:flutter/material.dart';

import 'game/flappy_game_page.dart';

void main() {
  runApp(const FlappyDucPhuApp());
}

class FlappyDucPhuApp extends StatelessWidget {
  const FlappyDucPhuApp({super.key});

  static const String gameTitle = 'Flappy Đức Phú';
  static const String playerName = 'Đức Phú';
  static const String fullName = 'Phu Huynh Le Duc';
  static const String studentId = '23521181';
  static const String shortIntro = "I'm an IT student";
  static const String aboutMe =
      'I am an IT student and passionate about programming and mobile development.';
  static const String university = 'UIT - VNUHCM';
  static const String profileImagePath = 'assets/images/duc_phu_portrait.jpg';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: gameTitle,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF45B5E9),
          brightness: Brightness.light,
        ),
      ),
      home: const FlappyGamePage(
        gameTitle: gameTitle,
        playerName: playerName,
        fullName: fullName,
        studentId: studentId,
        shortIntro: shortIntro,
        aboutMe: aboutMe,
        university: university,
        profileImagePath: profileImagePath,
      ),
    );
  }
}
