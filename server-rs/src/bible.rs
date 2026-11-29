use crate::{
    db::{id, row, rows},
    error::{Error, Result},
    routes::Context,
};
use rand::seq::IndexedRandom;
use serde_json::json;
pub async fn handle(op: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    match op {
        "random" => random(&ctx),
        "search" => lookup::search(&ctx),
        "today" => today::get(&ctx).await,
        "list" => Ok(json!(
            rows!(
                fetch_all,
                pool,
                "SELECT to_jsonb(m) FROM meditations m WHERE user_id=$1 ORDER BY created_at DESC",
                user
            )?
            .into_iter()
            .map(row)
            .collect::<Vec<_>>()
        )),
        "note" => {
            let result = sqlx::query("UPDATE meditations SET note=$1 WHERE id=$2 AND user_id=$3")
                .bind(ctx.text("note"))
                .bind(ctx.param("id"))
                .bind(user)
                .execute(pool)
                .await?;
            Ok(json!({"count":result.rows_affected()}))
        }
        _ => Err(Error::internal("unknown Bible operation")),
    }
}

mod lookup;
mod today;

fn random(ctx: &Context) -> Result {
    ctx.app
        .verses
        .choose(&mut rand::rng())
        .cloned()
        .ok_or_else(|| Error::internal("Bible data is empty"))
}
