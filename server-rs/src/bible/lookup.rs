use super::*;
use std::sync::LazyLock;

static REFERENCE: LazyLock<std::result::Result<regex::Regex, regex::Error>> =
    LazyLock::new(|| regex::Regex::new(r"^(.+?)\s+(\d+)(?::(\d+)(?:-(\d+))?)?$"));

pub fn search(ctx: &Context) -> Result {
    let mut out = Vec::new();
    let regex = REFERENCE.as_ref().map_err(Error::internal)?;
    for cap in ctx.query("ref").split(',').filter_map(|s| regex.captures(s.trim())) {
        let Some(book) = cap.get(1).map(|m| m.as_str().trim()) else {
            continue;
        };
        let number = |i| cap.get(i).and_then(|n| n.as_str().parse::<i64>().ok());
        out.extend(ctx.app.verses.iter().filter(|v| {
            v["book"] == book
                && v["chapter"].as_i64() == number(2)
                && number(3).is_none_or(|start| {
                    v["verse"]
                        .as_i64()
                        .is_some_and(|v| (start..=number(4).unwrap_or(start)).contains(&v))
                })
        }));
    }
    Ok(json!(out))
}
