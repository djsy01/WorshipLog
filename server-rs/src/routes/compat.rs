use super::*;
use axum::http::{Method, Uri};
pub fn path(mut request: Request) -> Request {
    let path = request.uri().path();
    if !path.bytes().any(|b| b.is_ascii_uppercase()) {
        return request;
    }
    let Some((prefix, rest)) = path.get(1..).and_then(|s| s.split_once('/')) else {
        return request;
    };
    if !prefix.eq_ignore_ascii_case("api") {
        return request;
    }
    let suffix = if rest.ends_with('/') { "/" } else { "" };
    let rest = rest.strip_suffix('/').unwrap_or(rest);
    let target = table::entries()
        .filter(|(method, ..)| accepts(*method, request.method()))
        .find_map(|(_, pattern, ..)| normalize(pattern, rest));
    let Some(target) = target else {
        return request;
    };
    let query = request.uri().query().map_or(String::new(), |q| format!("?{q}"));
    let path = format!("/api/{target}{suffix}{query}");
    let mut parts = request.uri().clone().into_parts();
    if let Ok(path) = path.parse() {
        parts.path_and_query = Some(path);
        if let Ok(uri) = Uri::from_parts(parts) {
            *request.uri_mut() = uri;
        }
    }
    request
}

fn normalize(pattern: &str, path: &str) -> Option<String> {
    let mut segments = path.split('/');
    let mut result = Vec::new();
    for expected in pattern.trim_start_matches('/').split('/') {
        let actual = segments.next()?;
        if expected.starts_with('{') && !actual.is_empty() {
            result.push(actual);
        } else if actual.eq_ignore_ascii_case(expected) {
            result.push(expected);
        } else {
            return None;
        }
    }
    if segments.next().is_some() { None } else { Some(result.join("/")) }
}

fn accepts(filter: MethodFilter, method: &Method) -> bool {
    let matched = match *method {
        Method::HEAD | Method::GET => MethodFilter::GET,
        Method::POST => MethodFilter::POST,
        Method::PATCH => MethodFilter::PATCH,
        Method::DELETE => MethodFilter::DELETE,
        Method::PUT => MethodFilter::PUT,
        _ => return false,
    };
    matched == filter
}
