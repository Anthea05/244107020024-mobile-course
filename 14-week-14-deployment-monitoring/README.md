# Week 14 - Deployment & Monitoring

- **Nama:** Anthea Amodia Syaffah Atthaillah
- **NIM:** 244107020024
- **Kelas / Prodi:** D4 Teknik Informatika — Politeknik Negeri Malang
- **Mata Kuliah:** Pemrograman Mobile (Semester 5)
- **Versi Kandidat Rilis:** `v1.1.0+2`

## Ringkasan Implementasi

Proyek ini melanjutkan fitur offline-first, AI chat (Gemini), optimasi performa, dan CI/CD dengan menambahkan fondasi **Deployment & Monitoring**:

- Menambahkan `lib/core/monitoring/monitoring_service.dart` dengan metode `logEvent` dan `recordError`.
- Menambahkan **sanitasi otomatis** pada parameter, pesan error, alasan, dan stack trace agar tidak mencatat data sensitif (PII, email, password, API key, atau token).
- Mengintegrasikan `FlutterError.onError` dan `PlatformDispatcher.instance.onError` di `lib/main.dart`.
- Mencatat event analytics `note_created` tanpa mengirim judul atau isi catatan.
- Membuat dokumentasi kandidat rilis dan prosedur rollback di [`docs/release-notes-and-monitoring.md`](docs/release-notes-and-monitoring.md).
- Memverifikasi kualitas kode dan menghasilkan Android App Bundle (`app-release.aab`, 52.0 MB).

## Hasil Verifikasi

| Perintah | Hasil |
| --- | --- |
| `flutter analyze` | `No issues found! (ran in 23.4s)` |
| `flutter test` | `All tests passed! (+18)` |
| `flutter build appbundle --release` | `Built build\app\outputs\bundle\release\app-release.aab (52.0MB)` |

## Dokumentasi & Bukti Screenshot

| No | File | Keterangan | Preview |
| --- | --- | --- | --- |
| 1 | `01-release-candidate-aab.png` | Hasil `flutter analyze`, `flutter test`, dan `flutter build appbundle --release` menghasilkan `app-release.aab` (52.0 MB) | ![Release Candidate AAB](screenshots/01-release-candidate-aab.png) |
| 2 | `02-monitoring-service-code.png` | Kode `lib/core/monitoring/monitoring_service.dart` (`logEvent`, `recordError`, dan sanitasi data) | ![Monitoring Service Code](screenshots/02-monitoring-service-code.png) |
| 3 | `03-telemetry-event-log.png` | Log event analytics `[analytics] note_created {}` saat aplikasi diuji di perangkat Android | ![Telemetry Event Log](screenshots/03-telemetry-event-log.png) |
| 4 | `04-release-notes-rollback.png` | Preview dokumen `docs/release-notes-and-monitoring.md` untuk kandidat rilis `v1.1.0+2` | ![Release Notes & Rollback](screenshots/04-release-notes-rollback.png) |

## Catatan

- Build rilis lokal saat ini masih menggunakan *debug signing*; untuk distribusi produksi ke Google Play Store diperlukan production keystore.
- Integrasi pengiriman remote Firebase (Crashlytics & Analytics) siap diaktifkan setelah file konfigurasi Firebase (`google-services.json` / `firebase_options.dart`) ditambahkan.
- Detail event analytics, sanitasi data, dan prosedur rollback tersedia di [`docs/release-notes-and-monitoring.md`](docs/release-notes-and-monitoring.md).
