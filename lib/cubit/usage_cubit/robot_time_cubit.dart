import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/robot_time_entry.dart';
import '../../data/robot_time_repository.dart';

part 'robot_time_state.dart';

class RobotTimeCubit extends Cubit<RobotTimeState> {
  final RobotTimeRepository repo;
  RobotTimeCubit(this.repo) : super(const RobotTimeState.initial());

  Future<void> load({DateTimeRange? range}) async {
    emit(state.copyWith(status: UsageStatus.loading, range: range));
    try {
      final data = await repo.load();
      final vis = _applyRange(data, range);
      emit(state.copyWith(
        status: UsageStatus.loaded,
        entries: data,
        visible: vis,
        range: range,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(status: UsageStatus.error, error: e.toString()));
    }
  }

  void setRange(DateTimeRange? range) {
    final vis = _applyRange(state.entries, range);
    emit(state.copyWith(
      visible: vis,
      range: range,
      error: null,
    ));
  }

  List<RobotTimeEntry> _applyRange(List<RobotTimeEntry> data, DateTimeRange? range) {
    if (range == null) return List.empty();
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59, 999);
    return data
        .where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return !d.isBefore(start) && !d.isAfter(end);
    }).toList();
  }

  void addOrReject({required DateTime date, required int minutes}) {
    final normalized = DateTime(date.year, date.month, date.day);
    final exists = state.entries.any((e) =>
    e.date.year == normalized.year &&
        e.date.month == normalized.month &&
        e.date.day == normalized.day);


    if (exists) {
      emit(state.copyWith(error: 'Duplicate date not allowed'));
      emit(state.copyWith(error: null));
      return;
    }

    final newAll = [...state.entries, RobotTimeEntry(date: normalized, minutes: minutes)]
      ..sort((a, b) => a.date.compareTo(b.date));
    final newVisible = _applyRange(newAll, state.range);
    emit(state.copyWith(entries: newAll, visible: newVisible));
  }
}