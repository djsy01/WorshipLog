use super::*;

pub async fn post(ctx: &Context) -> Result {
    let user = &ctx.user.sub;
    let meditation = ctx.text("meditationId").filter(|t| !t.is_empty());
    if let Some(meditation) = meditation {
        let found: bool = sqlx::query_scalar(
            "SELECT EXISTS(SELECT 1 FROM meditations WHERE id=$1 AND user_id=$2)",
        )
        .bind(meditation)
        .bind(user)
        .fetch_one(&ctx.app.pool)
        .await?;
        if !found {
            return Err(Error::missing("묵상을 찾을 수 없습니다."));
        }
    }
    let sql = format!("WITH p AS (INSERT INTO posts (id,user_id,title,category,content,file_url,is_anonymous,meditation_id,updated_at)
        VALUES ($1,$2,$3,$4,$5,$6,$7,$8,now()) RETURNING *) SELECT {POST} || '{{\"comment_count\":{{\"comments\":0}}}}'::jsonb FROM p JOIN users u ON u.id=p.user_id");
    let result = rows!(
        fetch_one,
        &ctx.app.pool,
        &sql,
        id(),
        user,
        ctx.text("title"),
        ctx.text("category").unwrap_or("free"),
        ctx.text("content"),
        ctx.text("fileUrl"),
        ctx.body["isAnonymous"].as_bool().unwrap_or(true),
        meditation
    )?;
    Ok(post_shape(result, user, false))
}

pub async fn remove(ctx: &Context, comment: bool) -> Result {
    let (table, key, missing) = if comment {
        ("comments", ctx.param("commentId"), "댓글을 찾을 수 없습니다.")
    } else {
        ("posts", ctx.param("id"), "게시글을 찾을 수 없습니다.")
    };
    let sql = format!("SELECT to_jsonb(t) FROM {table} t WHERE id=$1");
    let value = required(rows!(fetch_optional, &ctx.app.pool, &sql, key)?, missing)?;
    if comment && value["post_id"] != ctx.param("id") {
        return Err(Error::missing("게시글을 찾을 수 없습니다."));
    }
    if value["user_id"] != ctx.user.sub {
        return Err(Error::forbidden("작성자만 삭제할 수 있습니다."));
    }
    let sql = format!("DELETE FROM {table} WHERE id=$1");
    sqlx::query(&sql).bind(key).execute(&ctx.app.pool).await?;
    Ok(deleted())
}

mod comments;
pub use comments::comment;
