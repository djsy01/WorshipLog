use super::*;

pub async fn respond(ctx: &Context, accept: bool) -> Result {
    let pool = &ctx.app.pool;
    let invite_id = ctx.param("inviteId");
    let user = &ctx.user.sub;
    let invite = required(
        rows!(
            fetch_optional,
            pool,
            "SELECT to_jsonb(i) || jsonb_build_object('expired',expires_at<now()) FROM org_invites i WHERE id=$1 AND invitee_email=(SELECT email FROM users WHERE id=$2)",
            invite_id,
            user
        )?,
        "초대장을 찾을 수 없습니다.",
    )?;
    if invite["status"] != "pending" {
        return Err(Error::bad("이미 처리된 초대입니다."));
    }
    if invite["expired"] == true {
        return Err(Error::bad("만료된 초대입니다."));
    }
    let org = invite["org_id"].as_str().unwrap_or_default();
    let mut tx = pool.begin().await?;
    let result = sqlx::query("UPDATE org_invites SET status=$1,used_at=now() WHERE id=$2 AND status='pending' AND expires_at>=now()")
        .bind(if accept {"accepted"} else {"rejected"}).bind(invite_id).execute(&mut *tx).await?;
    if result.rows_affected() == 0 {
        return Err(Error::bad("이미 처리되었거나 만료된 초대입니다."));
    }
    if accept {
        sqlx::query("INSERT INTO org_members (id,org_id,user_id) VALUES ($1,$2,$3) ON CONFLICT (org_id,user_id) DO NOTHING")
            .bind(id()).bind(org).bind(user).execute(&mut *tx).await?;
    }
    tx.commit().await?;
    if accept { details(pool, org).await } else { Ok(message("초대를 거절했습니다.")) }
}
