use super::*;
use serde_json::json;

pub async fn send(app: &crate::http::App, user: &Value) -> Result<()> {
    let token = hex::encode(rand::random::<[u8; 32]>());
    crate::redis::set(
        &app.redis,
        &format!("email_verify:{token}"),
        user["id"].as_str().unwrap_or_default(),
        86400,
    )
    .await?;
    if !crate::mail::verify(
        app,
        user["email"].as_str().unwrap_or_default(),
        user["name"].as_str().unwrap_or_default(),
        &token,
    )
    .await
    {
        return Err(Error::bad("이메일 발송에 실패했습니다. 잠시 후 다시 시도해주세요."));
    }
    Ok(())
}

pub async fn resend(ctx: Context) -> Result {
    let user = find(&ctx, ctx.text("email").unwrap_or_default())
        .await?
        .ok_or_else(|| Error::missing("존재하지 않는 이메일입니다."))?;
    if user["emailVerified"] == true {
        return Err(Error::bad("이미 인증된 이메일입니다."));
    }
    send(&ctx.app, &user)
        .await
        .map_err(|_| Error::bad("이메일 발송에 실패했습니다. 잠시 후 다시 시도해주세요."))?;
    Ok(json!({"message": "인증 이메일을 재발송했습니다."}))
}
