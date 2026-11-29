use super::*;
use crate::config::env_or;
use url::Url;

pub fn configured() -> anyhow::Result<Client> {
    let raw = env_or("REDIS_URL", "");
    if !raw.is_empty() {
        return Ok(Client::open(raw)?);
    }
    let scheme = if env_or("REDIS_TLS", "") == "true" { "rediss" } else { "redis" };
    let mut url = Url::parse(&format!(
        "{scheme}://{}:{}",
        env_or("REDIS_HOST", "localhost"),
        env_or("REDIS_PORT", "6379")
    ))?;
    let password = env_or("REDIS_PASSWORD", "");
    if !password.is_empty() {
        url.set_password(Some(&password))
            .map_err(|()| anyhow::anyhow!("REDIS_PASSWORD 설정을 확인해주세요."))?;
    }
    Ok(Client::open(url.as_str())?)
}
