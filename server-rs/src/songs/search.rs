use regex::Regex;
use serde_json::Value;
use std::sync::LazyLock;

static QUERY: LazyLock<Result<Regex, regex::Error>> =
    LazyLock::new(|| Regex::new(r"^(.+?)\s+(\d+)(?::\d+)?$"));
static RANGE: LazyLock<Result<Regex, regex::Error>> =
    LazyLock::new(|| Regex::new(r"^(.+?)\s+(\d+)-(\d+)$"));

pub fn matches(song: &Value, search: &str) -> bool {
    let q = search.to_lowercase();
    if q.is_empty()
        || ["title", "artist", "scriptureRef"]
            .iter()
            .any(|k| song[*k].as_str().is_some_and(|s| s.to_lowercase().contains(&q)))
    {
        return true;
    }
    let Some(query) = QUERY.as_ref().ok().and_then(|r| r.captures(q.trim())) else {
        return false;
    };
    let Some(chapter) = query.get(2).and_then(|n| n.as_str().parse::<u32>().ok()) else {
        return false;
    };
    let book = query.get(1).map(|m| m.as_str().trim());
    let refs = song["scriptureRef"].as_str().unwrap_or_default().to_lowercase();
    refs.split(',').filter_map(|p| RANGE.as_ref().ok()?.captures(p.trim())).any(|r| {
        let start = r.get(2).and_then(|m| m.as_str().parse::<u32>().ok());
        let end = r.get(3).and_then(|m| m.as_str().parse::<u32>().ok());
        r.get(1).map(|m| m.as_str().trim()) == book
            && start.zip(end).is_some_and(|(a, b)| (a..=b).contains(&chapter))
    })
}
