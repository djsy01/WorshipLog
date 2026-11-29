use crate::{
    error::{Error, Result},
    http::App,
};
use axum::http::StatusCode;
use std::path::{Path, PathBuf};
use tokio::fs;

pub fn failure(error: std::io::Error) -> Error {
    tracing::error!(cause = ?error.kind(), "파일 저장에 실패했습니다.");
    Error::new(StatusCode::INTERNAL_SERVER_ERROR, "파일 저장에 실패했습니다.")
}

fn component(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|c| c.is_ascii_alphanumeric() || matches!(c, b'_' | b'-'))
}

pub async fn safe_directory(root: &Path, relative: &str) -> Result<PathBuf> {
    fs::create_dir_all(root).await.map_err(failure)?;
    let mut directory = fs::canonicalize(root).await.map_err(failure)?;
    for name in relative.split('/') {
        if name != ".incoming" && !component(name) {
            return Err(Error::new(StatusCode::INTERNAL_SERVER_ERROR, "잘못된 파일 경로입니다."));
        }
        directory.push(name);
        let mut builder = fs::DirBuilder::new();
        #[cfg(unix)]
        if name == ".incoming" {
            builder.mode(0o700);
        }
        if let Err(error) = builder.create(&directory).await
            && error.kind() != std::io::ErrorKind::AlreadyExists
        {
            return Err(failure(error));
        }
        if fs::canonicalize(&directory).await.map_err(failure)? != directory {
            return Err(Error::new(StatusCode::INTERNAL_SERVER_ERROR, "파일 저장에 실패했습니다."));
        }
    }
    Ok(directory)
}

pub fn temporary_failure(error: std::io::Error) -> Error {
    tracing::error!(cause = ?error.kind(), "임시 업로드 경로를 만들 수 없습니다.");
    Error::new(StatusCode::INTERNAL_SERVER_ERROR, "임시 업로드 경로를 만들 수 없습니다.")
}

pub async fn incoming(root: &Path) -> Result<PathBuf> {
    safe_directory(root, ".incoming").await.map_err(|_| {
        Error::new(StatusCode::INTERNAL_SERVER_ERROR, "임시 업로드 경로를 만들 수 없습니다.")
    })
}

mod remove;
pub use remove::remove_url;
