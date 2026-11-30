import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/community_categories.dart';
import '../widgets/community_category_picker.dart';
import '../widgets/community_feed.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  String _category = 'free';

  Future<void> _pickCategory() async {
    final selected = await pickCommunityCategory(
      context,
      selected: _category,
      includeAll: true,
    );
    if (mounted && selected != null) setState(() => _category = selected);
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authProvider).status == AuthStatus.authenticated;
    return Scaffold(
      appBar: AppBar(title: const Text('커뮤니티')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: OutlinedButton.icon(
              onPressed: _pickCategory,
              icon: const Icon(Icons.filter_list),
              label: Text(boardLabels[_category] ?? '전체 게시판'),
            ),
          ),
          Expanded(
            child: CommunityFeed(
              key: ValueKey(_category),
              category: _category,
              signedIn: signedIn,
            ),
          ),
        ],
      ),
    );
  }
}
