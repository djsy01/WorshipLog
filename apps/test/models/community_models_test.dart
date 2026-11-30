import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/community/models/community_comment.dart';
import 'package:worship_log/features/community/models/community_post.dart';
import 'package:worship_log/features/meditation/models/meditation.dart';

import '../support/fixtures.dart';

void main() {
  test('Meditation reads a flat verse, local date and note', () {
    final meditation = Meditation.fromJson(meditationJson);
    final localDate = DateTime.parse(timestamp).toLocal();

    expect(meditation.id, 'meditation-1');
    expect(meditation.verse.reference, '시편 23:1');
    expect(meditation.note, '오늘의 묵상 메모');
    expect(meditation.date, localDate);
    expect(meditation.month, DateTime(localDate.year, localDate.month));
  });

  test('CommunityPost reads nested fields and defaults to anonymous', () {
    final post = CommunityPost.fromJson({...postJson, 'isMine': true});

    expect(post.category, 'free');
    expect(post.title, '예배 이후의 나눔');
    expect(post.content, '함께 나눕니다.');
    expect(post.author, '익명');
    expect(post.commentCount, 2);
    expect(post.meditation?.reference, '시편 23:1');
    expect(post.isMine, isTrue);
  });

  test('CommunityComment parses authorship and localizes the date', () {
    final comment = CommunityComment.fromJson({
      'id': 'comment-1',
      'content': '아멘',
      'author': '은혜',
      'isMine': true,
      'createdAt': timestamp,
    });
    final anonymous = CommunityComment.fromJson({
      'id': 'comment-2',
      'content': '기도합니다',
      'createdAt': timestamp,
    });

    expect(comment.id, 'comment-1');
    expect(comment.author, '은혜');
    expect(comment.isMine, isTrue);
    expect(comment.content, '아멘');
    expect(comment.createdAt, DateTime.parse(timestamp).toLocal());
    expect(anonymous.author, '익명');
    expect(anonymous.isMine, isFalse);
  });
}
