# WorshipLog – App (Flutter)

Flutter 기반 iOS / Android 모바일 앱

---

## 기술 스택

| 항목       | 기술                                             |
| ---------- | ------------------------------------------------ |
| Framework  | Flutter 3.x (Dart)                               |
| 상태 관리  | flutter_riverpod 2.x (StateNotifier)             |
| 라우팅     | go_router 14.x                                   |
| HTTP       | dio 5.x (자동 토큰 갱신 인터셉터)               |
| 토큰 저장  | flutter_secure_storage (Keychain / Keystore)     |
| 다크모드   | ThemeMode.system — 시스템 설정 자동 적용         |
| 푸시 알림  | firebase_messaging + flutter_local_notifications |
| PDF        | printing + pdf (네이티브 인쇄 다이얼로그)        |
| 파일 선택  | file_picker (갤러리·PDF 다중 선택)               |

---

## 디렉토리 구조

```text
apps/lib/
├── core/
│   ├── constants.dart              # API URL (String.fromEnvironment)
│   ├── token_storage.dart          # JWT 안전 저장 (FlutterSecureStorage 래퍼)
│   ├── api_client.dart             # Dio 인스턴스 + 401 자동 토큰 갱신 인터셉터
│   ├── notification_service.dart   # FCM 초기화 + 로컬 알림
│   └── unread_service.dart         # 채팅 방별 미읽음 카운트 (ValueNotifier 싱글톤)
├── firebase_options.dart           # DefaultFirebaseOptions (iOS / Android)
├── features/
│   ├── auth/
│   │   ├── models/
│   │   ├── providers/
│   │   │   └── auth_provider.dart  # AuthNotifier (login / register / logout)
│   │   └── screens/
│   │       ├── login_screen.dart
│   │       └── register_screen.dart
│   ├── home/                       # 홈 (오늘의 말씀, 최근 콘티)
│   ├── songs/                      # 찬양 목록 & 검색
│   ├── contis/                     # 콘티 목록 & 상세 & 편집
│   ├── teams/                      # 팀스페이스 & 채팅
│   │   ├── models/organization.dart
│   │   ├── providers/orgs_provider.dart
│   │   ├── screens/team_screen.dart       # 팀 목록 + 채팅방 목록
│   │   └── screens/room_chat_screen.dart  # 채팅 탭 + 콘티 탭
│   └── shell/
│       └── screens/shell_screen.dart  # 하단 NavigationBar + 중첩 Navigator
└── main.dart                       # ProviderScope + GoRouter + Firebase 초기화
```

---

## 환경 설정

API URL은 빌드 시 `--dart-define-from-file=env.json`으로 주입합니다.

**`apps/env.json`** (gitignored — 직접 생성):

```json
{
  "API_URL": "<백엔드 API 서버 주소>/api"
}
```

**`apps/lib/core/constants.dart`**:

```dart
const String kApiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:3000/api',
);
```

VS Code에서는 `.vscode/launch.json`에 설정되어 있으므로 F5로 자동 적용됩니다.
(`.vscode/`는 gitignored이므로 각 환경에서 직접 생성 필요)

---

## Firebase 설정

`firebase_core ^3.x`부터 `Firebase.initializeApp()` 단독 호출은 동작하지 않습니다.
반드시 `DefaultFirebaseOptions`를 명시적으로 전달해야 합니다.

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

- iOS: `GoogleService-Info.plist` + `apps/lib/firebase_options.dart`
- Android: `google-services.json` + `apps/lib/firebase_options.dart`

---

## 실행 방법

```bash
# 의존성 설치
flutter pub get

# 실기기 실행 (env.json 포함)
flutter run --dart-define-from-file=env.json

# 특정 디바이스 지정
flutter devices
flutter run -d <device-id> --dart-define-from-file=env.json

# 릴리즈 빌드
flutter build apk --dart-define-from-file=env.json
flutter build ios --dart-define-from-file=env.json
```

---

## 릴리스 (APK 배포)

스토어 배포 없이 **GitHub Release에 APK를 올리는 방식**으로 배포합니다. iOS는 직접 설치가 막혀 있어서 아이폰 사용자는 웹(`https://worshiplog.inho.pe.kr`)을 이용합니다.

### 서명 키

