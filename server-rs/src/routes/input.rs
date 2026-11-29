use super::*;
use axum::http::{HeaderMap, Method, header};
mod body;
mod headers;
pub use headers::{headers, security_headers};

pub async fn context(
    app: Arc<App>,
    request: Request,
    operation: &'static str,
    auth: Access,
    schema: &str,
    response_headers: &mut HeaderMap,
) -> Result<Context> {
    let (mut parts, incoming) = request.into_parts();
    let (body, incoming) = body::parse(&parts.headers, incoming).await?;
    let params = Path::<HashMap<String, String>>::from_request_parts(&mut parts, &())
        .await
        .map(|p| p.0)
        .unwrap_or_default();
    let query = query(&parts);
    if operation.starts_with("auth.") {
        crate::auth::rate(&app, operation, crate::http::ip(&parts), response_headers)?;
    }
    let user = if auth == Access::Public {
        crate::auth::User::default()
    } else {
        let bearer = parts
            .headers
            .get(header::AUTHORIZATION)
            .and_then(|h| h.to_str().ok())
            .and_then(crate::auth::bearer);
        let token = bearer.or_else(|| {
            if parts.method == Method::GET && operation == "rooms.stream" {
                query.get("token").map(String::as_str)
            } else {
                None
            }
        });
        let user = crate::auth::authenticate(&app, token, auth == Access::Refresh).await;
        if auth == Access::Optional { user.unwrap_or_default() } else { user? }
    };
    let request = if schema == "multipart" {
        Some(Request::from_parts(parts, incoming.unwrap_or_else(axum::body::Body::empty)))
    } else {
        None
    };
    let body = if schema == "multipart" {
        Value::Null
    } else {
        crate::validation::validate(body, schema)?
    };
    Ok(Context { app, user, params, query, body, request: std::sync::Mutex::new(request) })
}

mod query;
use query::query;
