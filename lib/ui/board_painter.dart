import 'package:flutter/material.dart';

import '../engine/game.dart';
import 'theme.dart';

/// Größe bei vollem Platz; kleinere Felder passen sich dem Schirm an.
const maxCellWidth = 38.0;
const cellRatio = 36 / 38;

const _numberColors = [
  Color(0x00000000),
  Color(0xFF6AA8FF),
  Color(0xFF5FD08A),
  Color(0xFFFF7D70),
  Color(0xFFB79BFF),
  Color(0xFFFFA94D),
  Color(0xFF4FD1D1),
  Color(0xFFF2F3F7),
  Color(0xFFAAB1C6),
];

const _closed = Color(0xFF39425F);
const _opened = Color(0xFF181D2E);
const _boom = Color(0xFF7A2A2A);

class BoardPainter extends CustomPainter {
  BoardPainter(this.game, this.revision, this.cellWidth)
      : cellHeight = cellWidth * cellRatio;

  final Game game;

  /// Zählt jede Änderung, damit neu gezeichnet wird.
  final int revision;
  final double cellWidth;
  final double cellHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final k = cellWidth / maxCellWidth;
    final columns = game.config.width;
    final radius = Radius.circular(5 * k);
    final fill = Paint();

    for (var i = 0; i < game.config.cellCount; i++) {
      final cell = Rect.fromLTWH((i % columns) * cellWidth,
          (i ~/ columns) * cellHeight, cellWidth, cellHeight);
      final rect = cell.deflate(1);
      final lost = game.status == GameStatus.lost;
      final showMine = game.isMine(i) && (game.isOpen(i) || lost);

      fill.color = game.isOpen(i)
          ? (game.isMine(i) ? _boom : _opened)
          : _closed;
      canvas.drawRRect(RRect.fromRectAndRadius(rect, radius), fill);

      canvas.save();
      canvas.translate(cell.center.dx, cell.center.dy);
      canvas.scale(k);
      if (game.isFlagged(i)) {
        _flag(canvas);
        // Falsche Flagge nach verlorener Partie durchstreichen.
        if (lost && !game.isMine(i)) {
          final cross = Paint()
            ..color = const Color(0xFFF2F3F7)
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(const Offset(-9, -9), const Offset(9, 9), cross);
          canvas.drawLine(const Offset(9, -9), const Offset(-9, 9), cross);
        }
      } else if (showMine) {
        _mine(canvas);
      } else if (game.isOpen(i)) {
        final n = game.adjacentMines(i);
        if (n > 0) _number(canvas, n);
      }
      canvas.restore();
    }
  }

  void _mine(Canvas canvas) {
    final paint = Paint()
      ..color = ledRed
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final d in const [
      Offset(10, 0),
      Offset(0, 10),
      Offset(7, 7),
      Offset(7, -7),
    ]) {
      canvas.drawLine(Offset.zero - d, d, paint);
    }
    canvas.drawCircle(Offset.zero, 6.5, paint);
  }

  void _flag(Canvas canvas) {
    final pole = Paint()
      ..color = ink
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-3, -10), const Offset(-3, 10), pole);
    final cloth = Path()
      ..moveTo(-2, -10)
      ..lineTo(10, -4)
      ..lineTo(-2, 2)
      ..close();
    canvas.drawPath(cloth, Paint()..color = ledRed);
  }

  void _number(Canvas canvas, int n) {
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
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(BoardPainter old) =>
      old.revision != revision ||
      old.game != game ||
      old.cellWidth != cellWidth;
}
