use super::*;
use anyhow::bail;

pub fn expiry(key: &str, fallback: &str) -> anyhow::Result<u64> {
    let value = env_or(key, fallback);
    let (number, multiplier) = value
        .strip_suffix('s')
        .map(|n| (n, 1))
        .or_else(|| value.strip_suffix('m').map(|n| (n, 60)))
        .or_else(|| value.strip_suffix('h').map(|n| (n, 3600)))
        .or_else(|| value.strip_suffix('d').map(|n| (n, 86400)))
        .unwrap_or((&value, 1));
    if !number.is_empty()
        && number.bytes().all(|b| b.is_ascii_digit())
        && let Ok(n) = number.parse::<u64>()
        && let Some(seconds) = n.checked_mul(multiplier)
        && (1..=i32::MAX as u64).contains(&seconds)
    {
        return Ok(seconds);
    }
    bail!("{key}에 올바른 만료 시간을 설정해야 합니다.")
}
