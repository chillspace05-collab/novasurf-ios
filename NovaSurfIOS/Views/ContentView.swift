import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: ProfileStore
    @State private var activeProfile: MuseProfile?
    @State private var showForm = false
    @State private var editingProfile: MuseProfile?
    @State private var ipInfo: IPInfo?
    @State private var ipChecking = false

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
                                Text(profile.proxy.isComplete ? "Proxy terisi" : "Proxy belum lengkap")
                                    .font(.caption2)
                                    .foregroundStyle(profile.proxy.isComplete ? .green : .orange)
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
