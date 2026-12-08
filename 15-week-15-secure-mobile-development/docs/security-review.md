# Security Review — Minggu 15

## Temuan & Perbaikan

### 1. Backup Data Lokal Aktif (OWASP M8 / M9)
- **Sebelum:** ndroid:allowBackup belum dinonaktifkan di AndroidManifest.xml.
- **Sesudah:** Ditambahkan ndroid:allowBackup="false" dan ndroid:usesCleartextTraffic="false".
- **Verifikasi:** Tinjau ulang ndroid/app/src/main/AndroidManifest.xml.

### 2. Risiko Kebocoran Kredensial & Log Debug (OWASP M1 / M3)
- **Sebelum:** Potensi API key atau pesan error sensitif tercatat di log.
- **Sesudah:** API key hanya dibaca dari FlutterSecureStorage, log debug dibungkus if (kDebugMode), dan pesan error ke UI disanitasi.
- **Verifikasi:** Jalankan lutter analyze --fatal-infos dan cek lib/ai/ai_service.dart.

### 3. Binary Release Tanpa Obfuscation (OWASP M7)
- **Sebelum:** Build release belum mengaktifkan obfuscation.
- **Sesudah:** Build menggunakan --obfuscate --split-debug-info=build/symbols.
- **Verifikasi:** Jalankan perintah build release APK dan pastikan uild/symbols tidak di-commit ke Git.
