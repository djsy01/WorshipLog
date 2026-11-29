use super::*;

pub async fn copy(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let original = details::one(pool, ctx.param("id"), &ctx.user.sub).await?;
    let name = format!("{} (복제)", original["title"].as_str().unwrap_or_default());
    let key = id();
    let mut tx = pool.begin().await?;
    let value = rows!(
        fetch_one,
        &mut *tx,
        "INSERT INTO contis (id,title,description,worship_date,created_by,updated_at) VALUES ($1,$2,$3,$4,$5,now()) RETURNING to_jsonb(contis)",
        &key,
        name,
        original["description"].as_str(),
        crate::db::date(original["worshipDate"].as_str())?,
        &ctx.user.sub
    )?;
    if let Some(songs) = original["songs"].as_array() {
        for (i, song) in songs.iter().enumerate() {
            sqlx::query("INSERT INTO conti_songs (id,conti_id,song_id,key,tempo,note,order_index) VALUES ($1,$2,$3,$4,$5,$6,$7)")
                .bind(id()).bind(&key).bind(song["songId"].as_str()).bind(song["key"].as_str())
                .bind(song["tempo"].as_i64().and_then(|n|i32::try_from(n).ok())).bind(song["note"].as_str())
                .bind(i32::try_from(i).map_err(Error::internal)?).execute(&mut *tx).await?;
        }
    }
    tx.commit().await?;
    shape(pool, row(value), true, true).await
}
