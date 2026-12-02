import Foundation
import Combine

@MainActor
final class ProfileStore: ObservableObject {
    @Published private(set) var profiles: [MuseProfile] = []
    private let key = "novasurf.profiles.v1"

    init() { load() }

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
