use super::*;
use jsonwebtoken::{Algorithm, EncodingKey, Header, encode};

pub async fn access_token(
    client: &reqwest::Client,
    email: &str,
    pem: &str,
) -> anyhow::Result<String> {
    let url = "https://oauth2.googleapis.com/token";
    let now = chrono::Utc::now().timestamp();
    let claims = json!({"iss":email,"scope":"https://www.googleapis.com/auth/firebase.messaging","aud":url,"iat":now,"exp":now+3600});
    let assertion = encode(
        &Header::new(Algorithm::RS256),
        &claims,
        &EncodingKey::from_rsa_pem(pem.as_bytes())?,
    )?;
    let token: Value = client
        .post(url)
        .form(&[
            ("grant_type", "urn:ietf:params:oauth:grant-type:jwt-bearer"),
            ("assertion", assertion.as_str()),
        ])
        .send()
        .await?
        .error_for_status()?
        .json()
        .await?;
    token["access_token"]
        .as_str()
        .map(ToOwned::to_owned)
        .ok_or_else(|| anyhow::anyhow!("access_token 필드가 없습니다."))
}
