use super::*;
mod push;
const USER: &str = "jsonb_build_object('id',u.id,'name',u.name)";

async fn read(ctx: &Context) -> Result<()> {
    sqlx::query("INSERT INTO room_reads (room_id,user_id) VALUES ($1,$2) ON CONFLICT (room_id,user_id) DO UPDATE SET last_read_at=now()")
        .bind(ctx.param("id")).bind(&ctx.user.sub).execute(&ctx.app.pool).await?;
    Ok(())
}

pub async fn list(ctx: &Context, org: &str) -> Result {
    read(ctx).await?;
    let sql = format!("SELECT to_jsonb(m) || jsonb_build_object('user',{USER},'unread_count',
        greatest(0,(SELECT count(*) FROM org_members WHERE org_id=$2)-(SELECT count(*) FROM room_reads r WHERE r.room_id=$1 AND r.last_read_at>=m.created_at)))
        FROM messages m JOIN users u ON m.user_id=u.id WHERE m.room_id=$1 ORDER BY m.created_at");
    let messages = rows!(fetch_all, &ctx.app.pool, &sql, ctx.param("id"), org)?;
    Ok(json!(
        messages
            .into_iter()
            .map(|m| {
                let mut value = row(m);
                value["fileUrl"] = crate::db::attachment(&value["fileUrl"]);
                value
            })
            .collect::<Vec<_>>()
    ))
}

pub async fn create(ctx: &Context, org: &str) -> Result {
    let key = ctx.param("id");
    let sql = format!("WITH m AS (INSERT INTO messages (id,room_id,user_id,content,file_url) VALUES ($1,$2,$3,$4,$5) RETURNING *)
        SELECT to_jsonb(m) || jsonb_build_object('user',{USER}) FROM m JOIN users u ON m.user_id=u.id");
    let value = row(rows!(
        fetch_one,
        &ctx.app.pool,
        &sql,
        id(),
        key,
        &ctx.user.sub,
        ctx.text("content"),
        ctx.text("fileUrl")
    )?);
    read(ctx).await?;
    stream::publish(&ctx.app, key, org, &value);
    push::send(ctx, org, &value).await?;
    Ok(value)
}

mod remove;
pub use remove::remove;
