import SwiftUI

struct ProfileFormView: View {
    @EnvironmentObject var store: ProfileStore
    @Environment(\.dismiss) var dismiss

    var existing: MuseProfile? = nil

    @State private var name = ""
    @State private var country: ProxyCountry = .us
    @State private var provider = "webshare"
    @State private var host = ""
    @State private var port = ""
    @State private var username = ""
    @State private var password = ""

    // Isian otomatis: pilih provider + negara, host & port terisi sendiri.
    // Angka ini cuma awal — ubah kalau di dashboard provider kamu beda.
    var preset: (host: String, port: String) {
        switch provider {
        case "iproyal": return ("geo.iproyal.com", "12321")
        case "decodo": return ("gate.decodo.com", "10001")
        case "custom": return ("", "")
        default: return ("p.webshare.io", "20000")
        }
    }
    func autofill() {
        host = preset.host
        port = preset.port
        if name.isEmpty {
            let n = store.profiles.filter { $0.proxy.country == country }.count + 1
            name = "Muse \(country.rawValue)-\(n)"
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Akun") {
                    TextField("Nama profil, contoh: Muse Kerja", text: $name)
                    HStack {
                        Text("URL Muse")
                        Spacer()
                        Text("https://muse.ai").foregroundStyle(.secondary)
                    }
                }
                Section("Proxy — US / Canada") {
                    Picker("Provider", selection: $provider) {
                        Text("Webshare (tes free)").tag("webshare")
                        Text("IPRoyal").tag("iproyal")
                        Text("Decodo").tag("decodo")
                        Text("Lainnya / Custom").tag("custom")
                    }
                    .onChange(of: provider) { _ in autofill() }
                    Picker("Negara", selection: $country) {
                        ForEach(ProxyCountry.allCases) { c in
                            Text("\(c.flag) \(c.label)").tag(c)
                        }
                    }
                    .onChange(of: country) { _ in autofill() }
                    Text("Host & port terisi otomatis dari provider. Ubah kalau di dashboard provider kamu beda.")
                        .font(.caption).foregroundStyle(.secondary)
                    TextField("Host, contoh: \(country.defaultHostHint)", text: $host)
                        .textInputAutocapitalization(.never).disableAutocorrection(true)
                    TextField("Port, contoh: 8000", text: $port)
                        .keyboardType(.numberPad)
                    TextField("Username proxy", text: $username)
                        .textInputAutocapitalization(.never).disableAutocorrection(true)
                    SecureField("Password proxy", text: $password)
                    Text("Pakai proxy sticky / static ISP. Jangan rotating untuk akun login.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Section {
                    Button("Simpan Profil") { save() }
                        .disabled(name.isEmpty || host.isEmpty || port.isEmpty)
                }
            }
            .navigationTitle(existing == nil ? "Tambah Akun Muse" : "Edit Profil")
            .toolbar { Button("Batal") { dismiss() } }
            .onAppear { loadExisting(); if existing == nil { autofill() } }
        }
    }

    func loadExisting() {
        guard let e = existing else { return }
        name = e.name; country = e.proxy.country; host = e.proxy.host
        port = String(e.proxy.port); username = e.proxy.username
        password = Keychain.password(for: e.id) ?? ""
    }

    func save() {
        let proxy = ProxyConfig(
            country: country, host: host.trimmingCharacters(in: .whitespaces),
            port: Int(port) ?? 0, username: username, hasPassword: !password.isEmpty
        )
        if var e = existing {
            e.name = name; e.proxy = proxy; store.update(e)
            if !password.isEmpty { Keychain.savePassword(password, for: e.id) }
        } else {
            let profile = MuseProfile(name: name, proxy: proxy)
            store.add(profile)
            if !password.isEmpty { Keychain.savePassword(password, for: profile.id) }
        }
        dismiss()
    }
}
