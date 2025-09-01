import 'package:flutter/material.dart';
import '../../data/robot_time_entry.dart';

import 'line_chart_painter.dart';class LineChart extends StatelessWidget {
  final List<RobotTimeEntry> entries;
  const LineChart({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 80),
            child: CustomPaint(
              painter: LineChartPainter(entries: entries),
              size: Size(constraints.maxWidth, constraints.maxHeight - 32),
            ),
          ),
        );
      },
    );
  }
}