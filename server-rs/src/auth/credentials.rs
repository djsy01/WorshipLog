use super::*;

pub async fn login(ctx: Context) -> Result {
    let wrong =
        || Error::new(StatusCode::UNAUTHORIZED, "이메일 또는 비밀번호가 올바르지 않습니다.");
    let user = find(&ctx, ctx.text("email").unwrap_or_default()).await?.ok_or_else(wrong)?;
    let hash = user.get("passwordHash").and_then(Value::as_str).ok_or_else(wrong)?.to_owned();
    let mut password = ctx.text("password").unwrap_or_default().as_bytes().to_vec();
    password.truncate(72);
    let valid = tokio::task::spawn_blocking(move || bcrypt::verify(password, &hash))
        .await
        .map_err(Error::internal)?
        .map_err(Error::internal)?;
    if !valid {
        return Err(wrong());
    }
    if user["emailVerified"] != true {
        return Err(Error::forbidden("이메일 인증이 필요합니다. 메일함을 확인해주세요."));
    }
    tokens::session(&ctx.app, user).await
}

mod verify;
pub use verify::verify;

mod registration;
pub use registration::register;

mod letter;
pub use letter::resend;
