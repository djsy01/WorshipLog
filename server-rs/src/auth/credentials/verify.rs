use super::*;

pub async fn verify(ctx: Context) -> Result {
    let invalid = || Error::bad("유효하지 않거나 만료된 인증 링크입니다.");
    let token = ctx.query("token");
    if token.len() != 64 || !token.bytes().all(|c| c.is_ascii_digit() || (b'a'..=b'f').contains(&c))
    {
        return Err(invalid());
    }
    let key = format!("email_verify:{token}");
    let id = crate::redis::get(&ctx.app.redis, &key).await?.ok_or_else(invalid)?;
    let user = rows!(fetch_optional, &ctx.app.pool,
        "UPDATE users SET email_verified=true,email_verified_at=now(),updated_at=now() WHERE id=$1 AND NOT email_verified RETURNING to_jsonb(users)", id)?
        .ok_or_else(invalid)?;
    crate::redis::del(&ctx.app.redis, &key).await?;
    tokens::session(&ctx.app, row(user)).await
}
