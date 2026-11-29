use crate::{
    db::id,
    error::{Error, Result},
    http::App,
    routes::Context,
};
use axum::extract::{FromRequest, Multipart};
use tokio::fs;

mod mime;
mod paths;
mod receive;

pub async fn save(ctx: &mut Context, folder: &str, prefix: &str, sheet: bool) -> Result<String> {
    let request = ctx
        .request
        .get_mut()
        .map_err(|_| Error::internal("upload request lock poisoned"))?
        .take()
        .ok_or_else(|| Error::bad("파일이 없습니다."))?;
    let multipart =
        request.headers().get("content-type").and_then(|v| v.to_str().ok()).is_some_and(|v| {
            v.split(';').next().is_some_and(|t| t.eq_ignore_ascii_case("multipart/form-data"))
        });
    if !multipart {
        return Err(Error::bad("파일이 없습니다."));
    }
    let mut form = Multipart::from_request(request, &())
        .await
        .map_err(|_| Error::bad("Multipart: Boundary not found"))?;
    let root = &ctx.app.config.upload_dir;
    let incoming = paths::incoming(root).await?;
    let temp = tempfile::NamedTempFile::new_in(incoming).map_err(paths::temporary_failure)?;
    let extension = receive::file(&mut form, &temp, sheet).await?;
    let relative =
        if folder.is_empty() { ctx.user.sub.clone() } else { format!("{folder}/{}", ctx.user.sub) };
    let target = paths::safe_directory(root, &relative).await?;
    let name = format!("{prefix}-{}.{extension}", id());
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        fs::set_permissions(temp.path(), std::fs::Permissions::from_mode(0o644))
            .await
            .map_err(paths::failure)?;
    }
    fs::rename(temp.path(), target.join(&name)).await.map_err(paths::failure)?;
    Ok(format!("{}/{relative}/{name}", ctx.app.config.upload_url))
}

pub async fn remove(app: &App, url: Option<&str>) {
    paths::remove_url(app, url).await;
}
