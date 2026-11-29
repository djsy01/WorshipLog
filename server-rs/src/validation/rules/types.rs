use super::*;

pub fn coerce(value: &mut Value) {
    let parsed = match value {
        Value::String(s) if s.trim().is_empty() => Some(0),
        Value::String(s) => s
            .trim()
            .parse::<f64>()
            .ok()
            .filter(|n| n.fract() == 0.0 && n.is_finite())
            .map(|n| n as i64),
        Value::Bool(b) => Some(i64::from(*b)),
        _ => None,
    };
    if let Some(number) = parsed {
        *value = number.into();
    }
}

pub fn uuid(text: &str) -> bool {
    if text.len() != 36 {
        return false;
    }
    uuid::Uuid::parse_str(text).is_ok_and(|id| {
        matches!(id.as_u128(), 0 | u128::MAX)
            || (id.get_variant() == uuid::Variant::RFC4122
                && (1..=8).contains(&id.get_version_num()))
    })
}
