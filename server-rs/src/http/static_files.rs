use crate::routes;
use axum::{
    extract::Request,
    http::{HeaderValue, StatusCode},
    middleware::Next,
    response::{IntoResponse, Response},
};

pub async fn headers(request: Request, next: Next) -> Response {
    let path = request.uri().path().to_ascii_lowercase().replace("%2e", ".");
    let method = request.method().clone();
    let original = request
        .extensions()
        .get::<axum::extract::OriginalUri>()
        .map_or(request.uri(), |uri| &uri.0)
        .clone();
    if path.split('/').any(|part| part.starts_with('.')) {
        return routes::missing(&method, original.path()).into_response();
    }
    let mut response = next.run(request).await;
    if matches!(response.status(), StatusCode::NOT_FOUND | StatusCode::METHOD_NOT_ALLOWED) {
        return routes::missing(&method, original.path()).into_response();
    }
    response.headers_mut().insert("x-content-type-options", HeaderValue::from_static("nosniff"));
    response
}

pub fn router<S: Clone + Send + Sync + 'static>(root: &std::path::Path) -> axum::Router<S> {
    let files = tower_http::services::ServeDir::new(root).append_index_html_on_directories(false);
    axum::Router::new().fallback_service(files).layer(axum::middleware::from_fn(headers))
}
