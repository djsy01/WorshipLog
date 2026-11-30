const communityCategories = {
  '일반': {
    'free': '자유게시판',
    'meditation': '묵상나눔',
    'prayer': '기도제목',
    'testimony': '간증나눔',
    'sheets': '악보/자료',
  },
  '악기별': {
    'leader': '찬양팀 인도자',
    'singer': '싱어',
    'keyboard_main': '메인건반',
    'keyboard_second': '세컨건반',
    'electric': '일렉',
    'bass': '베이스',
    'acoustic': '어쿠스틱',
    'drums': '드럼',
  },
  '팀별': {'worship_team': '예배팀', 'broadcast_team': '방송팀'},
};

final boardLabels = {
  for (final section in communityCategories.values) ...section,
};
