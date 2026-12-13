# Minggu 10: Integrasi Fitur AI

## 1. Deskripsi Fitur yang Diintegrasikan
Pada praktikum ini diintegrasikan fitur **Chat Asisten AI** ke dalam aplikasi catatan offline-first menggunakan **Google Gemini API (`gemini-2.5-flash`)**. Fitur ini memungkinkan pengguna berdiskusi, merangkum materi, dan mencari ide judul catatan langsung di dalam aplikasi dengan tampilan *streaming response* kata demi kata, penyimpanan API key terenkripsi menggunakan `flutter_secure_storage`, peringatan privasi, serta dialog *fallback* saat terjadi gangguan koneksi atau API key bermasalah.

## 2. Arsitektur & Alur Kerja
- **AI Service (`lib/ai/ai_service.dart`)**: Mengelola penyimpanan dan pembacaan API key secara aman melalui `FlutterSecureStorage` (dengan key `ai_api_key`), mengirim permintaan HTTPS `POST` ke endpoint `generateContent` Gemini API lengkap dengan `systemInstruction`, serta menyediakan `askStream()` untuk efek mengetik bertahap.
- **Chat Interface (`lib/features/chat_screen.dart`)**: Menampilkan antarmuka percakapan (balon pesan user & AI, indikator loading, peringatan privasi agar tidak mengirim NIK/nomor telepon), serta menangkap *exception* untuk menampilkan dialog *fallback* **"Layanan AI Sibuk"**.
- **Pengaturan API Key (`lib/main.dart`)**: Menyediakan menu pengaturan bagi pengguna untuk memasukkan dan menyimpan API key Gemini secara lokal tanpa *hardcode* di dalam kode sumber.

## 3. Tabel Risiko dan Mitigasi (Privasi & Biaya)
| Risiko | Dampak | Mitigasi |
| ------ | ------ | -------- |
| Bocor data pribadi pengguna (NIK, nomor telepon, alamat) | Pelanggaran privasi pengguna saat data dikirim ke server pihak ketiga | Menampilkan peringatan privasi di atas kolom input chat dan membatasi *system prompt* agar AI tidak meminta atau memproses data pribadi sensitif |
| API key bocor di repositori publik GitHub | Penyalahgunaan kuota dan pembobolan akun API provider | Tidak melakukan *hardcode* API key di dalam kode; API key diinput oleh pengguna dan disimpan terenkripsi di perangkat menggunakan `flutter_secure_storage` |
| Biaya / kuota token melonjak | Limit kuota harian cepat habis atau timbul tagihan berlebih | Membatasi ruang lingkup jawaban melalui *system instruction* yang ringkas serta mempertahankan fitur pencarian dan penyimpanan catatan lokal |
| API error, jaringan terputus, atau API key belum diatur | Aplikasi *crash* atau macet saat menunggu respons dari server AI | Menangkap seluruh *exception* dengan `try-catch` dan menampilkan `AlertDialog` ramah (**"Layanan AI Sibuk"**) disertai opsi coba lagi dan mode offline |
| Respons AI kurang relevan atau halusinasi | Informasi yang ditampilkan membingungkan pengguna | Mengarahkan konteks AI khusus untuk membantu ide dan ringkasan catatan kuliah serta menjaga fitur catatan lokal tetap berfungsi mandiri |

## 4. Dokumentasi Hasil Praktikum & Bukti Mesin Hijau
- `flutter analyze`: **No issues found!**
- `flutter test`: **All tests passed!**

| No | Tahapan / Skenario | Keterangan | Tangkapan Layar |
| :-: | ------------------ | ---------- | :-------------: |
| 1 | Persiapan Proyek & Dependensi | Struktur folder `10-week-10-ai-feature-integration` dan instalasi paket (`http`, `flutter_secure_storage`, `flutter_riverpod`) melalui `flutter pub get` | ![Setup Pub Get](screenshots/01-setup-pub-get.png) |
| 2 | Implementasi `AiService` | Kelas `AiService` pada `lib/ai/ai_service.dart` dengan penyimpanan API key aman (`FlutterSecureStorage`) dan endpoint Gemini API | ![AI Service Code](screenshots/02-ai-service-code.png) |
| 3 | Pengaturan & Penyimpanan API Key | Input API key Gemini melalui menu pengaturan aplikasi yang tersimpan secara lokal dengan notifikasi konfirmasi | ![Save API Key](screenshots/03-save-api-key.png) |
| 4 | Chat AI & Streaming Response | Percakapan berhasil pada `ChatScreen` menampilkan balon chat pengguna, peringatan privasi, dan respons AI bertahap | ![Chat Streaming Success](screenshots/04-chat-streaming-success.png) |
| 5 | Error Handling & Fallback | Dialog fallback **"Layanan AI Sibuk"** muncul secara ramah saat koneksi offline atau API key tidak valid tanpa membuat aplikasi crash | ![Fallback Error](screenshots/05-fallback-error.png) |
| 6 | Bukti Mesin Hijau (`analyze` & `test`) | Hasil eksekusi `flutter analyze` tanpa issue dan seluruh unit/widget test lulus pada `flutter test` | ![Analyze and Test Green](screenshots/06-analyze-test-green.png) |

## 5. Refleksi
1. **Fitur AI mana yang Anda integrasikan dan mengapa?**
   Fitur yang diintegrasikan adalah **Chat Asisten AI** menggunakan Google Gemini API karena paling selaras dengan kebutuhan aplikasi catatan kuliah untuk membantu pengguna merangkum materi dan menghasilkan ide struktur catatan secara cepat.
2. **Bagaimana Anda melindungi privasi pengguna saat menggunakan AI API?**
   API key tidak pernah disimpan di kode sumber atau repositori Git, melainkan disimpan secara lokal dan terenkripsi menggunakan `flutter_secure_storage`. Selain itu, antarmuka chat menampilkan peringatan privasi eksplisit agar pengguna tidak menuliskan data sensitif seperti NIK, nomor telepon, maupun alamat ke dalam *prompt*.
3. **Fallback apa yang Anda sediakan jika layanan AI error?**
   Saat terjadi kegagalan koneksi, API key kosong/tidak valid, atau respons error dari server, aplikasi menangkap *exception* tersebut dan menampilkan `AlertDialog` **"Layanan AI Sibuk"** dengan penjelasan penyebab yang mudah dipahami serta tombol **Tutup** dan **Coba lagi**, sehingga pengguna tetap dapat menggunakan fitur catatan lokal secara offline.
4. **Satu hal yang Anda pelajari tentang UX fitur AI di mobile?**
   Pada layar mobile yang ringkas, kombinasi antara indikator *loading*, tampilan teks bertahap (*streaming response*), dan pesan *fallback* yang informatif sangat berpengaruh membuat interaksi AI terasa cepat, responsif, dan tidak membingungkan pengguna ketika jaringan sedang bermasalah.