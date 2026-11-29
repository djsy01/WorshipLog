use super::*;
use axum::{
    Json,
    response::{IntoResponse, Response},
};

impl IntoResponse for Error {
    fn into_response(self) -> Response {
        let mut body = json!({"message": self.1, "statusCode": self.0.as_u16()});
        if let Some(reason) = self.2 {
            body["error"] = json!(reason);
        }
        (self.0, Json(body)).into_response()
    }
}

impl From<sqlx::Error> for Error {
    fn from(error: sqlx::Error) -> Self {
        if let Some(db) = error.as_database_error() {
            return Self::internal(format_args!(
                "SQLSTATE={:?} constraint={:?}",
                db.code(),
                db.constraint()
            ));
        }
        Self::internal(format_args!(
            "database error: {}",
            match error {
                sqlx::Error::PoolTimedOut => "pool timeout",
                sqlx::Error::RowNotFound => "missing row",
                _ => "query or connection failed",
            }
        ))
    }
}
