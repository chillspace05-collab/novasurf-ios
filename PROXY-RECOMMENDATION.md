# Rekomendasi Proxy — NovaSurf iOS (US / Canada)

Harga dicek 2 Des 2026 dari halaman perbandingan publik.
Harga bisa berubah — cek halaman pricing provider sebelum bayar.

## Kesimpulan dulu

Untuk Muse multi-akun, JANGAN beli Residential per-GB.
Beli **Static Residential / ISP Proxy, dedicated, per-IP per bulan.**

Kenapa: Muse itu chat teks, traffic kecil. Yang kamu butuhkan
bukan GB banyak, tapi **1 IP tetap per akun, tidak berubah-ubah.**
Residential per-GB itu sticky session-nya cuma menit sampai
maksimal 90 menit / beberapa jam, lalu IP ganti — akun jadi
sering verifikasi / logout.

Static ISP: IP itu milik kamu selama sewa, tidak rotate,
unlimited bandwidth (atau 100 GB/IP/bulan, sudah jauh lebih
dari cukup untuk chat).

## 1. Rekomendasi utama: Decodo (dulu Smartproxy)

- Produk: **Static Residential — Dedicated**
- Harga: **$3.33/IP/bulan untuk 3 IP, $2.90/IP untuk 10 IP,
  $2.50/IP untuk 200 IP**
- Lokasi: US, Canada, UK, Jerman, dll — 19 negara untuk
  dedicated ISP
- IP bisa dipertahankan selamanya selama sewa aktif,
  HTTP(S) & SOCKS5, unlimited threads
- Cocok untuk: 3-10 akun, mau dashboard paling gampang

Contoh hitung: 5 akun (3 US + 2 CA) = 5 IP
- Beli paket 3 IP dulu ($10/bulan) + 2 IP tambahan,
  atau langsung 10 IP ($29/bulan) kalau rencana nambah akun.

## 2. Paling murah & fleksibel: IPRoyal

- Produk: **Static Residential Proxies**
- Harga: **$1.80/IP untuk 1 hari (coba dulu),
  $2.70/IP untuk 30 hari, $2.55 untuk 60 hari,
  $2.40/IP untuk 90 hari**
- Pool: US 135.681 IP, Canada 14.862 IP
- Unlimited traffic, unlimited concurrent sessions,
  HTTP/HTTPS + SOCKS5, 31+ negara
- Cocok untuk: coba 1-2 akun dulu sehari, baru commit bulanan

Contoh hitung: 5 akun x $2.70 = **$13.50/bulan**

## 3. Enterprise / paling dipercaya: Oxylabs & Bright Data

- Oxylabs ISP: dari **$1.50/IP shared, $2.10/IP dedicated**,
  100K+ pool, 14 negara, self-service
- Bright Data ISP: **$1.80/IP shared, $3.50/IP dedicated
  (10 IP), $2.75/IP di 100 IP**, 1.3M+ pool
- Cocok untuk: tim / skala besar, butuh invoice & compliance.
  Untuk solo 2-5 akun, biasanya overkill dan proses KYC lebih berat.
  Bright Data residential bahkan sekarang hanya untuk perusahaan
  terverifikasi.

## 4. Yang dihindari

- **Webshare $0.30/IP** — murah tapi shared / bukan dedicated
  di tier itu. IP dipakai bareng orang lain = akun gampang ke-flag.
- **Datacenter proxy $0.60-$1.40/IP** — paling gampang dideteksi
  sebagai proxy, jangan untuk akun login.
- **Proxy gratis / list gratis di internet** — IP sudah
  dipakai ribuan orang, sering sudah di-ban.
- **Residential per-GB rotating** — Decodo $4/GB, Bright Data
  $8/GB list, Oxylabs $6-8/GB. Mahal dan IP ganti terus.

## Checklist sebelum bayar (wajib)

Tanyakan / cek di dashboard provider:
- [ ] Produknya Static Residential / ISP, **dedicated** (bukan shared)
- [ ] Auth: **username:password** (bukan cuma IP whitelist,
      karena iPhone IP-nya berubah)
- [ ] Protokol: **HTTP / HTTPS (HTTP CONNECT)** — ini yang
      dipakai aplikasi NovaSurf iOS
- [ ] Country targeting: **US dan Canada bisa dipilih terpisah**
- [ ] IP tidak rotate selama masa sewa
- [ ] Bisa ganti / refund IP kalau IP-nya ternyata sudah jelek / di-ban

## Format yang dimasukkan ke aplikasi

Provider biasanya kasih seperti ini:

```
Host: us-static.provider.com
Port: 8000
Username: user-xxx-country-us-session-abc123
Password: ********
```

Catatan: beberapa provider menaruh kode negara / session ID
di dalam username, contoh `user-xxx-country-US`.
JANGAN ubah username itu — itu yang menentukan negara exit-nya.
Di aplikasi, isi persis seperti yang dikasih provider.

Untuk Canada, minta endpoint / username terpisah:
`country-CA`, bukan ganti IP yang sama.

## Cara test sebelum login Muse

1. Beli 1 IP US 1 hari (IPRoyal $1.80) atau 3 IP Decodo.
2. Masukkan ke 1 profil di aplikasi, tap **Cek IP**.
3. Harus muncul: IP baru, Country: US, City sesuai pilihan.
4. Buka muse.ai, login 1 akun, pakai 1-2 hari.
5. Kalau stabil, baru beli IP Canada + IP US lain untuk akun ke-2, ke-3.
6. Jangan login akun ke-2 dengan IP akun ke-1.
