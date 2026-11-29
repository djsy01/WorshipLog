use axum::http::StatusCode;
use serde_json::{Value, json};

pub struct Error(StatusCode, Value, Option<&'static str>);
pub type Result<T = Value> = std::result::Result<T, Error>;

impl Error {
    pub fn new(status: StatusCode, message: impl Into<Value>) -> Self {
        Self(status, message.into(), status.canonical_reason())
    }
    pub fn bare(status: StatusCode, message: impl Into<Value>) -> Self {
        Self(status, message.into(), None)
    }
    pub fn bad(message: impl Into<Value>) -> Self {
        Self::new(StatusCode::BAD_REQUEST, message)
    }
    pub fn forbidden(message: &'static str) -> Self {
        Self::new(StatusCode::FORBIDDEN, message)
    }
    pub fn missing(message: &'static str) -> Self {
        Self::new(StatusCode::NOT_FOUND, message)
    }
    pub fn unauthorized() -> Self {
        Self::bare(StatusCode::UNAUTHORIZED, "Unauthorized")
    }
    pub fn log(&self, operation: &str) {
        let status = self.0.as_u16();
        let reason = self.2.or_else(|| self.0.canonical_reason()).unwrap_or("HTTP error");
        if self.0.is_server_error() {
            tracing::error!(operation, status, reason, "요청이 실패했습니다.");
        } else {
            tracing::debug!(operation, status, reason, "요청이 거절되었습니다.");
        }
    }
    pub fn internal(reason: impl std::fmt::Display) -> Self {
        tracing::error!(cause = %reason, "요청 처리 중 서버 오류가 발생했습니다.");
        Self::bare(StatusCode::INTERNAL_SERVER_ERROR, "내부 서버 오류가 발생했습니다.")
    }
}

pub fn message(text: &str) -> Value {
    json!({"message": text})
}

pub fn deleted() -> Value {
    message("삭제되었습니다.")
}

mod response;
