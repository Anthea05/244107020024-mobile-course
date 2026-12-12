INI DITULIS DMN 
---

#### 2. `08-week-8-mid-project-review/docs/review-checklist.md`
```markdown
# Mid-Project Review Checklist & Audit Git

## 1. Perbaikan Pesan Commit (Conventional Commits)

Audit riwayat commit sebelum Minggu 8 menunjukkan beberapa pesan commit yang kurang deskriptif. Berikut penulisan ulang 3 pesan commit ke format Conventional Commits (`tipe(scope): deskripsi singkat`):

| Commit Sebelumnya | Penulisan Ulang (Conventional Commits) | Alasan Perbaikan |
| :--- | :--- | :--- |
| `update ui` | `feat(notes): tambah tampilan pesan error validasi judul` | Menjelaskan tipe perubahan (`feat`), ruang lingkup (`notes`), dan komponen spesifik yang diubah. |
| `fix bug` | `fix(notes): cegah penyimpanan catatan saat judul hanya berisi spasi` | Menjelaskan bug spesifik yang diperbaiki dan perilaku baru yang diharapkan. |
| `upgrade new file` | `ci(github): tambah workflow flutter analyze dan test pada PR` | Menjelaskan bahwa penambahan file merupakan konfigurasi otomasi CI (`ci`), bukan fitur aplikasi. |

---

## 2. Verifikasi Sterilitas Clean Architecture

Pemeriksaan impor pada layer `domain` (`_07_week_7_clean_architecture/lib/features/notes/domain/`) dilakukan untuk memastikan aturan ketergantungan (`presentation -> domain <- data`) tetap terjaga:

- [x] **Bebas Flutter SDK (`package:flutter/`):** 0 temuan di folder `domain/`.
- [x] **Bebas HTTP Client (`package:dio/`):** 0 temuan di folder `domain/`.
- [x] **Bebas Database Driver (`package:sqflite/`):** 0 temuan di folder `domain/`.

---

## 3. Checklist Kesiapan Tengah Semester

- [x] Branch fitur dibuat terpisah (`feat/notes-input-validation`) dan digabungkan melalui Pull Request (#1).
- [x] Ukuran Pull Request kecil dan fokus pada satu perubahan logis (< 300 baris perubahan kode inti).
- [x] `flutter analyze` menghasilkan *0 issues found*.
- [x] `dart format --set-exit-if-changed .` lolos tanpa selisih format.
- [x] `flutter test` seluruh skenario uji (validasi gagal & sukses) hijau.
- [x] Workflow `.github/workflows/ci.yml` aktif untuk pemeriksaan otomatis.
- [x] Dokumentasi review AI, keputusan final, dan screenshot terlampir lengkap.

