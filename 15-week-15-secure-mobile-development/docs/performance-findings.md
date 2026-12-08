# Temuan Profiling Performa (Baseline)

## 1. Metrik Baseline (Flutter DevTools - Mode Profile)
- **Rendering Engine:** Impeller (Target 120 FPS / Frame Budget 8,33 ms)
- **Rata-rata FPS:** 119 FPS
- **Jank / Slow Frame Terdeteksi:** Frame #5288 melonjak hingga ~15 ms (melewati budget 8,33 ms)
- **Analisis Flame Chart (`1.ui` Thread):** Fase `BUILD` mendominasi durasi eksekusi frame akibat rebuild widget yang belum terisolasi dan konstruktor statis yang belum menggunakan `const`.

## 2. Identifikasi Masalah (Bottleneck)
1. **Widget Rebuild Berlebih pada Halaman Utama & List Item:** Widget statis (seperti `Icon`, `Text`, `SizedBox`, `Padding`) dan item daftar catatan belum seluruhnya memakai `const` serta belum terisolasi dengan `RepaintBoundary`.
2. **Watch State Terlalu Luas pada Riverpod / Provider:** Perubahan pada satu bagian state (misalnya status sinkronisasi atau filter pencarian) memicu rebuild pada seluruh subtree halaman.
3. **Pemrosesan Filter & List Tanpa Isolasi / Caching:** Proses pemfilteran daftar catatan dan pembacaan data berulang saat mengetik query pencarian masih dijalankan ulang setiap kali terjadi `setState`/rebuild tanpa memoization atau pemisahan komponen.