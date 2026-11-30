use super::*;

pub async fn org(pool: &PgPool, key: &str) -> Result {
    required(
        rows!(fetch_optional, pool, "SELECT to_jsonb(o) FROM organizations o WHERE id=$1", key)?
            .map(row),
        "조직을 찾을 수 없습니다.",
    )
}

pub async fn details(pool: &PgPool, key: &str) -> Result {
    detail(pool, org(pool, key).await?).await
}

pub async fn list(pool: &PgPool, user: &str) -> Result {
    let organizations = rows!(
        fetch_all,
        pool,
        "SELECT to_jsonb(o) FROM organizations o JOIN org_members m ON o.id=m.org_id WHERE m.user_id=$1 ORDER BY o.created_at DESC",
        user
    )?;
    let mut out = Vec::with_capacity(organizations.len());
    for org in organizations {
        out.push(detail(pool, row(org)).await?);
    }
    Ok(json!(out))
}

mod related;
pub(super) use related::detail;

pub async fn create(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let key = id();
    let mut tx = pool.begin().await?;
    sqlx::query("INSERT INTO organizations (id,name,description,created_by,updated_at) VALUES ($1,$2,$3,$4,now())")
                .bind(&key).bind(ctx.text("name")).bind(ctx.text("description")).bind(user).execute(&mut *tx).await?;
    sqlx::query("INSERT INTO org_members (id,org_id,user_id,role) VALUES ($1,$2,$3,'leader')")
        .bind(id())
        .bind(&key)
        .bind(user)
        .execute(&mut *tx)
        .await?;
    tx.commit().await?;
    details(pool, &key).await
}
