# LaporKita — Public Complaint Management System

**LaporKita** adalah aplikasi mobile pelaporan fasilitas umum dan pelayanan publik berbasis **Flutter** dengan pemantauan status *real-time* antara **Masyarakat (Warga)** dan **Petugas (Admin)**.

---

## Fitur Utama

### 1. Autentikasi & Kontrol Akses (RBAC)
* **Splash Screen**: Memeriksa sesi `FirebaseAuth` secara otomatis dan mengarahkan pengguna ke halaman sesuai peran (`user` atau `admin`).
* **Pilih Peran (`RoleSelectionScreen`)**: Memisahkan alur masuk **Warga** dan **Petugas / Admin**.
* **Login & Registrasi**: Warga dapat mendaftar akun baru (otomatis `role: "user"`), sedangkan akun **Petugas / Admin** hanya dapat login (dikelola oleh administrator sistem).

### 2. Persona Warga (Citizen)
* **Beranda**: Menyediakan 8 kategori pengaduan (*Infrastruktur & Fasilitas Umum*, *Kebersihan & Lingkungan*, *Transportasi & Lalu Lintas*, *Penerangan Jalan*, *Pelayanan Publik*, *Keamanan & Ketertiban*, *Sosial*, dan *Lainnya*) serta tombol mengambang **`+ Lapor`**.
* **Buat Pengaduan**: Form tervalidasi dengan batas karakter (Judul maks 50, Deskripsi maks 500, Lokasi maks 150) dan lampiran hingga **5 foto bukti**.
* **Riwayat Laporan**: Daftar aduan *real-time*, filter status (`Semua`, `Menunggu`, `Diproses`, `Selesai`, `Ditolak`), pop-up detail + galeri foto, serta pembatalan aduan dengan konfirmasi **countdown 5 detik** (khusus status `Menunggu`).
* **Profil**: Lihat & edit profil, halaman FAQ, dan logout.

### 3. Persona Petugas (Admin)
* **Dashboard Petugas**: Ringkasan jumlah aduan (`Menunggu`, `Diproses`, `Selesai`), filter 5 status, dan daftar seluruh laporan secara *real-time*.
* **Kelola Aduan**: Detail lengkap laporan (galeri foto, pelapor, kategori, lokasi, deskripsi) serta tindak lanjut status sesuai *State Machine* (`Menunggu` → `Diproses`/`Ditolak`, `Diproses` → `Selesai`) beserta tanggapan resmi.

---

## Tech Stack

* **Frontend**: Flutter (Dart, Material 3), `google_fonts`, `flutter_svg`, `image_picker`
* **Backend & Database**: Firebase Authentication, Cloud Firestore
* **Media Storage**: Cloudinary (upload hingga 5 foto per pengaduan)

---

## Struktur Proyek (`lib/`)

```text
lib/
├── core/
│   ├── constants/    # Warna (AppColors), rute (AppRoutes), enum & kategori (AppCategories)
│   ├── theme/        # Konfigurasi tema global Material 3 (AppTheme)
│   └── utils/        # Validator form reusable (FormValidators)
├── models/           # UserModel & ComplaintModel
├── services/         # AuthService, ComplaintService, CategoryService
├── widgets/          # AppLogo, CustomInput, PrimaryButton, ComplaintCard, StatusBadge, ComplaintPhotoGallery
└── screens/
    ├── auth/         # Splash, Onboarding, RoleSelection, Login, Register
    ├── user/         # HomeUser, CreateComplaint, ComplaintHistory, DetailComplaint
    ├── admin/        # DashboardAdmin, DetailAdmin
    └── profile/      # Profile, EditProfile, FAQ
```

---

## Cara Menjalankan Proyek

### Prasyarat
* Flutter SDK terpasang (`flutter doctor` bersih)
* Konfigurasi Firebase (`lib/firebase_options.dart` & `android/app/google-services.json`) sudah tersedia

### Langkah Instalasi & Jalankan
```powershell
# 1. Unduh seluruh dependensi
flutter pub get

# 2. Jalankan di perangkat Android / Emulator
flutter run

# Atau jalankan ringan di web-server lokal
flutter run -d web-server --web-port=8080
```

### Pengujian & Build Rilis
```powershell
# Menjalankan seluruh automated widget test
flutter test

# Build APK Android versi rilis
flutter build apk --release
```

---

## Dokumentasi Terkait
* [PRD.md](PRD.md) — *Single Source of Truth* spesifikasi sistem, RBAC, skema data, dan State Machine.
* [FRONTEND_SETUP.md](FRONTEND_SETUP.md) — Dokumentasi inisialisasi struktur proyek dan *Design System*.
