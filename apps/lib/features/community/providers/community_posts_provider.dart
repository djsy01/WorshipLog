import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/community_post.dart';

typedef PostPage = ({
  List<CommunityPost> posts,
  bool hasMore,
  bool loadingMore,
});

final communityPostsProvider = StateNotifierProvider.autoDispose
    .family<CommunityPostsNotifier, AsyncValue<PostPage>, String>((
      ref,
      category,
    ) {
      ref.watch(authProvider.select((auth) => auth.status));
      return CommunityPostsNotifier(category);
    });

class CommunityPostsNotifier extends StateNotifier<AsyncValue<PostPage>> {
  CommunityPostsNotifier(this.category) : super(const AsyncLoading()) {
    load();
  }

  final String category;
  int _request = 0;

  Future<bool> load({bool more = false}) async {
    final current = state.valueOrNull;
    if (more &&
        (state.isLoading ||
            current == null ||
            current.loadingMore ||
            !current.hasMore)) {
      return true;
    }
    final previous = more ? current!.posts : const <CommunityPost>[];
    state = more
        ? AsyncData((posts: previous, hasMore: true, loadingMore: true))
        : const AsyncLoading<PostPage>().copyWithPrevious(state);
    final request = ++_request;
    try {
      final response = await dio.get<List<dynamic>>(
        'posts',
        queryParameters: {
          if (category.isNotEmpty) 'category': category,
          if (previous.isNotEmpty) 'cursor': previous.last.id,
        },
      );
      if (!mounted || request != _request) return true;
      final data = response.data!;
      final seen = previous.map((post) => post.id).toSet();
      final added = data
          .map((row) => CommunityPost.fromJson(row as Map<String, dynamic>))
          .where((post) => seen.add(post.id))
          .toList();
      state = AsyncData((
        posts: [...previous, ...added],
        hasMore: data.length == 20 && added.isNotEmpty,
        loadingMore: false,
      ));
      return true;
    } catch (error, stack) {
      if (!mounted || request != _request) return true;
      state = more ? AsyncData(current!) : AsyncError(error, stack);
      return false;
    }
  }
}
