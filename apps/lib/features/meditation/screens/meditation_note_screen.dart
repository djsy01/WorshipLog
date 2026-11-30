import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/meditation.dart';
import '../providers/meditation_provider.dart';
import '../widgets/meditation_verse.dart';

class MeditationNoteScreen extends ConsumerStatefulWidget {
  const MeditationNoteScreen({super.key, required this.entry});
  final Meditation entry;

  @override
  ConsumerState<MeditationNoteScreen> createState() => _NoteState();
}

class _NoteState extends ConsumerState<MeditationNoteScreen> {
  late String _note = widget.entry.note ?? '';
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(meditationProvider.notifier)
          .saveNote(widget.entry.id, _note);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('묵상 메모를 저장하지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('묵상 메모')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        MeditationVerse(verse: widget.entry.verse),
        const SizedBox(height: 24),
        TextFormField(
          initialValue: _note,
          enabled: !_saving,
          minLines: 5,
          maxLines: 12,
          onChanged: (value) => _note = value,
          decoration: const InputDecoration(
            labelText: '묵상',
            hintText: '이 말씀으로 묵상한 내용을 적어보세요.',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? '저장 중...' : '저장'),
        ),
      ],
    ),
  );
}
