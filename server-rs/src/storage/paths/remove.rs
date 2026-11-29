use super::*;

pub async fn remove(path: &Path) {
    if let Err(error) = fs::remove_file(path).await
        && error.kind() != std::io::ErrorKind::NotFound
    {
        tracing::warn!(file = ?path.file_name(), cause = ?error.kind(), "업로드 파일 삭제에 실패했습니다.");
    }
}

pub async fn remove_url(app: &App, url: Option<&str>) {
    let prefix = format!("{}/", app.config.upload_url);
    let Some(key) = url.and_then(|url| url.strip_prefix(&prefix)) else {
        return;
    };
    let Some((relative, name)) = key.rsplit_once('/') else {
        return;
    };
    let Some((stem, ext)) = name.split_once('.') else {
        return;
    };
    if !component(stem)
        || ext.is_empty()
        || !ext.bytes().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit())
        || relative.split('/').count() > 2
        || !relative.split('/').all(component)
    {
        return;
    }
    match fs::canonicalize(&app.config.upload_dir).await {
        Ok(root) => {
            let directory = root.join(relative);
            if fs::canonicalize(&directory).await.is_ok_and(|p| p == directory) {
                remove(&directory.join(name)).await;
            }
        }
        Err(error) if error.kind() != std::io::ErrorKind::NotFound => {
            tracing::warn!(cause = ?error.kind(), "업로드 파일 경로를 확인하지 못했습니다.");
        }
        Err(_) => {}
    }
}
