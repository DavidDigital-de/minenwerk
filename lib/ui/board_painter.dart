import 'package:flutter/material.dart';

import '../engine/game.dart';
import 'theme.dart';

/// Größe bei vollem Platz; kleinere Felder passen sich dem Schirm an.
const maxCellWidth = 38.0;
const cellRatio = 36 / 38;

const _numberColors = [
  Color(0x00000000),
  Color(0xFF0000D6),
  Color(0xFF006B00),
  Color(0xFFC40000),
  Color(0xFF000080),
  Color(0xFF800000),
  Color(0xFF006060),
  Color(0xFF000000),
  Color(0xFF444444),
];

class BoardPainter extends CustomPainter {
  BoardPainter(this.game, this.revision, this.cellWidth)
      : cellHeight = cellWidth * cellRatio;

  final double cellWidth;
  final double cellHeight;

  final Game game;

  /// Zählt jede Änderung, damit neu gezeichnet wird.
  final int revision;

  @override
  void paint(Canvas canvas, Size size) {
    final k = cellWidth / maxCellWidth;
    final columns = game.config.width;
    for (var i = 0; i < game.config.cellCount; i++) {
      final rect = Rect.fromLTWH((i % columns) * cellWidth,
          (i ~/ columns) * cellHeight, cellWidth, cellHeight);
      final showMine =
          game.isMine(i) && (game.isOpen(i) || game.status == GameStatus.lost);

      if (game.isOpen(i)) {
        _flat(canvas, rect,
            game.isMine(i) ? ledRed : const Color(0xFFBDBDBD));
      } else if (showMine && !game.isFlagged(i)) {
        _flat(canvas, rect, stone);
      } else {
        _raised(canvas, rect);
      }

      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.scale(k);
      final center = Offset.zero;
      final sub = Rect.fromCenter(
          center: center, width: maxCellWidth, height: maxCellWidth * cellRatio);
      if (showMine && !game.isFlagged(i)) {
        _mine(canvas, center);
      } else if (game.isFlagged(i)) {
        _flag(canvas, center);
        // Falsche Flagge nach verlorener Partie durchstreichen.
        if (game.status == GameStatus.lost && !game.isMine(i)) {
          final cross = Paint()
            ..color = Colors.black
            ..strokeWidth = 3;
          final r = sub.deflate(8);
          canvas.drawLine(r.topLeft, r.bottomRight, cross);
          canvas.drawLine(r.topRight, r.bottomLeft, cross);
        }
      } else if (game.isOpen(i)) {
        final n = game.adjacentMines(i);
        if (n > 0) _number(canvas, center, n);
      }
      canvas.restore();
    }
  }

  void _flat(Canvas canvas, Rect r, Color color) {
    canvas.drawRect(r, Paint()..color = const Color(0xFF8A8A8A));
    canvas.drawRect(r.deflate(1), Paint()..color = color);
  }

  void _raised(Canvas canvas, Rect r) {
    canvas.drawRect(r, Paint()..color = stoneShadow);
    final light = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.left, r.bottom)
      ..close();
    canvas.drawPath(light, Paint()..color = stoneLight);
    canvas.drawRect(r.deflate(4), Paint()..color = stone);
  }

  void _mine(Canvas canvas, Offset c) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final d in const [
      Offset(11, 0),
      Offset(0, 11),
      Offset(8, 8),
      Offset(8, -8),
    ]) {
      canvas.drawLine(c - d, c + d, paint);
    }
    canvas.drawCircle(c, 7.5, paint);
    canvas.drawRect(
        Rect.fromLTWH(c.dx - 4, c.dy - 4, 3, 3), Paint()..color = stoneLight);
  }

  void _flag(Canvas canvas, Offset c) {
    final pole = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5;
    canvas.drawLine(c + const Offset(2, -10), c + const Offset(2, 9), pole);
    canvas.drawLine(c + const Offset(-6, 10), c + const Offset(9, 10), pole);
    final cloth = Path()
      ..moveTo(c.dx + 3, c.dy - 11)
      ..lineTo(c.dx - 9, c.dy - 6)
      ..lineTo(c.dx + 3, c.dy - 1)
      ..close();
    canvas.drawPath(cloth, Paint()..color = const Color(0xFFC40000));
  }

  void _number(Canvas canvas, Offset c, int n) {
    final text = TextPainter(
      text: TextSpan(
        text: '$n',
        style: TextStyle(
          fontFamily: pixelFont,
          fontWeight: FontWeight.w700,
          fontSize: 22,
          color: _numberColors[n],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.revision != revision ||
      old.game != game ||
      old.cellWidth != cellWidth;
}
