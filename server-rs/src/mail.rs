use crate::{config::env_or, http::App};
use serde_json::json;

fn escape(value: &str) -> String {
    value
        .replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
        .replace('"', "&quot;")
        .replace('\'', "&#39;")
}

fn origin(app: &App) -> &str {
    app.config
        .origins
        .split(',')
        .next()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or("http://localhost:3001")
}

async fn send(app: &App, to: &str, subject: &str, html: String) -> bool {
    let response = app.client.post("https://api.resend.com/emails")
        .bearer_auth(env_or("RESEND_API_KEY", ""))
        .json(&json!({"from": "WorshipLog <noreply@inho.pe.kr>", "to": to, "subject": subject, "html": html}))
        .send().await.and_then(reqwest::Response::error_for_status);
    match response {
        Ok(_) => true,
        Err(error) => {
            tracing::warn!(cause = %error.without_url(), "이메일을 발송하지 못했습니다.");
            false
        }
    }
}

pub async fn verify(app: &App, to: &str, name: &str, token: &str) -> bool {
    let url = escape(&format!("{}/verify-email/confirm?token={token}", origin(app)));
    let html = format!(include_str!("mail/verify.html"), name = escape(name), url = url);
    send(app, to, "[WorshipLog] 이메일 인증을 완료해주세요", html).await
}

pub async fn invite(app: &App, to: &str, inviter: &str, team: &str) {
    let url = escape(&format!("{}/dashboard/team", origin(app)));
    let html = format!(
        include_str!("mail/invite.html"),
        inviter = escape(inviter),
        team = escape(team),
        url = url
    );
    send(app, to, &format!("[WorshipLog] {inviter}님이 \"{team}\" 팀에 초대했습니다"), html).await;
}
