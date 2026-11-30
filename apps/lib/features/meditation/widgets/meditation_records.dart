import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meditation.dart';
import '../providers/meditation_provider.dart';
import 'meditation_months.dart';

class MeditationRecords extends ConsumerWidget {
  const MeditationRecords({super.key, required this.onEdit});

  final ValueChanged<Meditation> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(meditationProvider);
    final load = ref.read(meditationProvider.notifier).load;
    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: load,
          child: const Text('묵상 기록을 불러오지 못했어요. 다시 시도'),
        ),
      ),
      data: (entries) =>
          MeditationMonths(entries: entries, onEdit: onEdit, onRefresh: load),
    );
  }
}
