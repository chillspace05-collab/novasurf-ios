import Foundation
import Combine

@MainActor
final class ProfileStore: ObservableObject {
    @Published private(set) var profiles: [MuseProfile] = []
    @Published private(set) var proxyPool: [ProxyPoolEntry] = []
    private let key = "novasurf.profiles.v1"
    private let poolKey = "novasurf.proxy_pool.v1"

    init() { load(); loadPool() }

    // MARK: - Database Proxy (bulk TXT)
    func loadPool() {
        guard let data = UserDefaults.standard.data(forKey: poolKey),
              let decoded = try? JSONDecoder().decode([ProxyPoolEntry].self, from: data)
        else { proxyPool = []; return }
        proxyPool = decoded
    }
    func savePool() {
        if let data = try? JSONEncoder().encode(proxyPool) {
            UserDefaults.standard.set(data, forKey: poolKey)
        }
    }
    /// Import teks bulk, kembalikan jumlah baris baru yang ditambahkan.
    @discardableResult
    func importPool(text: String) -> Int {
        let fresh = ProxyPoolEntry.parse(text: text)
        var added = 0
        for e in fresh where !proxyPool.contains(where: { $0.host == e.host && $0.port == e.port && $0.username == e.username }) {
            proxyPool.append(e); added += 1
        }
        savePool(); return added
    }
    func clearPool() { proxyPool = []; savePool() }
    /// Proxy berikutnya yang belum dipakai profil mana pun, berurutan.
    func nextPoolEntry() -> ProxyPoolEntry? {
        proxyPool.first { e in
            !profiles.contains { $0.proxy.host == e.host && $0.proxy.port == e.port && $0.proxy.username == e.username }
        }
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([MuseProfile].self, from: data)
        else { profiles = []; return }
        profiles = decoded
    }

    func save() {
        if let data = try? JSONEncoder().encode(profiles) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(_ profile: MuseProfile) { profiles.append(profile); save() }

    func update(_ profile: MuseProfile) {
        guard let i = profiles.firstIndex(where: { $0.id == profile.id }) else { return }
        profiles[i] = profile; save()
    }

    func delete(_ profile: MuseProfile) {
        profiles.removeAll { $0.id == profile.id }
        save()
        Task { await WebViewFactory.deleteProfileData(profile) }
        Keychain.deletePassword(for: profile.id)
    }

    func touch(_ profile: MuseProfile) {
        var p = profile; p.lastUsedAt = Date(); update(p)
    }
}
