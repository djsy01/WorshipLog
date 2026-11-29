use super::*;

pub async fn list(ctx: &Context) -> Result {
    let category = ctx.query("category");
    let cursor = ctx.query("cursor");
    let sql = format!(
        "SELECT {POST} || jsonb_build_object('comment_count',{COUNT})
        FROM posts p JOIN users u ON u.id=p.user_id WHERE ($1 = '' OR p.category=$1)
        AND ($2 = '' OR p.created_at <= (SELECT created_at FROM posts WHERE id=$2))
        ORDER BY p.created_at DESC LIMIT 20 OFFSET CASE WHEN $2 = '' THEN 0 ELSE 1 END"
    );
    let values = rows!(fetch_all, &ctx.app.pool, &sql, category, cursor)?;
    Ok(json!(values.into_iter().map(|v| post_shape(v, &ctx.user.sub, true)).collect::<Vec<_>>()))
}

pub async fn comments(ctx: &Context) -> Result {
    let values = rows!(
        fetch_all,
        &ctx.app.pool,
        "SELECT to_jsonb(c) || jsonb_build_object('user',jsonb_build_object('name',u.name)) FROM comments c JOIN users u ON c.user_id=u.id WHERE c.post_id=$1 ORDER BY c.created_at ASC",
        ctx.param("id")
    )?;
    Ok(json!(values.into_iter().map(|v| format(row(v), &ctx.user.sub, false)).collect::<Vec<_>>()))
}
