import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shell/providers/shell_tab_provider.dart';
import '../models/guide_sections.dart';

class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('사용 가이드')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('WorshipLog의 주요 기능을 단계별로 안내합니다.'),
          const SizedBox(height: 16),
          ExpansionPanelList.radio(
            initialOpenPanelValue: guideSections.first.title,
            children: [
              for (final section in guideSections)
                ExpansionPanelRadio(
                  value: section.title,
                  canTapOnHeader: true,
                  headerBuilder: (_, _) => ListTile(
                    leading: Icon(section.icon),
                    title: Text(section.title),
                  ),
                  body: Column(
                    children: [
                      for (final step in section.steps)
                        ListTile(
                          title: Text(step.title),
                          subtitle: Text(step.description),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () =>
                ref.read(shellTabProvider.notifier).state = songsTabIndex,
            child: const Text('찬양 등록하러 가기'),
          ),
        ],
      ),
    );
  }
}
