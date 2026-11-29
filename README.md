# WorshipLog – 예배 콘티 큐레이션 플랫폼

> 개인 및 팀을 위한 **찬양 콘티 기록 및 큐레이션 툴**
> **성경 말씀과 키워드** 기반 찬양 추천
> **악보 업로드 및 PDF 출력**을 통한 팀 협업 중심

---

## 프로젝트 개요

찬양 인도자, 예배자, 교회 공동체를 위한 예배 콘티 관리 플랫폼입니다.
팀/개인이 예배 콘티를 구성하고, 찬양과 말씀을 연결하며, 팀과 공유할 수 있습니다.

---

## 핵심 기능

### 찬양 관리

- 곡명 / 아티스트 / 키 / BPM / 가사 / 성경구절 CRUD
- Spotify API 자동완성으로 곡 정보 자동 입력
- 초성·알파벳 카테고리 사이드바 필터 + 가나다순 정렬 + 페이지네이션
- **기본 악보 업로드** — 찬양 추가/수정 모달에서 PDF·이미지 직접 첨부 (서버 디스크 저장)
- 관리자(admin) role — 전체 곡 수정·삭제 권한

### 콘티 작성

- 찬양 추가·순서 변경·삭제, Key·Tempo·송폼 개별 설정
- **악보 이중 구조**
  - 기본악보 (`songs.sheetMusicUrl`) — 찬양에 귀속된 원본, 콘티에서 자동 표시
  - 임시악보 (`conti_song_sheets`) — 콘티 전용 대체 악보, 추가·삭제 자유
- 인라인 뷰어 — PDF iframe / 이미지 표시, 장 수 배지 (`기본악보` / `임시악보 N장`)
- PDF 저장 — 기본·임시악보 fallback 자동 적용, 프린트 레이아웃 최적화
- 공유하기 (링크 복사)
- 콘티 복제 — 타인 콘티를 내 콘티로 복사

### 팀스페이스

- 팀 생성 / 초대 링크 (24시간 토큰) / QR코드 / 이메일 초대
- 멤버 관리 — 방장 이전, 부방장 설정, 멤버 추방
- 팀별 채팅방 (채널) — 방장·부방장만 생성·삭제
- **채팅** — 카카오톡 스타일 버블 UI
  - 날짜 구분선 (`yyyy-mm-dd`), 시간 표시 (`HH:MM`)
  - 이미지 인라인 표시 / 일반 파일 링크
  - 안읽음 인원 수 노란색으로 표시 (카톡 스타일)
  - 메시지 검색, 자동 스크롤
  - 파일 첨부 (최대 50MB)
- 팀에 콘티 공유·해제, 팀스페이스에서 공유 콘티 조회

### 말씀 묵상

- 성경 말씀 JSON 기반 오늘의 말씀 / 랜덤 추천
- 묵상 기록, 묵상 완료 시 커뮤니티 묵상나눔으로 자동 이동

### 히스토리

- 예배 콘티 사용 기록 자동 저장
- 날짜별 조회

### UI / UX

- 시스템 다크모드 자동 적용 (`prefers-color-scheme` + `html.dark` 클래스)
- 오버스크롤 배경 테마 일치
- 모바일 최적화 (반응형, 슬라이드인 드로어)
- 사용 가이드 페이지 (`/dashboard/guide`)

---

## 기술 스택

| 항목         | 기술                                             | 문서                            |
| ------------ | ------------------------------------------------ | ------------------------------- |
| 프론트엔드   | Next.js 15 + TypeScript + Tailwind CSS v4        | [Client](./client/README.md)    |
| 백엔드 (운영) | Rust + axum + sqlx + Redis                      | [Server (Rust)](./server-rs/README.md) |
| 백엔드 (롤백용) | NestJS 11 + TypeScript + Prisma 7 (스키마 기준) | [Server (NestJS)](./server/README.md) |
| 데이터베이스 | PostgreSQL + Redis (Oracle VM 로컬)              |                                 |
| 어플리케이션 | Flutter (Android APK 배포, iOS는 웹 이용)         | [App](./apps/README.md)         |
| 배포         | 웹 (`https://worshiplog.inho.pe.kr`) + Oracle Cloud (API, nginx, systemd) | [CUTOVER](./server-rs/deploy/CUTOVER.md) |
| 외부 API     | Spotify Web API (찬양 검색 자동완성)             |                                 |
| 기타         | 파일 저장소: 서버 디스크 + nginx, Firebase FCM, Resend (메일) |                    |

