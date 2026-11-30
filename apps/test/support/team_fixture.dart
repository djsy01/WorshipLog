const teamRoles = {
  'leader': '방장 은혜',
  'sub_leader': '부방장 소망',
  'member': '멤버 사랑',
};

final teamJson = {
  'id': 'team-1',
  'name': '예배팀',
  'description': '주일 예배',
  'createdBy': 'leader',
  'members': [
    for (final entry in teamRoles.entries)
      {
        'id': 'membership-${entry.key}',
        'userId': entry.key,
        'role': entry.key,
        'user': {'name': entry.value, 'email': '${entry.key}@example.com'},
      },
  ],
  'rooms': [
    {'id': 'room-1', 'name': '연습방', 'description': '찬양 연습'},
  ],
};
