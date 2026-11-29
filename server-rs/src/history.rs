use crate::{
    db::{date, id, required, row, rows},
    error::{Error, Result, deleted},
    routes::Context,
};
use serde_json::{Value, json};

pub async fn handle(op: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let key = ctx.param("id");
    match op {
        "create" => collection::create(&ctx).await,
        "list" => collection::list(&ctx).await,
        "one" | "delete" => {
            let value = required(
                rows!(fetch_optional, pool, "SELECT to_jsonb(h) FROM history h WHERE id=$1", key)?
                    .map(row),
                "히스토리를 찾을 수 없습니다.",
            )?;
            if value["userId"] != user.as_str() {
                return Err(Error::forbidden(if op == "one" {
                    "접근 권한이 없습니다."
                } else {
                    "삭제 권한이 없습니다."
                }));
            }
            if op == "one" {
                return collection::shape(&ctx, value).await;
            }
            sqlx::query("DELETE FROM history WHERE id=$1").bind(key).execute(pool).await?;
            Ok(deleted())
        }
        _ => Err(Error::internal("unknown history operation")),
    }
}

mod collection;
