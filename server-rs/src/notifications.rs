use crate::config::env_or;

use serde_json::{Value, json};

pub async fn send(
    client: reqwest::Client,
    tokens: Vec<String>,
    title: String,
    body: String,
    data: Value,
) {
    let project = env_or("FIREBASE_PROJECT_ID", "");
    let email = env_or("FIREBASE_CLIENT_EMAIL", "");
    let key = env_or("FIREBASE_PRIVATE_KEY", "").replace("\\n", "\n");
    if project.is_empty() || email.is_empty() || key.is_empty() {
        return;
    }
    let token = match access_token(&client, &email, &key).await {
        Ok(token) => token,
        Err(error) => {
            tracing::warn!(cause = %error,"Firebase 인증에 실패했습니다.");
            return;
        }
    };
    let url = format!("https://fcm.googleapis.com/v1/projects/{project}/messages:send");
    for (index, receiver) in tokens.into_iter().enumerate() {
        let value = json!({"message":{
            "token":receiver,"notification":{"title":title,"body":body},"data":data,
            "android":{"priority":"high","notification":{"sound":"default"}},
            "apns":{"payload":{"aps":{"sound":"default","badge":1}}}
        }});
        if let Err(error) = client
            .post(&url)
            .bearer_auth(&token)
            .json(&value)
            .send()
            .await
            .and_then(reqwest::Response::error_for_status)
        {
            tracing::warn!(recipient_index = index,cause = %error.without_url(),"푸시 알림 전송에 실패했습니다.");
        }
    }
}

mod oauth;
use oauth::access_token;
