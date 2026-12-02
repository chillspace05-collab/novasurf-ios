# NovaSurf Web — Cloudflare (Pages + Website kamu)

Jawaban singkat: **bisa, dan website + Cloudflare kamu malah
lebih berguna dari Vercel HTML saja** — tapi tetap bukan
pengganti penuh aplikasi iOS native untuk proxy per-akun.

## Yang bisa dilakukan dengan website + Cloudflare kamu

### 1. Hosting dashboard (paling gampang, Rp0)
File di folder ini (`index.html` + `functions/api/ip.js`)
adalah dashboard NovaSurf versi web, siap deploy ke
Cloudflare Pages.

Deploy:
- Cloudflare Dashboard > Workers & Pages > Create > Pages >
  Connect to Git > pilih repo ini > Build output directory:
  `cloudflare-web` > Deploy
- Atau CLI: `npx wrangler pages deploy cloudflare-web --project-name=novasurf-web`
- Hasil: `https://novasurf-web.pages.dev`
- Pasang domain kamu sendiri: Pages > Custom domains >
  tambah `surf.cps.web.id` > Cloudflare otomatis buatkan
  DNS CNAME-nya. Tidak perlu edit DNS manual.

Di iPhone: buka link itu di Safari > Share > Add to Home Screen.
Jadinya seperti aplikasi, tanpa Mac, tanpa build IPA.

### 2. Pakai domain kamu yang sudah ada
Kamu tidak perlu domain baru. Tambah 1 subdomain saja:
- `surf.cps.web.id` → dashboard ini
- Website utama kamu tetap jalan seperti biasa, tidak terganggu.

Kalau website kamu sudah di Cloudflare (DNS orange-cloud),
tambah subdomain di DNS > Add record > CNAME
`surf` → `novasurf-web.pages.dev` > Proxy status: Proxied.

### 3. Cek IP & negara via Cloudflare (sudah dibuat)
`GET /api/ip` di folder `functions/api/ip.js` mengembalikan
IP + negara dari header Cloudflare (`CF-Connecting-IP`,
`request.cf.country`). Tombol "Cek IP" di dashboard memanggil
endpoint ini dulu, fallback ke ipinfo.io kalau gagal.

### 4. Yang TIDAK bisa di web — jujur
- **Proxy per profil TIDAK bisa di HTML/JS browser.**
  Browser tidak punya API seperti `WKWebsiteDataStore.proxyConfigurations`
  di iOS. Proxy di dashboard ini hanya catatan.
  IP yang keluar tetap IP internet / VPN kamu.
- **Cookie Muse tidak terisolasi oleh domain kamu.**
  Login Muse tersimpan di `muse.ai`, bukan di `surf.cps.web.id`.
  Buka 2 profil di tab Safari yang sama = akun tercampur.
  Workaround di web: pakai Safari Profiles berbeda
  (iOS: Settings > Safari > Profiles, buat Profil Kerja &
  Profil Pribadi, masing-masing buka muse.ai sendiri),
  atau browser berbeda.
- **Reverse proxy muse.ai lewat Cloudflare Workers TIDAK
  disarankan untuk login asli.** Workers bisa forward request,
  tapi cookie, WebSocket/streaming Muse, dan verifikasi
  sering rusak, dan IP egress Workers adalah IP datacenter
  Cloudflare (gampang di-flag). Jangan pakai untuk akun asli.

### 5. Kalau mau proxy US/CA beneran, tetap butuh salah satu:
- **Aplikasi iOS native** (project di folder `NovaSurfIOS/`,
  build via GitHub Actions, lihat `NO-MAC-BUILD.md`) —
  satu-satunya yang bisa proxy per profil + cookie terisolasi.
- **VPN / WARP di iPhone** (Cloudflare WARP gratis) —
  1 IP untuk semua akun, bukan per akun. Cocok untuk
  browsing biasa, bukan multi-akun.
- **VPS + proxy server sendiri** + Cloudflare Tunnel
  (`cloudflared`) — untuk advanced, IP tetap 1 per server.

## Jadi, pakai website + Cloudflare untuk apa?
- ✅ Dashboard & pengelola profil (nama, negara, proxy)
- ✅ Landing page / pengingat config tiap akun
- ✅ Cek IP & negara cepat
- ✅ Add to Home Screen, tanpa Mac / tanpa IPA
- ❌ Bukan untuk isolasi cookie Muse
- ❌ Bukan untuk proxy US/CA per akun

Kombinasi ideal: website Cloudflare ini sebagai **dashboard**,
aplikasi iOS native sebagai **browser per profil**.
Di aplikasi iOS, home page bisa diarahkan ke
`https://surf.cps.web.id` — dashboard web jadi halaman
awal aplikasi.
