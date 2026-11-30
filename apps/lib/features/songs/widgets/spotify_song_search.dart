import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/spotify_track.dart';
import '../providers/song_lookup_provider.dart';

class SpotifySongSearch extends ConsumerStatefulWidget {
  final TextEditingController title;
  final TextEditingController artist;
  final TextEditingController tempo;
  final VoidCallback onSelected;

  const SpotifySongSearch({
    super.key,
    required this.title,
    required this.artist,
    required this.tempo,
    required this.onSelected,
  });

  @override
  ConsumerState<SpotifySongSearch> createState() => _SpotifySongSearchState();
}

class _SpotifySongSearchState extends ConsumerState<SpotifySongSearch> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    if (query == _query) ref.invalidate(spotifySearchProvider(query));
    setState(() => _query = query);
    FocusScope.of(context).unfocus();
  }

  void _select(SpotifyTrack track) {
    widget.title.text = track.title;
    widget.artist.text = track.artist;
    final tempo = track.tempo;
    if (tempo != null && tempo != 0) widget.tempo.text = tempo.toString();
    _controller.clear();
    setState(() => _query = '');
    widget.onSelected();
  }

  Widget _results(AsyncValue<List<SpotifyTrack>> results) => results.when(
    skipLoadingOnRefresh: false,
    loading: () => const LinearProgressIndicator(),
    error: (_, _) => const Text('Spotify 검색에 실패했습니다.'),
    data: (tracks) => tracks.isEmpty
        ? const Text('검색 결과가 없습니다.')
        : ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: SingleChildScrollView(
              primary: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final track in tracks)
                    ListTile(
                      title: Text(track.title),
                      subtitle: Text(track.artist),
                      trailing: track.tempo == null || track.tempo == 0
                          ? null
                          : Text('${track.tempo} BPM'),
                      onTap: () => _select(track),
                    ),
                ],
              ),
            ),
          ),
  );

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty
        ? null
        : ref.watch(spotifySearchProvider(_query));
    final canSearch =
        _controller.text.trim().isNotEmpty && results?.isLoading != true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          onSubmitted: canSearch ? (_) => _search() : null,
          onChanged: (_) => setState(() => _query = ''),
          decoration: InputDecoration(
            labelText: 'Spotify 검색',
            hintText: '곡명 또는 아티스트',
            suffixIcon: IconButton(
              tooltip: '검색',
              onPressed: canSearch ? _search : null,
              icon: const Icon(Icons.search),
            ),
          ),
        ),
        if (results != null) _results(results),
      ],
    );
  }
}
