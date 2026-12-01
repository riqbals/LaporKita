# LaporKita

Aplikasi mobile pelaporan fasilitas umum dan pelayanan publik berbasis Flutter. Masyarakat dapat melaporkan masalah seperti jalan rusak, lampu jalan mati, drainase tersumbat, atau sampah, lalu memantau status penanganannya secara *real-time*. Petugas (admin) dapat melihat seluruh aduan, mengubah status, dan memberikan tanggapan resmi.

Acuan regulasi: UU No. 25 Tahun 2009 dan Perpres No. 76 Tahun 2013 tentang Pelayanan Publik.

## Fitur

### Warga (`user`)

- Splash screen, onboarding (sekali), registrasi, login, dan logout.
- Membuat aduan: judul, kategori, deskripsi, alamat/patokan lokasi, dan foto dari kamera atau galeri.
- Melihat daftar aduan pribadi yang diperbarui secara *real-time*.
- Melihat detail aduan beserta tanggapan petugas.
- Membatalkan/menghapus aduan, hanya saat statusnya masih `Menunggu`.
- Melihat dan mengubah profil (`name`, `phone`).
- Halaman FAQ.

### Petugas (`admin`)

- Login dan logout (akun petugas tidak dibuat lewat registrasi).
- Dashboard ringkasan jumlah aduan per status.
- Melihat seluruh aduan dan memfilternya berdasarkan status.
- Mengubah status aduan dan menulis tanggapan resmi.
- Melihat dan mengubah profil sendiri.

### Alur status aduan

```
Menunggu ──► Diproses ──► Selesai   (tanggapan wajib saat Selesai)
    │
    └──────► Ditolak                (tanggapan wajib)
```

Warga hanya dapat membatalkan aduan yang berstatus `Menunggu`.

## Teknologi

- **Framework:** Flutter (Dart), target minimal Android 6.0 (API 23)
- **Autentikasi:** Firebase Authentication (Email/Password)
- **Database:** Cloud Firestore
- **Penyimpanan foto:** Cloudinary

## Struktur Folder

```
lib/
├── core/        # konstanta, tema, utilitas (validator, kompresi gambar)
├── models/      # user_model.dart, complaint_model.dart
├── services/    # auth, kategori, aduan
├── widgets/     # komponen UI yang dipakai ulang
└── screens/
    ├── auth/    # splash, onboarding, login, register
    ├── user/    # beranda, buat aduan, detail aduan
    ├── admin/   # dashboard, detail admin
    └── profile/ # profil, edit profil, FAQ
test/            # unit test dan widget test
```

## Menjalankan Proyek

### Prasyarat

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (sesuai versi pada `pubspec.yaml`)
- Android Studio atau VS Code dengan ekstensi Flutter
- Emulator Android atau perangkat fisik
- Konfigurasi Firebase proyek (misalnya `google-services.json` untuk Android) dan akun Cloudinary dengan upload preset `laporkita_upload`

### Langkah

```bash
# 1. Clone repositori
git clone https://github.com/riqbals/LaporKita.git
cd LaporKita

# 2. Pasang dependensi
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

Gunakan `flutter devices` untuk melihat perangkat yang tersedia, lalu `flutter run -d <id-perangkat>` untuk memilih salah satu.

## Menjalankan Test

```bash
# Semua test
flutter test

# Satu file saja
flutter test test/unit_test.dart
```

Isi folder `test/`:

- `unit_test.dart`: unit test `FormValidators`.
- `complaint_model_test.dart` dan `user_model_test.dart`: unit test model data.
- `widget_test.dart`: widget test alur utama aplikasi.

## Kontribusi

Gunakan satu branch per tugas, lalu ajukan Pull Request ke `main`. Format pesan commit mengikuti pola `jenis(lingkup): deskripsi`, misalnya:

```
test(unit): add unit tests for FormValidators
docs(readme): document project overview, setup, and test commands
```
