use super::*;

pub fn query(parts: &axum::http::request::Parts) -> HashMap<String, String> {
    let mut query = HashMap::new();
    let mut repeated = std::collections::HashSet::new();
    for (key, value) in
        url::form_urlencoded::parse(parts.uri.query().unwrap_or_default().as_bytes()).into_owned()
    {
        if query.insert(key.clone(), value).is_some() {
            repeated.insert(key);
        }
    }
    if repeated.contains("token") {
        query.remove("token");
    }
    query
}
