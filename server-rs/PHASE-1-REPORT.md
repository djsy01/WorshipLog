# Rust Phase 1 verification

The Rust API registers all 69 NestJS endpoints. Local verification ran both APIs against two databases initialized with the same Prisma bootstrap SQL and separate Redis databases in disposable Docker containers. The harness checked a fresh fixture marker before issuing writes and removed its containers and processes on exit.

## Final evidence

| Check | Result |
| --- | --- |
| `cargo fmt --check` | Exit 0, no output |
| `cargo check --all-targets` | Exit 0, zero warnings. `Finished dev profile [unoptimized + debuginfo] target(s) in 0.28s` |
| `cargo clippy --all-targets -- -D warnings` | Exit 0, zero warnings. `Finished dev profile [unoptimized + debuginfo] target(s) in 2.03s` |
| `cargo test` | 3 passed, 0 failed |
| `cargo build --release` | Exit 0. Local arm64 macOS binary is 22,349,648 bytes (21.3 MiB) |
| `bash server-rs/parity/local.sh` | 127/127 passed. Both SSE streams delivered matching message events, access tokens worked across servers, and refresh rotation and replay were compared |
| Peak RSS while the parity suite ran | Rust 62,592 KiB (61.1 MiB) and NestJS 278,768 KiB (272.2 MiB) |
| `actionlint .github/workflows/server-rs-deploy.yml` | Exit 0 |
| `bash -n` and `shellcheck` | Exit 0 for the VM setup, activation and parity scripts |
| Startup without required settings | Exit 1 for missing JWT secrets and missing `DATABASE_URL`, each with a Korean error |
| Docker cleanup | No containers from the parity harness remained |

No parity case allowed a deliberate mismatch. The iTunes-backed music route was called during the comparison. Resend and Firebase used dummy configuration. Production credentials and the GitHub Actions Linux build and deploy jobs remain unexercised locally. The workflow builds on x86_64 Ubuntu 22.04 for glibc 2.35 compatibility.

```text
$ cargo check --all-targets
    Finished `dev` profile [unoptimized + debuginfo] target(s) in 0.28s
$ cargo clippy --all-targets -- -D warnings
    Checking worshiplog-server v0.1.0 (/Users/inho/Cording/WorshipLog/server-rs)
    Finished `dev` profile [unoptimized + debuginfo] target(s) in 2.03s
```

```text
$ grep -rn 'unwrap()\|expect(\|unsafe' server-rs/src
server-rs/src/main.rs:1:#![forbid(unsafe_code)]
server-rs/src/routes/input/headers.rs:23:                "style-src 'self' https: 'unsafe-inline';upgrade-insecure-requests"
```

The matches are the crate-level prohibition and Helmet's Content Security Policy string.

## Phase 2 observations

- `GET /api/bible/today` can create a meditation and `GET /api/rooms/:id/messages` updates the user's read timestamp. The Rust implementation preserves both effects and the VM comparison omits those routes.
- The Spotify route calls iTunes Search. A conti clone copies song references and settings but drops conti-specific sheet records. Room unread counts can still include read markers for former members. These behaviors are preserved.
- The local NestJS run emitted the `pg` warning about issuing a query while the client was already executing one.
- Framework edge behavior remains outside the passing suite. The extended Express form parser accepts some nested encodings beyond the Rust form parser. The compressed JSON comparison verified validation and the decompressed 100 KiB limit. MIME detection uses Rust's `infer`, so unusual or truncated signatures may differ from NestJS `file-type`. SSE format and delivery were verified with one subscriber per channel. Events stay local to each process.
- The later startup requirement permits only required configuration to stop the process. Malformed optional settings or missing production upload settings produce warnings in Rust. Missing production upload settings can prevent NestJS from starting.

## Logging and file inventory

- `routes/router.rs` → logs the operation and status on rejected requests. `error/response.rs` records a sanitized SQL error code or failure category.
- `auth/credentials/registration.rs` and `mail.rs` → log asynchronous email failures and allow registration and invitations to return. Explicit resend retains the NestJS 400 response.
- `notifications.rs` → logs OAuth failure or the failed recipient index and response error. Recipient errors leave later sends running.
- `storage/paths/remove.rs` → logs file cleanup errors and preserves the committed response. `rooms/stream/events.rs` logs dropped events and continues the stream. `spotify.rs` logs provider errors through the NestJS-style 500 response.
- Created `server-rs/src/` with the 15 application modules and shared HTTP, configuration, validation, database and test code. Added `Cargo.toml`, `Cargo.lock`, `rustfmt.toml`, `.env.example`, `README.md`, the fixture and comparison tools in `parity/`, and the unit, setup, activation and cutover files in `deploy/`.
- Added `.github/workflows/server-rs-deploy.yml` and updated `.gitignore`. There are no tracked changes under `server/`. No commit, push, PR or VM operation was performed.
