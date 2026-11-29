use super::*;

pub async fn ids(conn: &mut PgConnection, key: &str) -> Result<Vec<String>> {
    Ok(sqlx::query_scalar("SELECT id FROM conti_songs WHERE conti_id=$1 ORDER BY order_index")
        .bind(key)
        .fetch_all(conn)
        .await?)
}

pub async fn assign(conn: &mut PgConnection, ids: &[String], temporary: bool) -> Result<()> {
    for (i, key) in ids.iter().enumerate() {
        let i = i32::try_from(i).map_err(Error::internal)?;
        let order = if temporary { -i - 1 } else { i };
        sqlx::query("UPDATE conti_songs SET order_index=$1 WHERE id=$2")
            .bind(order)
            .bind(key)
            .execute(&mut *conn)
            .await?;
    }
    Ok(())
}

pub async fn reorder(conn: &mut PgConnection, key: &str, values: &Value) -> Result<()> {
    let existing = ids(conn, key).await?;
    let requested: Vec<_> = values
        .as_array()
        .into_iter()
        .flatten()
        .filter_map(Value::as_str)
        .map(ToOwned::to_owned)
        .collect();
    if existing.len() != requested.len() || existing.iter().any(|key| !requested.contains(key)) {
        return Err(Error::bad("콘티의 모든 곡을 한 번씩 지정해야 합니다."));
    }
    assign(conn, &requested, true).await?;
    assign(conn, &requested, false).await
}
