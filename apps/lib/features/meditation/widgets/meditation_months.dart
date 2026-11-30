import 'package:flutter/material.dart';
import '../models/meditation.dart';
import 'meditation_card.dart';

class MeditationMonths extends StatefulWidget {
  const MeditationMonths({
    super.key,
    required this.entries,
    required this.onEdit,
    required this.onRefresh,
  });

  final List<Meditation> entries;
  final ValueChanged<Meditation> onEdit;
  final Future<void> Function() onRefresh;

  @override
  State<MeditationMonths> createState() => _MeditationMonthsState();
}

class _MeditationMonthsState extends State<MeditationMonths> {
  DateTime? month;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime, List<Meditation>>{};
    for (final entry in widget.entries) {
      groups.putIfAbsent(entry.month, () => []).add(entry);
    }
    final current = groups.containsKey(month) ? month : groups.keys.firstOrNull;
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (groups.isEmpty)
            const Center(child: Text('아직 묵상 기록이 없어요.'))
          else
            DropdownButton<DateTime>(
              value: current,
              isExpanded: true,
              onChanged: (value) => setState(() => month = value),
              items: [
                for (final entry in groups.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text(
                      '${entry.key.year}년 ${entry.key.month}월 (${entry.value.length})',
                    ),
                  ),
              ],
            ),
          for (final entry in groups[current] ?? const <Meditation>[])
            MeditationCard(entry: entry, onEdit: () => widget.onEdit(entry)),
        ],
      ),
    );
  }
}
