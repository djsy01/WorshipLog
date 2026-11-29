# Oracle VM 전환 절차

## 병렬 서비스 준비

1. VM의 NestJS 환경 파일 `/home/ubuntu/WorshipLog/server/.env`에 `HOST=127.0.0.1`, `UPLOAD_DIR=/home/ubuntu/uploads`, nginx 공개 `PUBLIC_UPLOAD_URL`, `NODE_ENV=production`이 설정되어 있는지 확인합니다.
2. VM에서 `sudo bash /home/ubuntu/WorshipLog/server-rs/deploy/setup-vm.sh`를 실행합니다. 스크립트는 처음 실행할 때 NestJS 설정을 복사하고 재실행 시 Rust 환경 파일에서 포트만 다시 설정합니다. 다른 설정을 바꾸려면 `/home/ubuntu/worshiplog-rs/.env`를 직접 수정합니다.
3. master의 **Rust Server Deploy to Oracle Cloud** 워크플로를 실행합니다. 최초 배포 이후 VM에서 `curl -fsS http://127.0.0.1:3100/api/health`와 `sudo journalctl -u worshiplog-rs -n 50`으로 확인합니다.

## 운영 데이터 읽기 비교

로컬에서 SSH 터널을 연 다음 별도 터미널에서 실행합니다. 선택적으로 기존 액세스 토큰을 `PARITY_ACCESS_TOKEN`에 지정하세요.

```sh
ssh -N -L 13000:127.0.0.1:3000 -L 13100:127.0.0.1:3100 ubuntu@<VM_HOST>
BASE_A=http://127.0.0.1:13000/api BASE_B=http://127.0.0.1:13100/api \
  node server-rs/parity/run.mjs
```

읽기 전용 모드는 `GET /api/bible/today`와 `GET /api/rooms/:id/messages`를 제외합니다. 전자는 묵상을 만들 수 있고 후자는 읽음 시각을 갱신합니다. `--local-fixtures`는 Docker 테스트 전용입니다.

## nginx 전환

> 2026-11-30 적용 완료. 운영에 적용된 최종 설정은 [`nginx-worshiplog.conf`](nginx-worshiplog.conf)입니다. JSON 응답 gzip 압축(`/api/auth/`는 BREACH 방지를 위해 압축 제외), HTTP/2, upstream keepalive가 들어 있고, SSE 경로는 `?token=`이 남지 않도록 쿼리 없이 로그를 기록합니다. 백업: `/home/ubuntu/worshiplog.nginx.bak-nestjs`(NestJS), `/home/ubuntu/worshiplog.nginx.bak-rust-v1`(최적화 전).

`sudo nginx -T`로 HTTPS 사이트 파일을 찾고 사본을 남깁니다. 기존 `location /`과 프록시 헤더를 보존하면서 Rust upstream을 지정합니다. 기존 SSE location이 있다면 새 블록을 중복 추가하는 대신 해당 블록에 같은 변경을 적용합니다.

```diff
+ location ~ ^/api/rooms/(stream/org|[^/]+/stream)/?$ {
+     proxy_pass http://127.0.0.1:3100;
+     proxy_http_version 1.1;
+     proxy_set_header Connection "";
+     proxy_set_header Host $host;
+     proxy_set_header X-Real-IP $remote_addr;
+     proxy_set_header X-Forwarded-For $remote_addr;
+     proxy_set_header X-Forwarded-Proto $scheme;
+     proxy_buffering off;
+     proxy_read_timeout 1h;
+ }
  location / {
-     proxy_pass http://127.0.0.1:3000;
+     proxy_pass http://127.0.0.1:3100;
      # 기존 프록시 헤더 유지
  }
```

`/uploads/` alias와 `/uploads/.incoming/` 차단은 현재 설정을 사용합니다. `sudo nginx -t && sudo systemctl reload nginx`를 실행한 뒤 공개 URL의 `/api/health`, 로그인, 채팅과 업로드를 확인합니다. 서버별 SSE 이벤트는 각 프로세스의 구독자에게 전달됩니다. 전환 전에 열린 연결이 남아 있으면 클라이언트에서 SSE를 다시 연결합니다.

## 롤백과 정리

위 두 `proxy_pass`를 `127.0.0.1:3000`으로 되돌리고 `sudo nginx -t && sudo systemctl reload nginx`를 실행합니다. 공개 `/api/health`와 주요 조회를 확인합니다.

안정화 기간 이후에만 `pm2 stop worshiplog-server`를 실행하고 기존 `.github/workflows/server-deploy.yml`을 별도 변경으로 정리합니다.
