use crate::{
    error::{Error, Result},
    routes::Context,
};
use serde::Deserialize;
use serde_json::json;

#[derive(Deserialize)]
struct Search {
    results: Vec<Track>,
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct Track {
    track_id: u64,
    track_name: String,
    artist_name: String,
    preview_url: Option<String>,
}

pub async fn search(ctx: Context) -> Result {
    let q = ctx.query("q").trim();
    if q.is_empty() {
        return Ok(json!([]));
    }
    let response = ctx
        .app
        .client
        .get("https://itunes.apple.com/search")
        .query(&[
            ("term", q),
            ("media", "music"),
            ("entity", "song"),
            ("country", "KR"),
            ("limit", "10"),
        ])
        .send()
        .await
        .and_then(reqwest::Response::error_for_status)
        .map_err(|e| Error::internal(e.without_url()))?;
    let data = response.json::<Search>().await.map_err(|e| Error::internal(e.without_url()))?;
    Ok(json!(data.results.into_iter().map(|t|json!({
        "id": t.track_id.to_string(), "title":t.track_name,"artist":t.artist_name,"tempo":null,"previewUrl":t.preview_url
    })).collect::<Vec<_>>()))
}
