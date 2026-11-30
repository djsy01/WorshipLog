import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../../home/models/bible_verse.dart';
import '../models/spotify_track.dart';

final songsVerseProvider = FutureProvider.autoDispose<BibleVerse?>((ref) async {
  final status = ref.watch(authProvider.select((state) => state.status));
  if (status == AuthStatus.unknown) return null;
  final response = await dio.get<Map<String, dynamic>>(
    status == AuthStatus.authenticated ? 'bible/today' : 'bible/random',
  );
  return BibleVerse.fromJson(response.data!);
});

final songScriptureProvider = FutureProvider.autoDispose
    .family<List<BibleVerse>, String>((ref, reference) async {
      final response = await dio.get<List<dynamic>>(
        'bible/search',
        queryParameters: {'ref': reference},
      );
      return response.data!
          .map((verse) => BibleVerse.fromJson(verse as Map<String, dynamic>))
          .toList();
    });

final spotifySearchProvider = FutureProvider.autoDispose
    .family<List<SpotifyTrack>, String>((ref, query) async {
      final response = await dio.get<List<dynamic>>(
        'spotify/search',
        queryParameters: {'q': query},
      );
      return response.data!
          .map((track) => SpotifyTrack.fromJson(track as Map<String, dynamic>))
          .toList();
    });
