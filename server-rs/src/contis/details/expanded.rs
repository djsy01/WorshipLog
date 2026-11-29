use super::*;

pub async fn shape(
    pool: &PgPool,
    mut value: Value,
    includes_sheets: bool,
    includes_creator: bool,
) -> Result {
    let mut conn = pool.acquire().await?;
    let key = value["id"].as_str().unwrap_or_default();
    let songs = rows!(
        fetch_all,
        &mut *conn,
        "SELECT to_jsonb(cs) || jsonb_build_object('song',to_jsonb(s)) FROM conti_songs cs JOIN songs s ON s.id=cs.song_id WHERE cs.conti_id=$1 ORDER BY cs.order_index",
        key
    )?;
    let mut out = Vec::with_capacity(songs.len());
    for song in songs {
        out.push(song_shape(&mut conn, song, includes_sheets, false).await?);
    }
    if includes_creator {
        let creator = rows!(
            fetch_one,
            &mut *conn,
            "SELECT jsonb_build_object('id',id,'name',name) FROM users WHERE id=$1",
            value["createdBy"].as_str()
        )?;
        let shares = rows!(
            fetch_all,
            &mut *conn,
            "SELECT jsonb_build_object('roomId',room_id) FROM conti_shares WHERE conti_id=$1",
            key
        )?;
        value["creator"] = creator;
        value["shares"] = json!(shares);
    }
    value["songs"] = json!(out);
    Ok(value)
}
