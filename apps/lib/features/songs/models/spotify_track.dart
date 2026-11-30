class SpotifyTrack {
  final String title;
  final String artist;
  final int? tempo;

  const SpotifyTrack({required this.title, required this.artist, this.tempo});

  factory SpotifyTrack.fromJson(Map<String, dynamic> json) => SpotifyTrack(
    title: json['title'] as String,
    artist: json['artist'] as String,
    tempo: (json['tempo'] as num?)?.toInt(),
  );
}
