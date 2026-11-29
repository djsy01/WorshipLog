use super::*;

pub async fn handle(op: &str, ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let org_id = ctx.param("id");
    let user = &ctx.user.sub;
    let target = ctx.param("memberId");
    if op == "kick" {
        return kick(pool, org_id, user, target).await;
    }
    let owner = org(pool, org_id).await?["createdBy"] == user.as_str();
    if op == "leave" {
        if owner {
            return Err(Error::bad("팀장은 나갈 수 없습니다. 조직을 삭제하세요."));
        }
        let result = sqlx::query(
            "DELETE FROM org_members WHERE org_id=$1 AND user_id=$2 AND role <> 'leader'",
        )
        .bind(org_id)
        .bind(user)
        .execute(pool)
        .await?;
        if result.rows_affected() == 0 {
            return Err(Error::forbidden("조직에서 나갈 수 없습니다."));
        }
        return Ok(message("조직에서 나갔습니다."));
    }

    role_changes::change(op, ctx, owner).await
}

mod kick;
use kick::kick;

mod role_changes;
