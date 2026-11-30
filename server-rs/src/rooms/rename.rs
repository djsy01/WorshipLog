use super::*;
use crate::organizations::MANAGER_ROLES;

pub(super) async fn room(ctx: &Context) -> Result {
    let updated = rows!(
        fetch_optional,
        &ctx.app.pool,
        "UPDATE rooms r SET name=$2, description=coalesce($3, r.description), updated_at=now()
        WHERE r.id=$1 AND EXISTS (
            SELECT 1 FROM org_members m WHERE m.org_id=r.org_id AND m.user_id=$4 AND m.role=ANY($5)
        ) RETURNING to_jsonb(r)",
        ctx.param("id"),
        ctx.text("name"),
        ctx.text("description"),
        &ctx.user.sub,
        &MANAGER_ROLES[..]
    )?;
    if let Some(updated) = updated {
        return Ok(row(updated));
    }
    super::room(ctx).await?;
    Err(Error::forbidden("방장 또는 부방장만 채팅방 이름을 변경할 수 있습니다."))
}
