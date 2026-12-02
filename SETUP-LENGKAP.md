# SETUP LENGKAP — NovaSurf Multi-Akun Muse (Sudah Diatur Semua)

Keputusan sudah dibuat. Kamu tidak perlu pilih-pilih lagi.
Ikuti urutan 1 → 5. Yang sudah jadi ditandai ✅, yang butuh
akun kamu ditandai 🔑 (tidak bisa aku lakukan tanpa login kamu).

## Jawaban singkat: BISA multi-akun Muse?

**Ya, bisa — dengan aplikasi iOS native.**
1 profil = 1 akun Muse = 1 cookie terpisah + 1 proxy US/CA sendiri.
Web saja (Vercel / Cloudflare Pages) TIDAK bisa — browser tidak
bisa set proxy per profil dan cookie Muse tetap milik muse.ai.

Jadi arsitekturnya 2 bagian, sudah aku atur:
- **Aplikasi iOS native** = tempat buka Muse multi-akun (inti)
- **Website Cloudflare kamu** = dashboard pengelola profil (pendukung)

## ✅ Yang sudah aku atur / buatkan

| # | Keputusan | File |
|---|---|---|
| 1 | Aplikasi iOS: SwiftUI, iOS 17+, WKWebView, 1 WKWebsiteDataStore per profil, 1 HTTP CONNECT proxy per profil, password di Keychain | `NovaSurfIOS/` |
| 2 | Project Xcode lengkap, tinggal buka | `NovaSurfIOS.xcodeproj/project.pbxproj` |
| 3 | Build tanpa Mac: GitHub Actions, repo Public = menit macOS gratis, hasil IPA unsigned | `.github/workflows/ios-build.yml` + `NovaSurfIOS.xcodeproj/xcshareddata/xcschemes/NovaSurfIOS.xcscheme` |
| 4 | Install ke iPhone: Sideloadly / AltStore, Apple ID gratis, sertifikat 7 hari | `NO-MAC-BUILD.md` |
| 5 | Dashboard web: Cloudflare Pages, subdomain `surf.cps.web.id` | `cloudflare-web/index.html`, `wrangler.toml`, `functions/api/ip.js` |
| 6 | Proxy tes: Webshare Free, 10 proxy + 1GB/bulan, tanpa kartu | `WEBSHARE-FREE-TEST.md` |
| 7 | Proxy asli: IPRoyal $1.80/IP 1 hari untuk tes, lalu Decodo Static $3.33/IP/bulan. JANGAN residential per-GB rotating | `PROXY-RECOMMENDATION.md` |
| 8 | Profil default (3 akun): Muse US-1, Muse US-2, Muse CA-1 — 1 IP tetap per akun, jangan dipakai bareng | `profiles-contoh.json` |
| 9 | Format profil bersama web ↔ iOS: JSON yang sama, export dari web bisa dipakai sebagai contekan isi form di iOS | `profiles-contoh.json` + tombol Export di dashboard web |

## 🔑 Yang HANYA bisa kamu lakukan (3 hal, ~30 menit total)

Aku tidak bisa lakukan ini tanpa akun / password kamu.
Jangan kirim password ke chat — lakukan sendiri di akun kamu:

### 1. GitHub (10 menit) — untuk build IPA
- Buat akun github.com (kalau belum ada), buat repo **Public** `novasurf-ios`
- Upload isi zip `novasurf-ios.zip` ini ke repo, branch `main`
- Buka tab Actions > Run workflow > tunggu hijau > download artifact `NovaSurfIOS-unsigned-ipa`

### 2. Cloudflare Pages (10 menit) — untuk dashboard web
- Di Cloudflare Dashboard > Workers & Pages > Create > Pages > Connect to Git > pilih repo yang sama
- Build output directory: `cloudflare-web` > Deploy
- Custom domain: tambah `surf.cps.web.id`
- Hasil: `https://surf.cps.web.id` — buka di iPhone > Share > Add to Home Screen

### 3. Proxy + akun Muse (10 menit)
- Daftar Webshare Free, ambil 2 proxy pertama, isi ke 2 profil tes di aplikasi (lihat `WEBSHARE-FREE-TEST.md`)
- Tes: Cek IP Profil 1 ≠ Profil 2, dan muse.ai di Profil 2 harus minta login lagi
- Kalau lolos, beli IPRoyal 1 IP US 1 hari ($1.80) untuk 1 akun asli, tes 1 hari, baru beli sisanya
- Login Muse: 1 akun per profil, jangan pernah login akun yang sama di 2 profil, jangan ganti proxy di tengah sesi

## Urutan kerja (jangan dibalik)

1. **Hari ini, Rp0:** GitHub Actions → IPA → Sideloadly → tes Webshare Free (2 profil)
2. **Besok, $1.80:** IPRoyal 1 hari → tes 1 akun Muse asli via US
3. **Kalau stabil:** Decodo / IPRoyal bulanan untuk akun ke-2 dan ke-3 (US + CA)
4. **Paralel:** Deploy dashboard Cloudflare, pakai sebagai pengelola profil

## Kalau gagal di mana?
- Build GitHub merah → buka log Actions, kirim screenshot error ke aku
- IPA tidak bisa install → cek trust Apple ID di Settings > General > VPN & Device Management
- Cek IP masih IP asli → host/port/username proxy salah ketik, copy-paste dari dashboard provider
- Muse minta verifikasi terus → IP datacenter/shared, ganti ke Static ISP residential

## File di zip ini (final)
```
novasurf-ios.zip
├── SETUP-LENGKAP.md            <- file ini, baca pertama
├── README.md
├── NO-MAC-BUILD.md
├── PROXY-RECOMMENDATION.md
├── WEBSHARE-FREE-TEST.md
├── profiles-contoh.json
├── NovaSurfIOS/                <- kode aplikasi iOS
├── NovaSurfIOS.xcodeproj/
├── .github/workflows/ios-build.yml
└── cloudflare-web/             <- dashboard web
    ├── index.html
    ├── wrangler.toml
    ├── functions/api/ip.js
    └── README-CLOUDFLARE.md
```
