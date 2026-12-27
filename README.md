# OpenBlast

Game puzzle blok 8×8 bergaya kasual untuk Android yang dibangun dengan **Flutter**. Susun berbagai bentuk blok di papan, bersihkan baris dan kolom secara bersamaan untuk mendapatkan kombo tinggi, dan selesaikan 96 level pada mode Petualangan.

> Dikembangkan oleh **Sunandar3221** • Lisensi **GNU GPLv3** • Tanpa iklan & bisa dimainkan offline.

---

## Unduh Versi Release (APK Android)

File **APK release** (sudah ditandatangani dengan *release keystore*, bukan versi debug) tersedia di **Google Drive**:

- **Link Download APK (`arm64-v8a`, ~15,5 MB):** [Unduh OpenBlast Release APK di Google Drive](https://drive.google.com/file/d/14KtcorlLHP21LbyXI9L5WY3KgHlRzrdP/view?usp=drivesdk)

Cara memasang:
1. Buka tautan Google Drive di atas lalu unduh file `OpenBlast-v1.0.0-release.apk`.
2. Buka file APK dari pengelola file Android.
3. Jika diminta, izinkan pemasangan aplikasi dari sumber tersebut (*Install unknown apps*), lalu tekan **Install**.

---

## Fitur Utama

- **Mode Klasik:** Bermain tanpa batas untuk mengejar skor tertinggi, kombo beruntun, dan **+10 Diamond** setiap kelipatan **10.000 poin** (10.000, 20.000, dst.).
- **Mode Petualangan (200 Level):**
  - Level **1–96** tersedia langsung, dengan hadiah **+10 Diamond** **satu kali per level** (disegel di brankas terenkripsi agar tidak bisa di-*farm* ulang lewat reset atau *reinstall*).
  - Ekspansi **Level 97–200** (Master & Legenda) bisa dibuka permanen seharga **100 Diamond**.
- **Mode Ledakan (Baru — 50 Diamond):** Mode arcade seru dengan **bom waktu** yang menghitung mundur tiap langkah; bersihkan baris/kolom bom untuk menjinakkannya dan raih bonus **+120 poin**.
- **Revive di Semua Mode (5 Diamond):** Kehabisan ruang atau bom meledak? Gunakan **5 Diamond** untuk membersihkan area tengah 4×4, memperpanjang bom tersisa, dan lanjut bermain.
- **Brankas Diamond Terenkripsi & Bertanda Tangan:** Diamond **tidak dapat dibeli** (hanya diperoleh dari bermain) dan disimpan dengan enkripsi **AES-256-GCM** + tanda tangan **HMAC-SHA256** (`DiamondVault.kt`) serta **Android Auto Backup** agar tetap aman dari modifikasi dan bertahan saat aplikasi dihapus lalu dipasang ulang (pada akun Google yang sama).
- **Simpan & Lanjutkan Otomatis:** Progres papan 8×8, potongan di tray, bom, skor, dan kombo otomatis tersimpan (`SharedPreferences` dengan `commit()`) setiap kali menaruh balok, menekan *back*, keluar ke menu, atau saat aplikasi ditutup paksa—selama belum kalah atau menamatkan level.
- **Drag & Drop Halus:** Potongan balok terangkat di atas jari lengkap dengan *ghost preview* dan sorotan baris/kolom yang akan terhapus.
- **Navigasi Gestur Android (Back):** Mendukung tombol kembali dan gestur *swipe back* Android (`PopScope` & `enableOnBackInvokedCallback`).
- **Layar Loading:** Menampilkan identitas **OpenBlast**, indikator loading berputar, dan kredit **Developer Sunandar3221** (±4,8 detik).
- **Multi-Bahasa (11 Bahasa + Auto):** Default **Auto** mengikuti bahasa HP secara otomatis. Mendukung **Inggris**, **Indonesia**, **Prancis**, **Spanyol**, **Korea**, **Jepang**, **Mandarin (Sederhana & Tradisional)**, **Hindi**, **Rusia**, dan **Jerman**—bisa diganti kapan saja di menu **Pengaturan → Bahasa**.
- **Pengaturan, Audio, Pencapaian & Repo GitHub:** Sakelar suara/musik sintetis native (`AudioTrack`), getaran haptik, tombol tautan langsung **Repo GitHub**, 8 medali pencapaian, dan penyimpanan progres lokal.

---

## Struktur Proyek

```text
lib/
├── main.dart                  # Shell aplikasi, navigasi PopScope & splash screen
├── theme/app_theme.dart       # Palet warna & gaya visual
├── models/game_models.dart    # Model data balok, level, pencapaian, progres
├── data/game_data.dart        # Data terstruktur 7 warna, 24 bentuk, 96 level, 8 medali
├── services/
│   ├── game_engine.dart       # Logika papan 8x8, validasi, kombo & spawner
│   └── platform_service.dart  # Bridge MethodChannel ke Android native
├── widgets/                   # Komponen UI 3D reusable (blok, tombol, logo, dialog)
└── screens/                   # Layar Loading, Beranda, Petualangan, Gameplay & Hasil
```

---

## Build dari Source Code

Pastikan **Flutter SDK** dan **Android SDK** sudah terpasang di komputer Anda:

```bash
git clone https://github.com/sunandar3221/OpenBlast.git
cd OpenBlast
flutter pub get
flutter test
```

Untuk membuat **APK release**, siapkan *keystore* Anda sendiri dan buat file `android/key.properties`:

```properties
storePassword=PASSWORD_KEYSTORE_ANDA
keyPassword=PASSWORD_KEY_ANDA
keyAlias=ALIAS_KEY_ANDA
storeFile=keystore/openblast-release.jks
```

Lalu jalankan:

```bash
flutter build apk --release
```

File APK hasil build akan berada di `build/app/outputs/flutter-apk/app-release.apk`.

---

## Lisensi

Proyek ini dirilis di bawah lisensi **GNU General Public License v3.0 (GPLv3)**. Lihat file [LICENSE](LICENSE) untuk informasi lengkap.

Copyright © 2026 **Sunandar3221**.
