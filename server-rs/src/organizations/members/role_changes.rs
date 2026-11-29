use super::*;

pub async fn change(op: &str, ctx: &Context, owner: bool) -> Result {
    let pool = &ctx.app.pool;
    let org_id = ctx.param("id");
    let user = &ctx.user.sub;
    let target = ctx.param("memberId");
    let transfer = op == "transfer";
    if !owner {
        return Err(Error::forbidden(if transfer {
            "팀장만 방장을 이전할 수 있습니다."
        } else {
            "팀장만 부방장을 설정할 수 있습니다."
        }));
    }
    if target == user {
        return Err(Error::bad(if transfer {
            "자기 자신에게 이전할 수 없습니다."
        } else {
            "자기 자신에게 설정할 수 없습니다."
        }));
    }
    let target_role =
        role(pool, org_id, target).await?.ok_or_else(|| Error::missing("해당 멤버가 없습니다."))?;
    if transfer {
        let mut tx = pool.begin().await?;
        let result = sqlx::query(
            "UPDATE organizations SET created_by=$1,updated_at=now() WHERE id=$2 AND created_by=$3",
        )
        .bind(target)
        .bind(org_id)
        .bind(user)
        .execute(&mut *tx)
        .await?;
        if result.rows_affected() == 0 {
            return Err(Error::internal("organization owner changed"));
        }
        let result = sqlx::query("UPDATE org_members SET role=CASE WHEN user_id=$1 THEN 'leader' ELSE 'member' END WHERE org_id=$2 AND user_id IN ($1,$3)")
            .bind(target).bind(org_id).bind(user).execute(&mut *tx).await?;
        if result.rows_affected() != 2 {
            return Err(Error::internal("organization members changed"));
        }
        tx.commit().await?;
    } else {
        if target_role == "leader" {
            return Err(Error::bad("방장의 역할은 변경할 수 없습니다."));
        }
        let new_role = if ctx.body["isSubLeader"] == true { "sub_leader" } else { "member" };
        let result = sqlx::query("UPDATE org_members SET role=$1 WHERE org_id=$2 AND user_id=$3 AND role <> 'leader' AND EXISTS (SELECT 1 FROM organizations WHERE id=$2 AND created_by=$4)")
            .bind(new_role).bind(org_id).bind(target).bind(user).execute(pool).await?;
        if result.rows_affected() == 0 {
            return Err(Error::forbidden("변경 권한이 없습니다."));
        }
    }
    details(pool, org_id).await
}
