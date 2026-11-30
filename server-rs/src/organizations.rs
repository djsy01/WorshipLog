use crate::{
    db::{id, required, row, rows},
    error::{Error, Result, deleted, message},
    routes::Context,
};
use serde_json::{Value, json};
use sqlx::PgPool;

mod details;
mod invites;
mod members;
mod rename;
pub use details::{details, org};

pub async fn role(pool: &PgPool, org: &str, user: &str) -> Result<Option<String>> {
    Ok(sqlx::query_scalar("SELECT role FROM org_members WHERE org_id=$1 AND user_id=$2")
        .bind(org)
        .bind(user)
        .fetch_optional(pool)
        .await?)
}

pub const MANAGER_ROLES: [&str; 2] = ["leader", "sub_leader"];

pub fn manager(role: Option<&str>) -> bool {
    role.is_some_and(|role| MANAGER_ROLES.contains(&role))
}

pub async fn handle(op: &str, ctx: Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let org_id = ctx.param("id");
    match op {
        "create" => details::create(&ctx).await,
        "list" => details::list(pool, user).await,
        "rename" => rename::organization(&ctx).await,
        "one" => {
            let value = details(pool, org_id).await?;
            if role(pool, org_id, user).await?.is_none() {
                return Err(Error::forbidden("조직 멤버가 아닙니다."));
            }
            Ok(value)
        }
        "delete" => {
            if org(pool, org_id).await?["createdBy"] != user.as_str() {
                return Err(Error::forbidden("팀장만 삭제할 수 있습니다."));
            }
            let result = sqlx::query("DELETE FROM organizations WHERE id=$1 AND created_by=$2")
                .bind(org_id)
                .bind(user)
                .execute(pool)
                .await?;
            if result.rows_affected() == 0 {
                return Err(Error::internal("organization owner changed"));
            }
            Ok(deleted())
        }
        "leave" | "kick" | "sub" | "transfer" => members::handle(op, &ctx).await,
        _ => invites::handle(op, &ctx).await,
    }
}
