use super::*;
use crate::http::App;
use jsonwebtoken::{Algorithm, DecodingKey, Validation, decode};
use serde::Deserialize;
use serde_json::json;

#[derive(Deserialize, Default)]
pub struct User {
    pub sub: String,
    pub exp: u64,
    #[serde(skip)]
    pub role: String,
    #[serde(skip)]
    refresh: String,
}

pub fn bearer(text: &str) -> Option<&str> {
    let mut fields = text.split_whitespace();
    fields.next().filter(|s| s.eq_ignore_ascii_case("bearer"))?;
    fields.next()
}

pub async fn authenticate(app: &App, token: Option<&str>, refresh: bool) -> Result<User> {
    let token = token.ok_or_else(Error::unauthorized)?;
    let secret = if refresh { &app.config.refresh } else { &app.config.access };
    let mut validation = Validation::new(Algorithm::HS256);
    validation.leeway = 0;
    validation.validate_aud = false;
    validation.validate_nbf = true;
    let key = DecodingKey::from_secret(secret.as_bytes()).map_err(Error::internal)?;
    let mut user =
        decode::<User>(token, &key, &validation).map_err(|_| Error::unauthorized())?.claims;
    if user.sub.is_empty()
        || user.exp > 9_007_199_254_740_991
        || user.exp <= chrono::Utc::now().timestamp() as u64
    {
        return Err(Error::unauthorized());
    }
    if refresh {
        user.refresh = token.to_owned();
    } else {
        user.role = sqlx::query_scalar("SELECT role FROM users WHERE id=$1")
            .bind(&user.sub)
            .fetch_optional(&app.pool)
            .await?
            .ok_or_else(Error::unauthorized)?;
    }
    Ok(user)
}

#[path = "tokens/session.rs"]
mod session;
pub use session::{refresh, session};

mod issue;
use issue::{digest, issue};
