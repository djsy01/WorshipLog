use super::*;

pub async fn send(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let org_id = ctx.param("id");
    let user = &ctx.user.sub;
    let email = ctx.text("email").unwrap_or_default();
    if role(pool, org_id, user).await?.as_deref() != Some("leader") {
        return Err(Error::forbidden("팀장만 초대할 수 있습니다."));
    }
    let target: String = sqlx::query_scalar("SELECT id FROM users WHERE email=$1")
        .bind(email)
        .fetch_optional(pool)
        .await?
        .ok_or_else(|| Error::missing("등록되지 않은 이메일입니다."))?;
    if role(pool, org_id, &target).await?.is_some() {
        return Err(conflict("이미 팀 멤버입니다."));
    }
    let pending: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM org_invites WHERE org_id=$1 AND invitee_email=$2 AND status='pending' AND expires_at>now())")
        .bind(org_id).bind(email).fetch_one(pool).await?;
    if pending {
        return Err(conflict("이미 초대장을 보냈습니다."));
    }
    insert(pool, org_id, user, Some(email)).await?;
    let names = sqlx::query_as::<_, (String, String)>(
        "SELECT o.name,u.name FROM organizations o CROSS JOIN users u WHERE o.id=$1 AND u.id=$2",
    )
    .bind(org_id)
    .bind(user)
    .fetch_optional(pool)
    .await?;
    if let Some((team, inviter)) = names {
        let app = ctx.app.clone();
        let email = email.to_owned();
        tokio::spawn(async move {
            crate::mail::invite(&app, &email, &inviter, &team).await;
        });
    }
    Ok(message(&format!("{email}님께 초대장을 보냈습니다.")))
}

pub async fn list(ctx: &Context) -> Result {
    let invites = rows!(fetch_all,&ctx.app.pool,"SELECT to_jsonb(i) || jsonb_build_object(
      'org',jsonb_build_object('id',o.id,'name',o.name,'description',o.description),
      'creator',jsonb_build_object('id',u.id,'name',u.name))
      FROM org_invites i JOIN organizations o ON o.id=i.org_id JOIN users u ON i.created_by=u.id
      WHERE invitee_email=(SELECT email FROM users WHERE id=$1) AND status='pending' AND expires_at>now() ORDER BY i.created_at DESC",
      &ctx.user.sub)?;
    Ok(json!(invites.into_iter().map(row).collect::<Vec<_>>()))
}

mod respond;
pub use respond::respond;
