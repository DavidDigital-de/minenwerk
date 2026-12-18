import 'package:flutter/material.dart';

const ground = Color(0xFF141826);
const panel = Color(0xFF1F2538);
const panelLine = Color(0xFF454E6B);
const ink = Color(0xFFF2F3F7);
const muted = Color(0xFFAAB1C6);
const yellow = Color(0xFFFFCC33);
const dark = Color(0xFF161A26);
const stone = Color(0xFFC0C0C0);
const stoneLight = Color(0xFFFFFFFF);
const stoneShadow = Color(0xFF6E6E6E);
const ledRed = Color(0xFFFF5A4D);
const pixelFont = 'PixelifySans';

/// Dunkle Karte mit runden Ecken.
class Card extends StatelessWidget {
  const Card({
    super.key,
    required this.child,
    this.radius = 14,
    this.padding = EdgeInsets.zero,
    this.color = panel,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Padding(padding: padding, child: child),
      );
}
