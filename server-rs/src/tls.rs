pub(super) fn install_crypto_provider() {
    if rustls::crypto::ring::default_provider().install_default().is_err() {
        tracing::warn!("rustls 암호화 공급자가 이미 설치되어 있습니다.");
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn installs_provider_for_default_tls_client_config() {
        super::install_crypto_provider();
        let _config = rustls::ClientConfig::builder()
            .with_root_certificates(rustls::RootCertStore::empty())
            .with_no_client_auth();
    }
}
