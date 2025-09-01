part of 'robot_time_cubit.dart';

enum UsageStatus { initial, loading, loaded, error }

const _unset = Object();

class RobotTimeState extends Equatable {
  final UsageStatus status;
  final List<RobotTimeEntry> entries;
  final List<RobotTimeEntry> visible;
  final DateTimeRange? range;
  final String? error;

  const RobotTimeState({
    required this.status,
    required this.entries,
    required this.visible,
    this.range,
    this.error,
  });

  const RobotTimeState.initial()
      : this(status: UsageStatus.initial, entries: const [], visible: const [], range: null);

  RobotTimeState copyWith({
    UsageStatus? status,
    List<RobotTimeEntry>? entries,
    List<RobotTimeEntry>? visible,
    Object? range = _unset,
    String? error,
  }) {
    return RobotTimeState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      visible: visible ?? this.visible,
      range: identical(range, _unset) ? this.range : range as DateTimeRange?,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, entries, visible, range, error];
}
