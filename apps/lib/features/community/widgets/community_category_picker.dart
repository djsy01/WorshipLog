import 'package:flutter/material.dart';
import '../models/community_categories.dart';

Future<String?> pickCommunityCategory(
  BuildContext context, {
  required String selected,
  bool includeAll = false,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => FractionallySizedBox(
    heightFactor: 0.75,
    child: ListView(
      children: [
        if (includeAll) _category(context, '', '전체 게시판', selected),
        for (final section in communityCategories.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              section.key,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final board in section.value.entries)
            _category(context, board.key, board.value, selected),
        ],
      ],
    ),
  ),
);

Widget _category(
  BuildContext context,
  String key,
  String label,
  String selected,
) => ListTile(
  title: Text(label),
  selected: key == selected,
  trailing: key == selected ? const Icon(Icons.check) : null,
  onTap: () => Navigator.of(context).pop(key),
);
