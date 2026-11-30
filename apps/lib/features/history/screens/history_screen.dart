import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shell/providers/shell_tab_provider.dart';
import '../providers/history_provider.dart';
import '../widgets/history_list.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('예배 히스토리')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('예배 기록을 불러오지 못했습니다.'),
              TextButton(onPressed: notifier.load, child: const Text('다시 시도')),
            ],
          ),
        ),
        data: (records) => HistoryList(
          records: records,
          onRefresh: notifier.load,
          onDelete: notifier.delete,
          onOpenContis: () =>
              ref.read(shellTabProvider.notifier).state = contisTabIndex,
        ),
      ),
    );
  }
}
