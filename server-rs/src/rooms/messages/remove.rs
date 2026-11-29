use super::*;

pub async fn remove(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let message = ctx.param("messageId");
    let value = required(
        rows!(
            fetch_optional,
            pool,
            "SELECT to_jsonb(m) || jsonb_build_object('org_id',r.org_id) FROM messages m JOIN rooms r ON r.id=m.room_id WHERE m.id=$1 AND m.room_id=$2",
            message,
            ctx.param("id")
        )?,
        "메시지를 찾을 수 없습니다.",
    )?;
    member(ctx, value["org_id"].as_str().unwrap_or_default()).await?;
    if value["user_id"] != ctx.user.sub {
        return Err(Error::forbidden("작성자만 삭제할 수 있습니다."));
    }
    sqlx::query("DELETE FROM messages WHERE id=$1").bind(message).execute(pool).await?;
    Ok(deleted())
}
