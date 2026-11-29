use super::*;

const ACCESS: &str = "c.created_by=$2 OR EXISTS(SELECT 1 FROM conti_shares s JOIN rooms r ON s.room_id=r.id JOIN org_members m ON m.org_id=r.org_id WHERE s.conti_id=c.id AND m.user_id=$2)";

pub async fn accessible(pool: &PgPool, key: &str, user: &str) -> Result<Option<Value>> {
    let sql = format!("SELECT to_jsonb(c) FROM contis c WHERE id=$1 AND ({ACCESS})");
    Ok(rows!(fetch_optional, pool, &sql, key, user)?.map(row))
}

pub async fn one(pool: &PgPool, key: &str, user: &str) -> Result {
    if let Some(value) = accessible(pool, key, user).await? {
        return shape(pool, value, true, true).await;
    }
    let found: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM contis WHERE id=$1)")
        .bind(key)
        .fetch_one(pool)
        .await?;
    if found {
        Err(Error::forbidden("접근 권한이 없습니다."))
    } else {
        Err(Error::missing(MISSING))
    }
}

mod songs;
pub use songs::song;
use songs::song_shape;

mod expanded;
pub use expanded::shape;