- 릴리스 키: `~/.android-keys/worshiplog-release.jks` (저장소 밖, 인증서 SHA-256 `61:E2:BD:CC:…:1B:10:93`)
- 비밀번호 등: `~/.android-keys/worshiplog-key.properties`
- `apps/android/key.properties`는 위 파일을 가리키는 심볼릭 링크입니다 (gitignore).
- Android 릴리스 빌드는 `android/key.properties`와 운영 `API_URL`이 필요합니다. 설정이 빠졌거나 API 주소가 로컬이면 빌드가 실패합니다.
- CI는 GitHub Secrets의 `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`로 릴리스 서명을 복원하고 운영 API 주소를 주입합니다.
- **키를 잃어버리면 기존 설치본에 업데이트를 설치할 수 없습니다.** 두 파일을 따로 백업해 두세요.

### 새 버전 배포

```bash
cd apps
# build-number는 이전 버전보다 반드시 커야 업데이트로 설치됩니다
flutter build apk --release --dart-define-from-file=env.json \
  --build-name=1.0.0-beta.2 --build-number=2

# 서명 확인 (릴리스 키 지문과 같아야 함)
~/Library/Android/sdk/build-tools/<버전>/apksigner verify --print-certs \
  build/app/outputs/flutter-apk/app-release.apk

# GitHub pre-release로 게시
cp build/app/outputs/flutter-apk/app-release.apk worshiplog-1.0.0-beta.2.apk
gh release create v1.0.0-beta.2 --prerelease --title "WorshipLog Android 1.0.0-beta.2" \
  --notes "변경 사항" worshiplog-1.0.0-beta.2.apk
```

| 버전 | 빌드 번호 | 날짜 | 링크 |
| ---- | --------- | ---- | ---- |
| 1.0.0-beta.1 | 1 | 2026-11-30 | [Release](https://github.com/djsy01/WorshipLog/releases/tag/v1.0.0-beta.1) |

---

## 인증 플로우

```text
앱 시작 → _checkAuth() → SecureStorage 토큰 확인
         ↓ 없음                  ↓ 있음
    /login 화면             /home (ShellScreen)
         ↓
  로그인 성공 → JWT 저장 → FCM 토큰 서버 등록 → /home
```

| 저장 키        | 내용                     |
| -------------- | ------------------------ |
| `accessToken`  | JWT Access Token (15분)  |
| `refreshToken` | JWT Refresh Token (30일) |
| `user`         | 사용자 정보 JSON         |

토큰 만료 시 Dio 인터셉터가 자동으로 `/auth/refresh` 호출 후 재시도.

---

## GoRouter 라우팅

```dart
redirect: (context, state) {
  if (isUnknown) return '/splash';              // 토큰 확인 중
  if (!isAuth && !isAuthRoute) return '/login'; // 미인증 → 로그인
  if (isAuth && isAuthRoute) return '/home';    // 인증됨 → 홈
  return null;
}
```

| 경로          | 화면             |
| ------------- | ---------------- |
| `/splash`     | 로딩 인디케이터  |
| `/login`      | 로그인           |
| `/register`   | 회원가입         |
| `/home`       | ShellScreen (탭) |
| `/contis/:id` | 콘티 상세        |

---

## 구현된 기능

### 인증

- 로그인 / 회원가입 / 로그아웃
- JWT 자동 갱신 (Dio 인터셉터)
- flutter_secure_storage 영구 저장

### 홈

- 오늘의 말씀 카드
- 최근 콘티 목록
- 빠른 액션 버튼

### 찬양

- 목록 조회 및 검색
- 상세 정보 표시

### 콘티

- 목록 / 상세 / 편집
- 악보 갤러리·PDF 업로드 (다중 선택)
- 악보 가로 스와이프 PageView
- PDF 내보내기 (네이티브 인쇄 다이얼로그)
- 콘티 복제 기능 (본인 콘티는 버튼 숨김)

### 팀스페이스

- 팀 목록 / 팀 생성 / 토큰으로 팀 참여
- 받은 초대 목록 (수락·거절)
- 팀별 채팅방 목록
- **채팅 탭** — 메시지 전송/삭제, 날짜 구분선, 본인/타인 버블 구분
- **콘티 탭** — 채팅방에 공유된 콘티 목록
- 미읽음 배지 (채팅방별 실시간 표시 — `UnreadService`)

### 푸시 알림 (FCM)

- 포그라운드: 로컬 알림으로 표시 + 해당 방 미읽음 카운트 증가
- 백그라운드: FCM 자동 표시
- 로그인 시 FCM 토큰 서버 등록

---

## API 엔드포인트 연결

서버 API 문서: [server/README.md](../server/README.md)
