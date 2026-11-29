use super::*;
use crate::http::App;
use axum::response::Response;
use tokio::sync::broadcast;

pub fn publish(app: &App, room: &str, org: &str, value: &Value) {
    match app.streams.lock() {
        Ok(mut streams) => {
            streams.retain(|_, s| s.receiver_count() > 0);
            for key in [format!("room:{room}"), format!("org:{org}")] {
                if let Some(sender) = streams.get(&key) {
                    let _ = sender.send(value.clone());
                }
            }
        }
        Err(error) => tracing::warn!(cause = %error,"채팅 스트림을 발행하지 못했습니다."),
    }
}

pub async fn connect(ctx: Context) -> Result<Response> {
    let key = ctx.param("id");
    let (org, channel) = if key.is_empty() {
        let org = ctx.query("orgId").to_owned();
        (org.clone(), format!("org:{org}"))
    } else {
        (room(&ctx).await?["orgId"].as_str().unwrap_or_default().to_owned(), format!("room:{key}"))
    };
    member(&ctx, &org).await?;
    let rx = ctx
        .app
        .streams
        .lock()
        .map_err(|_| Error::internal("chat stream lock poisoned"))?
        .entry(channel)
        .or_insert_with(|| broadcast::channel(256).0)
        .subscribe();
    Ok(events::response(ctx, org, rx))
}

mod events;
