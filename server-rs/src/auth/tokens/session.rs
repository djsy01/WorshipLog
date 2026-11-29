use super::*;

pub async fn session(app: &App, mut user: Value) -> Result {
    let (access, refresh) = issue(app, &user)?;
    let sub = user["id"].as_str().unwrap_or_default();
    crate::redis::set(
        &app.redis,
        &format!("refresh:{sub}"),
        &digest(&refresh),
        app.config.refresh_seconds,
    )
    .await?;
    if let Some(fields) = user.as_object_mut() {
        fields.shift_remove("passwordHash");
    }
    Ok(json!({"user": user, "accessToken": access, "refreshToken": refresh}))
}

pub async fn refresh(ctx: Context) -> Result {
    let unauthorized = || Error::new(StatusCode::UNAUTHORIZED, "다시 로그인해주세요.");
    let sub = &ctx.user.sub;
    let user =
        rows!(fetch_optional, &ctx.app.pool, "SELECT to_jsonb(u) FROM users u WHERE id=$1", sub)?
            .map(row)
            .ok_or_else(unauthorized)?;
    let (access, refresh) = issue(&ctx.app, &user)?;
    let replaced = crate::redis::replace(
        &ctx.app.redis,
        &format!("refresh:{sub}"),
        &digest(&ctx.user.refresh),
        &digest(&refresh),
        ctx.app.config.refresh_seconds,
    )
    .await?;
    if !replaced {
        return Err(unauthorized());
    }
    Ok(json!({"accessToken": access, "refreshToken": refresh}))
}
