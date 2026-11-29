use super::*;
use axum::{http::HeaderValue, middleware::Next};

pub async fn headers(request: Request, next: Next) -> Response {
    let mut response = next.run(request).await;
    use axum::http::header::CONTENT_TYPE;
    let headers = response.headers_mut();
    if headers.get(CONTENT_TYPE).is_some_and(|value| value == "application/json") {
        headers.insert(CONTENT_TYPE, HeaderValue::from_static("application/json; charset=utf-8"));
    }
    security_headers(headers);
    response
}

pub fn security_headers(headers: &mut HeaderMap) {
    for (name, value) in [
        (
            "content-security-policy",
            concat!(
                "default-src 'self';base-uri 'self';font-src 'self' https: data:;",
                "form-action 'self';frame-ancestors 'self';img-src 'self' data:;",
                "object-src 'none';script-src 'self';script-src-attr 'none';",
                "style-src 'self' https: 'unsafe-inline';upgrade-insecure-requests"
            ),
        ),
        ("cross-origin-opener-policy", "same-origin"),
        ("cross-origin-resource-policy", "same-origin"),
        ("origin-agent-cluster", "?1"),
        ("referrer-policy", "no-referrer"),
        ("strict-transport-security", "max-age=31536000; includeSubDomains"),
        ("x-content-type-options", "nosniff"),
        ("x-dns-prefetch-control", "off"),
        ("x-download-options", "noopen"),
        ("x-frame-options", "SAMEORIGIN"),
        ("x-permitted-cross-domain-policies", "none"),
        ("x-xss-protection", "0"),
    ] {
        headers.insert(name, HeaderValue::from_static(value));
    }
}
