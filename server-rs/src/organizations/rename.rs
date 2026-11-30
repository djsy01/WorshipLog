use super::*;

pub(super) async fn organization(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let key = ctx.param("id");
    let updated = rows!(
        fetch_optional,
        pool,
        "UPDATE organizations o SET name=$2, description=coalesce($3, o.description), updated_at=now()
        WHERE o.id=$1 AND EXISTS (
            SELECT 1 FROM org_members m WHERE m.org_id=o.id AND m.user_id=$4 AND m.role=ANY($5)
        ) RETURNING to_jsonb(o)",
        key,
        ctx.text("name"),
        ctx.text("description"),
        &ctx.user.sub,
        &MANAGER_ROLES[..]
    )?;
    if let Some(updated) = updated {
        return details::detail(pool, row(updated)).await;
    }
    org(pool, key).await?;
    Err(Error::forbidden("방장 또는 부방장만 팀 이름을 변경할 수 있습니다."))
}
