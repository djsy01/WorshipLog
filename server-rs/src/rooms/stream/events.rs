use super::*;
use axum::{body::Body, http::HeaderValue};
use std::time::Duration;

pub fn response(ctx: Context, org: String, mut rx: broadcast::Receiver<Value>) -> Response {
    let delay = ctx.user.exp.saturating_sub(chrono::Utc::now().timestamp() as u64);
    let stream = async_stream::stream! {
        yield Ok::<_,std::convert::Infallible>("\n".to_owned());
        let timeout = tokio::time::sleep(Duration::from_secs(delay));
        tokio::pin!(timeout);
        let mut id = 0;
        loop {
            let event = tokio::select! {
                _ = &mut timeout => break,
                result = rx.recv() => match result {
                    Ok(value) => value,
                    Err(broadcast::error::RecvError::Lagged(skipped)) => {
                        tracing::warn!(skipped,"채팅 스트림 이벤트를 건너뛰었습니다.");
                        continue;
                    }
                    Err(broadcast::error::RecvError::Closed) => break,
                }
            };
            if member(&ctx,&org).await.is_err() { break; }
            id += 1;
            yield Ok(format!("id: {id}\ndata: {event}\n\n"));
        }
    };
    let mut response = Response::new(Body::from_stream(stream));
    for (key, value) in [
        ("content-type", "text/event-stream"),
        ("connection", "keep-alive"),
        ("cache-control", "private, no-cache, no-store, must-revalidate, max-age=0, no-transform"),
        ("x-accel-buffering", "no"),
        ("pragma", "no-cache"),
        ("expire", "0"),
    ] {
        response.headers_mut().insert(key, HeaderValue::from_static(value));
    }
    response
}
