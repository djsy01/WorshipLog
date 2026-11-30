import 'package:flutter/material.dart';
import '../../contis/screens/conti_detail_screen.dart';
import '../models/history_record.dart';
import 'history_record_delete_button.dart';

class HistoryRecordCard extends StatelessWidget {
  const HistoryRecordCard({
    super.key,
    required this.record,
    required this.onDelete,
  });

  final HistoryRecord record;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final contiId = record.contiId;
    final songs = record.conti?.songs ?? [];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(record.conti?.title ?? '콘티 없음'),
        subtitle: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_dateLabel(record.worshipDate ?? record.createdAt)),
            if (songs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (final item in songs)
                      Chip(label: Text([item.song.title, ?item.key].join(' '))),
                  ],
                ),
              ),
          ],
        ),
        onTap: contiId == null
            ? null
            : () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ContiDetailScreen(contiId: contiId),
                ),
              ),
        trailing: HistoryRecordDeleteButton(onDelete: onDelete),
      ),
    );
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return '날짜 없음';
    const weekdays = ['월', '화', '수', '목', '금', '토', '일'];
    return '${date.year}년 ${date.month}월 ${date.day}일 (${weekdays[date.weekday - 1]})';
  }
}
