use regex::Regex;
use std::sync::LazyLock;
static USER: LazyLock<Result<Regex, regex::Error>> = LazyLock::new(|| {
    Regex::new(
        r"^[a-zA-Z0-9!#$%&'*+/=?^_`{|}~\-\u{00A1}-\u{D7FF}\u{F900}-\u{FDCF}\u{FDF0}-\u{FFEF}]+$",
    )
});
static QUOTED: LazyLock<Result<Regex, regex::Error>> = LazyLock::new(|| {
    Regex::new(
        r"^(?:[\s\x01-\x08\x0b\x0c\x0e-\x1f\x7f\x21\x23-\x5b\x5d-\x7e\u{00A0}-\u{D7FF}\u{F900}-\u{FDCF}\u{FDF0}-\u{FFEF}]|\\[\x01-\x09\x0b\x0c\x0d-\x7f\u{00A0}-\u{D7FF}\u{F900}-\u{FDCF}\u{FDF0}-\u{FFEF}])*$",
    )
});
static TLD: LazyLock<Result<Regex, regex::Error>> = LazyLock::new(|| {
    Regex::new(
        r"^(?:[a-zA-Z\u{00A1}-\u{00A8}\u{00AA}-\u{D7FF}\u{F900}-\u{FDCF}\u{FDF0}-\u{FFEF}]{2,}|[xX][nN][a-zA-Z0-9-]{2,})$",
    )
});

fn fqdn(domain: &str, require_tld: bool) -> bool {
    let tld = domain.rsplit('.').next().unwrap_or_default();
    if tld.bytes().all(|b| b.is_ascii_digit())
        || (require_tld
            && (!domain.contains('.')
                || tld.contains(char::is_whitespace)
                || !TLD.as_ref().is_ok_and(|r| r.is_match(tld))))
    {
        return false;
    }
    domain.split('.').all(|part| {
        !part.is_empty()
            && !part.starts_with('-')
            && !part.ends_with('-')
            && part.encode_utf16().count() <= 63
            && part.chars().all(|c| {
                c.is_ascii_alphanumeric()
                    || c == '-'
                    || (('\u{00a1}'..='\u{ffff}').contains(&c)
                        && !('\u{ff01}'..='\u{ff5e}').contains(&c))
            })
    })
}

pub fn email(s: &str) -> bool {
    let Some((user, domain)) = s.rsplit_once('@') else {
        return false;
    };
    if user.len() > 64
        || domain.len() > 254
        || s.encode_utf16().count() > 254
        || !fqdn(domain, true)
    {
        return false;
    }
    if let Some(quoted) = user.strip_prefix('"').and_then(|u| u.strip_suffix('"')) {
        return QUOTED.as_ref().is_ok_and(|r| r.is_match(quoted));
    }
    USER.as_ref().is_ok_and(|r| user.split('.').all(|part| r.is_match(part)))
}
mod link;
pub use link::url;
