# WorshipLog 문서

## 계획

- [plan.md](./plan.md) — 기술 선택, DB 구성, 개발 단계(Phase), 배포·저작권·초대·히스토리 설계

## 작업 일지 (`journal/`)

| 날짜 | 주요 내용 |
| ---- | --------- |
| [2026-05-04](./journal/2026-05-04.md) | 커뮤니티 카테고리, 파일 업로드 모듈, 로그아웃 확인 모달 |
| [2026-05-05](./journal/2026-05-05.md) | 네이버 웹마스터 인증, 사진 첨부 버그, 묵상 → 묵상나눔 이동, 찬양 키 플랫 통일, 초성 카테고리, 콘티 악보 다중 업로드 |
| [2026-05-06](./journal/2026-05-06.md) | 기본/임시 악보 분리, 관리자 역할, 사용 가이드, Flutter 중첩 Navigator·악보 스와이프 |
| [2026-05-11](./journal/2026-05-11.md) | 팀스페이스 폴링, 콘티 복제, PDF 레이아웃, 콘티에서 새 찬양 등록, iOS 흰 화면 수정 |
| [2026-05-12](./journal/2026-05-12.md) | 웹 채팅 안읽음 버그, Flutter 안읽음 뱃지 |
| [2026-05-27](./journal/2026-05-27.md) | 콘티 곡 중복 추가 제한 제거 |
| [2026-10-04](./journal/2026-10-04.md) | 비밀번호 정책 강화, 로그인·회원가입 요청 제한 |
| [2026-11-27](./journal/2026-11-27.md) | Supabase → Oracle 이전, 보안 패치, master 기준 배포, Flutter CI 복구 |
| [2026-11-30](./journal/2026-11-30.md) | 서버 Rust 교체 및 nginx 전환, Android 1.0.0-beta.1·CI 릴리스 서명, 자동 점검 후속, Flutter 미구현 기능 구현, 웹·Flutter 테스트 |

## 피드백 (`feedback/`)

- [2026-05-11](./feedback/2026-05-11.md) — 상현 강도사님 피드백과 반영 상태

## 운영·배포 문서

- [server-rs/README.md](../server-rs/README.md) — Rust 서버 실행·환경 변수·응답 비교
- [server-rs/deploy/CUTOVER.md](../server-rs/deploy/CUTOVER.md) — VM 설정, nginx 전환, 롤백
- [server-rs/deploy/nginx-worshiplog.conf](../server-rs/deploy/nginx-worshiplog.conf) — 운영 nginx 설정
- [server/scripts/README-db.md](../server/scripts/README-db.md) — Supabase 백업을 Oracle DB로 복원
- [server/SECURITY_REVIEW.md](../server/SECURITY_REVIEW.md) — 2026-11 보안 점검 결과
- [apps/README.md](../apps/README.md#릴리스-apk-배포) — Android APK 빌드·서명·배포
