class CommunityComment {
  CommunityComment.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      content = json['content'] as String,
      author = json['author'] as String? ?? '익명',
      isMine = json['isMine'] == true,
      createdAt = DateTime.parse(json['createdAt'] as String).toLocal();

  final String id;
  final String content;
  final String author;
  final bool isMine;
  final DateTime createdAt;
}
