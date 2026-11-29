use super::*;

pub async fn detail(pool: &PgPool, mut org: Value) -> Result {
    let key = org["id"].as_str().unwrap_or_default();
    let members = rows!(
        fetch_all,
        pool,
        "SELECT to_jsonb(m) || jsonb_build_object('user',jsonb_build_object('id',u.id,'name',u.name,'email',u.email)) FROM org_members m JOIN users u ON u.id=m.user_id WHERE org_id=$1 ORDER BY m.joined_at, m.ctid",
        key
    )?;
    let rooms = rows!(
        fetch_all,
        pool,
        "SELECT jsonb_build_object('id',r.id,'name',r.name,'description',r.description,'created_at',r.created_at,'message_count',(SELECT count(*) FROM messages WHERE room_id=r.id)) FROM rooms r WHERE org_id=$1 ORDER BY r.created_at",
        key
    )?;
    org["members"] = json!(members.into_iter().map(row).collect::<Vec<_>>());
    org["rooms"] = json!(
        rooms
            .into_iter()
            .map(|mut room| {
                if let Some(fields) = room.as_object_mut()
                    && let Some(count) = fields.shift_remove("message_count")
                {
                    let mut result = row(room);
                    result["_count"] = json!({"messages":count});
                    return result;
                }
                row(room)
            })
            .collect::<Vec<_>>()
    );
    Ok(org)
}
