use super::*;
use crate::storage;

pub async fn handle(op: &str, mut ctx: Context) -> Result {
    let upload = op == "upload";
    let url = if upload { Some(storage::save(&mut ctx, "", "conti", true).await?) } else { None };
    match update(&ctx, url.as_deref()).await {
        Ok((value, removed)) => {
            storage::remove(&ctx.app, removed.as_deref()).await;
            Ok(value)
        }
        Err(error) => {
            storage::remove(&ctx.app, url.as_deref()).await;
            Err(error)
        }
    }
}

async fn update(ctx: &Context, url: Option<&str>) -> Result<(Value, Option<String>)> {
    let mut tx = ctx.app.pool.begin().await?;
    let song = ctx.param("contiSongId");
    let found: Option<String> = sqlx::query_scalar("SELECT cs.id FROM conti_songs cs JOIN contis c ON c.id=cs.conti_id WHERE cs.id=$1 AND c.id=$2 AND c.created_by=$3 FOR UPDATE OF cs,c")
        .bind(song).bind(ctx.param("id")).bind(&ctx.user.sub).fetch_optional(&mut *tx).await?;
    if found.is_none() {
        return Err(Error::missing("콘티 곡을 찾을 수 없습니다."));
    }
    let removed = if let Some(url) = url {
        sqlx::query("INSERT INTO conti_song_sheets (id,conti_song_id,url,order_index) VALUES ($1,$2,$3,COALESCE((SELECT max(order_index)+1 FROM conti_song_sheets WHERE conti_song_id=$2),0))")
            .bind(id()).bind(song).bind(url).execute(&mut *tx).await?;
        None
    } else {
        let removed: String = sqlx::query_scalar(
            "DELETE FROM conti_song_sheets WHERE id=$1 AND conti_song_id=$2 RETURNING url",
        )
        .bind(ctx.param("sheetId"))
        .bind(song)
        .fetch_optional(&mut *tx)
        .await?
        .ok_or_else(|| Error::missing("악보를 찾을 수 없습니다."))?;
        Some(removed)
    };
    let value = details::song(&mut tx, song, true).await?;
    tx.commit().await?;
    Ok((value, removed))
}
