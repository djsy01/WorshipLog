use crate::error::{Error, Result};
use redis::{AsyncCommands, Client};

fn failure(error: redis::RedisError) -> Error {
    Error::internal(format_args!("Redis operation failed ({:?})", error.kind()))
}

pub async fn get(client: &Option<Client>, key: &str) -> Result<Option<String>> {
    let mut connection = connect(client).await?;
    connection.get(key).await.map_err(failure)
}

pub async fn set(client: &Option<Client>, key: &str, value: &str, ttl: u64) -> Result<()> {
    let mut connection = connect(client).await?;
    connection.set_ex(key, value, ttl).await.map_err(failure)
}

pub async fn del(client: &Option<Client>, key: &str) -> Result<()> {
    let mut connection = connect(client).await?;
    connection.del(key).await.map_err(failure)
}

pub async fn replace(
    client: &Option<Client>,
    key: &str,
    current: &str,
    next: &str,
    ttl: u64,
) -> Result<bool> {
    let mut connection = connect(client).await?;
    let script = redis::Script::new(
        "if redis.call('GET', KEYS[1]) ~= ARGV[1] then return 0 end return redis.call('SET', KEYS[1], ARGV[2], 'EX', ARGV[3]) and 1",
    );
    script
        .key(key)
        .arg(current)
        .arg(next)
        .arg(ttl)
        .invoke_async(&mut connection)
        .await
        .map(|result: i64| result == 1)
        .map_err(failure)
}

mod transport;
pub use transport::client;
use transport::connect;

mod connection;
use connection::configured;
