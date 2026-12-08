# AI Log - Minggu 10 (Integrasi Fitur AI)

## 1. Prompt Design Fitur AI di Aplikasi
- **System Prompt:**
  `Kamu adalah asisten yang ramah dan membantu. Bantu pengguna merangkum materi atau memberi ide catatan; jangan meminta, menyimpulkan, atau mengungkap data pribadi.`
- **User Prompt (Uji Coba):**
  `Bantu buatkan 3 ide judul catatan kuliah pemrograman mobile minggu ini.`
- **Output Awal AI:**
  `Berikut 3 ide judul catatan yang bisa kamu gunakan: 1) Integrasi LLM API dan Streaming Response di Flutter, 2) Penyimpanan API Key Aman dengan FlutterSecureStorage, dan 3) Strategi Error Handling serta Fallback Mode Offline pada Aplikasi Mobile.`

## 2. Log Penggunaan GitHub Copilot
- **Prompt 1 (AI Service):** Membuat kelas `AiService` dengan `FlutterSecureStorage` untuk menyimpan key `ai_api_key` secara terenkripsi dan memanggil endpoint `generateContent` Gemini API (`gemini-2.5-flash`) serta `askStream` untuk respons bertahap.
- **Prompt 2 (Chat UI & Fallback):** Membuat `ChatScreen` dengan balon chat, peringatan privasi agar tidak mengirim NIK/nomor telepon, indikator loading, dan dialog fallback `"Layanan AI Sibuk"`.
- **Verifikasi Manual:** Mengganti model default lama (`gemini-pro`) menjadi `gemini-2.5-flash` agar endpoint merespons normal, menambahkan detail pesan error pada dialog fallback, serta memastikan tidak ada API key yang di-hardcode.