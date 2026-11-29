use super::*;

pub async fn song(conn: &mut PgConnection, ctx: &Context, key: &str, user: &str) -> Result {
    let target = ctx.text("songId").unwrap_or_default();
    let found: bool = sqlx::query_scalar(
        "SELECT EXISTS(SELECT 1 FROM songs WHERE id=$1 AND (created_by=$2 OR is_public))",
    )
    .bind(target)
    .bind(user)
    .fetch_one(&mut *conn)
    .await?;
    if !found {
        return Err(Error::missing("찬양을 찾을 수 없습니다."));
    }
    let new = id();
    sqlx::query("INSERT INTO conti_songs (id,conti_id,song_id,key,note,order_index) VALUES ($1,$2,$3,$4,$5,COALESCE((SELECT max(order_index)+1 FROM conti_songs WHERE conti_id=$2),0))")
                .bind(&new).bind(key).bind(target).bind(ctx.text("key")).bind(ctx.text("note")).execute(&mut *conn).await?;
    details::song(conn, &new, false).await
}
