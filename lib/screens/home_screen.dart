import 'package:flutter/material.dart';
import 'game_screen.dart';
import '../models/enums.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لعبة سيجا 25')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const GameScreen(mode: GameMode.twoPlayer)));
              },
              child: const Text('العب ضد صديق (أوفلاين)'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const GameScreen(mode: GameMode.online)));
              },
              child: const Text('العب عبر الإنترنت'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const GameScreen(mode: GameMode.singlePlayer)));
              },
              child: const Text('العب ضد الذكاء الاصطناعي'),
            ),
          ],
        ),
      ),
    );
  }
}
