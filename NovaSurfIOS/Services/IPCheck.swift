import Foundation

/// Cek IP yang terlihat dari WebView profil itu.
/// Harus dipanggil lewat URLSession yang memakai proxy yang sama,
/// atau cukup buka https://ipinfo.io/json di dalam WebView.
/// Versi sederhana: fetch via URLSession dengan proxy yang sama.
struct IPInfo: Decodable {
    var ip: String?
    var country: String?
    var city: String?
    var org: String?
}

enum IPCheck {
    static func fetch(proxy: ProxyConfig, password: String?) async -> IPInfo? {
        let config = URLSessionConfiguration.ephemeral
        config.connectionProxyDictionary = [
            "HTTPEnable": true,
            "HTTPProxy": proxy.host,
            "HTTPPort": proxy.port,
            "HTTPProxyUsername": proxy.username,
            "HTTPProxyPassword": password ?? ""
        ]
        let session = URLSession(configuration: config)
        guard let url = URL(string: "https://ipinfo.io/json"),
              let (data, _) = try? await session.data(from: url) else { return nil }
        return try? JSONDecoder().decode(IPInfo.self, from: data)
    }
}
