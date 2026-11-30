import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/models/bible_verse.dart';
import '../providers/song_lookup_provider.dart';

class SongScriptureField extends ConsumerStatefulWidget {
  final TextEditingController controller;

  const SongScriptureField({super.key, required this.controller});

  @override
  ConsumerState<SongScriptureField> createState() => _SongScriptureFieldState();
}

class _SongScriptureFieldState extends ConsumerState<SongScriptureField> {
  final _focus = FocusNode();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => _queueSearch(widget.controller.text));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _queueSearch(String value) {
    _debounce?.cancel();
    setState(() => _query = '');
    final query = value.trim();
    if (!_focus.hasFocus || query.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _query = query);
    });
  }

  void _select(BibleVerse verse) {
    widget.controller.text = verse.reference;
    _focus.unfocus();
  }

  Widget _results() {
    if (!_focus.hasFocus) return const SizedBox.shrink();
    if (widget.controller.text.trim().isEmpty) {
      final today = ref.watch(songsVerseProvider).valueOrNull;
      if (today == null) return const SizedBox.shrink();
      return ListTile(
        title: Text(today.reference),
        subtitle: const Text('오늘의 말씀'),
        onTap: () => _select(today),
      );
    }
    if (_query.isEmpty) return const SizedBox.shrink();
    return ref
        .watch(songScriptureProvider(_query))
        .when(
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => const Text('말씀 구절 검색에 실패했습니다.'),
          data: (verses) => verses.isEmpty
              ? const Text('검색 결과가 없습니다.')
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 180),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final verse in verses)
                          ListTile(
                            title: Text(verse.reference),
                            subtitle: Text(verse.content),
                            onTap: () => _select(verse),
                          ),
                      ],
                    ),
                  ),
                ),
        );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: widget.controller,
        focusNode: _focus,
        onChanged: _queueSearch,
        decoration: const InputDecoration(
          labelText: '말씀 구절',
          hintText: '예) 시 23:1, 엡 2:21-22',
        ),
      ),
      TextFieldTapRegion(child: _results()),
    ],
  );
}
