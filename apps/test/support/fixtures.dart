const timestamp = '2026-04-15T12:00:00Z';

const verseJson = {
  'book': '시편',
  'chapter': 23,
  'verse': 1,
  'content': '여호와는 나의 목자시니',
};

const songJson = {
  'id': 'song-1',
  'title': '목자의 노래',
  'artist': '찬양팀',
  'defaultKey': 'G',
  'scriptureRef': '시편 23:1',
};

const contiJson = {
  'id': 'conti-1',
  'title': '주일 예배',
  'createdAt': timestamp,
  'worshipDate': '2026-04-19',
  'createdBy': 'leader',
  'songs': [
    {
      'id': 'item-1',
      'songId': 'song-1',
      'key': 'A',
      'song': songJson,
      'sheets': [
        {'id': 'sheet-1', 'url': '/sheet.pdf'},
      ],
    },
  ],
  'shares': [
    {'roomId': 'room-1'},
    {'roomId': 'room-1'},
  ],
};

const historyJson = {
  'id': 'record-1',
  'contiId': 'conti-1',
  'worshipDate': '2026-04-19',
  'createdAt': timestamp,
  'conti': contiJson,
};

const meditationJson = {
  ...verseJson,
  'id': 'meditation-1',
  'createdAt': timestamp,
  'note': '오늘의 묵상 메모',
};

const postJson = {
  'id': 'post-1',
  'category': 'free',
  'title': '예배 이후의 나눔',
  'content': '함께 나눕니다.',
  'createdAt': timestamp,
  '_count': {'comments': 2},
  'meditation': verseJson,
};
