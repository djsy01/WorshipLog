import 'package:flutter/material.dart';
import '../../meditation/widgets/meditation_verse.dart';
import '../models/community_categories.dart';
import '../models/community_post.dart';
import 'community_actions.dart';
import 'community_post_attachment.dart';

class CommunityPostBody extends StatelessWidget {
  const CommunityPostBody({super.key, required this.post});
  final CommunityPost post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              boardLabels[post.category] ?? post.category,
              style: TextStyle(color: theme.colorScheme.primary),
            ),
            if (post.title case final title?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
            const SizedBox(height: 8),
            Text('${post.author} · ${communityDate(post.createdAt)}'),
            if (post.meditation case final verse?) ...[
              const Divider(height: 24),
              MeditationVerse(verse: verse),
            ],
            const Divider(height: 24),
            SelectableText(post.content),
            if (post.fileUrl case final url?) ...[
              const SizedBox(height: 12),
              CommunityPostAttachment(url: url),
            ],
          ],
        ),
      ),
    );
  }
}
