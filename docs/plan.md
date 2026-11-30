# WorshipLog 프로젝트 계획서

---

## 1. 클라이언트 선택

| 옵션             | 특징                                                     | 적합도 |
| ---------------- | -------------------------------------------------------- | ------ |
| **React + Vite** | 생태계 최대, 컴포넌트 재사용 용이, Vite로 빠른 개발 환경 | ⭐⭐⭐ |
| **Vue 3 + Vite** | 러닝커브 낮음, Options/Composition API 선택 가능         | ⭐⭐   |
| **Next.js**      | SSR/SSG 지원, SEO에 유리, 파일 기반 라우팅               | ⭐⭐⭐ |

> **선택: Next.js** — SEO 및 장기 유지보수 고려

---

## 2. 서버 선택

| 옵션          | 특징                                               | 적합도 |
| ------------- | -------------------------------------------------- | ------ |
| **Node + JS** | 빠른 프로토타입, 진입장벽 낮음                     | ⭐⭐   |
| **Node + TS** | 타입 안정성, 유지보수성 향상                       | ⭐⭐⭐ |
| **NestJS**    | 구조화된 아키텍처(MVC), DI, 대규모 프로젝트에 적합 | ⭐⭐⭐ |

> **선택: NestJS** — 팀 프로젝트 및 장기 유지보수 고려

---

## 3. 앱

- **Flutter** 사용
- iOS / Android 동시 지원
- FCM 푸시 알림 연동

---

## 4. 데이터베이스 구성 및 역할

| DB             | 역할                                                          | 비고                     |
| -------------- | ------------------------------------------------------------- | ------------------------ |
| **PostgreSQL** | 메인 RDB — 사용자, 콘티, 찬양, 팀, 채팅, 히스토리, 커뮤니티 | Oracle VM 로컬 (2026-11-27까지 Supabase) |
| **Redis**      | Refresh Token, 이메일 인증 토큰, 요청 제한                    | Oracle VM 로컬 (2026-11-27까지 Upstash) |

### 악보 저장 방식

- PDF/이미지 악보는 **서버 디스크**(`/home/ubuntu/uploads`)에 저장하고 nginx `/uploads/`로 서빙 (2026-11-27까지 Supabase Storage)
- DB에는 파일 URL만 저장

### 로그인 설계

