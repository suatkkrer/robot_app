import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/robot_time_entry.dart';
import 'dart:ui' as ui show TextDirection;

class LineChartPainter extends CustomPainter {
  final List<RobotTimeEntry> entries;
  LineChartPainter({required this.entries});

  // Layout
  static const double marginLeft = 48;
  static const double marginRight = 16;
  static const double marginTop = 20;
  static const double marginBottom = 44;
  static const int desiredYTicks = 5;

  // Style
  static const double lineWidth = 2.5;
  static const double dotRadius = 2.5;
  static const Color lineColor = Colors.indigo;
  static const Color gridColor = Color(0xFFDDDDDD);
  static const Color borderColor = Color(0xFFBDBDBD);
  static const TextStyle labelStyle =
  TextStyle(fontSize: 11, color: Colors.black54);

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final plot = Rect.fromLTWH(
      marginLeft,
      marginTop,
      math.max(0, size.width - marginLeft - marginRight),
      math.max(0, size.height - marginTop - marginBottom),
    );

    // Background
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(full, bgPaint);

    // Empty state
    if (entries.isEmpty || plot.width <= 0 || plot.height <= 0) {
      final borderPaint = Paint()
        ..color = borderColor
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke;
      canvas.drawRect(plot, borderPaint);
      return;
    }

    // --- Domain/range ---
    final xs = entries
        .map((e) => e.date.millisecondsSinceEpoch.toDouble())
        .toList();
    final ys = entries.map((e) => e.hours).toList();

    final double minX = xs.first;
    final double maxX = xs.last;

    final yStats = _niceY(ys, desiredYTicks);
    final maxY = yStats.maxY;
    final ticks = yStats.ticks;

    double mapX(double x) {
      if (maxX == minX) return plot.left + plot.width / 2;
      return plot.left + (x - minX) / (maxX - minX) * plot.width;
    }

    double mapY(double y) {
      final maxV = (maxY == 0) ? 1.0 : maxY;
      return plot.bottom - (y / maxV) * plot.height;
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final t in ticks) {
      final y = mapY(t);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
    }

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    canvas.drawRect(plot, borderPaint);

    final points = <Offset>[];
    for (int i = 0; i < entries.length; i++) {
      points.add(Offset(mapX(xs[i]), mapY(ys[i])));
    }

    final linePath = (points.length >= 3)
        ? _catmullRomPath(points, tension: 0.5)
        : _polylinePath(points);

    // Area fill
    final areaPath = Path.from(linePath)
      ..lineTo(points.isNotEmpty ? points.last.dx : plot.left, plot.bottom)
      ..lineTo(points.isNotEmpty ? points.first.dx : plot.left, plot.bottom)
      ..close();

    final gradient = ui.Gradient.linear(
      Offset(plot.left, plot.top),
      Offset(plot.left, plot.bottom),
      [
        lineColor.withOpacity(0.30),
        lineColor.withOpacity(0.05),
      ],
    );
    final fillPaint = Paint()..shader = gradient;

    canvas.save();
    canvas.clipRect(plot);
    canvas.drawPath(areaPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (final p in points) {
      canvas.drawCircle(p, dotRadius, dotPaint);
    }
    canvas.restore();

    TextPainter tp(String s) => TextPainter(
      text: TextSpan(text: s, style: labelStyle),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    for (final t in ticks) {
      final y = mapY(t);
      final lbl = tp(_trimZero(t));
      lbl.paint(
        canvas,
        Offset(marginLeft - lbl.width - 6, y - lbl.height / 2),
      );
    }

    final df = DateFormat('dd/MM');
    final Map<double, String> xLabels = {};
    if (entries.length == 1) {
      xLabels[minX] = df.format(entries.first.date);
    } else {
      xLabels[minX] = df.format(entries.first.date);
      xLabels[maxX] = df.format(entries.last.date);
      if (entries.length > 2) {
        final midIndex = entries.length ~/ 2;
        xLabels[xs[midIndex]] = df.format(entries[midIndex].date);
      }
    }
    xLabels.forEach((epoch, label) {
      final x = mapX(epoch);
      final t = tp(label);
      final dx = (x - t.width / 2).clamp(plot.left, plot.right - t.width);
      t.paint(canvas, Offset(dx, plot.bottom + 6));
    });

    final title = tp('Hours per day');
    title.paint(canvas, Offset(plot.left, plot.top - title.height - 4));
  }

  @override
  bool shouldRepaint(covariant LineChartPainter old) =>
      !listEquals(old.entries, entries);

  Path _polylinePath(List<Offset> pts) {
    final p = Path();
    if (pts.isEmpty) return p;
    p.moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      p.lineTo(pts[i].dx, pts[i].dy);
    }
    return p;
  }

  Path _catmullRomPath(List<Offset> pts, {double tension = 0.5}) {
    final p = Path();
    if (pts.isEmpty) return p;
    if (pts.length < 3) return _polylinePath(pts);

    p.moveTo(pts.first.dx, pts.first.dy);

    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = (i == 0) ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = (i + 2 < pts.length) ? pts[i + 2] : pts[i + 1];

      final d1 = Offset((p2.dx - p0.dx) * tension / 6, (p2.dy - p0.dy) * tension / 6);
      final d2 = Offset((p3.dx - p1.dx) * tension / 6, (p3.dy - p1.dy) * tension / 6);

      final c1 = p1 + d1;
      final c2 = p2 - d2;

      p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return p;
  }

  _NiceY _niceY(List<double> ys, int maxTicks) {
    final minY = 0.0;
    final maxData = ys.reduce(math.max);
    final range = _niceNum(maxData - minY, round: false);
    final step = _niceNum(range / (maxTicks - 1), round: true);
    final maxY = (maxData / step).ceil() * step;

    final ticks = <double>[];
    for (double v = 0; v <= maxY + 1e-9; v += step) {
      final rounded = double.parse(v.toStringAsFixed(10));
      ticks.add(rounded);
    }
    return _NiceY(maxY: maxY, step: step, ticks: ticks);
  }

  double _niceNum(double range, {required bool round}) {
    final exponent = math.pow(10, (math.log(range) / math.ln10).floor()).toDouble();
    final fraction = range / exponent;
    double niceFraction;
    if (round) {
      if (fraction < 1.5) {
        niceFraction = 1;
      } else if (fraction < 3) {
        niceFraction = 2;
      } else if (fraction < 7) {
        niceFraction = 5;
      } else {
        niceFraction = 10;
      }
    } else {
      if (fraction <= 1) {
        niceFraction = 1;
      } else if (fraction <= 2) {
        niceFraction = 2;
      } else if (fraction <= 5) {
        niceFraction = 5;
      } else {
        niceFraction = 10;
      }
    }
    return niceFraction * exponent;
  }

  String _trimZero(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }
}

class _NiceY {
  final double maxY;
  final double step;
  final List<double> ticks;
  _NiceY({required this.maxY, required this.step, required this.ticks});
}
