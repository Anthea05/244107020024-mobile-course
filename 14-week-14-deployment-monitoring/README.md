# Week 14: Deployment & Monitoring

## Status Kandidat Rilis

- Versi aplikasi: `1.1.0+2` (`v1.1.0`)
- Format distribusi: Android App Bundle (`app-release.aab`)
- Monitoring: log Analytics dan error tersanitasi tampil di Debug Console. Pengiriman ke Firebase bersifat opsional dan hanya aktif setelah Firebase dikonfigurasi serta diinisialisasi.
- Catatan rilis, tabel telemetri, sanitasi, dan rollback: [docs/release-notes-and-monitoring.md](docs/release-notes-and-monitoring.md)

## Pemeriksaan Lokal

Jalankan `flutter analyze`, `flutter test`, dan `flutter build appbundle --release` dari folder ini. Artefak AAB dihasilkan di `build/app/outputs/bundle/release/app-release.aab`.

Build Android saat ini memakai debug signing sesuai konfigurasi Gradle. Sebelum distribusi Google Play, ganti dengan release keystore yang dikelola secara aman. Jangan menyimpan kredensial atau data pengguna di parameter analytics.

## Bukti Screenshot Wajib

Simpan tangkapan layar berikut di folder `screenshots/`:

| No. | Bukti | File |
| --- | --- | --- |
| 1 | AAB kandidat rilis dan versi build | ![AAB kandidat rilis](screenshots/01-release-candidate-aab.png) |
| 2 | Implementasi MonitoringService | ![Kode monitoring service](screenshots/02-monitoring-service-code.png) |
| 3 | Event dan simulasi error tersanitasi di Debug Console | ![Log telemetri](screenshots/03-telemetry-event-log.png) |
| 4 | Release notes dan prosedur rollback | ![Release notes dan rollback](screenshots/04-release-notes-rollback.png) |
