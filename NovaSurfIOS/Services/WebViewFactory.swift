import Foundation
import WebKit
import Network

/// Inti aplikasi: 1 profil = 1 WKWebsiteDataStore persistent + 1 proxy.
/// iOS 17+: WKWebsiteDataStore(forIdentifier:) membuat store terpisah
/// yang cookie / localStorage-nya tidak bocor ke profil lain.
/// Proxy per-store: WKWebsiteDataStore.proxyConfigurations
@MainActor
enum WebViewFactory {

    static func makeWebView(for profile: MuseProfile, password: String?) -> WKWebView {
        // 1. Store terisolasi per profil
        let store = WKWebsiteDataStore(forIdentifier: profile.dataStoreID)

        // 2. Proxy per profil (iOS 17+)
        if #available(iOS 17.0, *) {
            let p = profile.proxy
            if p.useExternalVPN {
                // Mode VPN luar: jangan set proxy sama sekali, dan
                // bersihkan proxy lama kalau profil ini dulu pakai proxy.
                store.proxyConfigurations = []
            } else if !p.host.isEmpty && p.port > 0 {
                let endpoint = NWEndpoint.hostPort(
                    host: NWEndpoint.Host(p.host),
                    port: NWEndpoint.Port(rawValue: UInt16(clamping: p.port)) ?? 8080
                )
                var proxy = ProxyConfiguration(httpCONNECTProxy: endpoint, tlsOptions: nil)
                if !p.username.isEmpty, let password {
                    proxy.applyCredential(username: p.username, password: password)
                }
                store.proxyConfigurations = [proxy]
            } else {
                store.proxyConfigurations = []
            }
        }

        let config = WKWebViewConfiguration()
        config.websiteDataStore = store
        config.allowsInlineMediaPlayback = true
        config.defaultWebpagePreferences.allowsContentJavaScript = true

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }

    /// Hapus semua data satu profil (logout total + hapus store).
    static func deleteProfileData(_ profile: MuseProfile) async {
        try? await WKWebsiteDataStore.remove(forIdentifier: profile.dataStoreID)
    }
}
