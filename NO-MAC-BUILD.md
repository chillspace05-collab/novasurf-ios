# Build NovaSurf iOS TANPA Mac — 3 Cara

Kamu tidak punya Mac. Tetap bisa. Intinya: Xcode hanya jalan
di macOS, jadi kita pinjam Mac orang lain (cloud) untuk
langkah build saja. Nulis kode tetap di Windows / HP.

## Cara A (REKOMENDASI, Rp0): GitHub Actions + Sideloadly

Paling murah, sudah disiapkan file-nya di project ini.

### Yang kamu butuhkan
- Akun GitHub (gratis)
- Akun Apple ID biasa (gratis, yang dipakai di iPhone)
- PC Windows + kabel USB ke iPhone
- Aplikasi Sideloadly (gratis, Windows) — untuk install IPA ke iPhone

### Langkah 1 — Upload ke GitHub (10 menit)
1. Buat repo baru di github.com, nama bebas misal `novasurf-ios`
2. Pilih **Public** — macOS runner minutes gratis untuk repo publik.
   Repo private juga bisa, tapi jatah gratisnya bulanan lalu
   bayar per menit (macOS ~10x harga Linux).
3. Upload semua isi folder `novasurf-ios/` ini ke repo,
   branch `main`. Bisa lewat web GitHub (Add file > Upload files),
   tidak perlu install git.
4. Pastikan file ini ada di repo:
   `.github/workflows/ios-build.yml`
   `NovaSurfIOS.xcodeproj/xcshareddata/xcschemes/NovaSurfIOS.xcscheme`

### Langkah 2 — Build di cloud (5-10 menit)
1. Di repo GitHub, buka tab **Actions**
2. Pilih **Build iOS App (NovaSurfIOS - unsigned IPA)**
3. Klik **Run workflow** (atau otomatis jalan tiap push ke main)
4. Tunggu sampai hijau / selesai.
   Yang terjadi di belakang: GitHub menyalakan Mac virtual,
   menjalankan `xcodebuild` yang sama seperti Xcode di Mac,
   lalu mematikan Mac-nya lagi.

### Langkah 3 — Download IPA
1. Di halaman run yang selesai, scroll ke bawah ke **Artifacts**
2. Download `NovaSurfIOS-unsigned-ipa`
3. Unzip — di dalamnya ada `NovaSurfIOS-unsigned.ipa`

### Langkah 4 — Install ke iPhone pakai Sideloadly
1. Install Sideloadly di Windows, colok iPhone via USB,
   trust computer di iPhone.
2. Di Sideloadly: pilih iPhone, drag IPA ke kolom IPA,
   isi Apple ID + password.
   Sideloadly akan sign IPA itu dengan sertifikat personal
   gratis (7 hari) dan install ke iPhone.
3. Di iPhone: Settings > General > VPN & Device Management >
   trust Apple ID kamu.
4. Buka NovaSurf, tes 2 profil Webshare free seperti di
   `WEBSHARE-FREE-TEST.md`.

Catatan 7 hari: sertifikat gratis Apple ID hanya 7 hari.
Tiap minggu ulang Langkah 4 saja (build ulang tidak perlu
kalau kode tidak berubah — IPA yang sama bisa di-sign ulang).
Kalau mau 1 tahun tanpa perpanjang mingguan, butuh Apple
Developer $99/tahun — itu tetap wajib kalau mau masuk
App Store / TestFlight, apapun cara build-nya.

### Kalau build gagal di GitHub
- Buka log job `build` di Actions, cari baris error pertama.
- Penyebab paling umum: scheme tidak ketemu — pastikan
  file `.xcscheme` di atas ter-upload (GitHub web kadang
  menyembunyikan folder `xcshareddata`, cek di repo).
- Penyebab kedua: repo private dan jatah menit habis —
  ganti ke Public, atau tunggu reset bulanan.

---

## Cara B (Paling gampang, Rp0 500 menit/bulan): Codemagic

Kalau GitHub terasa ribet, pakai Codemagic — CI khusus mobile.

- Free plan: **500 menit Mac mini M2 per bulan, 1 user,
  1 build sekaligus**. Setelah itu $0.095/menit.
- Build iOS biasanya 5-8 menit, jadi 500 menit itu banyak.
- Plus: code signing & upload ke TestFlight sudah built-in,
  tidak perlu tulis YAML manual untuk kasus sederhana.
  Untuk project native seperti ini tetap pakai `codemagic.yaml`
  (belum dibuat di project ini — minta kalau mau pakai cara ini).

Langkah: daftar codemagic.io > hubungkan repo GitHub kamu >
pilih workflow iOS > Build > download IPA / kirim ke TestFlight.

Kekurangan vs GitHub Actions: harus belajar dashboard Codemagic,
dan free minutes tidak berlaku untuk team account.

---

## Cara C (Mau pakai Xcode beneran, Rp4 ribu/hari): MacinCloud

Kalau kamu mau klik-klik Xcode seperti di Mac asli, sewa Mac cloud.

- Pay-As-You-Go: **$1/jam atau $4/hari**, Managed mulai $25/bulan.
- Dapat remote desktop Mac dengan Xcode + iOS Simulator
  sudah terinstall. Upload project zip ini, buka di Xcode,
  Run / Archive seperti biasa.
- Cocok untuk: debug interaktif, cek Simulator, atau kalau
  build GitHub gagal dan kamu mau lihat error-nya langsung
  di Xcode.

Kekurangan: bayar per jam, tidak ada admin/root di paket
termurah, dan tetap butuh Apple ID untuk signing.

---

## Cara yang TIDAK bisa

- Install Xcode di Windows / Linux — Xcode hanya untuk macOS.
- Build IPA pakai Swift toolchain Linux — itu hanya bisa
  compile Swift server, tidak ada SwiftUI / UIKit / iOS SDK.
- Minta IPA jadi langsung dari chat ini — IPA harus di-sign
  dengan Apple ID / sertifikat kamu, tidak bisa di-sign
  dengan akun orang lain.

## Rekomendasi urutan

1. Coba **Cara A** dulu — Rp0, file workflow sudah jadi.
2. Kalau stuck di GitHub, pindah ke **Cara B (Codemagic)**.
3. Kalau butuh debug di Xcode GUI, sewa **Cara C** 1 hari ($4)
   untuk beresin, lalu balik ke Cara A untuk build rutin.
