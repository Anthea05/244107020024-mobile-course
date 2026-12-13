# Minggu 11: Optimasi Performa

## 1. Ringkasan Optimasi Performa
Pada praktikum Minggu 11 dilakukan analisis dan optimasi performa aplikasi catatan berbasis Flutter menggunakan **Flutter DevTools (Mode Profile)** melalui pengujian *Frame Chart*, *Timeline Events*, dan *Memory Heap*. Teknik optimasi yang diterapkan meliputi:
1. **`const` Constructor pada Widget Statis (`lib/main.dart`, `note_tile.dart`, `chat_screen.dart`):** Mencegah Flutter membangun ulang widget statis (`Text`, `Icon`, `SizedBox`, `Padding`) saat parent widget mengalami `setState`.
2. **Ekstraksi Widget & `RepaintBoundary` (`ListView.builder` & Balon Chat AI):** Mengisolasi daftar catatan dan balon percakapan AI agar proses *repaint* hanya terjadi pada komponen yang berubah tanpa memicu *repaint* satu layar penuh.
3. **Penyempitan Rebuild State, Pembersihan Controller (`dispose()`), & Caching Lokal:** Mengurangi cakupan rebuild provider, memastikan `TextEditingController` dan `ScrollController` dilepas dengan benar saat halaman ditutup, serta mengutamakan pembacaan data dari cache lokal (*cache-first / stale-while-revalidate*).

---

## 2. Perbandingan Metrik Before vs After (Flutter DevTools)
| Metrik Pengukuran | Sebelum Optimasi (`01-before-profile.png`) | Sesudah Optimasi (`02-after-profile.png`) | Keterangan Perubahan |
| ------------------ | ------------------------------------------ | ----------------------------------------- | -------------------- |
| Rendering Engine & Target | Impeller (120 FPS / Frame Budget 8,33 ms) | Impeller (120 FPS / Frame Budget 8,33 ms) | Stabil di ~119 FPS |
| Puncak Frame Time (Jank) | ~15,0 ms (Frame #5288, fase `BUILD` panjang) | ~10,0 ms (Frame #257 saat inisialisasi awal) | Puncak jank turun ~33% |
| UI Thread Frame Time (Scroll/Idle) | 2–5 ms per frame | < 1–2 ms per frame | Widget rebuild berkurang drastis |
| Alokasi Memory Heap (`03-memory-profile.png`) | Stabil | Stabil di ~10,7 MB (Dart Heap) | Bebas *memory leak* setelah navigasi berulang |

---

## 3. Dokumentasi Profiling & Bukti Mesin Hijau
- `flutter analyze`: **No issues found!**
- `flutter test`: **All tests passed!**

| No | Tahapan / Skenario | Keterangan | Tangkapan Layar |
| :-: | ------------------ | ---------- | :-------------: |
| 1 | Baseline Profiling (`before`) | Pengukuran awal di DevTools Performance menunjukkan lonjakan frame time hingga ~15 ms pada track `1.ui` (`BUILD`) | ![Before Profile](screenshots/01-before-profile.png) |
| 2 | Verifikasi Profiling (`after`) | Setelah optimasi `const`, ekstraksi widget, dan `RepaintBoundary`, bar `Frame Time (UI)` menyusut hingga < 1–2 ms | ![After Profile](screenshots/02-after-profile.png) |
| 3 | Memory Profiling (`memory`) | Pengujian di tab Memory DevTools menunjukkan grafik alokasi memori mendatar stabil (~10,7 MB) dengan GC berjalan normal tanpa *memory leak* | ![Memory Profile](screenshots/03-memory-profile.png) |
| 4 | Bukti Mesin Hijau (`analyze` & `test`) | Hasil eksekusi `flutter analyze` bersih tanpa issue dan seluruh pengujian `flutter test` lulus (`All tests passed!`) | ![Analyze and Test Green](screenshots/04-analyze-test-green.png) |

---

## 4. Refleksi
1. **Optimasi mana yang memberikan dampak terbesar dan mengapa?**
   Penambahan `const` constructor disertai ekstraksi widget dan pembungkusan `RepaintBoundary` pada `ListView.builder` serta balon pesan `ChatScreen` memberikan dampak paling signifikan. Teknik ini langsung memangkas durasi fase `BUILD` dan `PAINT` pada *UI Thread* sehingga *frame time* saat melakukan *scroll* maupun *streaming* teks AI turun menjadi di bawah 1–2 ms.
2. **Bagaimana Anda memverifikasi bahwa optimasi benar-benar bekerja (bukan placebo)?**
   Verifikasi dilakukan secara terukur dengan menjalankan skenario interaksi yang sama dalam mode `--profile` menggunakan Flutter DevTools sebelum dan sesudah optimasi, kemudian membandingkan penurunan puncak *frame time* (dari ~15 ms menjadi ~10 ms saat inisialisasi dan 1–4 ms saat interaksi berjalan) serta kestabilan grafik Dart Heap (~10,7 MB) di tab Memory.
3. **Trade-off apa yang Anda hadapi (misalnya kompleksitas kode vs performa)?**
   Memecah komponen UI menjadi kelas `StatelessWidget` terpisah agar mendukung `const` dan menambahkan `RepaintBoundary` menambah jumlah kelas serta sedikit memperpanjang struktur file kode, namun *trade-off* tersebut sepadan dengan kelancaran rendering (119–120 FPS) dan kemudahan pemeliharaan setiap komponen.
4. **Kapan sebaiknya optimasi premature dihindari?**
   Optimasi sebaiknya dihindari sebelum fitur utama aplikasi berjalan dengan benar dan sebelum ada data pengukuran (*profiling*) dari Flutter DevTools. Mengoptimalkan bagian kode yang sebenarnya bukan merupakan *bottleneck* hanya akan menambah kerumitan kode tanpa memberikan peningkatan performa yang dirasakan pengguna.