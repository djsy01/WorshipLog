# iOS 통합 테스트

이 테스트는 iOS 시뮬레이터에서 실제 Flutter 화면을 조작하고 로컬 Rust API와 Postgres에 요청을 보냅니다. 매번 새 DB를 사용하세요. A는 방장, B는 부방장, C는 멤버이며 D는 초대를 받을 계정입니다.

## 로컬 API 준비

저장소 루트에서 실행합니다. Docker 컨텍스트는 현재 머신의 로컬 엔진을 사용하세요.

```sh
repo="$PWD"
scratch=$(mktemp -d)
pg="worshiplog-e2e-pg-$$"
redis="worshiplog-e2e-redis-$$"
docker run -d --name "$pg" -p 127.0.0.1::5432 \
  -e POSTGRES_USER=worship -e POSTGRES_PASSWORD=local-e2e \
  -e POSTGRES_DB=worship postgres:16
docker run -d --name "$redis" -p 127.0.0.1::6379 redis:7
until docker exec "$pg" pg_isready -h 127.0.0.1 -U worship -d worship -q; do sleep 1; done
docker exec -i "$pg" psql -U worship -d worship -v ON_ERROR_STOP=1 -1 \
  < server/prisma/bootstrap.sql
pg_port=$(docker port "$pg" 5432 | cut -d : -f 2)
redis_port=$(docker port "$redis" 6379 | cut -d : -f 2)
port=38171
api="http://127.0.0.1:$port/api"
(
  cd "$scratch" || exit 1
  exec env -i PATH="$PATH" HOST=127.0.0.1 PORT="$port" NODE_ENV=test \
    DATABASE_URL="postgresql://worship:local-e2e@127.0.0.1:$pg_port/worship" \
    REDIS_URL="redis://127.0.0.1:$redis_port/0" CLIENT_URL="http://127.0.0.1:$port" \
    HTTP_PROXY=http://127.0.0.1:1 HTTPS_PROXY=http://127.0.0.1:1 \
    NO_PROXY=localhost,127.0.0.1 UPLOAD_DIR="$scratch/uploads" \
    JWT_ACCESS_SECRET="$(openssl rand -hex 32)" JWT_REFRESH_SECRET="$(openssl rand -hex 32)" \
    cargo run --locked --manifest-path "$repo/server-rs/Cargo.toml"
) > "$scratch/server.log" 2>&1 &
server_pid=$!
# 로그에 실행 메시지가 나타난 뒤 실행합니다.
curl --noproxy '*' -fsS "$api/health"
python3 apps/integration_test/seed.py "$api" "$pg"
```

테스트는 Firebase 초기화와 푸시 토큰 등록을 생략합니다. 메일 배송과 Spotify 검색에는 외부 서비스가 필요하므로, 로컬 테스트는 초대 요청의 UI 응답까지 확인합니다.

## 시뮬레이터에서 실행

```sh
xcrun simctl list devices available
xcrun simctl boot "$sim" # sim에는 목록에서 선택한 iPhone UUID를 지정합니다.
cd apps
flutter pub get
flutter test integration_test -d "$sim" --dart-define=API_URL="$api" -r expanded
```

Xcode 27.2의 iOS 최소 버전 또는 Apple Silicon 아키텍처 오류가 나면 임시 설정 파일에 `IPHONEOS_DEPLOYMENT_TARGET = 15.0`과 `ARCHS = arm64`를 넣고 `XCODE_XCCONFIG_FILE`로 지정하세요. 화면을 저장할 때는 `--dart-define=E2E_SCREENSHOTS=true`를 추가하고 로그의 `E2E_SCREENSHOT` 표시에서 `xcrun simctl io "$sim" screenshot "$scratch/<name>.png"`을 실행하세요.

테스트가 끝나면 Rust 서버를 종료하고 생성한 컨테이너를 제거합니다.

```sh
kill "$server_pid"
docker rm -f -v "$pg" "$redis"
```
