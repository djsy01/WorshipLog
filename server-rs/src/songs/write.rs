use super::*;

pub async fn create(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    Ok(row(rows!(
        fetch_one,
        pool,
        "INSERT INTO songs (id,title,artist,default_key,tempo,lyrics,scripture_ref,is_public,created_by,updated_at) VALUES ($1,$2,$3,$4,$5::bigint::int,$6,$7,$8,$9,now()) RETURNING to_jsonb(songs)",
        id(),
        ctx.text("title"),
        ctx.text("artist"),
        ctx.text("defaultKey"),
        crate::db::integer(&ctx.body["tempo"]),
        ctx.text("lyrics"),
        ctx.text("scriptureRef"),
        ctx.body["isPublic"].as_bool().unwrap_or(true),
        user
    )?))
}

pub async fn update(ctx: &Context, song: &str, existing: Value) -> Result {
    if ctx.body.as_object().is_some_and(serde_json::Map::is_empty) {
        return Ok(existing);
    }
    let pool = &ctx.app.pool;
    let b = &ctx.body;
    Ok(row(rows!(
        fetch_one,
        pool,
        "UPDATE songs SET title=CASE WHEN $2::jsonb ? 'title' THEN $2->>'title' ELSE title END, artist=CASE WHEN $2 ? 'artist' THEN $2->>'artist' ELSE artist END, default_key=CASE WHEN $2 ? 'defaultKey' THEN $2->>'defaultKey' ELSE default_key END, tempo=CASE WHEN $2 ? 'tempo' THEN $3::bigint::int ELSE tempo END, lyrics=CASE WHEN $2 ? 'lyrics' THEN $2->>'lyrics' ELSE lyrics END, scripture_ref=CASE WHEN $2 ? 'scriptureRef' THEN $2->>'scriptureRef' ELSE scripture_ref END, is_public=CASE WHEN $2 ? 'isPublic' THEN ($2->>'isPublic')::bool ELSE is_public END, updated_at=now() WHERE id=$1 RETURNING to_jsonb(songs)",
        song,
        b,
        crate::db::integer(&b["tempo"])
    )?))
}
