use super::letter::send;
use super::*;

pub async fn register(ctx: Context) -> Result {
    let email = ctx.text("email").unwrap_or_default();
    if find(&ctx, email).await?.is_some() {
        return Err(Error::new(StatusCode::CONFLICT, "이미 사용 중인 이메일입니다."));
    }
    let password = ctx.text("password").unwrap_or_default().to_owned();
    if password.len() > 72 {
        return Err(Error::bad("비밀번호는 72바이트 이하여야 합니다."));
    }
    let hash = tokio::task::spawn_blocking(move || bcrypt::hash(password, 10))
        .await
        .map_err(Error::internal)?
        .map_err(Error::internal)?;
    let user = rows!(
        fetch_one,
        &ctx.app.pool,
        "INSERT INTO users (id,email,password_hash,name,updated_at) VALUES ($1,$2,$3,$4,now()) RETURNING to_jsonb(users)",
        id(),
        email,
        hash,
        ctx.text("name")
    )?;
    tokio::spawn(async move {
        if send(&ctx.app, &row(user)).await.is_err() {
            tracing::warn!("가입 인증 이메일 처리에 실패했습니다.");
        }
    });
    Ok(message("가입이 완료되었습니다. 이메일을 확인해주세요."))
}
