import 'package:flutter/material.dart';
import '../../home/models/bible_verse.dart';

class MeditationVerse extends StatelessWidget {
  const MeditationVerse({super.key, required this.verse});

  final BibleVerse verse;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${verse.book} ${verse.chapter}:${verse.verse}',
        style: TextStyle(color: Theme.of(context).colorScheme.primary),
      ),
      const SizedBox(height: 6),
      Text(verse.content, style: const TextStyle(height: 1.6)),
    ],
  );
}
