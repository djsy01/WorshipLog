import 'package:flutter/material.dart';

class RenameDialog extends StatefulWidget {
  const RenameDialog({
    super.key,
    required this.label,
    required this.initialName,
    required this.onSave,
  });

  final String label;
  final String initialName;
  final Future<String?> Function(String name) onSave;

  @override
  State<RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<RenameDialog> {
  late String _name = widget.initialName;
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final name = _name.trim();
    if (_saving || name.isEmpty) return;
    if (name.runes.length > 100) {
      setState(() => _error = '이름은 100자 이내로 입력해 주세요.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(name);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${widget.label} 이름 변경'),
    content: TextFormField(
      initialValue: _name,
      autofocus: true,
      enabled: !_saving,
      decoration: InputDecoration(
        labelText: '${widget.label} 이름',
        errorText: _error,
      ),
      onChanged: (value) => setState(() => _name = value),
      onFieldSubmitted: (_) => _save(),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(),
        child: const Text('취소'),
      ),
      FilledButton(
        onPressed: _saving || _name.trim().isEmpty ? null : _save,
        child: Text(_saving ? '저장 중...' : '저장'),
      ),
    ],
  );
}
