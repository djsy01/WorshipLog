use axum::Router;
use sqlx::PgPool;
use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
};
use tokio::sync::broadcast;

use crate::{config::Config, routes};

pub type Streams = Mutex<HashMap<String, broadcast::Sender<serde_json::Value>>>;

pub struct App {
    pub config: Config,
    pub pool: PgPool,
    pub redis: Option<redis::Client>,
    pub client: reqwest::Client,
    pub rates: Mutex<crate::auth::Buckets>,
    pub streams: Streams,
    pub verses: Vec<serde_json::Value>,
}

impl App {
    pub fn new(config: Config, pool: PgPool, redis: Option<redis::Client>) -> anyhow::Result<Self> {
        Ok(Self {
            config,
            pool,
            redis,
            client: reqwest::Client::builder()
                .timeout(std::time::Duration::from_secs(10))
                .build()?,
            rates: Mutex::new(HashMap::new()),
            streams: Mutex::new(HashMap::new()),
            verses: serde_json::from_str(include_str!("../../server/src/common/data/bible.json"))?,
        })
    }
}

pub fn app(state: App) -> Router {
    let mut app = Router::new().nest("/api", routes::router());
    if !state.config.production {
        app = app.nest("/uploads", static_files::router(&state.config.upload_dir));
    }
    let app = cors::apply(app.fallback(routes::not_found), &state);
    Router::new().fallback_service(
        tower::ServiceBuilder::new()
            .map_request(routes::normalize_path)
            .service(app.with_state(Arc::new(state))),
    )
}

mod cors;
mod ip;
mod static_files;
pub use ip::ip;
