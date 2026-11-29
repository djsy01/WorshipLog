use super::*;

pub async fn join(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let invite = required(
        rows!(
            fetch_optional,
            pool,
            "SELECT to_jsonb(i) || jsonb_build_object('expired',expires_at<now()) FROM org_invites i WHERE token=$1 AND status='link'",
            ctx.param("token")
        )?,
        "유효하지 않은 초대 링크입니다.",
    )?;
    if invite["expired"] == true {
        return Err(Error::bad("만료된 초대 링크입니다."));
    }
    let org_id = invite["org_id"].as_str().unwrap_or_default();
    if role(pool, org_id, user).await?.is_some() {
        return Err(conflict("이미 멤버입니다."));
    }
    add_member(pool, org_id, user).await?;
    details(pool, org_id).await
}

async fn add_member(pool: &PgPool, org: &str, user: &str) -> Result<()> {
    let result = sqlx::query("INSERT INTO org_members (id,org_id,user_id) VALUES ($1,$2,$3) ON CONFLICT (org_id,user_id) DO NOTHING")
        .bind(id()).bind(org).bind(user).execute(pool).await?;
    if result.rows_affected() == 0 {
        return Err(conflict("이미 멤버입니다."));
    }
    Ok(())
}
