use super::*;
mod order;

pub async fn handle(op: &str, ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let user = &ctx.user.sub;
    let song = ctx.param("songId");
    let mut tx = pool.begin().await?;
    let creator: String =
        sqlx::query_scalar("SELECT created_by FROM contis WHERE id=$1 FOR UPDATE")
            .bind(key)
            .fetch_optional(&mut *tx)
            .await?
            .ok_or_else(|| Error::missing(MISSING))?;
    if creator != *user {
        return Err(Error::forbidden("수정 권한이 없습니다."));
    }
    let value = match op {
        "addSong" => add::song(&mut tx, ctx, key, user).await?,
        "updateSong" => {
            let result = sqlx::query("UPDATE conti_songs SET key=CASE WHEN $3::jsonb ? 'key' THEN $3->>'key' ELSE key END,tempo=CASE WHEN $3 ? 'tempo' THEN $4::bigint::int ELSE tempo END,note=CASE WHEN $3 ? 'note' THEN $3->>'note' ELSE note END WHERE id=$1 AND conti_id=$2")
                .bind(song).bind(key).bind(&ctx.body).bind(crate::db::integer(&ctx.body["tempo"])).execute(&mut *tx).await?;
            if result.rows_affected() == 0 {
                return Err(Error::missing("콘티 곡을 찾을 수 없습니다."));
            }
            details::song(&mut tx, song, false).await?
        }
        "deleteSong" => {
            let result = sqlx::query("DELETE FROM conti_songs WHERE id=$1 AND conti_id=$2")
                .bind(song)
                .bind(key)
                .execute(&mut *tx)
                .await?;
            if result.rows_affected() == 0 {
                return Err(Error::missing("콘티 곡을 찾을 수 없습니다."));
            }
            let remaining = order::ids(&mut tx, key).await?;
            order::assign(&mut tx, &remaining, false).await?;
            deleted()
        }
        "reorder" => {
            order::reorder(&mut tx, key, &ctx.body["ids"]).await?;
            tx.commit().await?;
            return details::one(pool, key, user).await;
        }
        _ => return Err(Error::internal("unknown conti song operation")),
    };
    tx.commit().await?;
    Ok(value)
}

mod add;
