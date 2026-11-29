use super::App;
use axum::{
    Router,
    extract::Request,
    http::{HeaderValue, Method},
    middleware::Next,
    response::Response,
};
use std::sync::Arc;
use tower_http::cors::{AllowHeaders, CorsLayer};

pub fn apply(app: Router<Arc<App>>, state: &App) -> Router<Arc<App>> {
    let origins: Vec<_> = state
        .config
        .origins
        .split(',')
        .filter_map(|s| s.trim().parse::<HeaderValue>().ok())
        .collect();
    let cors = CorsLayer::new()
        .allow_origin(origins)
        .allow_credentials(true)
        .allow_methods([
            Method::GET,
            Method::HEAD,
            Method::PUT,
            Method::PATCH,
            Method::POST,
            Method::DELETE,
        ])
        .allow_headers(AllowHeaders::mirror_request());
    app.layer(cors).layer(axum::middleware::from_fn(preflight))
}

async fn preflight(request: Request, next: Next) -> Response {
    let method = request.method().clone();
    let api = request.uri().path().eq_ignore_ascii_case("/api")
        || request.uri().path().get(..5).is_some_and(|p| p.eq_ignore_ascii_case("/api/"));
    let mut response = next.run(request).await;
    if method == Method::OPTIONS && response.status() == axum::http::StatusCode::OK {
        *response.status_mut() = axum::http::StatusCode::NO_CONTENT;
        if api {
            crate::routes::security_headers(response.headers_mut());
        }
    }
    response
}
