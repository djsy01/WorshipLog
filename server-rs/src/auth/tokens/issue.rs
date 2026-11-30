use super::*;
use jsonwebtoken::{EncodingKey, Header, encode};
use sha2::{Digest, Sha256};

#[cfg(test)]
mod tests;

pub fn issue(app: &App, user: &Value) -> Result<(String, String)> {
    let now = chrono::Utc::now().timestamp() as u64;
    let mut claims = json!({"sub": user["id"], "email": user["email"], "role": user["role"], "iat": now, "exp": now + app.config.access_seconds});
    let sign = |payload: &Value, secret: &str| {
        let key = EncodingKey::from_secret(secret.as_bytes()).map_err(Error::internal)?;
        encode(&Header::default(), payload, &key).map_err(Error::internal)
    };
    let access = sign(&claims, &app.config.access)?;
    claims["exp"] = json!(now + app.config.refresh_seconds);
    claims["jti"] = json!(id());
    let refresh = sign(&claims, &app.config.refresh)?;
    Ok((access, refresh))
}

pub fn digest(token: &str) -> String {
    hex::encode(Sha256::digest(token))
}
