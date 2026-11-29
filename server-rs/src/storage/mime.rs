use crate::error::{Error, Result};

pub fn normalize(value: &str) -> &str {
    match value {
        "audio/x-m4a" => "audio/mp4",
        "audio/ogg; codecs=opus" => "audio/ogg",
        "video/vnd.avi" => "video/x-msvideo",
        "video/x-m4v" => "video/mp4",
        _ => value,
    }
}

pub fn extension(mime: &str, sheet: bool) -> Option<&'static str> {
    Some(match mime {
        "image/jpeg" => "jpg",
        "image/png" => "png",
        "image/webp" => "webp",
        "application/pdf" => "pdf",
        _ if sheet => return None,
        "image/gif" => "gif",
        "audio/mpeg" => "mp3",
        "audio/mp4" => "m4a",
        "audio/wav" | "audio/x-wav" => "wav",
        "audio/ogg" | "application/ogg" => "ogg",
        "audio/flac" | "audio/x-flac" => "flac",
        "audio/aac" => "aac",
        "video/mp4" => "mp4",
        "video/quicktime" => "mov",
        "video/webm" => "webm",
        "video/x-msvideo" => "avi",
        _ => return None,
    })
}

pub fn detect(bytes: &[u8], declared: &str, sheet: bool) -> Result<&'static str> {
    let mismatch = || Error::bad("파일 내용이 허용된 형식과 일치하지 않습니다.");
    let mimetype = infer::get(bytes)
        .map(|t| match t.mime_type() {
            "audio/x-wav" => "audio/wav",
            "audio/x-flac" => "audio/flac",
            "application/ogg" => "audio/ogg",
            mime => normalize(mime),
        })
        .ok_or_else(mismatch)?;
    if declared != mimetype
        && declared != "application/octet-stream"
        && !(declared == "audio/mp4" && mimetype == "video/mp4")
    {
        return Err(mismatch());
    }
    extension(if declared == "audio/mp4" { declared } else { mimetype }, sheet).ok_or_else(mismatch)
}
