use crate::{
    db::{id, row, rows},
    error::{Error, Result, message},
    routes::Context,
};
use axum::http::StatusCode;
use serde_json::Value;

mod credentials;
mod throttle;
mod tokens;
pub use throttle::{Buckets, rate};
pub use tokens::{User, authenticate, bearer};

pub async fn handle(operation: &str, ctx: Context) -> Result {
    let app = &ctx.app;
    match operation {
        "register" => credentials::register(ctx).await,
        "login" => credentials::login(ctx).await,
        "verify" => credentials::verify(ctx).await,
        "resend" => credentials::resend(ctx).await,
        "refresh" => tokens::refresh(ctx).await,
        "logout" => {
            crate::redis::del(&app.redis, &format!("refresh:{}", ctx.user.sub)).await?;
            Ok(message("로그아웃 되었습니다."))
        }
        "fcm" => {
            let result = sqlx::query("UPDATE users SET fcm_token=$1, updated_at=now() WHERE id=$2")
                .bind(ctx.text("token"))
                .bind(&ctx.user.sub)
                .execute(&app.pool)
                .await?;
            if result.rows_affected() == 0 {
                return Err(Error::internal("FCM token user absent"));
            }
            Ok(message("ok"))
        }
        _ => Err(Error::internal("unknown auth operation")),
    }
}

async fn find(ctx: &Context, email: &str) -> Result<Option<Value>> {
    Ok(rows!(
        fetch_optional,
        &ctx.app.pool,
        "SELECT to_jsonb(u) FROM users u WHERE email=$1",
        email
    )
    .map(|v| v.map(row))?)
}
