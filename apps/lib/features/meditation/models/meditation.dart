import '../../home/models/bible_verse.dart';

class Meditation {
  const Meditation({
    required this.id,
    required this.verse,
    required this.date,
    this.note,
  });

  factory Meditation.fromJson(Map<String, dynamic> json) => Meditation(
    id: json['id'] as String,
    verse: BibleVerse.fromJson(json),
    date: DateTime.parse(json['createdAt'] as String).toLocal(),
    note: json['note'] as String?,
  );

  final String id;
  final BibleVerse verse;
  final DateTime date;
  final String? note;

  DateTime get month => DateTime(date.year, date.month);
}
