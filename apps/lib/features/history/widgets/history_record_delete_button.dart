import 'package:flutter/material.dart';

class HistoryRecordDeleteButton extends StatelessWidget {
  const HistoryRecordDeleteButton({super.key, required this.onDelete});

  final Future<void> Function() onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('예배 기록 삭제'),
        content: const Text('이 기록을 삭제할까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await onDelete();
    } catch (_) {
      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('예배 기록을 삭제하지 못했습니다.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => _confirmDelete(context),
    tooltip: '예배 기록 삭제',
    icon: const Icon(Icons.delete_outline),
  );
}
