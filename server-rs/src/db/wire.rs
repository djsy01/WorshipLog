use serde_json::{Value, json};

pub fn row(value: Value) -> Value {
    let Value::Object(fields) = value else {
        return value;
    };
    Value::Object(
        fields
            .into_iter()
            .map(|(key, mut value)| {
                let mut words = key.split('_');
                let mut camel = words.next().unwrap_or_default().to_owned();
                for word in words {
                    let mut letters = word.chars();
                    if let Some(first) = letters.next() {
                        camel.extend(first.to_uppercase());
                        camel.push_str(letters.as_str());
                    }
                }
                if let Some(s) = value.as_str() {
                    if key.ends_with("_at") {
                        if let Ok(date) =
                            chrono::NaiveDateTime::parse_from_str(s, "%Y-%m-%dT%H:%M:%S%.f")
                        {
                            value = json!(
                                date.and_utc().to_rfc3339_opts(chrono::SecondsFormat::Millis, true)
                            );
                        }
                    } else if key == "worship_date" {
                        value = json!(format!("{s}T00:00:00.000Z"));
                    }
                }
                (camel, value)
            })
            .collect(),
    )
}
