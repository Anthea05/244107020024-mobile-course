# Week 08 — Mid Project Review & Code Review

Dokumentasi evaluasi paruh semester, disiplin Git Flow, otomasi CI, serta verifikasi hasil *code review* untuk aplikasi **Offline Notes & Campus Notify** (lanjutan arsitektur *Clean Architecture* pada `_07_week_7_clean_architecture`).

---

## Status Kesiapan Paruh Semester

- **Status Aplikasi:** Berjalan identik dengan akhir Minggu 7 ditambah fitur validasi input catatan.
- **Arsitektur:** *Feature-First Clean Architecture* (`presentation -> domain <- data`) dengan sterilitas layer `domain` terjaga (bebas import Flutter/Dio/SQLite).
- **Static Analysis (`flutter analyze`):** Bersih (*0 issues found*).
- **Code Formatting (`dart format`):** Terstandar otomatis.
- **Automated Testing (`flutter test`):** Seluruh unit test & widget test hijau (*All tests passed*).
- **Continuous Integration:** Aktif via `.github/workflows/ci.yml` pada setiap `pull_request`.

---

## Peta Issue & Pull Request

| Item | Judul / Nama | Branch Asal → Target | Status |
| :--- | :--- | :--- | :--- |
| **PR #1** | `feat(notes): validasi input judul kosong + test` | `feat/notes-input-validation` → `main` | Merged (`8f7cb83`) |

---

## Fitur Utama & Stack Teknologi

### Fitur Utama
- Manajemen catatan luring (*offline-first*) dengan penyimpanan lokal SQLite.
- Validasi domain pada *Use Case* (`AddNote`) untuk mencegah penyimpanan catatan dengan judul kosong atau hanya berisi spasi.
- Umpan balik pesan error secara reaktif pada antarmuka pengguna (*presentation layer*).

### Stack Teknologi
- **Framework:** Flutter & Dart
- **State Management:** Riverpod
- **Navigation:** GoRouter
- **Local Database & Networking:** SQLite (`sqflite`) & Dio
- **CI/CD:** GitHub Actions

---

## Cara Menjalankan Aplikasi & Pengujian

Seluruh kode sumber aplikasi berada pada direktori `_07_week_7_clean_architecture`. Jalankan perintah berikut dari terminal:

```bash
# 1. Masuk ke direktori project Minggu 7
cd _07_week_7_clean_architecture

# 2. Unduh seluruh dependensi
flutter pub get

# 3. Jalankan pemeriksaan static analysis & format kode
flutter analyze
dart format --output=none --set-exit-if-changed .

# 4. Jalankan seluruh unit test
flutter test

# 5. Jalankan aplikasi pada perangkat Android atau emulator
flutter run
```
## Dokumentasi & Bukti Pengujian

| No | Tahap / Skenario Pengujian | Keterangan Hasil | Bukti Screenshot |
| :---: | :--- | :--- | :---: |
| 1 | **Pull Request Merged (#1)** | PR kecil (`feat/notes-input-validation`) berisi deskripsi *Masalah, Solusi, Cara Uji* berhasil di-merge ke branch utama. | <img src="screenshots/01-pr-merged.png" alt="Pull Request Merged" width="250"> |
| 2 | **GitHub Actions CI Hijau** | Workflow `.github/workflows/ci.yml` otomatis menjalankan `flutter analyze` dan `flutter test` dengan status lulus. | <img src="screenshots/02-ci-green.png" alt="GitHub Actions CI Green" width="250"> |
| 3 | **Static Analysis & Unit Test** | Output terminal lokal menunjukkan `No issues found!` pada `flutter analyze` dan `All tests passed!` pada `flutter test`. | <img src="screenshots/03-analyze-test-green.png" alt="Flutter Analyze dan Test" width="250"> |
| 4 | **Uji Manual: Validasi Input Kosong** | Saat pengguna menekan tombol **Simpan** dengan kolom judul kosong/spasi, pesan error validasi muncul dan data ditolak. | <img src="screenshots/04-app-validation-error.jpeg" alt="Validasi Error" width="250"> |
| 5 | **Uji Manual: Simpan Input Valid** | Saat kolom judul dan isi catatan diisi dengan valid, catatan baru berhasil disimpan ke SQLite dan tampil di daftar. | <img src="screenshots/05-app-validation-success.jpeg" alt="Validasi Sukses" width="250"> |