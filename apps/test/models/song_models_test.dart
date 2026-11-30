import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/home/models/bible_verse.dart';
import 'package:worship_log/features/songs/models/song.dart';
import 'package:worship_log/features/songs/models/spotify_track.dart';

import '../support/fixtures.dart';

void main() {
  test('Song parses API fields and converts numeric tempo', () {
    final song = Song.fromJson({
      ...songJson,
      'tempo': 112.8,
      'lyrics': '가사',
      'sheetMusicUrl': '/sheet.pdf',
      'isPublic': false,
      'createdBy': 'leader',
    });

    expect(song.id, 'song-1');
    expect(song.title, '목자의 노래');
    expect(song.artist, '찬양팀');
    expect(song.defaultKey, 'G');
    expect(song.tempo, 112);
    expect(song.lyrics, '가사');
    expect(song.scriptureRef, '시편 23:1');
    expect(song.sheetMusicUrl, '/sheet.pdf');
    expect(song.isPublic, isFalse);
    expect(song.createdBy, 'leader');
  });

  test('Song defaults to public and allows absent metadata', () {
    final song = Song.fromJson({'id': 'solo', 'title': '찬양'});

    expect(song.isPublic, isTrue);
    expect(song.artist, isNull);
    expect(song.tempo, isNull);
    expect(song.scriptureRef, isNull);
  });

  test('SpotifyTrack parses numeric tempo and accepts missing tempo', () {
    const trackJson = {'title': 'Amazing Grace', 'artist': 'Choir'};
    final track = SpotifyTrack.fromJson({...trackJson, 'tempo': 92.7});

    expect(track.title, 'Amazing Grace');
    expect(track.artist, 'Choir');
    expect(track.tempo, 92);
    expect(SpotifyTrack.fromJson(trackJson).tempo, isNull);
  });

  test('BibleVerse formats a reference from the response coordinates', () {
    final verse = BibleVerse.fromJson(verseJson);

    expect(verse.content, '여호와는 나의 목자시니');
    expect(verse.reference, '시편 23:1');
  });
}
