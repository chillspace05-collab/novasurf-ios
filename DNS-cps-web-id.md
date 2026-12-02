# DNS untuk cps.web.id — NovaSurf Web di surf.cps.web.id

Domain kamu: **cps.web.id**
Dashboard NovaSurf akan jalan di: **https://surf.cps.web.id**
Website utama di `cps.web.id` TIDAK berubah, tidak terganggu.

## Langkah 1 — Deploy dulu di Cloudflare Pages (5 menit)

1. Cloudflare Dashboard > Workers & Pages > Create > Pages
2. Connect to Git > pilih repo `novasurf-ios`
3. Build output directory: `cloudflare-web` > Deploy
4. Catat alamat Pages-nya, contoh: `novasurf-web.pages.dev`
   (nama persisnya muncul setelah deploy — pakai nama itu di langkah 2)

## Langkah 2 — Tambah Custom Domain di Pages (2 menit)

1. Di project Pages `novasurf-web` > Custom domains > Set up a custom domain
2. Ketik persis: `surf.cps.web.id` > Continue > Activate domain
3. Cloudflare akan bilang salah satu dari dua hal ini:

### A. Kalau DNS cps.web.id sudah di Cloudflare
Cloudflare akan menambahkan record-nya sendiri secara otomatis.
Tidak ada yang perlu kamu ketik di DNS. Tunggu 1-5 menit, lalu
buka `https://surf.cps.web.id` — harusnya sudah tampil dashboard.
Selesai. Lanjut ke Langkah 3.

### B. Kalau DNS cps.web.id masih di registrar / hosting lain
Cloudflare akan menampilkan record yang harus kamu tambahkan
secara manual. Tambahkan record ini di tempat DNS kamu dikelola
(tempat kamu beli domain / hosting — misal Niagahoster, Rumahweb,
IDCloudHost, atau panel hosting kamu):

```
Type:  CNAME
Name:  surf
Target / Value:  novasurf-web.pages.dev
TTL:   Auto / 3600
Proxy status: Proxied (awan orange, kalau ada pilihan itu)
```

Catatan penting untuk `.web.id`:
- Name cukup isi `surf` saja, BUKAN `surf.cps.web.id` — kebanyakan
  panel DNS otomatis menambahkan `cps.web.id` di belakangnya.
  Kalau panel kamu minta FQDN, isi penuh `surf.cps.web.id`.
- JANGAN hapus atau ubah record yang sudah ada untuk `cps.web.id`
  (A / MX / TXT website & email kamu). Hanya TAMBAH record CNAME
  `surf` ini.
- Kalau panel DNS kamu tidak punya pilihan Proxied / orange cloud,
  tidak apa-apa — CNAME biasa (DNS only) tetap jalan, hanya
  tanpa proteksi Cloudflare di depan.

Tunggu propagasi DNS 5 menit – 1 jam, lalu buka
`https://surf.cps.web.id`.

## Langkah 3 — Cek sudah jalan atau belum

- Buka `https://surf.cps.web.id` di iPhone
- Harusnya tampil dashboard "NovaSurf Web"
- Tekan Cek IP — harusnya tampil IP + negara dari Cloudflare
- Kalau muncul error "Invalid SSL" / "525": tunggu 10-15 menit,
  Cloudflare sedang menerbitkan sertifikat SSL untuk subdomain baru.
  Itu otomatis, tidak perlu beli SSL.
- Kalau muncul halaman Pages 404: deploy Pages belum selesai,
  atau custom domain belum di-activate di langkah 2.

## Langkah 4 — Pasang di Home Screen iPhone

1. Buka `https://surf.cps.web.id` di Safari
2. Share > Add to Home Screen > Add
3. Ikon NovaSurf Web muncul di Home Screen, seperti aplikasi

## Ringkasan record (untuk disalin)

```
surf.cps.web.id  CNAME  novasurf-web.pages.dev
```

Itu saja. Satu record. Website utama kamu tetap di
`cps.web.id` seperti biasa.
