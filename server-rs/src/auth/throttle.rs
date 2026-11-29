use crate::{
    error::{Error, Result},
    http::App,
};
use axum::http::{HeaderMap, HeaderValue, StatusCode};
use std::{
    collections::HashMap,
    time::{Duration, Instant},
};
pub type Buckets = HashMap<(String, &'static str), Bucket>;
const TTL: Duration = Duration::from_secs(60);

pub struct Bucket {
    hits: Vec<Instant>,
    reset: Instant,
    blocked: Option<Instant>,
}

pub fn rate(app: &App, operation: &'static str, ip: String, headers: &mut HeaderMap) -> Result<()> {
    let limit = if matches!(operation, "auth.login" | "auth.register") { 5 } else { 20 };
    let mut buckets =
        app.rates.lock().map_err(|_| Error::internal("rate limiter lock poisoned"))?;
    let now = Instant::now();
    buckets.retain(|_, bucket| {
        bucket.reset > now
            || bucket.blocked.is_some_and(|t| t > now)
            || bucket.hits.last().is_some_and(|hit| *hit + TTL > now)
    });
    let bucket = buckets.entry((ip, operation)).or_insert_with(|| Bucket {
        hits: Vec::new(),
        reset: now + TTL,
        blocked: None,
    });
    if bucket.reset <= now {
        bucket.reset = now + TTL;
    }
    if bucket.blocked.is_some_and(|until| until <= now) {
        bucket.blocked = None;
        bucket.hits.clear();
    }
    bucket.hits.retain(|hit| *hit + TTL > now);
    if bucket.blocked.is_none() {
        bucket.hits.push(now);
        if bucket.hits.len() > limit {
            bucket.blocked = Some(now + TTL);
        }
    }
    let seconds = |time: Instant| time.saturating_duration_since(now).as_secs_f64().ceil() as u64;
    if let Some(until) = bucket.blocked {
        headers.insert("retry-after", HeaderValue::from(seconds(until)));
        return Err(Error::bare(
            StatusCode::TOO_MANY_REQUESTS,
            "ThrottlerException: Too Many Requests",
        ));
    }
    headers.insert("x-ratelimit-limit", HeaderValue::from(limit as u64));
    headers.insert("x-ratelimit-remaining", HeaderValue::from((limit - bucket.hits.len()) as u64));
    headers.insert("x-ratelimit-reset", HeaderValue::from(seconds(bucket.reset)));
    Ok(())
}
