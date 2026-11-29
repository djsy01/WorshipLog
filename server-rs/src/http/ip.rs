use axum::{extract::ConnectInfo, http::request::Parts};
use std::net::{IpAddr, Ipv4Addr, Ipv6Addr, SocketAddr};

pub fn ip(parts: &Parts) -> String {
    let Some(peer) =
        parts.extensions.get::<ConnectInfo<SocketAddr>>().map(|x| x.0.ip().to_canonical())
    else {
        return String::new();
    };
    if peer.is_loopback() {
        let list = parts
            .headers
            .get("x-forwarded-for")
            .or_else(|| parts.headers.get("x-real-ip"))
            .and_then(|h| h.to_str().ok())
            .unwrap_or_default();
        let addresses = list.rsplit(',').map(str::trim).filter(|s| !s.is_empty());
        let mut oldest = None;
        for address in addresses {
            oldest = Some(address);
            if !address.parse::<IpAddr>().is_ok_and(|a| a.to_canonical().is_loopback()) {
                break;
            }
        }
        if let Some(address) = oldest {
            return normalize(address);
        }
    }
    normalize(&peer.to_string())
}

fn normalize(raw: &str) -> String {
    let raw_address = raw.split('%').next().unwrap_or_default();
    let Ok(ip) = raw_address.parse::<IpAddr>() else {
        return raw.to_owned();
    };
    match ip.to_canonical() {
        IpAddr::V4(ip) => ip.to_string(),
        IpAddr::V6(ip) if ip.is_loopback() => ip.to_string(),
        IpAddr::V6(ip) => {
            let bits = u128::from(ip);
            if bits >> 32 == 0x0064_ff9b_0000_0000_0000_0000 {
                return Ipv4Addr::from(bits as u32).to_string();
            }
            format!("{}/64", Ipv6Addr::from((bits >> 64) << 64))
        }
    }
}
