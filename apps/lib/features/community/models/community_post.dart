import '../../home/models/bible_verse.dart';

class CommunityPost {
  CommunityPost.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      category = json['category'] as String,
      title = json['title'] as String?,
      content = json['content'] as String,
      author = json['author'] as String? ?? '익명',
      isMine = json['isMine'] == true,
      createdAt = DateTime.parse(json['createdAt'] as String).toLocal(),
      commentCount = (json['_count'] as Map?)?['comments'] as int? ?? 0,
      fileUrl = json['fileUrl'] as String?,
      meditation = json['meditation'] is Map<String, dynamic>
          ? BibleVerse.fromJson(json['meditation'] as Map<String, dynamic>)
          : null;

  final String id;
  final String category;
  final String? title;
  final String content;
  final String author;
  final bool isMine;
  final DateTime createdAt;
  final int commentCount;
  final String? fileUrl;
  final BibleVerse? meditation;
}
