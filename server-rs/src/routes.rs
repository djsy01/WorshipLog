use crate::{
    error::{Error, Result},
    http::App,
};
use axum::{
    Json, Router,
    extract::{FromRequestParts, Path, Request, State},
    http::{HeaderMap, StatusCode},
    response::{IntoResponse, Response},
    routing::{MethodFilter, on},
};
use serde_json::Value;
use std::{collections::HashMap, sync::Arc};

mod input;
pub use input::security_headers;
mod table;

#[derive(Clone, Copy, PartialEq, Eq)]
enum Access {
    Public,
    Required,
    Optional,
    Refresh,
}

type Entry = (MethodFilter, &'static str, &'static str, Access, &'static str);

pub async fn not_found(request: Request) -> Error {
    let path = request
        .extensions()
        .get::<axum::extract::OriginalUri>()
        .map_or(request.uri(), |uri| &uri.0)
        .path();
    missing(request.method(), path)
}

pub fn missing(method: &axum::http::Method, path: &str) -> Error {
    Error::new(StatusCode::NOT_FOUND, format!("Cannot {method} {path}"))
}

mod context;
pub use context::Context;

mod router;
pub use router::router;

mod compat;
pub use compat::path as normalize_path;
