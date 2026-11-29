use super::*;

pub async fn song(conn: &mut PgConnection, key: &str, stable: bool) -> Result {
    let value = rows!(
        fetch_one,
        &mut *conn,
        "SELECT to_jsonb(cs) || jsonb_build_object('song',to_jsonb(s)) FROM conti_songs cs JOIN songs s ON cs.song_id=s.id WHERE cs.id=$1",
        key
    )?;
    song_shape(conn, value, true, stable).await
}

pub async fn song_shape(
    conn: &mut PgConnection,
    value: Value,
    includes_sheets: bool,
    stable: bool,
) -> Result {
    let mut value = row(value);
    value["song"] = row(value["song"].take());
    if includes_sheets {
        let order = if stable { "order_index,id" } else { "order_index" };
        let sql = format!(
            "SELECT to_jsonb(s) FROM conti_song_sheets s WHERE conti_song_id=$1 ORDER BY {order}"
        );
        let sheets = rows!(fetch_all, conn, &sql, value["id"].as_str())?;
        value["sheets"] = json!(sheets.into_iter().map(row).collect::<Vec<_>>());
    }
    Ok(value)
}
