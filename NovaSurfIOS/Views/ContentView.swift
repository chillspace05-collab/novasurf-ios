import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject var store: ProfileStore
    @State private var activeProfile: MuseProfile?
    @State private var showForm = false
    @State private var editingProfile: MuseProfile?
    @State private var ipInfo: IPInfo?
    @State private var ipChecking = false
    @State private var showPoolImporter = false
    @State private var poolMessage: String?

    // Dashboard web kamu (Cloudflare Pages).
    // Ganti dengan subdomain kamu sendiri, contoh: https://surf.cps.web.id
    // Kalau belum deploy, biarkan seperti ini — tombol Dashboard tidak akan dibuka.
    static let dashboardURL = URL(string: "https://surf.cps.web.id")

    var body: some View {
        NavigationStack {
            if let profile = activeProfile {
                browserScreen(for: profile)
            } else {
                profileList
            }
        }
    }

    // MARK: - Daftar Profil (Home)
    var profileList: some View {
        List {
            Section("Profil Muse — 1 profil = 1 akun, 1 proxy") {
                ForEach(store.profiles) { profile in
                    Button {
                        store.touch(profile)
                        activeProfile = profile
                    } label: {
                        HStack {
                            Text(profile.proxy.country.flag).font(.largeTitle)
                            VStack(alignment: .leading) {
                                Text(profile.name).font(.headline)
                                Text(profile.proxy.display)
                                    .font(.caption).foregroundStyle(.secondary)
                                Text(profile.proxy.useExternalVPN ? "VPN luar — pastikan VPN aktif" : (profile.proxy.isComplete ? "Proxy terisi" : "Proxy belum lengkap"))
                                    .font(.caption2)
                                    .foregroundStyle(profile.proxy.useExternalVPN ? .green : (profile.proxy.isComplete ? .green : .orange))
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.secondary)
                        }
                    }
                    .swipeActions {
                        Button("Edit") { editingProfile = profile }
                        Button("Hapus", role: .destructive) { store.delete(profile) }
                    }
                }
            }
            Section("Database Proxy (TXT)") {
                Text("Import file .txt, 1 baris = 1 proxy — format host:port:username:password. Profil baru akan diisi otomatis berurutan dari database ini.")
                    .font(.caption).foregroundStyle(.secondary)
                Text(store.proxyPool.isEmpty ? "Database proxy masih kosong." : "\(store.proxyPool.count) proxy di database.")
                    .font(.caption)
                Button("Import File .txt") { showPoolImporter = true }
                if !store.proxyPool.isEmpty {
                    Button("Buat Profil dari Semua Proxy") { bulkCreateFromPool() }
                    Button("Hapus Database Proxy", role: .destructive) { store.clearPool() }
                }
                if let msg = poolMessage {
                    Text(msg).font(.caption).foregroundStyle(.secondary)
                }
            }
            Section {
                Text("NovaSurf iOS — tiap profil punya cookie & proxy sendiri. Login Muse sekali per profil, setelah itu tinggal tap untuk switch akun.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section("Dashboard Web") {
                if let url = Self.dashboardURL {
                    Link("Buka Dashboard Web (Cloudflare)", destination: url)
                        .font(.caption)
                }
                Text("Atur profil di dashboard web, lalu isi proxy yang sama di aplikasi ini. Web tidak bisa ganti proxy — proxy hanya jalan di aplikasi ini.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("NovaSurf")
        .toolbar {
            Button { showForm = true } label: {
                Label("Tambah Akun", systemImage: "plus")
            }
        }
        .sheet(isPresented: $showForm) { ProfileFormView() }
        .sheet(item: $editingProfile) { ProfileFormView(existing: $0) }
        .fileImporter(isPresented: $showPoolImporter, allowedContentTypes: [.plainText]) { result in
            switch result {
            case .success(let url):
                guard url.startAccessingSecurityScopedResource() else { return }
                defer { url.stopAccessingSecurityScopedResource() }
                if let text = try? String(contentsOf: url, encoding: .utf8) {
                    let added = store.importPool(text: text)
                    poolMessage = added > 0 ? "\(added) proxy ditambahkan ke database." : "Tidak ada proxy baru yang valid di file itu."
                }
            case .failure:
                poolMessage = "Gagal membaca file."
            }
        }
    }

    func bulkCreateFromPool() {
        let unused = store.proxyPool.filter { e in
            !store.profiles.contains { $0.proxy.host == e.host && $0.proxy.port == e.port && $0.proxy.username == e.username }
        }
        guard !unused.isEmpty else { poolMessage = "Tidak ada proxy yang belum dipakai."; return }
        var made = 0
        for e in unused {
            let n = store.profiles.filter { $0.proxy.country == .us }.count + 1
            let proxy = ProxyConfig(country: .us, host: e.host, port: e.port, username: e.username, hasPassword: !e.password.isEmpty)
            let profile = MuseProfile(name: "Muse US-\(n)", proxy: proxy)
            store.add(profile)
            if !e.password.isEmpty { Keychain.savePassword(e.password, for: profile.id) }
            made += 1
        }
        poolMessage = "\(made) profil dibuat dari database proxy."
    }

    // MARK: - Browser per profil
    func browserScreen(for profile: MuseProfile) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button { activeProfile = nil } label: {
                    Label("Profil", systemImage: "chevron.left")
                }
                Spacer()
                Text("\(profile.proxy.country.flag) \(profile.name)")
                    .font(.subheadline).bold()
                Spacer()
                Button("Cek IP") { Task { await checkIP(for: profile) } }
                    .disabled(ipChecking)
            }
            .padding(.horizontal).padding(.vertical, 8)

            if let ip = ipInfo {
                Text("IP: \(ip.ip ?? "-") • \(ip.city ?? "-"), \(ip.country ?? "-") • \(ip.org ?? "")")
                    .font(.caption2).foregroundStyle(.secondary)
                    .padding(.horizontal).padding(.bottom, 4)
            }

            BrowserView(profile: profile, password: Keychain.password(for: profile.id))
        }
        .navigationBarHidden(true)
        .onAppear { ipInfo = nil }
    }

    func checkIP(for profile: MuseProfile) async {
        ipChecking = true
        defer { ipChecking = false }
        ipInfo = await IPCheck.fetch(proxy: profile.proxy, password: Keychain.password(for: profile.id))
    }
}
