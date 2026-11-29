use super::*;
mod clone;

pub async fn handle(op: &str, ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let key = ctx.param("id");
    if op == "clone" {
        return clone::copy(ctx).await;
    }
    if op == "create" {
        let value = rows!(
            fetch_one,
            pool,
            "INSERT INTO contis (id,title,description,worship_date,created_by,updated_at) VALUES ($1,$2,$3,$4,$5,now()) RETURNING to_jsonb(contis)",
            id(),
            ctx.text("title"),
            ctx.text("description"),
            crate::db::date(ctx.text("worshipDate"))?,
            user
        )?;
        return shape(pool, row(value), true, true).await;
    }
    let denied = match op {
        "update" => "수정 권한이 없습니다.",
        "delete" => "삭제 권한이 없습니다.",
        "share" => "공유 권한이 없습니다.",
        _ => "권한이 없습니다.",
    };
    owner(pool, key, user, denied).await?;
    match op {
        "update" => {
            let has_change = ctx.body.get("title").is_some()
                || ctx.body.get("description").is_some()
                || ctx.text("worshipDate").is_some_and(|s| !s.is_empty());
            if !has_change {
                return details::one(pool, key, user).await;
            }
            let value = rows!(
                fetch_one,
                pool,
                "UPDATE contis SET title=CASE WHEN $2::jsonb ? 'title' THEN $2->>'title' ELSE title END,description=CASE WHEN $2 ? 'description' THEN $2->>'description' ELSE description END,worship_date=COALESCE($3,worship_date),updated_at=now() WHERE id=$1 RETURNING to_jsonb(contis)",
                key,
                &ctx.body,
                crate::db::date(ctx.text("worshipDate"))?
            )?;
            shape(pool, row(value), true, true).await
        }
        "delete" => {
            sqlx::query("DELETE FROM contis WHERE id=$1").bind(key).execute(pool).await?;
            Ok(deleted())
        }
        "share" => shares::add(ctx).await,
        "unshare" => shares::remove(ctx).await,
        _ => Err(Error::internal("unknown conti write operation")),
    }
}

mod shares;
