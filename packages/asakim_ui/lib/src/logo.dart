import 'package:asakim_ui/src/theme.dart';
import 'package:flutter/material.dart';

/// The Hebrew letter ayin, first letter of *asakim*: two branches that meet in one stroke.
/// Several businesses, one person.
class AsakimMark extends StatelessWidget {
  const AsakimMark({this.size = 40, this.color = Tone.paper, this.tile = Tone.brand, super.key});

  final double size;
  final Color color;
  final Color? tile;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MarkPainter(color, tile));
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, this.tile);

  final Color color;
  final Color? tile;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100;
    if (tile != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(20 * u)),
        Paint()..color = tile!,
      );
    }
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11 * u
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        Path()
          ..moveTo(69 * u, 26 * u)
          ..cubicTo(72 * u, 50 * u, 60 * u, 72 * u, 26 * u, 76 * u),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(34 * u, 26 * u)
          ..cubicTo(35 * u, 42 * u, 41 * u, 56 * u, 53 * u, 64 * u),
        p,
      );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color || old.tile != tile;
}

class AsakimLogo extends StatelessWidget {
  const AsakimLogo({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Asakim',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AsakimMark(size: size),
        SizedBox(width: size * .32),
        Text('Asakim', style: Type.title.copyWith(fontSize: size * .68)),
      ],
    ),
  );
}
