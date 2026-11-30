import 'package:flutter/material.dart';
import '../providers/community_write_api.dart';

class CommunityCommentForm extends StatefulWidget {
  const CommunityCommentForm({
    super.key,
    required this.onSubmit,
    required this.enabled,
  });
  final Future<bool> Function(String, bool) onSubmit;
  final bool enabled;

  @override
  State<CommunityCommentForm> createState() => _CommentFormState();
}

class _CommentFormState extends State<CommunityCommentForm> {
  final _input = TextEditingController();
  bool _anonymous = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final content = cleanCommunityText(_input.text);
    if (content.isEmpty) return;
    if (await widget.onSubmit(content, _anonymous) && mounted) _input.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(
        controller: _input,
        enabled: widget.enabled,
        minLines: 2,
        maxLines: 5,
        decoration: const InputDecoration(labelText: '댓글을 입력하세요'),
      ),
      Row(
        children: [
          Expanded(
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text('익명'),
              value: _anonymous,
              onChanged: widget.enabled
                  ? (value) => setState(() => _anonymous = value ?? true)
                  : null,
            ),
          ),
          FilledButton(
            onPressed: widget.enabled ? _submit : null,
            child: const Text('등록'),
          ),
        ],
      ),
    ],
  );
}
