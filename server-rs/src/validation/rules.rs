use serde_json::Value;

pub fn message(rule: &str, key: &str, value: &Value) -> Option<String> {
    let text = value.as_str().unwrap_or_default();
    let len = text.chars().count();
    let number = value.as_f64();
    let (ok, error) = match rule {
        "str" => (value.is_string(), format!("{key} must be a string")),
        "teamName" => (
            !value.is_string() || (1..=100).contains(&len),
            format!("{key} must be between 1 and 100 characters"),
        ),
        "strEach" => (
            value.as_array().map_or_else(|| value.is_string(), |v| v.iter().all(Value::is_string)),
            format!("each value in {key} must be a string"),
        ),
        "email" => (network::email(text), format!("{key} must be an email")),
        "invite" => (network::email(text), "유효한 이메일 주소를 입력하세요.".to_owned()),
        "bool" => (value.is_boolean(), format!("{key} must be a boolean value")),
        "int" | "convertedInt" => {
            (number.is_some_and(|n| n.fract() == 0.0), format!("{key} must be an integer number"))
        }
        "min1" => (number.is_some_and(|n| n >= 1.0), format!("{key} must not be less than 1")),
        "max4096" => (
            value.is_string() && len <= 4096,
            format!("{key} must be shorter than or equal to 4096 characters"),
        ),
        "min2" => (len >= 2, format!("{key} must be longer than or equal to 2 characters")),
        "min8" => (len >= 8, "비밀번호는 8자 이상이어야 합니다.".to_owned()),
        "password" => (
            text.bytes().any(|c| c.is_ascii_alphabetic())
                && text.bytes().any(|c| c.is_ascii_digit())
                && !text.contains(['\n', '\r', '\u{2028}', '\u{2029}'])
                && text.bytes().any(|c| !c.is_ascii_alphanumeric()),
            "비밀번호는 영문, 숫자, 특수문자를 각각 1개 이상 포함해야 합니다.".to_owned(),
        ),
        "uuid" => (types::uuid(text), format!("{key} must be a UUID")),
        "array" => (value.is_array(), format!("{key} must be an array")),
        "date" => (crate::db::is_iso(text), format!("{key} must be a valid ISO 8601 date string")),
        "url" => (network::url(text), format!("{key} must be a URL address")),
        _ => (false, format!("{key} failed validation")),
    };
    (!ok).then_some(error)
}

mod types;
pub use types::coerce;
mod network;
