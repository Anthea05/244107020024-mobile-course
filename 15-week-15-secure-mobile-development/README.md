# Minggu 15: Pengembangan Mobile yang Aman (Secure Mobile Development)

## 1. Tujuan & Ruang Lingkup
Modul ini berfokus pada peninjauan keamanan (*security review*), pemodelan ancaman (*threat modeling*), dan penerapan *hardening* nyata pada aplikasi catatan Flutter yang terintegrasi dengan layanan Gemini AI[cite: 7].

---

## 2. Ringkasan Hardening yang Diterapkan
1. **Penyimpanan Kredensial Aman (`lib/ai/ai_service.dart`):**
   - API key Gemini disimpan menggunakan `FlutterSecureStorage` (Android Keystore / EncryptedSharedPreferences), bukan di-hardcode pada kode sumber[cite: 2, 7].
2. **Keamanan Platform & Jaringan (`android/app/src/main/AndroidManifest.xml`):**
   - `android:allowBackup="false"` untuk mencegah ekstraksi data aplikasi melalui mekanisme backup Android[cite: 7].
   - `android:usesCleartextTraffic="false"` untuk memblokir lalu lintas HTTP tidak terenkripsi dan memastikan komunikasi melalui HTTPS/TLS[cite: 7].
   - Tetap mempertahankan permission `INTERNET` yang dibutuhkan untuk komunikasi API Gemini[cite: 7].
3. **Hardening Build Release:**
   - Menggunakan *obfuscation* dan pemisahan informasi debug saat build release:
     ```powershell
     flutter build apk --release --obfuscate --split-debug-info=build/symbols
     ```
   - Folder `build/symbols` disimpan secara lokal dan tidak di-commit ke repository[cite: 7].

---

## 3. Dokumentasi Keamanan (`docs/`)
- [`docs/threat-model.md`](docs/threat-model.md) — Pemetaan aset, ancaman, jalur serangan, kontrol, dan tingkat risiko awal[cite: 7].
- [`docs/security-review.md`](docs/security-review.md) — Daftar temuan keamanan, bukti perbaikan sebelum/sesudah, dampak, mitigasi, dan status[cite: 7].
- [`docs/risk-register.md`](docs/risk-register.md) — Daftar risiko sisa (*residual risk*) serta justifikasi keputusan menerima atau menunda risiko[cite: 7].

---

## 4. Verifikasi & Pengujian
- **`flutter analyze --fatal-infos`**: *(isi hasil akhir, mis. No issues found!)*
- **`flutter test`**: *(isi hasil akhir, mis. All tests passed!)*
- **Build release ter-obfuscate**: *(isi hasil build APK/AAB dengan `--obfuscate --split-debug-info=build/symbols`)*

---

## 5. Dokumentasi Tangkapan Layar (`screenshots/`)
| No | Nama File | Keterangan | Tangkapan Layar |
| :-: | :--- | :--- | :-------------: |
| 1 | `01-static-review-grep.png` | Hasil pemeriksaan statis awal dan pengecekan indikasi secret di `lib/` | ![Static Review](screenshots/01-static-review-grep.png) |
| 2 | `02-hardening-manifest-code.png` | Bukti hardening pada `AndroidManifest.xml` dan `lib/ai/ai_service.dart` | ![Hardening Code](screenshots/02-hardening-manifest-code.png) |
| 3 | `03-obfuscated-build-success.png` | Hasil build release menggunakan `--obfuscate --split-debug-info=build/symbols` | ![Obfuscated Build](screenshots/03-obfuscated-build-success.png) |
| 4 | `04-analyze-test-green.png` | Hasil akhir `flutter analyze` dan `flutter test` lulus setelah hardening | ![Analyze and Test Green](screenshots/04-analyze-test-green.png) |

*(Seluruh tangkapan layar telah diperiksa agar tidak memuat token, API key, maupun data pribadi.)*

---

## 6. Refleksi
1. **Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?**
   Kebocoran API key Gemini, karena apabila dieksploitasi dapat menyebabkan penyalahgunaan kuota dan pembengkakan biaya layanan.
2. **Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?**
   Sebelumnya backup Android dan lalu lintas cleartext belum dibatasi secara eksplisit. Prioritas pertama adalah mengamankan penyimpanan API key menggunakan `FlutterSecureStorage`, kemudian menutup akses backup dan HTTP cleartext di `AndroidManifest.xml`.
3. **Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?**
   Saran untuk menyimpan API key menggunakan `--dart-define` dianggap belum cukup aman sebagai penyimpanan rahasia karena nilainya tetap ikut terkompilasi ke dalam binary aplikasi dan masih dapat diekstrak.
4. **Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?**
   Pemanggilan Gemini API masih dilakukan dari sisi klien (diterima sementara khusus untuk lingkungan praktikum) dan *certificate pinning* belum diaktifkan agar rotasi sertifikat tidak memutus akses selama pengembangan.
