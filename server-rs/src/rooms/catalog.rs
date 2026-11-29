use super::*;

pub async fn rooms(op: &str, ctx: &Context, org: String, membership: Option<String>) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let user = &ctx.user.sub;
    match op {
        "create" => {
            if !manager(membership.as_deref()) {
                return Err(Error::forbidden("방장 또는 부방장만 채팅방을 생성할 수 있습니다."));
            }
            Ok(row(rows!(
                fetch_one,
                pool,
                "INSERT INTO rooms (id,org_id,name,description,created_by,updated_at) VALUES ($1,$2,$3,$4,$5,now()) RETURNING to_jsonb(rooms)",
                id(),
                org,
                ctx.text("name"),
                ctx.text("description"),
                user
            )?))
        }
        "list" => Ok(json!(
            rows!(
                fetch_all,
                pool,
                "SELECT to_jsonb(r) FROM rooms r WHERE org_id=$1 ORDER BY created_at",
                org
            )?
            .into_iter()
            .map(row)
            .collect::<Vec<_>>()
        )),
        "delete" => {
            if !manager(membership.as_deref()) {
                return Err(Error::forbidden("방장 또는 부방장만 채팅방을 삭제할 수 있습니다."));
            }
            sqlx::query("DELETE FROM rooms WHERE id=$1").bind(key).execute(pool).await?;
            Ok(deleted())
        }
        _ => Err(Error::internal("unknown room management operation")),
    }
}

pub async fn contis(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let items = rows!(
        fetch_all,
        pool,
        "SELECT to_jsonb(c) FROM contis c JOIN conti_shares s ON s.conti_id=c.id WHERE s.room_id=$1 ORDER BY c.created_at DESC",
        key
    )?;
    let mut out = Vec::with_capacity(items.len());
    for item in items {
        out.push(crate::contis::shape(pool, row(item), false, true).await?);
    }
    Ok(json!(out))
}
