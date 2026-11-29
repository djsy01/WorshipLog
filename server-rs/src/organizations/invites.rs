use super::*;
use axum::http::StatusCode;
mod email;

pub async fn handle(op: &str, ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let org_id = ctx.param("id");
    match op {
        "invite" => {
            org(pool, org_id).await?;
            if role(pool, org_id, user).await?.as_deref() != Some("leader") {
                return Err(Error::forbidden("팀장만 초대 링크를 생성할 수 있습니다."));
            }
            let invite = insert(pool, org_id, user, None).await?;
            Ok(json!({"token":invite["token"],"expiresAt":invite["expiresAt"]}))
        }
        "join" => link::join(ctx).await,
        "inviteEmail" => email::send(ctx).await,
        "invites" => email::list(ctx).await,
        "accept" | "reject" => email::respond(ctx, op == "accept").await,
        _ => Err(Error::internal("unknown invitation operation")),
    }
}

fn conflict(reason: &'static str) -> Error {
    Error::new(StatusCode::CONFLICT, reason)
}

async fn insert(pool: &PgPool, org: &str, user: &str, email: Option<&str>) -> Result {
    let token = hex::encode(rand::random::<[u8; 20]>());
    let (status, days) = if email.is_some() { ("pending", 7_i32) } else { ("link", 1_i32) };
    Ok(row(rows!(
        fetch_one,
        pool,
        "INSERT INTO org_invites (id,org_id,token,created_by,expires_at,invitee_email,status) VALUES ($1,$2,$3,$4,now() + $5::int * interval '1 day',$6,$7) RETURNING to_jsonb(org_invites)",
        id(),
        org,
        token,
        user,
        days,
        email,
        status
    )?))
}

mod link;
