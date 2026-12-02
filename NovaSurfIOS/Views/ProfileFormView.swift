import SwiftUI

struct ProfileFormView: View {
    @EnvironmentObject var store: ProfileStore
    @Environment(\.dismiss) var dismiss

    var existing: MuseProfile? = nil

    @State private var name = ""
    @State private var country: ProxyCountry = .us
    @State private var host = ""
    @State private var port = ""
    @State private var username = ""
    @State private var password = ""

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
                    Picker("Negara", selection: $country) {
                        ForEach(ProxyCountry.allCases) { c in
                            Text("\(c.flag) \(c.label)").tag(c)
                        }
                    }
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
            .onAppear { loadExisting() }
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
