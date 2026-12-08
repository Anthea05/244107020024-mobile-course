# Risk Register — Minggu 15 (Secure Mobile Development)

Daftar risiko sisa (*residual risk*) setelah hardening diterapkan pada aplikasi Flutter, beserta keputusan penanganan dan alasannya.

| ID Risiko | Deskripsi Risiko Sisa | Kategori | Tingkat Risiko | Keputusan | Justifikasi & Rencana Mitigasi |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **RSK-001** | **API Key Gemini masih dipanggil langsung dari sisi klien (mobile)** | Tinggi (OWASP M1 / M5) | Sedang | **Diterima sementara** (untuk lingkungan praktikum) | Penyimpanan sudah dipindahkan ke `FlutterSecureStorage`, namun pada produksi nyata kunci API tidak boleh dikirim ke perangkat klien. Rencana berikutnya: pindahkan pemanggilan Gemini API melalui *backend proxy* dengan token berumur pendek dan *rate limiting*. |
| **RSK-002** | **Obfuscation bukan enkripsi penuh** | Rendah–Sedang (OWASP M7) | Rendah | **Diterima** | Flag `--obfuscate --split-debug-info=build/symbols` menyulitkan *reverse engineering* simbol Dart, tetapi tidak mencegah inspeksi penuh pada perangkat yang di-root. Kontrol lain (tidak ada hardcoded secret) tetap menjadi pertahanan utama. |
| **RSK-003** | **Pengelolaan *signing keystore* produksi** | Tinggi | Sedang | **Ditunda ke rilis produksi** | Pada tahap praktikum ini belum menggunakan *release keystore* ber-password yang disimpan di secret manager / CI/CD. Rencana: gunakan Google Play App Signing dan simpan kredensial penandatanganan di GitHub Actions Secrets. |
| **RSK-004** | **Belum ada Certificate Pinning** | Sedang (OWASP M5) | Rendah–Sedang | **Diterima sementara** | Lalu lintas cleartext HTTP sudah dinonaktifkan (`usesCleartextTraffic="false"`), sehingga hanya HTTPS/TLS yang diizinkan. Certificate pinning belum diterapkan agar pembaruan sertifikat server tidak memutus akses aplikasi saat praktikum. |
```[cite: 3]

---

### 2. Perbarui `15-week-15-secure-mobile-development/README.md`
Ganti seluruh isi `README.md` Minggu 15 yang masih berupa dokumentasi Minggu 13 dengan template di bawah ini:

```markdown
# Minggu 15: Pengembangan Mobile yang Aman (Secure Mobile Development)

## 1. Tujuan & Ruang Lingkup
Modul ini berfokus pada peninjauan keamanan (*security review*), pemodelan ancaman (*threat modeling*), dan penerapan *hardening* nyata pada aplikasi catatan Flutter yang terintegrasi dengan layanan Gemini AI.

---

## 2. Ringkasan Hardening yang Diterapkan
1. **Penyimpanan Kredensial Aman (`lib/ai/ai_service.dart`):**
   - API key Gemini disimpan menggunakan `FlutterSecureStorage` (Android Keystore / EncryptedSharedPreferences), tidak di-hardcode di kode sumber.
2. **Keamanan Platform & Jaringan (`android/app/src/main/AndroidManifest.xml`):**
   - `android:allowBackup="false"` untuk mencegah ekstraksi data aplikasi melalui mekanisme backup Android.
   - `android:usesCleartextTraffic="false"` untuk memblokir lalu lintas HTTP tidak terenkripsi dan memaksa komunikasi melalui HTTPS/TLS ke Gemini API.
   - Tetap mempertahankan permission `INTERNET` yang dibutuhkan untuk komunikasi API.
3. **Hardening Build Release:**
   - Menggunakan *obfuscation* dan pemisahan informasi debug saat build release:
     ```powershell
     flutter build apk --release --obfuscate --split-debug-info=build/symbols
     ```

---

## 3. Dokumentasi Keamanan (`docs/`)
- [`docs/threat-model.md`](docs/threat-model.md) — Pemetaan aset, ancaman, jalur serangan, kontrol, dan tingkat risiko awal.
- [`docs/security-review.md`](docs/security-review.md) — Daftar temuan keamanan, bukti perbaikan sebelum/sesudah, dampak, mitigasi, dan status.
- [`docs/risk-register.md`](docs/risk-register.md) — Daftar risiko sisa (*residual risk*) serta justifikasi keputusan menerima atau menunda risiko.

---

## 4. Verifikasi & Pengujian
- **`flutter analyze --fatal-infos`**: *(isi hasil akhir, mis. No issues found!)*
- **`flutter test`**: *(isi hasil akhir, mis. All tests passed!)*
- **Build release ter-obfuscate**: *(isi hasil build APK/AAB dengan `--obfuscate --split-debug-info=build/symbols`)*

---

## 5. Dokumentasi Tangkapan Layar (`screenshots/`)
| No | Nama File | Keterangan |
| :-: | :--- | :--- |
| 1 | `01-static-review-grep.png` | Hasil pemeriksaan statis awal dan pengecekan indikasi secret di `lib/` |
| 2 | `02-hardening-manifest-code.png` | Bukti hardening pada `AndroidManifest.xml` dan `lib/ai/ai_service.dart` |
| 3 | `03-obfuscated-build-success.png` | Hasil build release menggunakan `--obfuscate --split-debug-info=build/symbols` |
| 4 | `04-analyze-test-green.png` | Hasil akhir `flutter analyze` dan `flutter test` lulus setelah hardening |

*(Pastikan tidak ada token, API key, maupun data pribadi yang terlihat pada tangkapan layar.)*

---

## 6. Refleksi
1. **Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?**
   Kebocoran API key Gemini, karena apabila dieksploitasi dapat menyebabkan penyalahgunaan kuota dan pembengkakan biaya layanan.
2. **Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?**
   Sebelumnya backup Android dan lalu lintas cleartext belum dibatasi secara eksplisit. Prioritas pertama adalah mengamankan penyimpanan API key (`FlutterSecureStorage`), kemudian menutup akses backup dan HTTP cleartext di `AndroidManifest.xml`.
3. **Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?**
   Saran untuk menyimpan API key menggunakan `--dart-define` dianggap belum cukup aman sebagai penyimpanan rahasia karena nilainya tetap ikut terkompilasi ke dalam binary aplikasi dan masih dapat diekstrak.
4. **Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?**
   Pemanggilan Gemini API masih dilakukan dari sisi klien (diterima sementara khusus untuk lingkungan praktikum) dan *certificate pinning* belum diaktifkan agar rotasi sertifikat tidak memutus akses selama pengembangan.
```[cite: 3]

---

### 3. Verifikasi Terakhir & Commit ke Git
Buka terminal di root repository (`244107020024-mobile-course`), pastikan tidak ada folder `build/symbols` yang ikut masuk ke Git, lalu jalankan:

```powershell
# 1. Cek status file Minggu 15
git status

# 2. Pastikan analisis & test masih hijau (opsional jalankan di dalam folder 15)
cd 15-week-15-secure-mobile-development
flutter analyze
flutter test
cd ..

# 3. Stage, commit, dan push ke main
git add 15-week-15-secure-mobile-development/
git commit -m "feat(week-15): add secure storage, Android hardening, threat model, security review, and risk register"
git push origin main
```[cite: 3]

Kalau semua sudah di-push dan kamu mau cek status keseluruhan repo atau merapikan `README.md` utama di root repository, kabari saja!
