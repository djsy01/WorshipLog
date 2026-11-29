use std::{collections::HashMap, env, sync::LazyLock};

static FILE: LazyLock<HashMap<String, String>> =
    LazyLock::new(|| match dotenvy::from_path_iter(".env") {
        Ok(lines) => lines
            .filter_map(|line| match line {
                Ok(entry) => Some(entry),
                Err(_) => {
                    tracing::warn!("일부 .env 설정을 읽을 수 없습니다.");
                    None
                }
            })
            .collect(),
        Err(error) if error.not_found() => HashMap::new(),
        Err(_) => {
            tracing::warn!(".env 파일을 읽을 수 없습니다.");
            HashMap::new()
        }
    });

pub fn read(key: &str) -> Option<String> {
    env::var(key).ok().or_else(|| FILE.get(key).cloned())
}

pub fn env_or(key: &str, fallback: &str) -> String {
    read(key).filter(|s| !s.is_empty()).unwrap_or_else(|| fallback.to_owned())
}
