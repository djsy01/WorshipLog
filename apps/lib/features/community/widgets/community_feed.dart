import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/community_posts_provider.dart';
import '../screens/community_detail_screen.dart';
import '../screens/community_write_screen.dart';
import 'community_actions.dart';
import 'community_post_list.dart';

class CommunityFeed extends ConsumerWidget {
  const CommunityFeed({
    super.key,
    required this.category,
    required this.signedIn,
  });

  final String category;
  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = communityPostsProvider(category);
    final state = ref.watch(provider);
    final posts = ref.read(provider.notifier);
    Future<void> open(Widget page) async {
      final changed = await Navigator.of(
        context,
      ).push<bool>(MaterialPageRoute(builder: (_) => page));
      if (context.mounted && changed == true) {
        await ref.read(provider.notifier).load();
      }
    }

    return Scaffold(
      floatingActionButton: signedIn
          ? FloatingActionButton.extended(
              onPressed: () => open(CommunityWriteScreen(category: category)),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('글쓰기'),
            )
          : null,
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: posts.load,
            child: const Text('게시글을 불러오지 못했어요. 다시 시도'),
          ),
        ),
        data: (page) => CommunityPostList(
          page: page,
          onRefresh: posts.load,
          onMore: () async {
            final ok = await posts.load(more: true);
            if (!ok && context.mounted) {
              showCommunityError(context, '게시글을 더 불러오지 못했어요.');
            }
          },
          onSelect: (post) => open(
            CommunityDetailScreen(post: post, onCommentsChanged: posts.load),
          ),
        ),
      ),
    );
  }
}
