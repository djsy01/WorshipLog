import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../providers/songs_provider.dart';
import 'song_scripture_field.dart';
import 'song_widgets.dart';
import 'spotify_song_search.dart';

class SongCreateDialog extends ConsumerStatefulWidget {
  final String initialTitle;

  const SongCreateDialog({super.key, this.initialTitle = ''});

  @override
  ConsumerState<SongCreateDialog> createState() => _SongCreateDialogState();
}

class _SongCreateDialogState extends ConsumerState<SongCreateDialog> {
  late final _title = TextEditingController(text: widget.initialTitle);
  final _artist = TextEditingController();
  final _tempo = TextEditingController();
  final _scripture = TextEditingController();
  String? _key;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _tempo.dispose();
    _scripture.dispose();
    super.dispose();
  }

  void _onFieldsChanged() => setState(() {});

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final response = await dio.post<Map<String, dynamic>>(
        'songs',
        data: {
          'title': _title.text.trim(),
          'artist': _artist.text.trim(),
          'defaultKey': _key,
          'tempo': int.tryParse(_tempo.text.trim()),
          if (_scripture.text.trim().isNotEmpty)
            'scriptureRef': _scripture.text.trim(),
          'isPublic': true,
        },
      );
      if (!mounted) return;
      final query = ref.read(songsProvider).search;
      ref.read(songsProvider.notifier).fetch(query);
      Navigator.pop(context, response.data);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '찬양 등록에 실패했습니다.';
      });
    }
  }

  Widget _fields() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      SpotifySongSearch(
        title: _title,
        artist: _artist,
        tempo: _tempo,
        onSelected: _onFieldsChanged,
      ),
      TextField(
        controller: _title,
        onChanged: (_) => _onFieldsChanged(),
        decoration: const InputDecoration(labelText: '곡명 *'),
      ),
      TextField(
        controller: _artist,
        onChanged: (_) => _onFieldsChanged(),
        decoration: const InputDecoration(labelText: '아티스트 / 찬양팀 *'),
      ),
      DropdownButtonFormField<String>(
        initialValue: _key,
        decoration: const InputDecoration(labelText: '기본 키'),
        items: [
          const DropdownMenuItem(value: null, child: Text('선택 안함')),
          ...kSongKeys.map(
            (key) => DropdownMenuItem(value: key, child: Text(key)),
          ),
        ],
        onChanged: (value) => setState(() => _key = value),
      ),
      TextField(
        controller: _tempo,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'BPM'),
      ),
      SongScriptureField(controller: _scripture),
      if (_error != null)
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final canSave =
        !_saving &&
        _title.text.trim().isNotEmpty &&
        _artist.text.trim().isNotEmpty;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: const Text('새 찬양 등록'),
        scrollable: true,
        content: SizedBox(width: 420, child: _fields()),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: canSave ? _save : null,
            child: Text(_saving ? '등록 중...' : '등록'),
          ),
        ],
      ),
    );
  }
}
