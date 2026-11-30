import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/community_categories.dart';
import '../providers/community_write_api.dart';
import '../widgets/community_actions.dart';
import '../widgets/community_attachment_picker.dart';
import '../widgets/community_category_picker.dart';
import '../widgets/community_post_fields.dart';

class CommunityWriteScreen extends StatefulWidget {
  const CommunityWriteScreen({super.key, required this.category});
  final String category;

  @override
  State<CommunityWriteScreen> createState() => _WriteState();
}

class _WriteState extends State<CommunityWriteScreen> {
  final _form = GlobalKey<FormState>();
  late String _category = widget.category.isEmpty ? 'free' : widget.category;
  String _title = '', _content = '';
  bool _anonymous = true, _saving = false;
  PlatformFile? _file;
  String? _uploadedUrl;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (_file case final file?) {
        _uploadedUrl ??= await uploadCommunityAttachment(file);
      }
      await createCommunityPost(
        title: _title,
        content: _content,
        category: _category,
        anonymous: _anonymous,
        fileUrl: _uploadedUrl,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showCommunityError(context, '게시글을 등록하지 못했어요.');
    }
  }

  Future<void> _pickCategory() async {
    final category = await pickCommunityCategory(context, selected: _category);
    if (mounted && category != null) setState(() => _category = category);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('글쓰기')),
    body: IgnorePointer(
      ignoring: _saving,
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            OutlinedButton.icon(
              onPressed: _pickCategory,
              icon: const Icon(Icons.list),
              label: Text(boardLabels[_category] ?? _category),
            ),
            const SizedBox(height: 12),
            CommunityPostFields(
              onTitleChanged: (value) => _title = cleanCommunityText(value),
              onContentChanged: (value) => _content = cleanCommunityText(value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('익명으로 게시'),
              value: _anonymous,
              onChanged: (value) => setState(() => _anonymous = value),
            ),
            CommunityAttachmentPicker(
              enabled: !_saving,
              file: _file,
              onChanged: (file) => setState(() {
                _file = file;
                _uploadedUrl = null;
              }),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? '등록 중...' : '등록'),
            ),
          ],
        ),
      ),
    ),
  );
}
