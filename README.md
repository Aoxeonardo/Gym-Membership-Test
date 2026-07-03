# Gym Membership App (Flutter MVP)

Aplikasi ini dibuat dari proposal **Gym Membership Management System** dan diadaptasi menjadi **mobile app Flutter** dengan data lokal (`shared_preferences`). Fitur utamanya:

- Login admin dan member
- Dashboard admin
- CRUD member
- CRUD paket membership
- Aktivasi / perpanjang membership
- Check-in berbasis **kode member / QR MVP**
- Notifikasi membership akan habis
- QR member
- Riwayat check-in member

## Akun (di database `gym_membership`)

### Admin
- Email: `admin@gymfit.com`
- Password: `admin123`

### Member
- `budi@email.com` / `member123`
- `sari@email.com` / `member123`

> Aplikasi sekarang **online penuh** ke MySQL lewat API (`gym_api`). Tidak ada lagi data contoh /
> `shared_preferences`. Pastikan server (Laragon) menyala, HP & PC satu WiFi, dan `ApiService.baseUrl`
> di `lib/data/api_service.dart` sesuai IP PC (`ipconfig` → Wi-Fi IPv4).

## Cara Menjalankan

Karena paket ini berisi **source code utama** (`lib/` + `pubspec.yaml`), langkah paling aman adalah:

1. Ekstrak folder ini lalu buka terminal di dalam folder `gym_membership_app`
2. Generate folder platform Flutter:
   ```bash
   flutter create .
   ```
3. Ambil dependency:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```
5. Login memakai akun demo di atas.

Alternatif lain: buat project Flutter baru di VS Code, lalu salin folder `lib/` dan file `pubspec.yaml` dari paket ini ke project tersebut.

## Catatan MVP

- Data disimpan lokal memakai `shared_preferences`.
- Halaman **QR Check-in** saat ini memakai input **kode member** sebagai simulasi hasil scan agar mudah dijalankan di emulator maupun perangkat tanpa setup kamera.
- QR member sudah ditampilkan dan siap di-upgrade ke scanner kamera pada tahap berikutnya.

## Struktur Folder

```text
lib/
  data/
  models/
  pages/
    admin/
    member/
  utils/
  widgets/
  main.dart
```

## Pengembangan Lanjutan

- Integrasi scanner kamera (`mobile_scanner`)
- Backend Firebase / REST API
- Upload foto member
- Export laporan
- Push notification
