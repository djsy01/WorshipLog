import 'package:flutter/material.dart';
import '../models/community_post.dart';
import '../providers/community_posts_provider.dart';
import 'community_actions.dart';

class CommunityPostList extends StatelessWidget {
  const CommunityPostList({
    super.key,
    required this.page,
    required this.onRefresh,
    required this.onMore,
    required this.onSelect,
  });

  final PostPage page;
  final Future<void> Function() onRefresh;
  final VoidCallback onMore;
  final ValueChanged<CommunityPost> onSelect;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh,
    child: ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
      itemCount: page.posts.length + 1,
      itemBuilder: (context, index) {
        if (page.posts.isEmpty) {
          return const Center(child: Text('아직 게시글이 없어요.'));
        }
        if (index == page.posts.length) {
          return page.hasMore
              ? TextButton(
                  onPressed: page.loadingMore ? null : onMore,
                  child: Text(page.loadingMore ? '불러오는 중...' : '더 보기'),
                )
              : const SizedBox.shrink();
        }
        final post = page.posts[index];
        return Card(
          child: ListTile(
            onTap: () => onSelect(post),
            title: Text(
              post.title ?? post.content,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text('${post.author} · ${communityDate(post.createdAt)}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (post.fileUrl != null)
                  const Icon(Icons.attach_file, size: 16),
                const Icon(Icons.chat_bubble_outline, size: 16),
                const SizedBox(width: 4),
                Text('${post.commentCount}'),
              ],
            ),
          ),
        );
      },
    ),
  );
}
