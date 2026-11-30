import 'package:flutter/material.dart';
import '../models/meditation.dart';
import 'meditation_verse.dart';

class MeditationCard extends StatelessWidget {
  const MeditationCard({super.key, required this.entry, required this.onEdit});

  final Meditation entry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final date = entry.date;
    final note = entry.note;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${date.year}년 ${date.month}월 ${date.day}일'),
                ),
                TextButton(onPressed: onEdit, child: const Text('메모')),
              ],
            ),
            MeditationVerse(verse: entry.verse),
            if (note != null && note.isNotEmpty) ...[
              const Divider(height: 24),
              Text('묵상', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(note),
            ],
          ],
        ),
      ),
    );
  }
}
