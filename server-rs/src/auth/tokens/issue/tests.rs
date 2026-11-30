use super::*;
use crate::{config::Config, db};
use axum::http::StatusCode;
use axum::response::IntoResponse;

#[tokio::test]
async fn hs256_tokens_round_trip() -> anyhow::Result<()> {
    let config = Config {
        database: "postgres://localhost/worshiplog_test".into(),
        access: "access-test-key-at-least-32-bytes".into(),
        refresh: "refresh-test-key-at-least-32-bytes".into(),
        access_seconds: 60,
        refresh_seconds: 120,
        port: 3000,
        host: "localhost".into(),
        origins: String::new(),
        production: false,
        upload_dir: "uploads".into(),
        upload_url: String::new(),
    };
    let pool = db::connect(&config.database)?;
    let app = App::new(config, pool, None)?;
    let (access, refresh) = issue(&app, &json!({"id": "test-user"}))
        .map_err(|err| anyhow::anyhow!("JWT issuance returned {}", err.into_response().status()))?;

    let validation = Validation::new(Algorithm::HS256);
    let key = DecodingKey::from_secret(app.config.access.as_bytes())?;
    assert_eq!(decode::<User>(&access, &key, &validation)?.claims.sub, "test-user");

    let user = authenticate(&app, Some(&refresh), true).await.map_err(|err| {
        anyhow::anyhow!("JWT verification returned {}", err.into_response().status())
    })?;
    assert_eq!(user.sub, "test-user");
    assert_eq!(user.refresh, refresh);
    let error = authenticate(&app, Some(&access), true)
        .await
        .err()
        .ok_or_else(|| anyhow::anyhow!("access token accepted as a refresh token"))?;
    assert_eq!(error.into_response().status(), StatusCode::UNAUTHORIZED);
    Ok(())
}
