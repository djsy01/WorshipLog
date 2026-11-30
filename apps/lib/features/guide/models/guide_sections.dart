import 'package:flutter/material.dart';
import 'guide_section.dart';

const guideSections = [
  GuideSection(Icons.music_note_outlined, '찬양 관리', [
    (
      title: '찬양 추가하기',
      description: '찬양 탭의 ＋ 버튼을 눌러 곡명, 아티스트, 키, 템포, 가사, 말씀 구절을 입력하세요.',
    ),
    (title: '찬양 검색하기', description: '검색창에 곡명, 아티스트 또는 말씀 구절(예: 시 23)을 입력하세요.'),
    (
      title: '악보 업로드',
      description: '찬양 등록 또는 수정 화면에서 이미지(JPG, PNG, WEBP)나 PDF 악보를 첨부할 수 있습니다.',
    ),
    (
      title: '찬양 수정 / 삭제',
      description: '내가 등록한 찬양은 찬양 상세 화면에서 수정하거나 삭제할 수 있습니다.',
    ),
  ]),
  GuideSection(Icons.list_alt_outlined, '콘티 작성', [
    (title: '콘티 만들기', description: '콘티 탭의 ＋ 버튼을 누르고 제목과 예배 날짜를 입력하세요.'),
    (
      title: '찬양 추가 및 순서 변경',
      description: '[추가]에서 찬양, 키와 송폼을 설정하세요. 화살표로 순서를 바꿀 수 있습니다.',
    ),
    (
      title: '악보 여러 장 첨부',
      description: '[+ 악보추가]로 여러 장을 첨부하세요. [악보보기]에서 악보를 열거나 삭제할 수 있습니다.',
    ),
    (
      title: 'PDF 저장 / 공유',
      description: '콘티 상세 상단의 [PDF 공유]를 눌러 콘티 PDF를 저장하거나 다른 앱으로 공유하세요.',
    ),
  ]),
  _teamGuide,
  _meditationGuide,
];

const _teamGuide = GuideSection(Icons.group_outlined, '팀스페이스', [
  (title: '팀 만들기', description: '팀 탭의 ＋ 버튼을 눌러 팀 이름과 설명을 입력하세요.'),
  (
    title: '팀원 초대',
    description:
        '팀 메뉴의 [초대 링크 생성]에서 토큰을 복사해 공유하세요. 받은 토큰은 [팀 참가]에서 입력할 수 있습니다.',
  ),
  (title: '공유된 콘티 보기', description: '팀의 채팅방을 열고 [콘티] 탭에서 공유된 콘티를 확인하세요.'),
  (title: '커뮤니티 채팅', description: '팀의 채팅방에서 팀원과 실시간으로 메시지를 주고받을 수 있습니다.'),
]);

const _meditationGuide = GuideSection(Icons.menu_book_outlined, '말씀 묵상', [
  (title: '오늘의 말씀', description: '홈 상단에서 오늘의 성경 구절을 읽을 수 있습니다.'),
  (
    title: '묵상 기록하기',
    description: '홈의 [말씀 묵상]에서 성경 책·장·절을 선택하고 말씀을 읽으며 느낀 점을 기록하세요.',
  ),
  (
    title: '묵상 목록 확인',
    description: '기록한 묵상은 목록에서 날짜순으로 확인할 수 있으며 수정하거나 삭제할 수 있습니다.',
  ),
]);
