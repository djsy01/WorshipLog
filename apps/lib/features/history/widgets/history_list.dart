import 'package:flutter/material.dart';
import '../models/history_record.dart';
import 'history_record_card.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({
    super.key,
    required this.records,
    required this.onRefresh,
    required this.onDelete,
    required this.onOpenContis,
  });

  final List<HistoryRecord> records;
  final Future<void> Function() onRefresh;
  final Future<void> Function(String id) onDelete;
  final VoidCallback onOpenContis;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: records.isEmpty ? 2 : records.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('지난 예배 기록을 확인하세요.'),
            );
          }
          if (records.isEmpty) {
            return Column(
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.event_note_outlined, size: 40),
                const SizedBox(height: 12),
                const Text('아직 예배 기록이 없습니다.'),
                TextButton(
                  onPressed: onOpenContis,
                  child: const Text('콘티 둘러보기'),
                ),
              ],
            );
          }
          final record = records[index - 1];
          return HistoryRecordCard(
            key: ValueKey(record.id),
            record: record,
            onDelete: () => onDelete(record.id),
          );
        },
      ),
    );
  }
}
