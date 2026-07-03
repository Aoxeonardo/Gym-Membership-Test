# Skenario Pengujian Menyeluruh — Gyro's Fit

Dokumen ini berisi skenario uji manual end-to-end untuk berburu bug. Aplikasi **online penuh** ke MySQL
`gym_membership` lewat API `gym_api`. Tiap skenario punya **Langkah**, **Ekspektasi**, dan **Verifikasi DB**.

Legenda hasil: ☐ belum diuji · ✅ lolos · ❌ bug ditemukan (catat di bagian "Catatan Bug").

---

## 0. Prasyarat lingkungan

1. Laragon menyala: **nginx** + **MySQL** hijau.
2. HP dan PC berada di **WiFi yang sama**.
3. `ApiService.baseUrl` (`lib/data/api_service.dart`) = IP Wi-Fi PC. Cek dengan `ipconfig`
   → "Wireless LAN adapter Wi-Fi" → IPv4 (saat ditulis: `192.168.1.6`).
4. Uji koneksi dari HP: buka browser HP → `http://<IP-PC>/gym_api/get_members.php` → harus tampil JSON.
5. `flutter pub get` lalu `flutter run`.

**Query reset data uji (jalankan bila perlu kondisi bersih):**
```sql
-- Hapus data buatan saat tes (selain seed mbr-001/mbr-002), hati-hati di produksi
DELETE FROM check_in_records WHERE member_id NOT IN ('mbr-001','mbr-002');
DELETE FROM memberships      WHERE id NOT IN ('ms-001','ms-002');
DELETE FROM members          WHERE id NOT IN ('mbr-001','mbr-002');
```

---

## 1. Konektivitas & integrasi (bukan shared_preferences)

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 1.1 | Buka app dengan server menyala | Data member/paket muncul sesuai isi DB | `SELECT COUNT(*) FROM members;` cocok dengan jumlah di app |
| 1.2 | Tambah 1 member lewat app, lalu cek DB | Member langsung ada di tabel DB | `SELECT * FROM members ORDER BY created_at DESC LIMIT 1;` |
| 1.3 | Ubah data langsung di DB (mis. nama member), restart app | App menampilkan nilai baru dari DB | — (bukti data dari DB, bukan cache) |
| 1.4 | **Matikan WiFi**, buka app | Login gagal dengan pesan "Tidak dapat terhubung ke server…"; daftar kosong | — |
| 1.5 | Nyalakan lagi WiFi, login | Data tampil kembali | — |

> Lulus bagian ini = aplikasi benar-benar online (tidak ada fallback dummy/lokal).

---

## 2. Hak akses (autentikasi & peran)

| # | Langkah | Ekspektasi |
|---|---------|-----------|
| 2.1 | Login admin benar (`admin@gymfit.com` / `admin123`) | Masuk ke dashboard admin |
| 2.2 | Login admin password salah | Pesan "Email atau password salah." |
| 2.3 | Login member benar (`budi@email.com` / `member123`) | Masuk ke tampilan member (QR, riwayat) |
| 2.4 | Login email tidak terdaftar | Pesan "Email atau password salah." |
| 2.5 | Nonaktifkan member (set `is_active=0` via app/DB), coba login member itu | Ditolak (login gagal) |
| 2.6 | Email dengan huruf besar/spasi (` BUDI@email.com `) | Tetap bisa login (dinormalkan ke lowercase/trim) |
| 2.7 | Logout dari admin & member | Kembali ke halaman login; tidak bisa "back" ke halaman sebelumnya tanpa login |
| 2.8 | Member tidak bisa mengakses menu admin | Tidak ada akses ke CRUD/dashboard admin |

Verifikasi DB 2.5: `UPDATE members SET is_active=0 WHERE email='budi@email.com';` (kembalikan ke 1 setelah tes).

---

## 3. Data master — Member (CRUD)

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 3.1 | Tambah member valid (isi semua field, pilih **tanggal lahir via date picker**, gender Perempuan) | Sukses; muncul di daftar dengan kode `GYM-XXXX` | `SELECT name,gender,member_code FROM members ORDER BY created_at DESC LIMIT 1;` → gender = `female` |
| 3.2 | Tambah member, gender Laki-laki | Tersimpan | gender = `male` di DB |
| 3.3 | Tambah dengan email yang sudah ada | Ditolak "Email sudah digunakan." | tidak ada baris baru |
| 3.4 | Submit form kosong | Validasi form menahan submit (pesan wajib diisi) | — |
| 3.5 | Edit member (ubah nama/telepon) | Tersimpan | nilai berubah di DB |
| 3.6 | Edit email member jadi email member lain | Ditolak "Email sudah dipakai member lain." | — |
| 3.7 | Hapus member yang punya membership & check-in | Terhapus beserta data terkait | member + memberships + check-ins miliknya hilang dari DB |
| 3.8 | Cari member (search box) berdasarkan nama/kode | Daftar terfilter benar | — |
| 3.9 | Tanggal lahir: buka date picker, pilih tanggal | Memakai date picker bawaan Android; tanggal terisi benar | `birth_date` sesuai di DB |

---

