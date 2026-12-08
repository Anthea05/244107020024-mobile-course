# AI Development Log — Praktikum 9 (AI-Assisted Development)

Dokumentasi siklus penggunaan AI dalam pengembangan fitur **Pencarian Judul Catatan (Real-Time Search) & Empty State** pada aplikasi Flutter *offline-first notes*.

---

## 1. Praktikum 1 — Prompt & Context Engineering (Formula 5 Slot)

### Prompt Utama yang Digunakan

**Peran:** Senior Flutter Developer

**Konteks:**  
Aplikasi *offline-first notes* menggunakan Flutter dan SQLite (`sqflite`).  
Struktur folder saat ini:
- `lib/data/local/note.dart`
- `lib/data/repositories/note_repository.dart`
- `lib/presentation/pages/`
- `lib/presentation/widgets/`

#### Konteks `pubspec.yaml`
```yaml
name: week_5_local_storage_offline_first
description: "A new Flutter project."
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.13.2

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.5.6
  flutter_riverpod: ^3.4.3
  sqflite: ^2.4.4+2
  path: ^1.9.1
  dio: ^5.11.1
  go_router: ^18.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0

flutter:
  uses-material-design: true

  Konteks Model (lib/data/local/note.dart)
class Note {
  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;

  Note({
    this.id,
    required this.title,
    this.body = '',
    DateTime? updatedAt,
    this.dirty = false,
  }) : updatedAt = updatedAt ?? DateTime.now();

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      title: (map['title'] ?? '') as String,
      body: (map['body'] ?? '') as String,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : DateTime.now(),
      // Mendukung int (SQLite 1/0) maupun bool bawaan Dart
      dirty: map['dirty'] == 1 || map['dirty'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'body': body,
      'updated_at': updatedAt.toIso8601String(),
      'dirty': dirty ? 1 : 0,
    };
  }
}

Konteks UI Daftar Catatan (lib/main.dart)
child: ListView(
  padding: const EdgeInsets.all(12),
  children: [
    // Info Waktu Terakhir Dibuka (SharedPreferences)
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.access_time, size: 16),
          const SizedBox(width: 8),
          Text(
            'Terakhir dibuka: $_lastOpened',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),

    // Daftar Catatan
    Card(
      color: isDark ? Colors.grey.shade900 : Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Catatan (Dirty: $_dirtyCount)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addNote,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                ),
              ],
            ),
            const Divider(),
            if (_notes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text('Belum ada catatan lokal.'),
              )
            else
              ..._notes.map(
                (note) => NoteTile(
                  note: note,
                  onTap: () {
                    if (note.id != null) {
                      context.go('/note/${note.id}');
                    }
                  },
                  onDelete: () async {
                    if (note.id != null) {
                      await globalNoteRepo.deleteNote(note.id!);
                      await _loadNotes();
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  ],
),

Tugas:   Tambahkan fitur pencarian (search) judul notes secara real-time beserta tampilan empty state jika judul yang dicari tidak ditemukan.   Batas:   Jangan ubah skema tabel SQLite.   Jangan panggil SQLite/NoteRepository langsung dari dalam widget untuk melakukan filter.   Pisahkan logika filter ke fungsi/use case murni di folder lib/domain/usecases/ yang bebas dari import Flutter maupun sqflite.   Maksimal 80 baris kode.   Output:   Kode implementasi (use case filter + perubahan pada UI search bar & empty state).   2 unit test untuk logika filter.   1 widget test untuk empty state.   2. Praktikum 2 & 3 — Verifikasi, Bug UI, & PengujianAudit Layer & API: Fungsi filterNotesByTitle terisolasi di lib/domain/usecases/ tanpa mengimpor package:flutter atau package:sqflite, serta menggunakan field note.title sesuai model Note.Temuan Bug UI: Penambahan elemen baru pada Row header daftar catatan memicu RenderFlex overflow (RIGHT OVERFLOWED BY 9.0 PIXELS) di sebelah tombol + Tambah, yang diperbaiki dengan membungkus teks judul menggunakan Expanded.Verifikasi Otomatis: Seluruh unit test dan widget test berjalan lulus (flutter analyze tanpa isu dan flutter test hijau).3. AI Challenge — Code Review & Tabel KeputusanPrompt Review yang DigunakanPlaintextReview kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data), Riverpod, SQLite.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
Output Mentah Review AISaran: Empty state bisa muncul sebelum catatan selesai dimuat. _notes mulai sebagai list kosong dan _isLoading masih false; pemuatan catatan baru dimulai lewat proses async. Akibatnya, kondisi empty state dapat menampilkan "Belum ada catatan lokal" sebelum SQLite mengembalikan data. _isLoading baru diaktifkan saat pemuatan post, bukan saat pemuatan catatan. (Lokasi: main.dart:104, main.dart:138, main.dart:274)Saran: Alur pencarian belum mengikuti batas arsitektur yang diminta. Use case domain mengimpor Note dari lapisan data. Selain itu, halaman mengelola daftar catatan sendiri dan memakai globalNoteRepo, sementara provider Riverpod tersedia tetapi tidak tampak dipakai; app root juga menjalankan MyApp tanpa ProviderScope. Ini membuat domain terikat ke detail data dan alur pencarian sulit diuji atau dioverride lewat Riverpod. (Lokasi: filter_notes_by_title.dart:1, main.dart:15, main.dart:51, note_repository.dart:6)Saran: Widget test tidak menguji wiring halaman aplikasi. Test membuat StatefulBuilder sendiri dan mengulang pemanggilan filter serta kondisi empty state, sehingga dapat lulus meskipun OfflineFirstHomePage salah menghubungkan field pencarian ke hasil filter. Uji halaman sebenarnya dengan repository yang dapat diinjeksi agar interaksi UI dan state pemuatan ikut terverifikasi. (Lokasi: widget_test.dart:16)

```
### Tabel Keputusan Tindak Lanjut Review

