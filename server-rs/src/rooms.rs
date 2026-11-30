use crate::{
    db::{id, required, row, rows},
    error::{Error, Result, deleted},
    organizations::{manager, role},
    routes::Context,
};
use serde_json::{Value, json};

mod messages;
mod rename;
mod stream;
pub use stream::connect;

const MISSING: &str = "채팅방을 찾을 수 없습니다.";

async fn room(ctx: &Context) -> Result {
    required(
        rows!(
            fetch_optional,
            &ctx.app.pool,
            "SELECT to_jsonb(r) FROM rooms r WHERE id=$1",
            ctx.param("id")
        )?
        .map(row),
        MISSING,
    )
}

async fn member(ctx: &Context, org: &str) -> Result<()> {
    if role(&ctx.app.pool, org, &ctx.user.sub).await?.is_none() {
        Err(Error::forbidden("조직 멤버가 아닙니다."))
    } else {
        Ok(())
    }
}

pub async fn handle(op: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    if op == "deleteMessage" {
        return messages::remove(&ctx).await;
    }
    if op == "rename" {
        return rename::room(&ctx).await;
    }
    let org = match op {
        "create" => ctx.text("orgId").unwrap_or_default().to_owned(),
        "list" => ctx.query("orgId").to_owned(),
        _ => room(&ctx).await?["orgId"].as_str().unwrap_or_default().to_owned(),
    };
    let membership = role(pool, &org, &ctx.user.sub).await?;
    if membership.is_none() && op != "delete" {
        return Err(Error::forbidden("조직 멤버가 아닙니다."));
    }
    match op {
        "create" | "list" | "delete" => catalog::rooms(op, &ctx, org, membership).await,
        "messages" => messages::list(&ctx, &org).await,
        "message" => messages::create(&ctx, &org).await,
        "contis" => catalog::contis(&ctx).await,
        _ => Err(Error::internal("unknown rooms operation")),
    }
}

mod catalog;