- 이메일/비밀번호 + **이메일 인증 필수**, 비밀번호 8자 이상 + 영문·숫자·특수문자
- JWT 액세스/리프레시 분리, 리프레시 토큰은 사용할 때마다 교체 (Redis TTL)
- 로그인·회원가입 IP당 분당 5회 제한
- 소셜 로그인(카카오·구글·Apple) 예정 — [#36](https://github.com/djsy01/WorshipLog/issues/36)

---

## 5. 개발 순서 및 연결 계획

### Phase 1 — 기반 구축 ✅

1. DB 스키마 설계 (사용자, 찬양, 콘티, 팀, 히스토리) ✅
2. 서버 프로젝트 초기화 및 REST API 설계 ✅
3. 인증 시스템 구현 (로그인/회원가입, JWT, 이메일 인증) ✅

### Phase 2 — 핵심 기능 ✅

1. 클라이언트 프로젝트 초기화 및 라우팅 구성 ✅
2. 로그인·회원가입 UI + 이메일 인증 플로우 ✅
3. 다크모드 — 시스템 `prefers-color-scheme` 자동 적용 ✅
4. **찬양 CRUD API + 검색 UI** ✅
   - Spotify API 연동 (곡명/아티스트 자동완성) ✅
   - 오늘의 말씀 카드 + 구절 기반 찬양 찾기 ✅
   - 찬양 추가 / 수정 / 삭제 ✅
5. **콘티 생성·편집 페이지** ✅
   - conti_songs 순서 관리, Key·송폼 설정 ✅
   - 악보 업로드 (Supabase Storage 연동) ✅
   - 악보 인라인 뷰어 (iframe/img) ✅
   - PDF 출력 (`window.print()`, 모바일 최적화) ✅
   - 공유하기 버튼 (Web Share API / 클립보드 복사) ✅
   - 모바일 UI 최적화 ✅

### Phase 3 — 팀 & 커뮤니티 ✅

1. **팀 생성/초대 기능** (24시간 토큰 링크, 이메일 초대, 방장 이전·멤버 추방·부방장 설정) ✅
2. **팀별 채팅방** — 채널 단위로 분리, 방장·부방장만 생성·삭제 ✅
3. **팀별 채팅** — 카카오톡 스타일 채팅방 (버블 UI) ✅
4. **팀 콘티 공유** — 팀 채팅방에 콘티 공유/해제, 팀스페이스 콘티 탭 ✅
5. **콘티 복제** — 타인 콘티를 내 콘티로 복사 ✅
6. QR 코드 초대 ✅
7. 히스토리 기록 및 조회 ✅
8. 말씀 묵상 기록 ✅
9. 커뮤니티 게시판 (전체 공개, 카테고리, 댓글) ✅

### Phase 4 — 앱 & 배포 ✅

1. **Flutter 앱** ✅
   - 인증 (로그인/로그아웃, JWT, 자동 갱신) ✅
   - 홈 화면 (오늘의 말씀, 최근 콘티, 빠른 액션) ✅
   - 찬양 검색 화면 ✅
   - 콘티 목록 / 상세 / 편집 화면 ✅
   - 콘티 PDF 내보내기 (네이티브 인쇄 다이얼로그) ✅
   - 악보 다중 업로드 (사진 갤러리 여러 장 / PDF) ✅
   - 악보 뷰어 가로 스와이프 (PageView) ✅
   - 하단 네비게이션 유지 중첩 Navigator 구조 ✅
   - 팀스페이스 채팅 (버블 UI, 날짜 구분선) ✅
   - 팀 콘티 탭 ✅
   - FCM 푸시 알림 (포그라운드·백그라운드) ✅
   - 채팅 안읽음 뱃지 (방 목록 실시간 표시) ✅
   - 콘티 복제 ✅
2. **배포** ✅
   - 백엔드: Oracle Cloud (pm2, GitHub Actions 자동 배포)
   - 웹: `https://worshiplog.inho.pe.kr`
   - API: 백엔드 API 서버 (Oracle Cloud, env.json 참고)

### Phase 5 — 채팅 UX 개선 ✅

1. **채팅 안읽음 인원 수 표시** — 서버 `RoomRead` 기반, 카톡 스타일 노란 숫자 ✅
2. **이미지 인라인 표시** — jpg/png/gif/webp/svg 자동 감지 후 인라인 렌더링 ✅
3. **날짜 포맷 개선** — 날짜 구분선 `yyyy-mm-dd`, 시간만 `HH:MM` 표시 ✅
4. **Flutter env.json 연동** — `.vscode/launch.json`으로 F5 실행 시 자동 적용 ✅

### Phase 6 — 보안·인프라 이전 ✅ (2026-10 ~ 11)

1. 비밀번호 정책 강화, 로그인·회원가입 요청 제한 ✅
2. Supabase → Oracle VM 이전 (Postgres·Redis·파일 저장소) ✅
3. 보안 패치 (의존성 취약점 42건, 권한 검사, JWT 분리·교체, Helmet) ✅
4. master 기준 배포, 배포 전 검증, 웹 PR CI, Flutter CI 복구 ✅

### Phase 7 — 서버 Rust 교체 ([#39](https://github.com/djsy01/WorshipLog/issues/39) 완료, 후속 [#42](https://github.com/djsy01/WorshipLog/issues/42))

1. **1단계** API 그대로 Rust(axum + sqlx)로 이식, 3100 포트 병행 → nginx 전환 ✅ (2026-11-30)
2. nginx gzip·HTTP/2·keepalive, SSE 토큰 로그 차단 ✅
3. 안정화 후 NestJS(pm2) 종료 ⏳
4. **2단계** `/api/v2`로 API 정리, 웹·Flutter 이전 ⏳

### Phase 8 — 앱 배포·권한·로그인 ⏳

1. Android 테스트 버전 APK 배포 (GitHub Release `v1.0.0-beta.1`) ✅
2. CI 릴리스 서명 (Secrets로 키 복원, 키·API 주소가 없으면 빌드 실패) ✅ (2026-11-30, #51) / 태그 push 시 APK 자동 릴리스 ⏳
3. 팀 단위 2단계 권한 (방장이 부방장에게 팀 편집 권한 위임) — [#35](https://github.com/djsy01/WorshipLog/issues/35) ⏳
4. 소셜 로그인 — [#36](https://github.com/djsy01/WorshipLog/issues/36) ⏳

### Phase 9 — Flutter 기능 맞추기·테스트 ✅ (2026-11-30)

1. 웹에만 있던 기능을 Flutter에 구현 (설정, 히스토리, 가이드, 묵상, 커뮤니티, 팀 초대·멤버 관리·채팅방 공유, 말씀·Spotify 검색) ✅ (#55~#58)
2. 팀·채팅방 이름 변경 (server-rs·웹·Flutter), iOS 백그라운드 푸시 ✅ (#59)
3. 웹 테스트 62개, Flutter 테스트 45개, CI에서 실행 ✅ (#60, #61, [#49](https://github.com/djsy01/WorshipLog/issues/49))
4. iOS 시뮬레이터 통합 테스트 15개 (로컬 서버·임시 DB) ✅ (#62)
5. 자동 점검 후속: cargo audit CI, 의존성 업데이트, 옛 배포 수동화 ✅ (#52~#54) / Firebase API 키 제한 ⏳ (#47)

---

## 6. 개발 일정 (3/5 ~ 3/13)

> 기술 스택: Next.js + NestJS + TypeScript / Supabase(PostgreSQL) / Redis
> 마감: 2026-03-13(금)

| 날짜             | 작업                                                                                                | 상태 |
| ---------------- | --------------------------------------------------------------------------------------------------- | ---- |
| **3/5 (목)** ✅  | DB 스키마 + 마이그레이션 / NestJS 초기화 + Prisma 연동 / JWT + Redis 인증 API                       | 완료 |
| **3/6 (금)** ✅  | Next.js 초기화 + 레이아웃·라우팅 / 로그인·회원가입 UI / 이메일 인증 / 다크모드 (시스템 자동)        | 완료 |
| **3/7~8**        | 주말                                                                                                | —    |
| **3/9 (월)** ✅  | Songs CRUD API + 찬양 검색 UI / Spotify 연동 / 말씀 JSON 연동 / 파비콘                              | 완료 |
| **3/10 (화)** ✅ | Contis CRUD API / 콘티 생성·편집 페이지 / conti_songs 순서 관리                                     | 완료 |
| **3/11 (수)** ✅ | Supabase Storage 악보 업로드 / 팀 생성·초대 API / 팀 페이지 UI                                      | 완료 |
| **3/12 (목)** ✅ | PDF 출력 + 공유 / 악보 인라인 뷰어 / 팀 채팅방 + 채팅 / 팀 콘티 공유 / 모바일 최적화               | 완료 |
| **3/13 이후** ✅ | Flutter 앱 전체 구현 / FCM 푸시 알림 / 콘티 복제 / Oracle Cloud 배포 / 도메인 연결                  | 완료 |
| **5월 이후** ✅  | 채팅 UX 개선 (안읽음 수, 이미지 인라인, 날짜 포맷) / env.json 연동 / 문서 정비                      | 완료 |

### 기능 우선순위

| 등급             | 기능                                            |
| ---------------- | ----------------------------------------------- |
| **Must**         | 인증, 찬양 검색, 콘티 생성·편집, 히스토리, 배포 |
| **Should**       | 팀 초대, 악보 업로드, PDF 출력                  |
| **Nice to have** | 커뮤니티, 말씀 랜덤 추천                        |

---

## 7. 배포 방법

### 프론트엔드

- 도메인: `https://worshiplog.inho.pe.kr`

### 백엔드 — Oracle Cloud (Ubuntu 22.04, x86_64, RAM 1GB)

- **운영 서버: Rust** (`server-rs/`) — systemd `worshiplog-rs`, 포트 3100
  - GitHub Actions에서 빌드 → SCP → 재시작 → 헬스체크, 실패 시 이전 릴리스로 롤백 (`server-rs/**` 변경 시, master)
  - `.env`: `/home/ubuntu/worshiplog-rs/.env` (VM에 직접 유지)
- **롤백용: NestJS** (`server/`) — pm2 `worshiplog-server`, 포트 3000
- nginx: `https://worshiplog.duckdns.org` → `/api` 는 Rust, `/uploads/` 는 디스크에서 직접 서빙
- 상세: [server-rs/deploy/CUTOVER.md](../server-rs/deploy/CUTOVER.md)

**주의사항**:

- `CLIENT_URL`에 프로덕션 도메인 포함 필요 (CORS)
  - 예: `CLIENT_URL=https://worshiplog.inho.pe.kr,http://localhost:3001`
- `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`가 없으면 서버가 시작되지 않음

### 앱 — Android APK 직접 배포

- GitHub Release에 APK를 올리는 방식 (스토어 배포 없음). iOS는 웹 이용
- 상세: [apps/README.md](../apps/README.md#릴리스-apk-배포)

---

## 8. 악보 저작권 처리 방안

- 악보는 **로그인 세션 내 개인 사용**으로 제한
- 다른 유저와의 직접 악보 공유 기능 비활성화
- **PDF 출력 시에만 악보 포함** → 출력물은 개인 오프라인 사용 목적
- 팀 내 공유 시에는 악보 파일이 아닌 **콘티 정보(곡명, 키, 템포 등)만 공유**

---

## 9. 팀 초대 기능 동작 방식

1. 팀장이 **초대 링크 또는 QR 코드 생성** (서버에서 토큰 발급, 만료 시간 설정)
2. 초대받은 유저가 링크/QR 접속 → 로그인 후 팀 자동 가입
3. 토큰은 1회용 + 시간 제한 (24시간)

**구현:**

- `invite_token` 발급 (UUID) → Redis TTL 저장
- QR 코드는 `qrcode` 라이브러리로 생성
- 이메일 초대: 대상 이메일로 초대 링크 발송

---

## 10. 히스토리 기록

- 콘티 생성/사용 시 DB에 자동 기록
- 예배 일자별 필터링 및 조회
- 개인 히스토리 관리

---

## 11. 커뮤니티 & 말씀 랜덤 추천

### 커뮤니티

- 로그인한 사용자만 접근 가능
- 카테고리 분류 (자유, 묵상나눔 등)
- 댓글 기능

### 말씀 랜덤 추천

- 성경 말씀은 **JSON 파일로 서버에 번들 저장**
  - 위치: `server/src/common/data/bible.json`
  - 구조: `[{ "book": "창", "chapter": 1, "verse": 1, "content": "..." }, ...]`
- 매일 또는 접속 시 랜덤 말씀 추천 → 관련 찬양 큐레이션 연결

---

## 12. DB 주의사항

- 스키마 기준은 `server/prisma/schema.prisma`, 새 DB는 `server/prisma/bootstrap.sql`로 생성
- Rust 서버는 스키마를 바꾸지 않음 (마이그레이션은 Prisma 쪽에서 관리)
- 테스트·응답 비교는 반드시 임시 Docker DB에서 실행. 운영 DB에는 읽기 요청만 보냄
- (Supabase 시절) `prisma db push`는 pooler(6543)에서 실패해서 SQL을 직접 실행한 뒤 `npx prisma generate`를 사용했음
