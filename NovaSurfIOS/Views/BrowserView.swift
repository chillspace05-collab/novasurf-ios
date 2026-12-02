import SwiftUI
import WebKit

struct BrowserView: UIViewRepresentable {
    let profile: MuseProfile
    let password: String?

    func makeUIView(context: Context) -> WKWebView {
        let webView = WebViewFactory.makeWebView(for: profile, password: password)
        webView.navigationDelegate = context.coordinator
        if let url = URL(string: profile.museURL) {
            webView.load(URLRequest(url: url))
        }
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            // Error paling umum di sini: proxy salah / auth gagal / IP diblokir.
            // Tampilkan di UI lewat delegate / binding di versi lengkap.
            print("Navigation failed: \(error.localizedDescription)")
        }
    }
}
