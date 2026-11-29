use super::*;
use crate::notifications;

pub async fn send(ctx: &Context, org: &str, value: &Value) -> Result<()> {
    let tokens: Vec<String> = sqlx::query_scalar("SELECT u.fcm_token FROM org_members m JOIN users u ON u.id=m.user_id WHERE m.org_id=$1 AND m.user_id<>$2 AND u.fcm_token IS NOT NULL AND u.fcm_token<>''")
        .bind(org).bind(&ctx.user.sub).fetch_all(&ctx.app.pool).await?;
    if tokens.is_empty() {
        return Ok(());
    }
    let room = room(ctx).await?;
    let room_id = ctx.param("id");
    let room_name = room["name"].as_str().unwrap_or_default();
    let name = value["user"]["name"].as_str().unwrap_or_default();
    let content: Vec<_> = ctx.text("content").unwrap_or_default().encode_utf16().take(80).collect();
    let text = format!("{name}: {}", String::from_utf16_lossy(&content));
    let data = json!({"roomId":room_id,"roomName":room_name,"orgId":org});
    let title = format!("#{room_name}");
    let client = ctx.app.client.clone();
    tokio::spawn(async move {
        notifications::send(client, tokens, title, text, data).await;
    });
    Ok(())
}
