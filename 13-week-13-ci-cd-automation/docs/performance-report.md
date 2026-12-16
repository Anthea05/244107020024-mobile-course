# Laporan Optimasi Performa - Minggu 11

## 1. Ringkasan Metrik Before vs After (Flutter DevTools - Mode Profile)

| Metrik | Sebelum Optimasi (`before-profile.png`) | Sesudah Optimasi (`after-profile.png`) | Perubahan |
| ------ | --------------------------------------- | -------------------------------------- | --------- |
| Rendering Engine | Impeller (120 FPS / Budget 8,33 ms) | Impeller (120 FPS / Budget 8,33 ms) | Stabil 119–120 FPS |
| Puncak Frame Time (Jank) | ~15,0 ms (Frame #5288) | ~10,0 ms (Frame #257 saat init) | Turun ~33% |
| Frame Time UI Thread saat Scroll/Idle | 2–5 ms per frame | < 1–2 ms per frame | Rebuild berkurang signifikan |
| Memory Heap (Navigasi 5x) | Stabil setelah GC | Stabil (~10,7 MB), tanpa kebocoran controller | Bebas memory leak |

## 2. Temuan Profiling (Flame Chart & Frame Chart)

- **Sebelum Optimasi (`screenshots/before-profile.png`):** Track `1.ui` menunjukkan fase `BUILD` yang panjang pada frame #5288 (~15 ms) akibat rebuild seluruh subtree widget statis dan list item saat interaksi dan scroll.
- **Sesudah Optimasi (`screenshots/after-profile.png`):** Bar biru muda `Frame Time (UI)` pada frame #258–#279 menyusut hingga hampir 0–1 ms, dan tidak ditemukan jank berulang selama proses scroll daftar catatan maupun percakapan AI.
- **Memory Profiling (`screenshots/memory-profile.png`):** Alokasi Dart Heap tetap mendatar stabil di kisaran ~10,7 MB dengan siklus Garbage Collection (GC) normal setelah navigasi berulang 5 kali, membuktikan seluruh controller berhasil dibersihkan.

## 3. Teknik Optimasi yang Diterapkan & Alasan Pemilihan

1. **`const` Constructor pada Widget Statis (`lib/main.dart`, `note_tile.dart`, `chat_screen.dart`):**
   Mencegah Flutter membangun ulang elemen UI yang sifatnya statis (`Text`, `Icon`, `SizedBox`, `Padding`) ketika parent widget melakukan `setState`.
2. **Ekstraksi Widget & `RepaintBoundary` (`ListView.builder` & Balon Chat AI):**
   Mengisolasi area yang sering berubah (daftar scroll catatan dan efek *streaming* teks AI) agar proses *repaint* hanya terjadi pada komponen tersebut tanpa memicu *repaint* satu layar penuh.
3. **Penyempitan Cakupan State & Strategi Caching Repository:**
   Memastikan `TextEditingController` dan `ScrollController` dibersihkan melalui `dispose()` serta mengutamakan pembacaan data dari cache lokal (*cache-first / stale-while-revalidate*) agar tampilan daftar catatan muncul instan tanpa menunggu jaringan.