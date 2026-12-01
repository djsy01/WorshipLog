#![forbid(unsafe_code)]
#![deny(clippy::unwrap_used, clippy::expect_used, clippy::panic)]

mod auth;
mod bible;
mod config;
mod contis;
mod db;
mod error;
mod health;
mod history;
mod http;
mod mail;
mod notifications;
mod organizations;
mod posts;
mod redis;
mod rooms;
mod routes;
mod songs;
mod spotify;
mod storage;
mod tls;
mod uploads;
mod validation;

use std::process::ExitCode;

#[tokio::main]
async fn main() -> ExitCode {
    let filter =
        tracing_subscriber::EnvFilter::try_from_default_env().unwrap_or_else(|_| "warn".into());
    tracing_subscriber::fmt().with_env_filter(filter).init();
    tls::install_crypto_provider();
    match run().await {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("{error:#}");
            ExitCode::FAILURE
        }
    }
}

async fn run() -> anyhow::Result<()> {
    use anyhow::Context;
    let config = config::Config::read()?;
    let pool = db::connect(&config.database)?;
    let listener = tokio::net::TcpListener::bind((config.host.as_str(), config.port))
        .await
        .context("서버 포트에 바인딩할 수 없습니다.")?;
    let app = http::app(http::App::new(config, pool, redis::client())?);
    println!("서버가 {}번 포트에서 실행 중입니다.", listener.local_addr()?.port());
    axum::serve(listener, app.into_make_service_with_connect_info::<std::net::SocketAddr>())
        .await
        .context("HTTP 서버가 종료되었습니다.")
}

#[cfg(test)]
mod tests;
