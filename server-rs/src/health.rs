use chrono::{SecondsFormat, Utc};
use serde_json::{Value, json};

pub fn check() -> Value {
    json!({"status": "ok", "timestamp": Utc::now().to_rfc3339_opts(SecondsFormat::Millis, true)})
}
