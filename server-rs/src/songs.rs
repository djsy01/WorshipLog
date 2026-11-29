use crate::{
    db::{id, required, row, rows},
    error::{Error, Result, deleted},
    routes::Context,
};
use serde_json::{Value, json};

mod search;
mod sheet;

pub async fn handle(operation: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let song = ctx.param("id");
    if operation == "list" {
        let data = rows!(
            fetch_all,
            pool,
            "SELECT to_jsonb(s) FROM songs s WHERE is_public OR created_by=$1 ORDER BY title",
            user
        )?;
        return Ok(json!(
            data.into_iter()
                .map(row)
                .filter(|s| search::matches(s, ctx.query("search")))
                .collect::<Vec<_>>()
        ));
    }
    if operation == "create" {
        return write::create(&ctx).await;
    }
    if matches!(operation, "upload" | "removeSheet") {
        return sheet::replace(operation, ctx).await;
    }
    let value = required(
        rows!(fetch_optional, pool, "SELECT to_jsonb(s) FROM songs s WHERE id=$1", song)?.map(row),
        "찬양을 찾을 수 없습니다.",
    )?;
    let owner = value["createdBy"] == user.as_str();
    if operation == "one" {
        if !owner && value["isPublic"] != true {
            return Err(Error::forbidden("접근 권한이 없습니다."));
        }
        return Ok(value);
    }
    if !owner && ctx.user.role != "admin" {
        return Err(Error::forbidden(if operation == "update" {
            "수정 권한이 없습니다."
        } else {
            "삭제 권한이 없습니다."
        }));
    }
    if operation == "delete" {
        sqlx::query("DELETE FROM songs WHERE id=$1").bind(song).execute(pool).await?;
        return Ok(deleted());
    }
    write::update(&ctx, song, value).await
}

mod write;
