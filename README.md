# NovaSurf iOS — Multi-Akun Muse + Proxy US / Canada

Clone fungsional NovaSurf untuk iOS, bukan port Windows-nya.
NovaSurf asli adalah browser desktop Windows — pilih negara, browsing
lewat proxy negara itu, ganti negara dari toolbar.
Fitur intinya: Global Browsing, Fast Country Switching, dan
Encrypted proxy connections.

Versi iOS ini menambahkan yang NovaSurf Windows tidak punya:
**1 profil = 1 akun Muse, 1 cookie jar, 1 proxy sendiri.**

## Kenapa ini bisa jalan di iOS (iOS 17+)

1. **Multi-akun terisolasi — API resmi WebKit**
iOS 17 memperkenalkan persistent `WKWebsiteDataStore` per profil.
"Users with multiple accounts on the same site can simultaneously
log into them within different profiles. They don't need to keep
logging in and out to switch between accounts because cookies are
separate between profiles."
Caranya: `WKWebsiteDataStore(forIdentifier: profileUUID)` —
satu UUID = satu store = satu akun.

2. **Proxy per-profil — API resmi iOS 17+, tanpa VPN / Network Extension**
`WKWebsiteDataStore.proxyConfigurations = [ProxyConfiguration(...)]`
dengan `httpCONNECTProxy` + `applyCredential(username:password:)`.
Setiap store punya proxy sendiri, jadi Akun A bisa US, Akun B bisa
Canada, bersamaan. Ini API publik, bukan private API.

3. **Engine wajib WebKit**
iOS tidak mengizinkan Chromium. Semua profil pakai `WKWebView`.
Itu bukan kekurangan untuk Muse — muse.ai adalah web app.

## Struktur proyek

```
NovaSurfIOS/
App/NovaSurfApp.swift Entry point SwiftUI
Models/Profile.swift Profil + ProxyConfig (Codable)
Services/ProfileStore.swift CRUD profil, persist UserDefaults
Services/Keychain.swift Simpan password proxy di Keychain
Services/WebViewFactory.swift Buat WKWebView per profil + proxy
Services/IPCheck.swift Cek IP / negara aktif
Views/ContentView.swift Daftar profil + browser
Views/BrowserView.swift WKWebView wrapper + toolbar
Views/ProfileFormView.swift Tambah / edit profil & proxy
```

## Cara build — v2, project lengkap (20 Des 2026 update)

Project Xcode lengkap sudah dibuat: `NovaSurfIOS.xcodeproj`
sudah ada di zip ini, tinggal buka — tidak perlu buat project baru.

1. Butuh **Mac + Xcode 15+**. File IPA tidak bisa dibuat dari
   Linux / dari chat ini — iOS app hanya bisa di-build & di-sign
   di Xcode di Mac.
2. Di Mac: unzip, buka `NovaSurfIOS.xcodeproj`, pilih iPhone kamu
   sebagai target, di Signing & Capabilities pilih Team Apple ID
   kamu (free Apple ID bisa, sertifikat 7 hari).
   Bundle ID default `com.novasurf.ios` — ganti kalau sudah dipakai.
3. Tekan Run (Cmd+R). Tidak perlu capability Network Extension / VPN.
   Yang dibutuhkan hanya `WebKit` + `Network` framework (auto-link).
4. Run di iPhone fisik (Simulator bisa, tapi cek IP proxy tetap jalan).
5. Tambah profil: Nama akun → Negara US / Canada / Lainnya (tes free)
   → isi proxy `host:port:user:pass` dari provider kamu → Save →
   tap profil → login muse.ai di profil itu. Jangan login akun yang
   sama di 2 profil.
6. Tes gratis dulu: lihat `WEBSHARE-FREE-TEST.md` — 2 profil tes,
   Cek IP harus beda, dan muse.ai harus minta login lagi di profil 2.

## Proxy — yang harus kamu siapkan sendiri

Aplikasi ini TIDAK menyediakan proxy. Kamu butuh provider proxy
residential / static ISP US & Canada, format HTTP CONNECT:

```
US: us.resi.provider.com:8000 user: xxx pass: yyy
CA: ca.resi.provider.com:8000 user: xxx pass: yyy
```

Aturan penting untuk akun login:
- **Sticky / static, bukan rotating.** IP berubah di tengah sesi =
Muse minta verifikasi / logout. Rotating hanya untuk browsing biasa.
- **1 akun = 1 IP tetap.** Jangan pakai IP yang sama untuk 2 akun.
- **Jangan ganti negara di tengah sesi login.** Ganti proxy =
buat profil baru, atau logout dulu, ganti, login lagi.
- Datacenter proxy murah tapi paling gampang di-flag. Residential /
static ISP lebih mahal tapi lebih stabil untuk akun.

## Batasan jujur (baca sebelum pakai)

- iOS hanya bisa menampilkan 1 WKWebView aktif dengan nyaman.
Profil lain tetap login (cookie tersimpan di store-nya), tapi
tidak jalan paralel di foreground seperti desktop. Switch profil =
ganti WebView, bukan logout.
- WebSocket / streaming Muse tetap lewat proxy yang sama, karena
proxy di-set di level data store.
- Kalau provider proxy kamu hanya SOCKS5, butuh gateway HTTP CONNECT
di depan, atau ganti provider. `ProxyConfiguration` di contoh ini
pakai HTTP CONNECT.
- Multi-akun untuk mengelabui deteksi / melanggar ToS Muse bisa
membuat akun di-flag. Gunakan untuk akun kerja/pribadi yang sah
dan berbeda, masing-masing dengan IP-nya sendiri yang konsisten.
- App Store: jangan pasarkan sebagai "bypass / antidetect / evade".
Pasarkan sebagai "multi-profile browser with per-profile proxy".

## File yang sudah ada / belum ada

- ✅ `NovaSurfIOS.xcodeproj/project.pbxproj` — sudah dibuat,
  target iOS 17.0, Swift 5, bundle `com.novasurf.ios`
- ✅ Semua Swift + Assets.xcassets (icon placeholder, isi
  AppIcon 1024x1024 sendiri sebelum submit App Store)
- ✅ `Info.plist` digenerate otomatis Xcode
  (`GENERATE_INFOPLIST_FILE = YES`)
- ❌ File IPA — hanya bisa dibuat di Xcode di Mac dengan signing
  team kamu sendiri, tidak bisa dibuat di sini.
- Akun Apple Developer (99 USD/tahun) untuk TestFlight / App Store.
  Untuk coba sendiri: sideload dengan free provisioning (7 hari)
  atau AltStore / SideStore.
