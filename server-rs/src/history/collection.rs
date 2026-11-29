use super::*;

pub async fn create(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let conti_id = ctx.text("contiId").filter(|s| !s.is_empty());
    if let Some(key) = conti_id
        && crate::contis::accessible(pool, key, user).await?.is_none()
    {
        return Err(Error::missing(crate::contis::MISSING));
    }
    let value = rows!(
        fetch_one,
        pool,
        "INSERT INTO history (id,user_id,conti_id,worship_date) VALUES ($1,$2,$3,$4) RETURNING to_jsonb(history)",
        id(),
        user,
        conti_id,
        date(ctx.text("worshipDate"))?
    )?;
    shape(ctx, row(value)).await
}

pub async fn list(ctx: &Context) -> Result {
    let pool = &ctx.app.pool;
    let user = &ctx.user.sub;
    let items = rows!(
        fetch_all,
        pool,
        "SELECT to_jsonb(h) FROM history h WHERE user_id=$1 ORDER BY created_at DESC",
        user
    )?;
    let mut out = Vec::with_capacity(items.len());
    for value in items {
        out.push(shape(ctx, row(value)).await?);
    }
    Ok(json!(out))
}

pub async fn shape(ctx: &Context, mut value: Value) -> Result {
    let pool = &ctx.app.pool;
    value["conti"] = match value["contiId"].as_str() {
        Some(key) => match crate::contis::accessible(pool, key, &ctx.user.sub).await? {
            Some(conti) => crate::contis::shape(pool, conti, false, false).await?,
            None => Value::Null,
        },
        None => Value::Null,
    };
    Ok(value)
}
