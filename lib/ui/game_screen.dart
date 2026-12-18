import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/game.dart';
import 'board_view.dart';
import 'theme.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.title, required this.newGame});

  final String title;
  final Game Function() newGame;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late Game _game;
  final _watch = Stopwatch();
  Timer? _ticker;
  int _revision = 0;
  bool _flagMode = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game = widget.newGame();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_watch.isRunning) setState(() {});
    });
    _syncClock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        _game.status == GameStatus.playing) {
      _setPaused(true);
    }
  }

  void _syncClock() {
    if (_game.status == GameStatus.playing && !_paused) {
      _watch.start();
    } else {
      _watch.stop();
    }
  }

  void _setPaused(bool value) {
    setState(() {
      _paused = value;
      _syncClock();
    });
  }

  void _restart() {
    setState(() {
      _watch
        ..stop()
        ..reset();
      _game = widget.newGame();
      _paused = false;
      _revision++;
      _syncClock();
    });
  }

  /// [other] ist langes Drücken: die jeweils andere Aktion.
  void _act(int i, {bool other = false}) {
    if (_game.isOver) return;
    final bool changed;
    if (_game.isOpen(i)) {
      changed = _game.chord(i);
    } else if (_flagMode != other) {
      changed = _game.toggleFlag(i);
    } else {
      changed = _game.reveal(i);
    }
    if (!changed) return;
    if (other || _game.status == GameStatus.lost) {
      HapticFeedback.mediumImpact();
    }
    setState(() {
      _revision++;
      _syncClock();
    });
  }

  String get _status {
    final seconds = _watch.elapsed.inSeconds;
    return switch (_game.status) {
      GameStatus.ready => 'Tippe auf ein beliebiges Feld',
      GameStatus.playing => '',
      GameStatus.won => 'Feld geräumt in $seconds Sekunden',
      GameStatus.lost => 'Mine ausgelöst',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Menü'),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontFamily: pixelFont, fontSize: 22),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _game.status == GameStatus.playing
                        ? () => _setPaused(!_paused)
                        : null,
                    child: Text(_paused ? 'Weiter' : 'Pause'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _counters(),
              const SizedBox(height: 8),
              Expanded(
                child: _paused
                    ? const Center(child: Text('Pause – das Feld ist verdeckt'))
                    : BoardView(
                        key: ValueKey(_game),
                        game: _game,
                        revision: _revision,
                        onTap: _act,
                        onLongPress: (i) => _act(i, other: true),
                      ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 22,
                child: Text(_status, style: const TextStyle(color: yellow)),
              ),
              const SizedBox(height: 8),
              _modeSwitch(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _counters() {
    Widget led(String label, String value, Color color, CrossAxisAlignment a) =>
        Expanded(
          child: Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              crossAxisAlignment: a,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, letterSpacing: 1, color: muted)),
                Text(value,
                    style: TextStyle(
                        fontFamily: pixelFont, fontSize: 28, color: color)),
              ],
            ),
          ),
        );
    final left = _game.minesLeft;
    final mines = left < 0
        ? '-${min(99, -left).toString().padLeft(2, '0')}'
        : min(999, left).toString().padLeft(3, '0');
    final time =
        min(999, _watch.elapsed.inSeconds).toString().padLeft(3, '0');

    return Row(
      children: [
        led('MINEN', mines, ledRed, CrossAxisAlignment.start),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _restart,
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: yellow, borderRadius: BorderRadius.circular(14)),
            child: const Text('Neu',
                style: TextStyle(color: ground, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 10),
        led('ZEIT', time, yellow, CrossAxisAlignment.end),
      ],
    );
  }

  Widget _modeSwitch() {
    Widget segment(String label, bool flag) {
      final active = _flagMode == flag;
      return Expanded(
        child: TextButton(
          onPressed: () => setState(() => _flagMode = flag),
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            backgroundColor: active ? yellow : Colors.transparent,
            foregroundColor: active ? ground : ink,
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(label),
        ),
      );
    }

    return Panel(
      radius: 16,
      padding: const EdgeInsets.all(6),
      child: Row(children: [
        segment('Aufdecken', false),
        const SizedBox(width: 8),
        segment('Flagge', true),
      ]),
    );
  }
}
