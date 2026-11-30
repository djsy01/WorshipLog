import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'community_actions.dart';

class CommunityAttachmentPicker extends StatelessWidget {
  const CommunityAttachmentPicker({
    super.key,
    required this.file,
    required this.onChanged,
    required this.enabled,
  });

  final PlatformFile? file;
  final ValueChanged<PlatformFile?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(withData: true);
      final picked = result?.files.single;
      if (picked == null || !context.mounted) return;
      if (picked.size > 50 * 1024 * 1024) {
        showCommunityError(context, '파일은 최대 50MB까지 첨부할 수 있어요.');
      } else if (picked.bytes == null) {
        showCommunityError(context, '첨부파일을 읽지 못했어요.');
      } else {
        onChanged(picked);
      }
    } catch (_) {
      if (context.mounted) showCommunityError(context, '파일을 선택하지 못했어요.');
    }
  }

  @override
  Widget build(BuildContext context) => file == null
      ? OutlinedButton.icon(
          onPressed: enabled ? () => _pick(context) : null,
          icon: const Icon(Icons.attach_file),
          label: const Text('파일 첨부'),
        )
      : ListTile(
          title: Text(file!.name),
          trailing: IconButton(
            onPressed: enabled ? () => onChanged(null) : null,
            icon: const Icon(Icons.close),
            tooltip: '첨부파일 제거',
          ),
        );
}
