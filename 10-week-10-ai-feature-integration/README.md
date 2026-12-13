# Week 09 — AI-Assisted Development / Vibe Coding

## Deskripsi Fitur

Penambahan fitur **pencarian judul catatan secara real-time (*real-time search*)** beserta tampilan ***empty state*** apabila judul catatan yang dicari tidak ditemukan pada aplikasi *offline-first notes*. Pengembangan dilakukan mengikuti siklus **AI-Assisted Development** (`Prompt -> Generate -> Verify -> Test -> Refactor -> Explain`).

---

## Tech Stack & Arsitektur

- **Framework & Bahasa:** Flutter & Dart
- **Local Storage:** SQLite (`sqflite`) & `shared_preferences`
- **Routing:** `go_router`
- **Arsitektur:** Pemisahan layer (`presentation -> domain <- data`), di mana logika penyaringan catatan diisolasi sebagai fungsi murni pada `lib/domain/usecases/` tanpa ketergantungan pada widget Flutter maupun SQLite.

---

## Ringkasan Prompt & Dokumentasi AI

Penyusunan instruksi ke AI menggunakan struktur **Prompt 5 Slot** (*Peran, Konteks, Tugas, Batas, Output*) dengan melampirkan konteks nyata dari `pubspec.yaml`, model `Note`, serta potongan UI daftar catatan tanpa menyertakan kredensial sensitif.

- Dokumentasi lengkap prompt, output mentah pertama AI, temuan bug/verifikasi, dan tabel keputusan **AI Challenge** tersedia di: [`docs/ai-log.md`](docs/ai-log.md)

---

## Cara Menjalankan & Pengujian

```bash
# 1. Unduh seluruh dependencies
flutter pub get

# 2. Jalankan aplikasi pada emulator atau perangkat fisik
flutter run

# 3. Jalankan static analysis dan automated tests
flutter analyze
flutter test
```

---

## Bukti Hasil Pengujian

### 1. Static Analysis & Automated Test (`flutter analyze` + `flutter test`)

| Verifikasi Terminal (`No issues found!` & `All tests passed!`) |
| :---: |
| <img src="screenshots/04-analyze-test-green.png" alt="Hasil flutter analyze dan flutter test" width="600"> |

### 2. Uji Manual Fitur Pencarian pada Aplikasi

| Query Kosong (Semua Catatan) | Query Cocok | Query Tidak Cocok (Empty State) |
| :---: | :---: | :---: |
| <img src="screenshots/01-search-empty-query.jpeg" alt="Query kosong" width="220"> | <img src="screenshots/02-search-match.jpeg" alt="Query cocok" width="220"> | <img src="screenshots/03-search-empty-state.jpeg" alt="Empty state" width="220"> |

---

## Refleksi Minggu 9

### 1. Satu halusinasi/bug AI yang ditemukan dan cara membuktikannya

AI menghasilkan tata letak header daftar catatan yang memicu `RenderFlex overflow` sebesar 9.0 pixels di sisi kanan layar, serta kondisi empty state awal yang sempat muncul sebelum proses pemuatan data asinkron dari SQLite selesai. Hal ini dibuktikan melalui pengujian langsung pada perangkat Android dan inspeksi kode saat tahap code review.

### 2. Prompt yang paling membantu dan perubahannya

Prompt dengan format 5 Slot paling membantu setelah dipertegas pada bagian **Batas** agar AI tidak memanggil SQLite/`NoteRepository` langsung dari dalam widget dan memisahkan logika filtering ke fungsi murni di layer domain.

### 3. Satu refactor yang dilakukan pada kode AI

Memisahkan flag loading khusus pemuatan catatan lokal (`_isLoadingNotes`) agar empty state tidak berkedip sebelum SQLite selesai memuat data, merapikan header daftar catatan menggunakan `Expanded` agar bebas overflow, serta mengubah widget test agar menguji langsung halaman utama aplikasi dibandingkan widget simulasi `StatefulBuilder`.

### 4. Keputusan terima/tolak yang paling sulit

Menolak saran review AI untuk merombak seluruh struktur entitas `Note` dan migrasi penuh `globalNoteRepo` ke `ProviderScope` Riverpod di seluruh halaman. Meskipun secara arsitektur ideal, perubahan menyeluruh tersebut berada di luar cakupan fitur pencarian dan berisiko merusak alur CRUD serta sinkronisasi yang sudah berjalan stabil dari praktikum sebelumnya.