import 'dart:math';

import 'package:flutter/material.dart';

import '../engine/board_config.dart';
import '../engine/daily.dart';
import '../engine/game.dart';
import 'game_screen.dart';
import 'theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, String title, Game Function() newGame) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GameScreen(title: title, newGame: newGame),
    ));
  }

  void _chooseLevel(BuildContext context) {
    const levels = [
      ('Anfänger', '9 × 9 · 10 Minen', BoardConfig.beginner),
      ('Fortgeschritten', '16 × 16 · 40 Minen', BoardConfig.intermediate),
      ('Experte', '16 × 30 · 99 Minen', BoardConfig.expert),
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: panel,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (name, info, config) in levels)
              ListTile(
                title: Text(name),
                subtitle: Text(info),
                onTap: () {
                  Navigator.of(sheet).pop();
                  _open(context, name,
                      () => Game(config, seed: Random().nextInt(1 << 32)));
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final date = '${today.day}.${today.month}.${today.year}';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
          children: [
            const Text(
              'MINENWERK',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: pixelFont, fontSize: 48),
            ),
            const Text(
              'Klassisch räumen. Jeden Tag neu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () => _chooseLevel(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
                backgroundColor: yellow,
                foregroundColor: ground,
                textStyle:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Spielen'),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: () => _open(
                  context, 'Tagesfeld', () => dailyGame(DateTime.now())),
              child: Panel(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tagesfeld',
                        style: TextStyle(
                            color: ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    Text(date, style: const TextStyle(color: muted)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
