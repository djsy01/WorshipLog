use crate::error::{Error, Result};
use serde_json::{Value, json};

mod rules;

// Fields are in decorator execution order. A leading ? marks an optional field.
pub fn validate(mut body: Value, schema: &str) -> Result {
    if schema.is_empty() {
        return Ok(body);
    }
    let fields: Vec<_> =
        schema.split_whitespace().filter_map(|field| field.split_once(':')).collect();
    let mut errors = Vec::new();
    if let Some(object) = body.as_object() {
        errors.extend(
            object
                .keys()
                .filter(|key| !fields.iter().any(|(name, _)| name.trim_start_matches('?') == *key))
                .map(|key| format!("property {key} should not exist")),
        );
    }
    for (name, constraints) in fields {
        let key = name.trim_start_matches('?');
        if constraints == "convertedInt"
            && let Some(value) = body.get_mut(key)
        {
            rules::coerce(value);
        }
        if constraints.split(',').any(|rule| rule == "teamName")
            && let Some(value) = body.get_mut(key)
            && let Some(text) = value.as_str()
        {
            *value = json!(text.trim());
        }
        let value = body.get(key).unwrap_or(&Value::Null);
        if value.is_null() && name.starts_with('?') {
            continue;
        }
        errors.extend(constraints.split(',').filter_map(|rule| rules::message(rule, key, value)));
    }
    if errors.is_empty() { Ok(body) } else { Err(Error::bad(json!(errors))) }
}
