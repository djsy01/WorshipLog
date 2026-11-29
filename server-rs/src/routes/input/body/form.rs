use super::*;

pub fn urlencoded(bytes: &[u8]) -> Value {
    let mut result = serde_json::Map::new();
    for (key, value) in url::form_urlencoded::parse(bytes) {
        if matches!(key.as_ref(), "__proto__" | "constructor" | "prototype") {
            continue;
        }
        let value = Value::String(value.into_owned());
        if let Some(key) = key.strip_suffix("[]") {
            let entry = result.entry(key.to_owned()).or_insert_with(|| Value::Array(Vec::new()));
            if let Some(array) = entry.as_array_mut() {
                array.push(value);
            }
            continue;
        }
        match result.entry(key.into_owned()) {
            serde_json::map::Entry::Vacant(entry) => {
                entry.insert(value);
            }
            serde_json::map::Entry::Occupied(mut entry) => {
                let entry = entry.get_mut();
                if let Some(array) = entry.as_array_mut() {
                    array.push(value);
                } else {
                    *entry = json!([entry.take(), value]);
                }
            }
        }
    }
    Value::Object(result)
}