| No | File / Bagian | Usulan / Temuan AI | Keputusan | Alasan Teknis & Bukti |
| :-: | :--- | :--- | :-: | :--- |
| 1 | `lib/main.dart` (baris 104, 138, 274) | Memisahkan flag loading (`_isLoadingNotes`) agar teks *"Belum ada catatan lokal"* tidak berkedip sebelum SQLite selesai memuat data. | **Terima** | Valid secara UX dan mencegah *race condition* visual pada state awal sebelum `getAllNotes()` selesai dieksekusi. |
| 2 | `lib/domain/usecases/filter_notes_by_title.dart` & `main.dart` | Memindahkan entity `Note` ke domain layer murni dan migrasi penuh seluruh halaman dari `globalNoteRepo` ke `ProviderScope` Riverpod. | **Tolak** | Cakupan praktikum membatasi perubahan pada fitur pencarian tanpa merombak arsitektur repository warisan Minggu 5 (`globalNoteRepo`). Mengubah seluruh struktur berisiko merusak fitur CRUD/sinkronisasi yang sudah berjalan. |
| 3 | `test/widget_test.dart` (baris 16) | Menguji langsung widget halaman utama (`OfflineFirstHomePage`) dibandingkan widget simulasi `StatefulBuilder` agar *wiring* input ke hasil filter teruji nyata. | **Terima** | Dikonfirmasi dari pembacaan `widget_test.dart`; pengujian langsung terhadap halaman nyata memastikan `TextField` pencarian benar-benar terhubung dengan daftar catatan dan *empty state*. |


## Tabel Usulan vs Keputusan (AI Challenge)

| No | File / Bagian | Usulan / Temuan Review AI | Keputusan | Alasan Teknis & Bukti |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `lib/domain/usecases/filter_notes.dart` | Fungsi filter awal belum menormalisasi spasi (`.trim()`) dan huruf kapital (`.toLowerCase()`) | **Terima + Refactor** | Dibuktikan gagal pada unit test `test/search_filter_test.dart` sebelum diperbaiki; setelah ditambah `.trim().toLowerCase()`, test lulus. |
| 2 | `lib/main.dart` (UI Header & Search) | Row judul `"Daftar Catatan"` dan tombol `"+ Tambah"` mengalami overflow 9.0 px serta `TextEditingController` perlu di-`dispose()` | **Terima** | Terbukti dari indikator overflow pada layar HP saat uji manual dan inspeksi lifecycle widget; diperbaiki dengan `Expanded` dan `dispose()`. |
| 3 | `lib/data/repositories/note_repository.dart` | AI menyarankan query SQL `WHERE title LIKE ?` langsung ke SQLite setiap kali teks search berubah | **Tolak** | Dataset catatan lokal berukuran kecil dan sudah dimuat di state memori; memfilter di fungsi murni layer `domain` jauh lebih cepat, bebas I/O berulang, dan mudah diuji unit test tanpa mocking SQLite. |
