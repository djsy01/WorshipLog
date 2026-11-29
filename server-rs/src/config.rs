use anyhow::{Context, bail};
use std::path::PathBuf;
mod env_file;
mod jwt;

pub use env_file::env_or;

pub struct Config {
    pub database: String,
    pub access: String,
    pub refresh: String,
    pub access_seconds: u64,
    pub refresh_seconds: u64,
    pub port: u16,
    pub host: String,
    pub origins: String,
    pub production: bool,
    pub upload_dir: PathBuf,
    pub upload_url: String,
}

impl Config {
    pub fn read() -> anyhow::Result<Self> {
        let access = env_or("JWT_ACCESS_SECRET", "").trim().to_owned();
        let refresh = env_or("JWT_REFRESH_SECRET", "").trim().to_owned();
        if access.len() < 32 || refresh.len() < 32 || access == refresh {
            bail!("JWT 비밀키는 서로 다르게 32바이트 이상으로 설정해야 합니다.");
        }
        let database = env_file::read("DATABASE_URL")
            .filter(|v| !v.is_empty())
            .context("DATABASE_URL을 설정해야 합니다.")?;
        let port = env_or("PORT", "3000").parse().unwrap_or_else(|_| {
            tracing::warn!("PORT 설정이 잘못되어 기본 포트 3000을 사용합니다.");
            3000
        });
        let production = env_or("NODE_ENV", "") == "production";
        if production
            && (env_or("UPLOAD_DIR", "").is_empty() || env_or("PUBLIC_UPLOAD_URL", "").is_empty())
        {
            tracing::warn!("운영 환경에 UPLOAD_DIR과 PUBLIC_UPLOAD_URL을 설정해야 합니다.");
        }
        Ok(Self {
            database,
            access,
            refresh,
            port,
            production,
            host: env_or("HOST", "127.0.0.1"),
            access_seconds: jwt::expiry("JWT_ACCESS_EXPIRES_IN", "15m")?,
            refresh_seconds: jwt::expiry("JWT_REFRESH_EXPIRES_IN", "30d")?,
            origins: env_file::read("CLIENT_URL")
                .unwrap_or_else(|| "http://localhost:3001".to_owned()),
            upload_dir: env_or("UPLOAD_DIR", "uploads").into(),
            upload_url: env_or("PUBLIC_UPLOAD_URL", &format!("http://localhost:{port}/uploads"))
                .trim_end_matches('/')
                .to_owned(),
        })
    }
}
