# Minggu 12: Pengujian dan Jaminan Kualitas (Testing & Quality Assurance)

## 1. Strategi & Skenario Pengujian
Pengujian pada aplikasi catatan berbasis Flutter dibagi menjadi tiga lapisan utama untuk memastikan keandalan logika bisnis, tampilan antarmuka, dependensi asinkron, serta alur pengguna secara *end-to-end*:

| Jenis Pengujian | Cakupan Pengujian | Skenario yang Diuji (Sukses, Kasus Tepi, & Kegagalan) |
| --------------- | ----------------- | ----------------------------------------------------- |
| **Unit Test** | Validasi input & filter pencarian catatan | - **Sukses:** Judul catatan valid diterima dan filter pencarian mengembalikan catatan yang sesuai (*case-insensitive*).<br>- **Kasus Tepi (*Edge Case*):** Menolak judul string kosong (`""`) atau hanya spasi (`"   "`), serta menangani query pencarian kosong maupun tidak cocok. |
| **Async & Fake Test** | Repository catatan & layanan AI (`FakeNoteRepository` & `FakeAiService`) | - **Sukses:** Mengembalikan daftar catatan dan respons AI secara asinkron tanpa menyentuh database/jaringan asli.<br>- **Kegagalan:** Memastikan *exception* saat database atau API gagal diteruskan dengan benar tanpa berubah diam-diam menjadi daftar kosong. |
| **Widget Test** | Halaman daftar catatan & `ChatScreen` | - **Tampilan Awal & Input Invalid:** Memastikan halaman utama ter-render dengan benar serta form menolak penyimpanan saat judul catatan kosong.<br>- **Interaksi Sukses & Fallback Error:** Menambah catatan baru melalui UI hingga tampil di daftar, serta memverifikasi dialog fallback **"Layanan AI Sibuk"** muncul saat `FakeAiService` mengalami error. |
| **Integration Test** | Alur utama aplikasi di perangkat Android (`integration_test/app_test.dart`) | Menjalankan aplikasi secara utuh pada perangkat Android (`RRCX2022CDP`), melakukan penambahan catatan baru, memverifikasi kemunculan item di daftar, dan menguji pencarian catatan. |

---

## 2. Hasil Pengujian, Analisis Statis & Code Coverage
- **`flutter analyze`**: **No issues found!** (Analisis statis bersih tanpa error maupun warning).
- **`flutter test --coverage`**: **All tests passed!** (Seluruh unit test, fake repository test, dan widget test lulus, serta menghasilkan laporan cakupan pada `coverage/lcov.info`).
- **`flutter test integration_test/app_test.dart -d RRCX2022CDP`**: **All tests passed!** (Pengujian integrasi *end-to-end* berhasil dijalankan pada perangkat Android).
- **Temuan Belum Terselesaikan**: Pengujian integrasi pada fitur Chat AI eksternal masih menggunakan *fake/mock implementation* di lingkungan pengujian otomatis agar tidak bergantung pada koneksi internet maupun kuota harian API, serta mencegah risiko kebocoran API key.

---

## 3. Dokumentasi Pengujian & Bukti Mesin Hijau
| No | Tahapan / Skenario | Keterangan | Tangkapan Layar |
| :-: | ------------------ | ---------- | :-------------: |
| 1 | Unit & Fake Repository Test | Implementasi unit test dengan `group`, pola *Arrange-Act-Assert*, pengujian kasus tepi, serta *Fake Repository / Service* | ![Unit and Fake Test Code](screenshots/01-unit-fake-test-code.png) |
| 2 | Integration Test (`app_test.dart`) | Eksekusi alur aplikasi *end-to-end* pada perangkat Android hingga seluruh skenario lulus (`All tests passed!`) | ![Integration Test Passed](screenshots/02-integration-test-passed.png) |
| 3 | Unit & Widget Test + Coverage | Eksekusi `flutter test --coverage` dengan seluruh pengujian lulus dan pembuatan laporan cakupan `coverage/lcov.info` | ![Unit Widget Test Coverage](screenshots/03-unit-widget-test-coverage.png) |
| 4 | Analisis Statis (`flutter analyze`) | Hasil pemeriksaan kualitas kode statis menggunakan `flutter analyze` bersih tanpa issue (`No issues found!`) | ![Flutter Analyze Green](screenshots/04-analyze-green.png) |

---

## 4. Refleksi
1. **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**
   Bug pada kasus tepi (*edge cases*) seperti pengguna menyimpan catatan dengan judul berisi spasi saja (`"   "`), pencarian huruf besar/kecil yang tidak konsisten, serta kegagalan asinkron dari API/database yang diam-diam tertelan menjadi daftar kosong tanpa memberi pesan peringatan atau *fallback* kepada pengguna.
2. **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?**
   Bagian akses penyimpanan lokal dan layanan eksternal (`NoteRepository` dan `AiService`) perlu diganti dengan *fake implementation*. Dengan *fake*, pengujian berjalan cepat dan deterministik tanpa bergantung pada koneksi jaringan, latensi server, atau status database perangkat, sekaligus memudahkan simulasi kondisi error (seperti timeout atau API key kosong).
3. **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?**
   Pengujian widget memverifikasi perilaku komponen UI secara terisolasi (seperti validasi form input dan kemunculan dialog error) dengan waktu eksekusi sangat singkat tanpa memerlukan perangkat fisik/emulator, sedangkan pengujian integrasi memastikan seluruh lapisan aplikasi (UI, *state management*, navigasi, dan penyimpanan data) terhubung dan bekerja selaras dalam satu alur nyata pengguna dari awal hingga akhir.