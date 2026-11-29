use super::*;

pub async fn comment(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let post = ctx.param("id");
    let exists: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM posts WHERE id=$1)")
        .bind(post)
        .fetch_one(pool)
        .await?;
    if !exists {
        return Err(Error::missing("게시글을 찾을 수 없습니다."));
    }
    let result = rows!(fetch_one,pool,"WITH c AS (
        INSERT INTO comments (id,post_id,user_id,content,is_anonymous,updated_at) VALUES ($1,$2,$3,$4,$5,now()) RETURNING *)
        SELECT to_jsonb(c) || jsonb_build_object('user',jsonb_build_object('name',u.name)) FROM c JOIN users u ON u.id=c.user_id",
        id(), post, &ctx.user.sub, ctx.text("content"), ctx.body["isAnonymous"].as_bool().unwrap_or(true))?;
    Ok(format(row(result), &ctx.user.sub, false))
}
