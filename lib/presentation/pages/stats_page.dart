import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/usage_cubit/robot_time_cubit.dart';
import '../widgets/line_chart.dart';
import '../widgets/add_entry_sheet.dart';
import 'package:intl/intl.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  String _dateFormat(DateTime dateTime) => DateFormat('dd/MM/yyyy').format(dateTime);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RobotTimeCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Robot Hours')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<RobotTimeCubit, RobotTimeState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(now.year - 5, 1, 1),
                          lastDate: DateTime(now.year + 2, 12, 31),
                          initialDateRange: state.range ??
                              DateTimeRange(
                                start: DateTime(now.year, now.month, 1),
                                end: now,
                              ),
                          helpText: 'Pick date range to retrieve',
                        );
                        if (picked != null) {
                          cubit.load(range: picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Pick dates & retrieve'),
                    ),
                    const SizedBox(width: 12),
                    if (state.range != null || state.visible.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => cubit.setRange(null),
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear filter'),
                      ),
                  ],
                ),
                if (state.range != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InputChip(
                        label: Text(
                            '${_dateFormat(state.range!.start)} – ${_dateFormat(state.range!.end)}'),
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2000, 1, 1),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                            initialDateRange: state.range,
                            helpText: 'Adjust date range',
                          );
                          if (picked != null) cubit.setRange(picked);
                        },
                        avatar:
                            const Icon(Icons.edit_calendar_outlined, size: 18),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Expanded(
                  child: () {
                    if (state.status == UsageStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == UsageStatus.error) {
                      return Center(child: Text('Error: ${state.error}'));
                    }
                    if (state.visible.isEmpty) {
                      return Center(
                        child: Text(
                          state.range == null
                              ? 'Tap "Pick dates & retrieve" to load.'
                              : 'No data in the selected range.',
                        ),
                      );
                    }
                    return LineChart(entries: state.visible);
                  }(),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await showModalBottomSheet<AddEntryResult>(
            context: context,
            isScrollControlled: true,
            builder: (context) => const AddEntrySheet(),
          );
          if (result != null) {
            context.read<RobotTimeCubit>()
                .addOrReject(date: result.date, minutes: result.minutes);
          }
        },
        label: const Text('Add data'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
