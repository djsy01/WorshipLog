use crate::{
    db::{id, row, rows},
    error::{Error, Result, deleted},
    routes::Context,
};
use serde_json::{Value, json};
use sqlx::{PgConnection, PgPool};

mod details;
mod edit;
mod sheets;
mod write;
pub use details::{accessible, shape};

pub const MISSING: &str = "콘티를 찾을 수 없습니다.";

pub async fn handle(op: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let key = ctx.param("id");
    match op {
        "list" => {
            let rows = rows!(
                fetch_all,
                pool,
                "SELECT to_jsonb(c) FROM contis c WHERE created_by=$1 ORDER BY created_at DESC",
                user
            )?;
            let mut out = Vec::with_capacity(rows.len());
            for value in rows {
                out.push(shape(pool, row(value), true, true).await?);
            }
            Ok(json!(out))
        }
        "one" => details::one(pool, key, user).await,
        "create" | "update" | "delete" | "clone" | "share" | "unshare" => {
            write::handle(op, &ctx).await
        }
        "addSong" | "updateSong" | "deleteSong" | "reorder" => edit::handle(op, &ctx).await,
        "upload" | "removeSheet" => sheets::handle(op, ctx).await,
        _ => Err(Error::internal("unknown conti operation")),
    }
}

async fn owner(pool: &PgPool, key: &str, user: &str, denied: &'static str) -> Result<()> {
    let creator: String = sqlx::query_scalar("SELECT created_by FROM contis WHERE id=$1")
        .bind(key)
        .fetch_optional(pool)
        .await?
        .ok_or_else(|| Error::missing(MISSING))?;
    if creator == user { Ok(()) } else { Err(Error::forbidden(denied)) }
}
