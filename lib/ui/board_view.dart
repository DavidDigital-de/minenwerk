import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/game.dart';
import 'board_painter.dart';
import 'theme.dart';

/// Spielfeld mit Zoom und Verschieben, falls es nicht auf den Schirm passt.
class BoardView extends StatelessWidget {
  const BoardView({
    super.key,
    required this.game,
    required this.revision,
    required this.onTap,
    required this.onLongPress,
  });

  final Game game;
  final int revision;
  final void Function(int index) onTap;
  final void Function(int index) onLongPress;

  int? _index(Offset p, double cw) {
    final ch = cw * cellRatio;
    final x = (p.dx / cw).floor();
    final y = (p.dy / ch).floor();
    if (x < 0 || y < 0 || x >= game.config.width || y >= game.config.height) {
      return null;
    }
    return y * game.config.width + x;
  }

  @override
  Widget build(BuildContext context) {
    final cols = game.config.width;
    final rows = game.config.height;
    return LayoutBuilder(builder: (context, box) {
      // 14 px für den Rahmen um das Raster.
      final availW = box.maxWidth - 14;
      final availH = box.maxHeight - 14;
      var cw = math.min(maxCellWidth, availW / cols);
      // Bis 16 Reihen ganz auf den Schirm, Experte darf höher sein.
      final tall = rows > 16;
      if (!tall) cw = math.min(cw, availH / (rows * cellRatio));
      final size = Size(cols * cw, rows * cw * cellRatio);

      final board = GestureDetector(
        key: const Key('board'),
        onTapUp: (d) {
          final i = _index(d.localPosition, cw);
          if (i != null) onTap(i);
        },
        onLongPressStart: (d) {
          final i = _index(d.localPosition, cw);
          if (i != null) onLongPress(i);
        },
        child: CustomPaint(
            size: size, painter: BoardPainter(game, revision, cw)),
      );
      final framed = Panel(radius: 18, padding: const EdgeInsets.all(7), child: board);

      if (!tall) return Center(child: framed);
      // Experte: Breite passt, hoch wird verschoben und gezoomt.
      final fitH = availH / size.height;
      return ClipRect(
        child: InteractiveViewer(
          constrained: false,
          alignment: Alignment.topCenter,
          minScale: math.min(1, math.max(0.3, fitH)),
          maxScale: 2.5,
          child: SizedBox(width: box.maxWidth, child: Center(child: framed)),
        ),
      );
    });
  }
}
