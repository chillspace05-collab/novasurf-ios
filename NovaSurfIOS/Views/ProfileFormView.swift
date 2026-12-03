import SwiftUI

struct ProfileFormView: View {
    @EnvironmentObject var store: ProfileStore
    @Environment(\.dismiss) var dismiss

    var existing: MuseProfile? = nil

    @State private var name = ""
    @State private var country: ProxyCountry = .us
    @State private var provider = "webshare"
    @State private var useExternalVPN = false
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
        // Urutan pertama: database proxy bulk (TXT) — proxy berikutnya
        // yang belum dipakai, berurutan. Kalau tidak ada, pakai preset provider.
        if let next = store.nextPoolEntry(), existing == nil {
            host = next.host
            port = String(next.port)
            username = next.username
            password = next.password
        } else {
            host = preset.host
            port = preset.port
        }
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
                    Picker("Koneksi", selection: $useExternalVPN) {
                        Text("Proxy per profil").tag(false)
                        Text("Tanpa proxy — pakai VPN luar").tag(true)
                    }
                    .pickerStyle(.segmented)
                    if useExternalVPN {
                        Text("Profil ini tidak set proxy sama sekali — koneksi jalan lewat VPN yang sudah nyala di iPhone. Pastikan VPN aktif sebelum buka profil ini. Semua profil VPN keluar lewat IP yang sama, jadi jangan pakai mode ini untuk 2 akun sekaligus.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Picker("Negara", selection: $country) {
                        ForEach(ProxyCountry.allCases) { c in
                            Text("\(c.flag) \(c.label)").tag(c)
                        }
                    }
                    .onChange(of: country) { _ in autofill() }
                    if !useExternalVPN {
                        Picker("Provider", selection: $provider) {
                            Text("Webshare (tes free)").tag("webshare")
                            Text("IPRoyal").tag("iproyal")
                            Text("Decodo").tag("decodo")
                            Text("Lainnya / Custom").tag("custom")
                        }
                        .onChange(of: provider) { _ in autofill() }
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
                }
                Section {
                    Button("Simpan Profil") { save() }
                        .disabled(name.isEmpty || (!useExternalVPN && (host.isEmpty || port.isEmpty)))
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
        useExternalVPN = e.proxy.useExternalVPN
    }

    func save() {
        let proxy = ProxyConfig(
            country: country,
            host: useExternalVPN ? "" : host.trimmingCharacters(in: .whitespaces),
            port: useExternalVPN ? 0 : (Int(port) ?? 0),
            username: useExternalVPN ? "" : username,
            hasPassword: useExternalVPN ? false : !password.isEmpty,
            useExternalVPN: useExternalVPN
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
