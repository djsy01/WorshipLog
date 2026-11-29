use super::fqdn;
use std::net::{IpAddr, Ipv6Addr};

pub fn url(s: &str) -> bool {
    if s.contains(|c: char| c.is_whitespace() || matches!(c, '<' | '>'))
        || s.encode_utf16().count() > 2084
    {
        return false;
    }
    let Some((scheme, rest)) = s.split_once(':') else {
        return false;
    };
    if !matches!(scheme.to_ascii_lowercase().as_str(), "http" | "https") {
        return false;
    }
    let rest = rest.strip_prefix("//").unwrap_or(rest);
    let authority = rest.split(['/', '#', '?']).next().unwrap_or_default();
    let host = if let Some((auth, host)) = authority.split_once('@') {
        if matches!(auth, "" | ":") || auth.matches(':').count() > 1 {
            return false;
        }
        host
    } else {
        authority
    };
    let (host, port) = if let Some(ip) = host.strip_prefix('[') {
        let Some((ip, port)) = ip.split_once(']') else {
            return false;
        };
        return ip.parse::<Ipv6Addr>().is_ok()
            && (port.is_empty() || port.strip_prefix(':').is_some_and(valid_port));
    } else {
        host.split_once(':').unwrap_or((host, ""))
    };
    (host.parse::<IpAddr>().is_ok() || fqdn(host, false)) && (port.is_empty() || valid_port(port))
}

fn valid_port(port: &str) -> bool {
    port.bytes().all(|b| b.is_ascii_digit()) && port.parse::<u16>().is_ok_and(|p| p > 0)
}
