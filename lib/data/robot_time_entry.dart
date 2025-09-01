import 'package:equatable/equatable.dart';


class RobotTimeEntry extends Equatable {
  final DateTime date;
  final int minutes;

  const RobotTimeEntry({required this.date, required this.minutes});

  double get hours => minutes / 60.0;

  @override
  List<Object?> get props => [date, minutes];
}