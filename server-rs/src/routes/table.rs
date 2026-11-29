use super::*;
use axum::routing::MethodFilter as M;
macro_rules! spec {
    ($($method:ident $path:literal => $operation:literal [$access:ident, $schema:literal];)+) => {
        &[$((M::$method, $path, $operation, Access::$access, $schema)),+]
    };
}

mod content;
mod teams;

const CORE: &[Entry] = spec! {
    GET "/health" => "health" [Public, ""];
    POST "/auth/register" => "auth.register" [Public, "email:email password:password,min8,str name:min2,str"];
    POST "/auth/login" => "auth.login" [Public, "email:email password:str"];
    POST "/auth/verify-email" => "auth.verify" [Public, ""];
    POST "/auth/resend-verification" => "auth.resend" [Public, "email:email"];
    POST "/auth/logout" => "auth.logout" [Required, ""];
    POST "/auth/refresh" => "auth.refresh" [Refresh, ""];
    PATCH "/auth/fcm-token" => "auth.fcm" [Required, "token:max4096,str"];
    GET "/bible/random" => "bible.random" [Public, ""];
    GET "/bible/today" => "bible.today" [Required, ""];
    GET "/bible/meditations" => "bible.list" [Required, ""];
    PATCH "/bible/meditations/{id}" => "bible.note" [Required, "note:str"];
    GET "/bible/search" => "bible.search" [Required, ""];
    GET "/spotify/search" => "spotify.search" [Required, ""];
    POST "/uploads" => "uploads.upload" [Required, "multipart"];
};

pub fn entries() -> impl Iterator<Item = &'static Entry> {
    CORE.iter().chain(content::ROUTES).chain(teams::ROUTES)
}

pub async fn dispatch(operation: &str, ctx: Context) -> Result {
    match operation.split_once('.') {
        Some(("auth", op)) => crate::auth::handle(op, ctx).await,
        Some(("songs", op)) => crate::songs::handle(op, ctx).await,
        Some(("bible", op)) => crate::bible::handle(op, ctx).await,
        Some(("spotify", _)) => crate::spotify::search(ctx).await,
        Some(("uploads", _)) => crate::uploads::upload(ctx).await,
        Some(("posts", op)) => crate::posts::handle(op, ctx).await,
        Some(("organizations", op)) => crate::organizations::handle(op, ctx).await,
        Some(("contis", op)) => crate::contis::handle(op, ctx).await,
        Some(("history", op)) => crate::history::handle(op, ctx).await,
        Some(("rooms", op)) => crate::rooms::handle(op, ctx).await,
        _ if operation == "health" => Ok(crate::health::check()),
        _ => Err(Error::internal("unknown operation")),
    }
}
