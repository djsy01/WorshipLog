use super::*;

pub fn router() -> Router<Arc<App>> {
    let mut router = Router::new();
    for &(method, path, operation, auth, schema) in table::entries() {
        let handler = on(method, move |State(app): State<Arc<App>>, request: Request| async move {
            let mut headers = HeaderMap::new();
            let result = input::context(app, request, operation, auth, schema, &mut headers).await;
            let response = match result {
                Ok(ctx) if operation == "rooms.stream" => crate::rooms::connect(ctx).await,
                Ok(ctx) => table::dispatch(operation, ctx).await.map(|v| {
                    let status = if method == MethodFilter::POST {
                        StatusCode::CREATED
                    } else {
                        StatusCode::OK
                    };
                    (status, Json(v)).into_response()
                }),
                Err(error) => Err(error),
            };
            if let Err(error) = &response {
                error.log(operation);
            }
            let mut response = response.into_response();
            response.headers_mut().extend(headers);
            response
        });
        router = router.route(path, handler.clone()).route(&format!("{path}/"), handler);
    }
    router
        .fallback(not_found)
        .method_not_allowed_fallback(not_found)
        .layer(axum::extract::DefaultBodyLimit::disable())
        .layer(axum::middleware::from_fn(input::headers))
}
