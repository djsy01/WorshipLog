use super::*;

pub async fn kick(pool: &PgPool, org_id: &str, user: &str, target: &str) -> Result {
    if user == target {
        return Err(Error::bad("자기 자신을 추방할 수 없습니다."));
    }
    let actor = role(pool, org_id, user)
        .await?
        .filter(|role| manager(Some(role)))
        .ok_or_else(|| Error::forbidden("방장 또는 부방장만 추방할 수 있습니다."))?;
    let target_role =
        role(pool, org_id, target).await?.ok_or_else(|| Error::missing("해당 멤버가 없습니다."))?;
    if actor == "sub_leader" && target_role != "member" {
        return Err(Error::forbidden("부방장은 일반 멤버만 추방할 수 있습니다."));
    }
    if target_role == "leader" {
        return Err(Error::forbidden("방장은 추방할 수 없습니다."));
    }
    let result = sqlx::query("DELETE FROM org_members WHERE org_id=$1 AND user_id=$2 AND role=$3 AND EXISTS (SELECT 1 FROM org_members WHERE org_id=$1 AND user_id=$4 AND role=$5)")
        .bind(org_id).bind(target).bind(target_role).bind(user).bind(actor).execute(pool).await?;
    if result.rows_affected() == 0 {
        return Err(Error::forbidden("추방 권한이 변경되었습니다."));
    }
    Ok(message("추방되었습니다."))
}