## 4. Data master — Paket Membership (CRUD)

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 4.1 | Tambah paket (nama, durasi, harga, deskripsi, aktif) | Muncul di daftar paket | `SELECT * FROM membership_packages ORDER BY created_at DESC LIMIT 1;` |
| 4.2 | Edit paket (ubah harga/durasi) | Tersimpan | nilai berubah di DB |
| 4.3 | Nonaktifkan paket | Paket tidak muncul di pilihan saat assign membership | `is_active=0` |
| 4.4 | Hapus paket yang **belum** dipakai | Terhapus | baris hilang |
| 4.5 | Hapus paket yang **sudah** dipakai membership | Ditolak "Paket tidak bisa dihapus karena sudah dipakai membership." | baris tetap ada |
| 4.6 | Durasi/harga diisi huruf atau negatif | Validasi menahan / ditolak server | tidak ada baris invalid |

---

## 5. Transaksi — Membership (assign/perpanjang paket)

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 5.1 | Assign paket ke member yang belum punya membership aktif | Membership dibuat, mulai hari ini, berakhir sesuai durasi | `SELECT start_date,end_date,price_at_purchase,assigned_by FROM memberships ORDER BY created_at DESC LIMIT 1;` |
| 5.2 | Assign lagi (perpanjang) saat masih aktif | Mulai = sehari setelah end_date sebelumnya (lanjut, tidak menimpa) | dua baris membership, tanggal berurutan |
| 5.3 | Cek `assigned_by` | Berisi id admin yang login | `assigned_by` = id admin login |
| 5.4 | Cek `price_at_purchase` | Sama dengan harga paket saat itu (tidak berubah meski harga paket diubah kemudian) | bandingkan dengan harga paket |
| 5.5 | Assign paket nonaktif | Ditolak "Paket sedang tidak aktif." | tidak ada baris baru |

---

## 6. Transaksi — Check-in

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 6.1 | Check-in dengan kode member aktif | Sukses "Check-in berhasil" | `SELECT * FROM check_in_records ORDER BY check_in_time DESC LIMIT 1;` |
| 6.2 | Check-in kode tidak ada | Ditolak "Kode member tidak ditemukan." | tidak ada baris baru |
| 6.3 | Check-in member tanpa membership aktif | Ditolak "Membership member ini sedang tidak aktif." | tidak ada baris baru |
| 6.4 | Check-in member yang membership-nya kedaluwarsa | Ditolak | tidak ada baris baru |
| 6.5 | Kode huruf kecil/spasi | Tetap dikenali (dinormalkan uppercase/trim) | sukses |
| 6.6 | Riwayat check-in tampil di halaman member | Urut terbaru di atas, method tampil "QR Code" | cocok dengan DB |

---

## 7. Report / Dashboard

| # | Langkah | Ekspektasi | Verifikasi DB |
|---|---------|-----------|----------------|
| 7.1 | Dashboard "Member Aktif" | = jumlah member dengan membership aktif hari ini | `SELECT COUNT(DISTINCT member_id) FROM memberships WHERE start_date<=CURDATE() AND end_date>=CURDATE();` |
| 7.2 | "Member Baru Bulan Ini" | = member join bulan berjalan | `SELECT COUNT(*) FROM members WHERE YEAR(join_date)=YEAR(CURDATE()) AND MONTH(join_date)=MONTH(CURDATE());` |
| 7.3 | "Akan Habis (≤7 hari)" | sesuai data | `SELECT COUNT(*) FROM memberships WHERE end_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(),INTERVAL 7 DAY);` |
| 7.4 | "Check-in Hari Ini" | = check-in tanggal hari ini | `SELECT COUNT(*) FROM check_in_records WHERE DATE(check_in_time)=CURDATE();` |
| 7.5 | Notifikasi "Membership akan habis" | muncul untuk membership aktif yang tersisa ≤7 hari | bandingkan dengan query 7.3 |
| 7.6 | Lakukan transaksi baru (assign/check-in) lalu buka dashboard lagi | Angka ikut bertambah | — |

---

## 8. Edge case & bug-hunting

| # | Skenario | Yang dicek |
|---|----------|-----------|
| 8.1 | Nama/alamat berisi karakter unicode/emoji & tanda kutip (`O'Brien`) | Tersimpan utuh (charset utf8mb4), tidak error |
| 8.2 | Field hanya spasi | Ditolak validasi (tidak menyimpan string kosong) |
| 8.3 | Tekan tombol Simpan/Check-in **dua kali cepat** | Tidak membuat data ganda |
| 8.4 | Putus WiFi di tengah operasi tulis | Pesan error jelas; data tidak setengah-jadi (cek DB) |
| 8.5 | Harga sangat besar (mis. 999999999) | Tersimpan / ditolak rapi, tidak overflow tampilan |
| 8.6 | Tanggal lahir di masa depan | Date picker dibatasi `lastDate = hari ini` (tidak bisa pilih) |
| 8.7 | Logout lalu tekan back | Tidak kembali ke sesi sebelumnya |
| 8.8 | Dua perangkat: tambah member di HP-A, refresh di HP-B (login ulang) | Data sinkron dari DB |
| 8.9 | Ganti IP WiFi PC tanpa update baseUrl | App tidak konek → pesan error (ingat update `baseUrl`) |
| 8.10 | Karakter SQL (`'; DROP TABLE`) di input | Aman (prepared statement) — tidak merusak DB |

---

## Catatan Bug (isi saat pengujian)

| Tanggal | Skenario # | Deskripsi bug | Status |
|---------|-----------|---------------|--------|
|         |           |               |        |
