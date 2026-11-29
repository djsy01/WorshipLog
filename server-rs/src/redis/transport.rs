use super::*;

pub fn client() -> Option<Client> {
    match configured() {
        Ok(client) => Some(client),
        Err(_) => {
            tracing::warn!("Redis 연결 설정이 올바르지 않습니다.");
            None
        }
    }
}

pub async fn connect(client: &Option<Client>) -> Result<redis::aio::MultiplexedConnection> {
    let client = client.as_ref().ok_or_else(|| Error::internal("Redis is unavailable"))?;
    tokio::time::timeout(
        std::time::Duration::from_secs(10),
        client.get_multiplexed_async_connection(),
    )
    .await
    .map_err(|_| Error::internal("Redis connection timed out"))?
    .map_err(failure)
}
