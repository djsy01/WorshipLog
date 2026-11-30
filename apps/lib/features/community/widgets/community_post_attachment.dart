import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'community_actions.dart';

class CommunityPostAttachment extends StatelessWidget {
  const CommunityPostAttachment({super.key, required this.url});
  final String url;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show the same message for unsupported handlers and failed launches.
    }
    if (context.mounted) showCommunityError(context, '첨부파일을 열지 못했어요.');
  }

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.isScheme('https') || uri.isScheme('http')) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return const SizedBox.shrink();
    }
    final link = OutlinedButton.icon(
      onPressed: () => _open(context, uri),
      icon: const Icon(Icons.attach_file),
      label: const Text('첨부파일 보기'),
    );
    if (!RegExp(
      r'\.(jpg|jpeg|png|gif|webp)$',
      caseSensitive: false,
    ).hasMatch(uri.path)) {
      return link;
    }
    return Image.network(
      uri.toString(),
      semanticLabel: '첨부 이미지',
      errorBuilder: (_, _, _) => link,
    );
  }
}
