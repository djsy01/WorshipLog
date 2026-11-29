use crate::{error::Result, routes::Context};
use serde_json::json;

pub async fn upload(mut ctx: Context) -> Result {
    let prefix = chrono::Utc::now().timestamp_millis().to_string();
    let url = crate::storage::save(&mut ctx, "community", &prefix, false).await?;
    Ok(json!({"url":url}))
}
