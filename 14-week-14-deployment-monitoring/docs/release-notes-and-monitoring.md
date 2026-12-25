# Release Notes and Monitoring

## Kandidat Rilis `v1.1.0+2`

Kandidat ini membawa penyimpanan offline-first yang sudah ada, integrasi dasar monitoring, dan paket Android App Bundle untuk validasi rilis. Versi aplikasi pada `pubspec.yaml` adalah `1.1.0+2`.

Sebelum distribusi produksi, validasi AAB pada track internal, lakukan smoke test di perangkat, dan siapkan signing key produksi. Build lokal saat ini menggunakan debug signing. Firebase belum dikonfigurasi di proyek ini; karena itu log tetap tampil di Debug Console, sedangkan pengiriman remote baru aktif setelah Firebase diinisialisasi.

## Perubahan

- `MonitoringService` mencatat event dan error ke Debug Console.
- Parameter, pesan error, alasan, dan stack trace disanitasi sebelum dicatat atau dikirim.
- Hook `FlutterError.onError` dan `PlatformDispatcher.instance.onError` meneruskan error ke monitoring.
- Pembuatan catatan mencatat event `note_created` tanpa mengirim judul atau isi catatan.
- Mode debug mencatat satu error non-fatal contoh untuk memverifikasi alur monitoring.

## Event Analytics dan Sanitasi

| Event / sumber | Parameter yang dicatat | Perlindungan data |
| --- | --- | --- |
| `note_created` | Tidak ada | Judul dan isi catatan tidak dikirim |
| Error Flutter / async | Jenis/pesan error, alasan, stack tersanitasi | Email dan string mirip kredensial disensor |
| Event umum | Parameter non-sensitif yang diberikan pemanggil | Key email, password, API key, token, authorization, telepon, alamat, nama lengkap, user ID, dan username dihapus nilainya; email dan string kredensial di nilai string disensor |

Parameter bertipe map/list dibersihkan secara rekursif untuk log lokal. Pengiriman Analytics hanya meneruskan nilai scalar string/angka yang didukung Firebase. Hindari memasukkan PII dalam nama event, pesan exception, atau parameter bebas; sanitasi adalah pertahanan tambahan, bukan pengganti minimisasi data.

## Validasi dan Rollback

Validasi kandidat dengan `flutter analyze`, `flutter test`, dan `flutter build appbundle --release`. Uji AAB pada track internal terlebih dahulu, lalu pantau crash, kegagalan startup, dan event `note_created` sebelum promosi bertahap.

Jika ada masalah produksi:

1. Hentikan promosi dan rollout kandidat pada Google Play Console; bila tersedia, hentikan rollout bertahap.
2. Bandingkan versi, build number, perangkat terdampak, log Crashlytics, dan perubahan sejak rilis terakhir tanpa menyalin PII ke tiket atau log.
3. Untuk mengembalikan layanan, bangun ulang commit rilis stabil sebelumnya dengan `version` dan `versionCode` baru yang lebih tinggi. Google Play tidak menerima downgrade build number.
4. Distribusikan kandidat rollback melalui track internal, verifikasi startup, penyimpanan lokal, dan sinkronisasi, lalu promosikan setelah lulus.
5. Catat insiden, dampak, mitigasi, dan tindak lanjut; jangan menghapus telemetri diagnostik yang diperlukan untuk audit.

Rollback aplikasi tidak mengembalikan data database pengguna. Perubahan skema yang merusak perlu memiliki migrasi kompatibel balik atau jalur pemulihan tersendiri.