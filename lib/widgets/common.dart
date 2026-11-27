import 'package:flutter/material.dart';

const ink = Color(0xff103e37);
const mint = Color(0xffdfede2);
const sand = Color(0xfffaf9f3);
const amber = Color(0xffffe5b9);
const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
String stamp(BuildContext c, DateTime d) =>
    '${d.day}/${d.month} · ${TimeOfDay.fromDateTime(d).format(c)}';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: ink.withAlpha(20)),
    ),
    child: Material(type: MaterialType.transparency, child: child),
  );
}

class Heading extends StatelessWidget {
  const Heading(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 16),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: ink,
        letterSpacing: -1.2,
      ),
    ),
  );
}

const gap = SizedBox(height: 14);

class Trend extends StatelessWidget {
  const Trend(this.values, {super.key, this.light = false});
  final List<double> values;
  final bool light;
  @override
  Widget build(BuildContext c) => SizedBox(
    width: double.infinity,
    height: 75,
    child: CustomPaint(
      painter: _Plot(values, light ? const Color(0xffa6e8c4) : ink),
    ),
  );
}

class _Plot extends CustomPainter {
  _Plot(this.values, this.color);
  final List<double> values;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final low = values.reduce((a, b) => a < b ? a : b),
        high = values.reduce((a, b) => a > b ? a : b);
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = i * size.width / (values.length - 1);
      final y =
          size.height -
          7 -
          (values[i] - low) /
              (high == low ? 1 : high - low) *
              (size.height - 14);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Plot old) => old.values != values || old.color != color;
}

