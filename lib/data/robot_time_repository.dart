import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:robot_app/data/robot_time_entry.dart';

class RobotTimeRepository {
  final String assetPath;
  RobotTimeRepository({required this.assetPath});


  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  Future<List<RobotTimeEntry>> load() async {
    final raw = await rootBundle.loadString(assetPath);
    final jsonObj = json.decode(raw);
    final collector = jsonObj['Collector'];
    final List<RobotTimeEntry> out = [];

    int parseMinutes(dynamic v) {
      if (v is int) return v;
      if (v is String) {
        final m = RegExp(r"(\d+)").firstMatch(v);
        if (m != null) return int.parse(m.group(1)!);
      }
      throw FormatException('Unrecognized duration: $v');
    }

    if (collector is List) {
      for (final item in collector) {
        final dateStr = item['date'] as String;
        final mins = parseMinutes(item['duration']);
        out.add(RobotTimeEntry(date: _dateFormat.parseStrict(dateStr), minutes: mins));
      }
    } else if (collector is Map) {
      collector.forEach((dateStr, durationStr) {
        out.add(RobotTimeEntry(date: _dateFormat.parseStrict(dateStr), minutes: parseMinutes(durationStr)));
      });
    } else {
      throw const FormatException('Unsupported Collector format');
    }

    out.sort((a, b) => a.date.compareTo(b.date));
    return out;
  }
}