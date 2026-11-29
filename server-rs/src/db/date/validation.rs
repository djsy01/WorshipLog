use std::sync::LazyLock;

static PATTERN: LazyLock<std::result::Result<regex::Regex, regex::Error>> = LazyLock::new(|| {
    regex::Regex::new(concat!(
        r"^[+-]?[0-9]{4}(?:(?:-?(?:0[1-9]|1[0-2])(?:-?(?:0[1-9]|[12][0-9]|3[01]))?",
        r"|-?W(?:[0-4][0-9]|5[0-3])(?:-?[1-7])?|-?(?:00[1-9]|0[1-9][0-9]|[12][0-9]{2}|3(?:[0-5][0-9]|6[1-6])))",
        r"(?:[T\s](?:(?:[01][0-9]|2[0-3])(?::?[0-5][0-9])?(?::?[0-5][0-9])?|24:?00)?(?:[.,][0-9]+)?",
        r"(?:[zZ]|[+-](?:[01][0-9]|2[0-3])(?::?[0-5][0-9])?)?)?)?$",
    ))
});

pub fn is_iso(input: &str) -> bool {
    PATTERN.as_ref().is_ok_and(|pattern| pattern.is_match(input))
}
