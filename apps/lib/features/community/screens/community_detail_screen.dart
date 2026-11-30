import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/community_post.dart';
import '../providers/community_write_api.dart';
import '../widgets/community_actions.dart';
import '../widgets/community_comments.dart';
import '../widgets/community_post_body.dart';

class CommunityDetailScreen extends ConsumerStatefulWidget {
  const CommunityDetailScreen({
    super.key,
    required this.post,
    required this.onCommentsChanged,
  });
  final CommunityPost post;
  final VoidCallback onCommentsChanged;

  @override
  ConsumerState<CommunityDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<CommunityDetailScreen> {
  bool _deleting = false;

  Future<void> _delete() async {
    final confirmed = await confirmCommunityDelete(context, '게시글을 삭제할까요?');
    if (!confirmed || !mounted || _deleting) return;
    setState(() => _deleting = true);
    try {
      await deleteCommunityPost(widget.post.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showCommunityError(context, '게시글을 삭제하지 못했어요.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final signedIn = ref.watch(authProvider).status == AuthStatus.authenticated;
    return Scaffold(
      appBar: AppBar(
        title: const Text('게시글'),
        actions: [
          if (signedIn && post.isMine)
            IconButton(
              onPressed: _deleting ? null : _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: '게시글 삭제',
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CommunityPostBody(post: post),
          CommunityComments(
            postId: post.id,
            onChanged: widget.onCommentsChanged,
          ),
        ],
      ),
    );
  }
}
