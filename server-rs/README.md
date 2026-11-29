# WorshipLog Rust API

Axum 서버는 NestJS와 같은 `/api` 경로와 기존 Postgres 스키마를 사용합니다. 마이그레이션은 실행하지 않습니다. 성경 데이터는 빌드할 때 저장소의 `server/src/common/data/bible.json`에서 읽습니다.

## 로컬 실행

Rust stable, Postgres, Redis가 필요합니다. `server-rs`에서 `.env.example`을 `.env`로 복사하고 로컬 DB의 접속 정보와 JWT 키를 입력하세요. 빈 개발 DB에는 `server/prisma/bootstrap.sql`을 적용합니다. 포트 3100에서 빌드하고 실행하려면 다음 명령을 사용합니다.

```sh
cd server-rs
PORT=3100 cargo run --release --locked
curl -fsS http://127.0.0.1:3100/api/health
```

| 변수 | 동작 |
| --- | --- |
| `DATABASE_URL` | 필수 Postgres 연결 문자열 |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | 필수. 서로 다른 32바이트 이상의 키 |
| `JWT_ACCESS_EXPIRES_IN`, `JWT_REFRESH_EXPIRES_IN` | 기본 `15m`, `30d`. 초 또는 `s`, `m`, `h`, `d` 단위 |
| `REDIS_URL` | Redis URL. 설정하면 개별 Redis 변수에 우선하며 `rediss://`도 지원 |
| `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `REDIS_TLS` | 기본 `localhost:6379`. TLS를 쓰려면 `REDIS_TLS=true` |
| `HOST`, `PORT` | 기본 `127.0.0.1:3000`. VM 서비스는 `3100` |
| `CLIENT_URL` | 쉼표로 구분한 CORS origin. 기본 `http://localhost:3001`. 이메일 링크에는 첫 번째 origin 사용 |
| `RESEND_API_KEY` | 인증 및 팀 초대 이메일 발송 |
| `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` | FCM 사용자 알림 |
| `UPLOAD_DIR`, `PUBLIC_UPLOAD_URL` | 기본 `uploads`, `http://localhost:<port>/uploads`. 운영에서는 nginx의 실제 업로드 경로와 공개 URL을 지정 |
| `NODE_ENV` | `production`이면 nginx가 공개 업로드를 제공 |
| `SPOTIFY_CLIENT_ID`, `SPOTIFY_CLIENT_SECRET` | 기존 설정과 함께 사용 가능. 곡 검색은 NestJS와 동일하게 iTunes Search API 호출 |
| `RUST_LOG` | 선택 사항. `warn`, `info` 등 tracing 필터 |

## API 비교

저장소 루트에서 Docker와 Node.js 24를 사용해 실행합니다.

```sh
bash server-rs/parity/local.sh
```

스크립트가 임시 Postgres, Redis, 테스트 계정과 별도 업로드 디렉터리를 만들고 NestJS와 Rust를 실행합니다. 기본 포트가 사용 중이면 `PARITY_PORT_A`, `PARITY_PORT_B`로 빈 포트를 지정하세요. 결과에는 HTTP 상태, JSON, SSE 메시지 비교와 두 프로세스의 샘플링 최대 RSS가 포함됩니다. 종료 시 두 프로세스와 생성한 컨테이너를 정리합니다.

`node server-rs/parity/run.mjs`는 읽기 전용 GET만 보냅니다. 기본 주소는 `http://localhost:3000/api`, `http://localhost:3100/api`이며 `BASE_A`, `BASE_B`로 바꿀 수 있습니다. 기존 계정의 두 서버 공용 액세스 토큰을 `PARITY_ACCESS_TOKEN`에 지정하면 인증된 조회도 비교합니다.

VM 준비와 nginx 전환은 [전환 절차](deploy/CUTOVER.md)를 참고하세요.
