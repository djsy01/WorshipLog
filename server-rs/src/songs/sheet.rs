use super::*;
use crate::storage;

pub async fn replace(op: &str, mut ctx: Context) -> Result {
    if ctx.user.role != "admin" {
        return Err(Error::forbidden("관리자만 악보를 변경할 수 있습니다."));
    }
    let url =
        if op == "upload" { Some(storage::save(&mut ctx, "", "song", true).await?) } else { None };
    match save(&ctx, url.as_deref()).await {
        Ok((song, previous)) => {
            storage::remove(&ctx.app, previous.as_deref()).await;
            Ok(song)
        }
        Err(error) => {
            storage::remove(&ctx.app, url.as_deref()).await;
            Err(error)
        }
    }
}

async fn save(ctx: &Context, url: Option<&str>) -> Result<(Value, Option<String>)> {
    let mut tx = ctx.app.pool.begin().await?;
    let song = ctx.param("id");
    let previous = sqlx::query_scalar::<_, Option<String>>(
        "SELECT sheet_music_url FROM songs WHERE id=$1 FOR UPDATE",
    )
    .bind(song)
    .fetch_optional(&mut *tx)
    .await?
    .ok_or_else(|| Error::missing("찬양을 찾을 수 없습니다."))?;
    let updated = rows!(
        fetch_one,
        &mut *tx,
        "UPDATE songs SET sheet_music_url=$1,updated_at=now() WHERE id=$2 RETURNING to_jsonb(songs)",
        url,
        song
    )?;
    tx.commit().await?;
    Ok((row(updated), previous))
}
