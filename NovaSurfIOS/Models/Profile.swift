import Foundation

enum ProxyCountry: String, Codable, CaseIterable, Identifiable {
    case us = "US"
    case canada = "CA"
    case other = "OTHER" // untuk tes Webshare Free — lokasi random
    var id: String { rawValue }
    var flag: String {
        switch self {
        case .us: return "🇺🇸"
        case .canada: return "🇨🇦"
        case .other: return "🌍"
        }
    }
    var label: String {
        switch self {
        case .us: return "Amerika Serikat"
        case .canada: return "Kanada"
        case .other: return "Lainnya (tes free)"
        }
    }
    var defaultHostHint: String {
        switch self {
        case .us: return "us.resi.provider.com"
        case .canada: return "ca.resi.provider.com"
        case .other: return "p.webshare.io"
        }
    }
}

struct ProxyConfig: Codable, Equatable {
    var country: ProxyCountry
    var host: String
    var port: Int
    var username: String
    // Password TIDAK disimpan di sini — simpan di Keychain,
    // key: "proxy-password-<profileUUID>"
    var hasPassword: Bool = false

    var display: String { "\(country.flag) \(host):\(port)" }
    var isComplete: Bool { !host.isEmpty && port > 0 && !username.isEmpty && hasPassword }
}

struct MuseProfile: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String                 // contoh: "Muse Kerja", "Muse Pribadi"
    var colorHex: String = "#0EA5E9" // warna kartu profil
    var proxy: ProxyConfig
    var museURL: String = "https://muse.ai"
    var createdAt: Date = Date()
    var lastUsedAt: Date? = nil

    // Identifier untuk WKWebsiteDataStore — HARUS stabil selamanya.
    // Kalau UUID ini berubah, cookie / login akun itu hilang.
    var dataStoreID: UUID { id }
}
