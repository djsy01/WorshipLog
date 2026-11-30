import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/community_comment.dart';

final communityCommentsProvider = StateNotifierProvider.autoDispose
    .family<
      CommunityCommentsNotifier,
      AsyncValue<List<CommunityComment>>,
      String
    >((ref, postId) {
      ref.watch(authProvider.select((auth) => auth.status));
      return CommunityCommentsNotifier(postId);
    });

class CommunityCommentsNotifier
    extends StateNotifier<AsyncValue<List<CommunityComment>>> {
  CommunityCommentsNotifier(this.postId) : super(const AsyncLoading()) {
    load();
  }
  final String postId;
  String get _path => 'posts/$postId/comments';

  Future<void> load() async {
    final result = await AsyncValue.guard(() async {
      final response = await dio.get<List<dynamic>>(_path);
      return response.data!
          .map((row) => CommunityComment.fromJson(row as Map<String, dynamic>))
          .toList();
    });
    if (mounted) state = result;
  }

  Future<void> create(String content, bool anonymous) async {
    await dio.post(_path, data: {'content': content, 'isAnonymous': anonymous});
    if (mounted) await load();
  }

  Future<void> delete(String id) async {
    await dio.delete('$_path/$id');
    if (mounted) await load();
  }
}
