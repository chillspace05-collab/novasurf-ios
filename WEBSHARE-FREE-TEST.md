# Tes NovaSurf iOS dengan Webshare Free — Rp0

Tujuan tes ini BUKAN login akun Muse beneran.
Tujuan: buktikan aplikasi jalan — profil terisolasi,
proxy per-profil jalan, Cek IP berubah.

## 1. Daftar Webshare (5 menit)

1. Buka webshare.io di Safari / laptop
2. Sign up pakai email atau Google — tanpa kartu kredit.
   Free plan aktif langsung: 10 proxies, no card.
3. Buka dashboard: dashboard.webshare.io → menu **Proxy → List**
4. Pastikan Authentication = **Username / Password**,
   BUKAN IP Whitelist. iPhone IP-nya berubah-ubah,
   whitelist akan gagal.

Yang kamu dapat (gratis, selamanya):
- 10 proxies, 1 GB/bulan
- Protokol HTTP / SOCKS5

## 2. Catat 2 proxy pertama

Di dashboard, tiap baris punya:
- Proxy Address (IP atau hostname, contoh: 45.x.x.x)
- Port (contoh: 20000-20009 untuk 10 proxy free)
- Username (BEDA per proxy — username ke-1 untuk IP ke-1,
  username ke-2 untuk IP ke-2, dst)
- Password (sama untuk semua, lihat di dashboard)

Contoh format di dashboard (angka contoh, JANGAN pakai ini):
```
Proxy 1:  45.123.45.10:20000  user: abc123-1  pass: ****
Proxy 2:  45.123.45.11:20001  user: abc123-2  pass: ****
```

PENTING: lokasi free itu random — kebanyakan Eropa,
kadang US, Meksiko, Israel. Kamu TIDAK bisa pilih
US / Canada di free tier. Jadi jangan kaget kalau
Cek IP muncul Jerman / Belanda. Itu normal untuk tes ini.

## 3. Masukkan ke NovaSurf iOS

Buat 2 profil tes:

**Profil A — Test 1**
- Nama: Test Webshare 1
- Negara: Lainnya (tes free)
- Host: [Proxy Address Proxy 1]
- Port: [Port Proxy 1]
- Username: [Username Proxy 1]
- Password: [Password dari dashboard]

**Profil B — Test 2**
- Nama: Test Webshare 2
- Negara: Lainnya (tes free)
- Host: [Proxy Address Proxy 2]
- Port: [Port Proxy 2]
- Username: [Username Proxy 2]
- Password: [Password yang sama]

## 4. Checklist tes (yang harus lolos)

Buka Profil A → tap **Cek IP**:
- [ ] IP yang muncul BUKAN IP asli kamu
- [ ] Country sesuai negara proxy itu di dashboard
- [ ] Buka muse.ai — halaman kebuka, bukan error proxy

Buka Profil B → tap **Cek IP**:
- [ ] IP-nya BEDA dari Profil A
- [ ] Kalau buka muse.ai di Profil B, status login
      TIDAK ikut dari Profil A (harus minta login lagi).
      Itu bukti cookie terisolasi — PASS.

Ganti ke Profil A lagi:
- [ ] IP balik ke IP Profil A
- [ ] Tidak perlu login ulang kalau tadi sudah login di A

## 5. Kalau gagal — troubleshooting

| Gejala | Penyebab paling umum | Perbaiki |
|---|---|---|
| Cek IP masih IP asli | Proxy belum kepakai / host salah ketik | Cek host & port dari dashboard, copy-paste jangan ketik manual |
| Error 407 / Proxy Auth Required | Username salah per proxy | Username Proxy 1 ≠ Username Proxy 2. Pakai username yang sebaris dengan IP itu |
| Timeout / tidak bisa connect | IP free itu mati / 1 GB habis | Di dashboard, pakai fitur Replace IP, atau coba proxy ke-3 |
| muse.ai minta verifikasi | IP datacenter shared sudah di-flag | NORMAL untuk free tier. Jangan login akun utama. Lanjut ke Decodo trial untuk tes residential |

## 6. Setelah tes ini lolos, lanjut ke

Decodo trial 3 hari / 100 MB — di sana kamu baru bisa
pilih US dan Canada beneran, dan tes login akun Muse
dengan residential IP. Webshare free sudah selesai
tugasnya di titik ini: membuktikan aplikasi jalan.

Jangan pakai profil Test Webshare untuk akun Muse asli.
Hapus kedua profil tes itu sebelum buat profil US / CA berbayar.
