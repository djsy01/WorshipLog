import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/models/bible_verse.dart';

class SongsVerseCard extends StatelessWidget {
  final AsyncValue<BibleVerse?> verse;
  final ValueChanged<String> onSearch;
  final VoidCallback onRetry;

  const SongsVerseCard({
    super.key,
    required this.verse,
    required this.onSearch,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const loading = LinearProgressIndicator(semanticsLabel: '말씀 불러오는 중');
    return Card(
      margin: EdgeInsets.zero,
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: colors.onSecondaryContainer),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '오늘의 말씀',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              verse.when(
                loading: () => loading,
                error: (_, _) => Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('말씀을 불러오지 못했습니다.'),
                    TextButton(onPressed: onRetry, child: const Text('다시 시도')),
                  ],
                ),
                data: (value) => value == null
                    ? loading
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value.content),
                          Text(value.reference),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonal(
                              onPressed: () => onSearch(value.reference),
                              child: const Text('이 말씀으로 찬양 찾기'),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
