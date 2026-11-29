use crate::error::{Error, Result};
use anyhow::Context;
use serde_json::Value;
use sqlx::{PgPool, postgres::PgPoolOptions};
use uuid::Uuid;

pub fn connect(database: &str) -> anyhow::Result<PgPool> {
    PgPoolOptions::new()
        .max_connections(8)
        .connect_lazy(database)
        .context("DATABASE_URL 형식이 올바르지 않습니다.")
}

pub fn id() -> String {
    Uuid::new_v4().to_string()
}

pub fn required(value: Option<Value>, message: &'static str) -> Result {
    value.ok_or_else(|| Error::missing(message))
}

macro_rules! rows {
    ($mode:ident, $conn:expr, $sql:expr $(, $arg:expr)* $(,)?) => {
        sqlx::query_scalar::<_, serde_json::Value>($sql)$(.bind($arg))*.$mode($conn).await
    };
}
pub(crate) use rows;

pub fn integer(value: &Value) -> Option<i64> {
    value.as_i64().or_else(|| value.as_f64().map(|n| n as i64))
}

pub fn attachment(value: &Value) -> Value {
    if value
        .as_str()
        .and_then(|s| url::Url::parse(s).ok())
        .is_some_and(|u| matches!(u.scheme(), "http" | "https"))
    {
        value.clone()
    } else {
        Value::Null
    }
}

mod date;
pub use date::{date, is_iso};

mod wire;
pub use wire::row;
