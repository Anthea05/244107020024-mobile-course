# Minggu 13: CI/CD dan Otomatisasi (GitHub Actions)

## 1. Ringkasan Pipeline & Bukti Eksekusi
Pipeline Continuous Integration dan Continuous Delivery (CI/CD) dikonfigurasi menggunakan **GitHub Actions** pada file `.github/workflows/week13-ci-cd.yml` untuk mengotomatiskan verifikasi kualitas kode hingga pembuatan artefak rilis Android secara konsisten setiap kali ada perubahan pada branch `main` atau *pull request*[cite: 4, 11].

- **Nama Workflow:** `Week 13 Flutter CI/CD` (`week13-ci-cd.yml`)
- **Job Pipeline:** `ci_and_build_release_android` (`ubuntu-latest`)
- **Commit Sukses (Hijau):** `91ea0d4` (`fix(week-13): restore and fix CI/CD workflow`)
- **Artefak yang Dihasilkan:** `app-release.apk` dan `app-release.aab` (tersimpan selama 7 hari di tab **Actions** $\rightarrow$ **Artifacts**)

---

## 2. Pemeriksaan Otomatis yang Dijalankan
Setiap eksekusi pipeline menjalankan tahapan berurutan berikut di dalam direktori `13-week-13-ci-cd-automation`:

1. **`flutter pub get`**: Mengunduh dan memverifikasi seluruh dependensi proyek.
2. **`dart format --output=none --set-exit-if-changed .`**: Memastikan seluruh kode Dart mematuhi standar pemformatan resmi.
3. **`flutter analyze`**: Menjalankan analisis statis untuk mendeteksi potensi bug, peringatan linter, atau kesalahan tipe sebelum kode di-merge.
4. **`flutter test`**: Menjalankan seluruh unit test dan widget test secara otomatis untuk mencegah regresi fitur.
5. **`flutter build apk --release`**: Membangun paket instalasi Android (`app-release.apk`) untuk kebutuhan pengujian internal.
6. **`flutter build appbundle --release`**: Membangun Android App Bundle (`app-release.aab`) sebagai format distribusi standar Google Play.
7. **`actions/upload-artifact@v4`**: Mengunggah file APK dan AAB sebagai artefak yang dapat diunduh dan ditinjau langsung dari halaman *workflow run*.

---

## 3. Rencana Versi Berikutnya (Semantic Versioning)
Pengelolaan versi mengikuti format `MAJOR.MINOR.PATCH+BUILD_NUMBER` pada `pubspec.yaml` yang dihubungkan dengan Git Tag pada commit yang telah lulus pemeriksaan pipeline[cite: 11]:

- **Versi Saat Ini:** `1.0.0+1`
- **Rencana Versi Berikutnya:** `1.1.0+2` (Tag rilis: `v1.1.0`)
  - **Alasan Kenaikan `MINOR` (`1.0.0` $\rightarrow$ `1.1.0`):** Menambahkan otomatisasi pipeline CI/CD untuk pengujian dan pembuatan artefak rilis tanpa merusak kompatibilitas fitur yang sudah ada.
  - **Kenaikan `BUILD_NUMBER` (`+1` $\rightarrow$ `+2`):** Memastikan nomor build selalu bertambah untuk setiap paket rilis APK/AAB baru yang dihasilkan[cite: 11].

---

## 4. Risiko Keamanan yang Masih Perlu Ditangani
Meskipun proses build APK dan AAB sudah berjalan otomatis, masih terdapat beberapa aspek keamanan yang perlu ditangani sebelum aplikasi dirilis ke publik:

1. **Pengelolaan Android Signing Keystore Produksi:** Artefak rilis saat ini belum ditandatangani dengan *release keystore* produksi. File `.jks` / `.keystore`, password keystore, dan alias harus disimpan terenkripsi menggunakan **GitHub Actions Secrets** serta hanya diinjeksikan pada workflow rilis terbatas (tidak pernah di-commit ke repository dan tidak dijalankan pada *pull request* dari fork)[cite: 11].
2. **Proteksi Kredensial & API Key Klien:** Konfigurasi yang disuntikkan saat compile melalui `--dart-define` dapat diekstrak dari berkas APK/AAB hasil kompilasi[cite: 11]. Kredensial sensitif harus tetap disimpan di sisi server atau diamankan melalui *secure storage* / pembatasan *API key* berdasarkan SHA-1 sertifikat aplikasi dan *package name*.
3. **Pembatasan Izin Workflow (`permissions`):** Workflow dibatasi dengan prinsip *least privilege* (`contents: read`) agar runner tidak memiliki akses tulis ke repository tanpa kebutuhan eksplisit[cite: 11].

---

## 5. Dokumentasi Tangkapan Layar (Screenshots)
| No | Tahapan CI/CD | Keterangan | Tangkapan Layar |
| :-: | ------------- | ---------- | :-------------: |
| 1 | Pemeriksaan Lokal (`Local Check`) | Eksekusi `dart format`, `flutter analyze`, dan `flutter test` di terminal lokal lulus bersih sebelum push | ![Local Check Green](screenshots/01-local-check-green.png) |
| 2 | Konfigurasi Workflow YAML | Kode `.github/workflows/week13-ci-cd.yml` yang mengatur trigger, pengujian otomatis, build APK/AAB, dan upload artifact | ![Workflow YAML Code](screenshots/02-workflow-yaml-code.png) |
| 3 | Eksekusi GitHub Actions Hijau | Seluruh tahapan job `ci_and_build_release_android` pada commit `91ea0d4` lulus dengan status hijau | ![GitHub Actions Green](screenshots/03-github-actions-green.png) |
| 4 | Artefak APK & AAB Tersimpan | Daftar artefak rilis (`APK` dan `AAB`) yang berhasil diunggah dan siap diunduh di bagian **Artifacts** GitHub Actions | ![GitHub Artifacts APK AAB](screenshots/04-github-artifacts-apk-aab.png) |

---

## 6. Refleksi
1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
   Perbedaan format penulisan kode (`dart format`), peringatan analisis statis atau *unused imports/variables* (`flutter analyze`), kegagalan regresi pada logika unit maupun widget (`flutter test`), serta kegagalan kompilasi Android Gradle saat membangun APK/AAB dapat terdeteksi secara otomatis sebelum kode masuk ke branch `main`.
2. **Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?**
   Nama job dan langkah (*step*) spesifik yang berstatus gagal, pesan error lengkap beserta *stack trace* pada log runner GitHub Actions, kode keluar (*exit code*) proses, hash commit yang memicu workflow, serta versi Flutter SDK/Java/Gradle yang digunakan pada lingkungan runner.
3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**
   Verifikasi fungsional langsung pada perangkat Android fisik menggunakan artefak APK/AAB yang diunduh, peninjauan izin aplikasi (*AndroidManifest permissions*), penandatanganan digital (*release signing*) dengan keystore produksi, kelengkapan aset/metadata toko aplikasi, serta persetujuan akhir (*manual approval*) sebelum unggah ke Google Play Console.