---

## 디렉토리 구조

```text
WorshipLog/
├── server-rs/          # 백엔드 — 운영 (Rust, axum)
│   ├── parity/         #   NestJS와 응답 비교 도구
│   └── deploy/         #   systemd, VM 설정, nginx 설정, 전환·롤백 절차
├── server/             # 백엔드 — 롤백용 (NestJS), DB 스키마(Prisma) 기준
├── client/             # 프론트엔드 (Next.js)
├── apps/               # 모바일 앱 (Flutter)
├── docs/               # 문서 (목차: docs/README.md)
│   ├── plan.md         #   프로젝트 계획서
│   ├── journal/        #   작업 일지 (YYYY-MM-DD.md)
│   └── feedback/       #   사용자 피드백과 반영 상태
└── README.md
```

---

## 개발 현황

| Phase   | 내용                                                                           | 상태    |
| ------- | ------------------------------------------------------------------------------ | ------- |
| Phase 1 | DB 스키마 + NestJS 초기화 + 인증 API                                           | ✅ 완료 |
| Phase 2 | Next.js 초기화 + 라우팅 + 로그인/회원가입 UI + 이메일 인증                     | ✅ 완료 |
| Phase 2 | 찬양 CRUD + Spotify 연동 + 오늘의 말씀 + 카테고리·정렬·페이지네이션            | ✅ 완료 |
| Phase 2 | 콘티 생성/편집 + 악보 이중 구조 + 인라인 뷰어 + PDF 출력/공유 + 모바일 최적화  | ✅ 완료 |
| Phase 3 | 팀스페이스 — 팀 생성/초대/관리 + 채팅방 + 팀별 채팅 + 콘티 공유                | ✅ 완료 |
| Phase 3 | 말씀 묵상 + 히스토리 + 사용 가이드                                             | ✅ 완료 |
| Phase 4 | Flutter 앱 — 인증, 홈, 찬양, 콘티, 팀스페이스, FCM 푸시 알림                  | ✅ 완료 |
| Phase 4 | 배포 — Oracle Cloud (백엔드) + 웹 도메인 연결                                  | ✅ 완료 |
| Phase 5 | 채팅 안읽음 인원 수 표시 (카톡 스타일) + 이미지 인라인 + 날짜 포맷 개선        | ✅ 완료 |
| Phase 6 | Supabase → Oracle 이전 + 보안 패치 + master 기준 배포·CI                       | ✅ 완료 |
| Phase 7 | 서버 Rust 교체 1단계 (API 동일) + nginx 압축·HTTP/2                           | ✅ 완료 |
| Phase 7 | NestJS 종료 + API v2 정리 ([#42](https://github.com/djsy01/WorshipLog/issues/42)) | ⏳ 예정 |
| Phase 8 | Android APK 배포 (`v1.0.0-beta.1`)                                            | ✅ 완료 |
| Phase 8 | 팀 단위 2단계 권한 ([#35](https://github.com/djsy01/WorshipLog/issues/35)), 소셜 로그인 ([#36](https://github.com/djsy01/WorshipLog/issues/36)) | ⏳ 예정 |

> 자세한 일정 및 작업 내역은 [docs/](./docs/README.md) 참고

---

## 다운로드

- **Android:** [최신 APK (GitHub Releases)](https://github.com/djsy01/WorshipLog/releases) — 설치 시 "출처를 알 수 없는 앱 설치" 허용 필요
- **iOS / PC:** 웹 [`https://worshiplog.inho.pe.kr`](https://worshiplog.inho.pe.kr)
- 설치 안내: [Wiki — Android 설치](https://github.com/djsy01/WorshipLog/wiki/Android-설치)

---

## 저작권

Copyright (c) 2026 djsy01. All Rights Reserved. — [LICENSE](./LICENSE) 참고
