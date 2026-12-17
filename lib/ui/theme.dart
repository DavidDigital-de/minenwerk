import 'package:flutter/material.dart';

const ground = Color(0xFF1B2030);
const panel = Color(0xFF2A3147);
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

/// Klassischer 3D-Rahmen.
class Bevel extends StatelessWidget {
  const Bevel({
    super.key,
    required this.child,
    this.sunken = false,
    this.width = 4,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final bool sunken;
  final double width;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = BorderSide(
        color: sunken ? stoneShadow : stoneLight, width: width);
    final bottom = BorderSide(
        color: sunken ? stoneLight : stoneShadow, width: width);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: stone,
        border: Border(top: top, left: top, right: bottom, bottom: bottom),
      ),
      child: Padding(padding: EdgeInsets.all(width) + padding, child: child),
    );
  }
}
