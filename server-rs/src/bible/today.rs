use super::*;

pub async fn get(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let start = chrono::Local::now()
        .date_naive()
        .and_hms_opt(0, 0, 0)
        .and_then(|naive| naive.and_local_timezone(chrono::Local).earliest())
        .ok_or_else(|| Error::internal("cannot resolve local midnight"))?
        .naive_utc();
    if let Some(v) = rows!(
        fetch_optional,
        pool,
        "SELECT to_jsonb(m) FROM meditations m WHERE user_id=$1 AND created_at >= $2 LIMIT 1",
        user,
        start
    )? {
        return Ok(
            json!({"book": v["book"], "chapter": v["chapter"], "verse": v["verse"], "content": v["content"], "meditationId": v["id"]}),
        );
    }
    let mut v = random(ctx)?;
    let meditation = id();
    sqlx::query("INSERT INTO meditations (id,user_id,book,chapter,verse,content) VALUES ($1,$2,$3,$4,$5,$6)")
                .bind(&meditation).bind(user).bind(v["book"].as_str()).bind(v["chapter"].as_i64().and_then(|n|i32::try_from(n).ok()))
                .bind(v["verse"].as_i64().and_then(|n|i32::try_from(n).ok())).bind(v["content"].as_str()).execute(pool).await?;
    v["meditationId"] = json!(meditation);
    Ok(v)
}
