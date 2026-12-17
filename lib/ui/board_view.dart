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

  int? _index(Offset p) {
    final x = (p.dx / cellWidth).floor();
    final y = (p.dy / cellHeight).floor();
    if (x < 0 || y < 0 || x >= game.config.width || y >= game.config.height) {
      return null;
    }
    return y * game.config.width + x;
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(game.config.width * cellWidth,
        game.config.height * cellHeight);
    final board = GestureDetector(
      key: const Key('board'),
      onTapUp: (d) {
        final i = _index(d.localPosition);
        if (i != null) onTap(i);
      },
      onLongPressStart: (d) {
        final i = _index(d.localPosition);
        if (i != null) onLongPress(i);
      },
      child: CustomPaint(size: size, painter: BoardPainter(game, revision)),
    );

    return LayoutBuilder(builder: (context, box) {
      // 14 px Rahmen um das Raster.
      final fit = math.min((box.maxWidth - 14) / size.width,
          (box.maxHeight - 14) / size.height);
      final framed = Bevel(sunken: true, width: 3, child: board);

      // Kleine Felder: ganz zeigen, notfalls leicht verkleinert.
      if (game.config.width <= 9) {
        return Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: framed),
        );
      }
      return ClipRect(
        child: InteractiveViewer(
          constrained: false,
          minScale: math.min(1, math.max(0.2, fit)),
          maxScale: 2.5,
          child: framed,
        ),
      );
    });
  }
}
