use super::{Error, Result, mime, paths};
use axum::{extract::Multipart, http::StatusCode};
use tokio::io::AsyncWriteExt;

pub async fn file(
    form: &mut Multipart,
    temp: &tempfile::NamedTempFile,
    sheet: bool,
) -> Result<&'static str> {
    let limit = if sheet { 10 } else { 50 } * 1024 * 1024;
    let Some(mut field) = form.next_field().await.map_err(malformed)? else {
        return Err(Error::bad("파일이 없습니다."));
    };
    let name = field.name().unwrap_or_default();
    if field.file_name().is_none() {
        return Err(Error::bad("Too many fields"));
    }
    if name != "file" {
        return Err(Error::bad(format!("Unexpected file field - {name}")));
    }
    let declared = mime::normalize(field.content_type().unwrap_or("application/octet-stream"));
    if declared != "application/octet-stream" && mime::extension(declared, sheet).is_none() {
        return Err(Error::bad("지원하지 않는 파일 형식입니다."));
    }
    let declared = declared.to_owned();
    let handle = temp.reopen().map_err(paths::temporary_failure)?;
    let mut file = tokio::fs::File::from_std(handle);
    let mut size = 0;
    let mut signature = Vec::new();
    while let Some(chunk) = field.chunk().await.map_err(malformed)? {
        size += chunk.len();
        if size >= limit {
            return Err(Error::new(
                StatusCode::PAYLOAD_TOO_LARGE,
                "파일 크기 제한을 초과했습니다.",
            ));
        }
        let count = 4100_usize.saturating_sub(signature.len()).min(chunk.len());
        if let Some(start) = chunk.get(..count) {
            signature.extend_from_slice(start);
        }
        file.write_all(&chunk).await.map_err(paths::failure)?;
    }
    file.flush().await.map_err(paths::failure)?;
    drop(field);
    if form.next_field().await.map_err(malformed)?.is_some() {
        return Err(Error::bad("Too many parts"));
    }
    mime::detect(&signature, &declared, sheet)
}

fn malformed(error: axum::extract::multipart::MultipartError) -> Error {
    if error.body_text().contains("header") {
        Error::bad("Multipart: Malformed part header")
    } else {
        Error::bad("Multipart: Unexpected end of form")
    }
}
