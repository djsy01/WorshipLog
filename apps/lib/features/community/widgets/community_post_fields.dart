import 'package:flutter/material.dart';
import '../providers/community_write_api.dart';

class CommunityPostFields extends StatelessWidget {
  const CommunityPostFields({
    super.key,
    required this.onTitleChanged,
    required this.onContentChanged,
  });

  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onContentChanged;

  String? _required(String? value) =>
      cleanCommunityText(value ?? '').isEmpty ? '필수 입력 항목이에요.' : null;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextFormField(
        decoration: const InputDecoration(labelText: '제목'),
        maxLength: 100,
        textInputAction: TextInputAction.next,
        validator: _required,
        onChanged: onTitleChanged,
      ),
      TextFormField(
        decoration: const InputDecoration(labelText: '내용'),
        minLines: 6,
        maxLines: 12,
        validator: _required,
        onChanged: onContentChanged,
      ),
    ],
  );
}
