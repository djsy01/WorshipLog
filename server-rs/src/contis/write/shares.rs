use super::*;

pub async fn add(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let user = &ctx.user.sub;
    let room = ctx.text("roomId").unwrap_or_default();
    let org: String = sqlx::query_scalar("SELECT org_id FROM rooms WHERE id=$1")
        .bind(room)
        .fetch_optional(pool)
        .await?
        .ok_or_else(|| Error::missing("채팅방을 찾을 수 없습니다."))?;
    let role = crate::organizations::role(pool, &org, user).await?;
    if !crate::organizations::manager(role.as_deref()) {
        return Err(Error::forbidden("방장 또는 부방장만 공유할 수 있습니다."));
    }
    sqlx::query("INSERT INTO conti_shares (id,conti_id,room_id,shared_by) VALUES ($1,$2,$3,$4) ON CONFLICT (conti_id,room_id) DO NOTHING").bind(id()).bind(key).bind(room).bind(user).execute(pool).await?;
    details::one(pool, key, user).await
}

pub async fn remove(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let user = &ctx.user.sub;
    sqlx::query("DELETE FROM conti_shares WHERE conti_id=$1 AND room_id=$2")
        .bind(key)
        .bind(ctx.param("roomId"))
        .execute(pool)
        .await?;
    details::one(pool, key, user).await
}
