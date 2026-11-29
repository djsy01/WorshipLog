use super::*;
use async_compression::tokio::bufread::{BrotliDecoder, GzipDecoder, ZlibDecoder};
use futures_util::TryStreamExt;
use std::{io, pin::Pin};
use tokio::io::{AsyncRead, AsyncReadExt};
use tokio_util::io::StreamReader;

const LIMIT: usize = 102400;

pub async fn read(headers: &HeaderMap, body: Body) -> Result<Vec<u8>> {
    let encoding = headers
        .get(header::CONTENT_ENCODING)
        .and_then(|h| h.to_str().ok())
        .unwrap_or("identity")
        .to_ascii_lowercase();
    let incoming = StreamReader::new(body.into_data_stream().map_err(io::Error::other));
    let mut reader: Pin<Box<dyn AsyncRead + Send>> = match encoding.as_str() {
        "" | "identity" => Box::pin(incoming),
        "gzip" => Box::pin(GzipDecoder::new(incoming)),
        "deflate" => Box::pin(ZlibDecoder::new(incoming)),
        "br" => Box::pin(BrotliDecoder::new(incoming)),
        _ => {
            return Err(Error::bare(
                StatusCode::UNSUPPORTED_MEDIA_TYPE,
                "요청을 처리할 수 없습니다.",
            ));
        }
    };
    let mut bytes = Vec::new();
    reader
        .as_mut()
        .take((LIMIT + 1) as u64)
        .read_to_end(&mut bytes)
        .await
        .map_err(|_| Error::bad("요청 본문을 읽을 수 없습니다."))?;
    if bytes.len() > LIMIT {
        return Err(Error::bare(StatusCode::PAYLOAD_TOO_LARGE, "요청을 처리할 수 없습니다."));
    }
    Ok(bytes)
}
