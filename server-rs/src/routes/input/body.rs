use super::*;
use axum::body::Body;
use serde_json::json;

pub async fn parse(headers: &HeaderMap, body: Body) -> Result<(Value, Option<Body>)> {
    let kind = headers
        .get(header::CONTENT_TYPE)
        .and_then(|h| h.to_str().ok())
        .and_then(|s| s.split(';').next())
        .unwrap_or_default()
        .to_ascii_lowercase();
    if !matches!(kind.as_str(), "application/json" | "application/x-www-form-urlencoded") {
        return Ok((json!({}), Some(body)));
    }
    let bytes = encoding::read(headers, body).await?;
    if bytes.is_empty() {
        return Ok((json!({}), None));
    }
    if kind == "application/x-www-form-urlencoded" {
        return Ok((urlencoded(&bytes), None));
    }
    let value = serde_json::from_slice::<Value>(&bytes)
        .ok()
        .filter(|v| v.is_object() || v.is_array())
        .ok_or_else(|| Error::bad("요청 본문을 읽을 수 없습니다."))?;
    Ok((value, None))
}

mod form;
use form::urlencoded;

mod encoding;
