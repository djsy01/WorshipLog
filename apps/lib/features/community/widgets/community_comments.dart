import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/community_comment.dart';
import '../providers/community_comments_provider.dart';
import 'community_actions.dart';
import 'community_comment_form.dart';
import 'community_comment_list.dart';

class CommunityComments extends ConsumerStatefulWidget {
  const CommunityComments({
    super.key,
    required this.postId,
    required this.onChanged,
  });
  final String postId;
  final VoidCallback onChanged;

  @override
  ConsumerState<CommunityComments> createState() => _CommentsState();
}

class _CommentsState extends ConsumerState<CommunityComments> {
  bool _busy = false;
  AutoDisposeStateNotifierProvider<
    CommunityCommentsNotifier,
    AsyncValue<List<CommunityComment>>
  >
  get _provider => communityCommentsProvider(widget.postId);

  Future<bool> _change(Future<void> Function() action, String failure) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) widget.onChanged();
      return true;
    } catch (_) {
      if (mounted) showCommunityError(context, failure);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(String id) async {
    final confirmed = await confirmCommunityDelete(context, '댓글을 삭제할까요?');
    if (!confirmed || !mounted) return;
    await _change(
      () => ref.read(_provider.notifier).delete(id),
      '댓글을 삭제하지 못했어요.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authProvider).status == AuthStatus.authenticated;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('댓글', style: Theme.of(context).textTheme.titleMedium),
          CommunityCommentList(
            comments: ref.watch(_provider),
            onRetry: ref.read(_provider.notifier).load,
            onDelete: signedIn && !_busy ? _delete : null,
          ),
          if (signedIn)
            CommunityCommentForm(
              enabled: !_busy,
              onSubmit: (content, anonymous) => _change(
                () => ref.read(_provider.notifier).create(content, anonymous),
                '댓글을 등록하지 못했어요.',
              ),
            ),
        ],
      ),
    );
  }
}
