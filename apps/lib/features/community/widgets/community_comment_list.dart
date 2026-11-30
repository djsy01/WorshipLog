import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/community_comment.dart';
import 'community_actions.dart';

class CommunityCommentList extends StatelessWidget {
  const CommunityCommentList({
    super.key,
    required this.comments,
    required this.onRetry,
    this.onDelete,
  });

  final AsyncValue<List<CommunityComment>> comments;
  final VoidCallback onRetry;
  final ValueChanged<String>? onDelete;

  @override
  Widget build(BuildContext context) => comments.when(
    loading: () => const LinearProgressIndicator(),
    error: (_, _) => TextButton(
      onPressed: onRetry,
      child: const Text('댓글을 불러오지 못했어요. 다시 시도'),
    ),
    data: (entries) => entries.isEmpty
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('아직 댓글이 없어요.'),
          )
        : Column(
            children: [
              for (final comment in entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(comment.content),
                  subtitle: Text(
                    '${comment.author} · ${communityDate(comment.createdAt)}',
                  ),
                  trailing: comment.isMine
                      ? IconButton(
                          onPressed: onDelete == null
                              ? null
                              : () => onDelete!(comment.id),
                          icon: const Icon(Icons.delete_outline),
                          tooltip: '댓글 삭제',
                        )
                      : null,
                ),
            ],
          ),
  );
}
