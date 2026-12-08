# Threat Model — Minggu 15

| No | Aset Aplikasi | Ancaman | Jalur Serangan | Kontrol Keamanan | Risiko Awal |
|---|---|---|---|---|---|
| 1 | API Key Gemini | Kebocoran kredensial | Hardcoded di source code atau log | Disimpan di FlutterSecureStorage & redaksi log | Tinggi |
| 2 | Data Catatan Lokal | Akses tidak sah via backup | Backup ADB / cloud backup | android:allowBackup="false" | Sedang |
| 3 | Source Code / Binary | Reverse engineering | Dekompilasi APK release | Obfuscation & split debug info | Sedang |
| 4 | Lalu Lintas Jaringan | Man-in-the-Middle (MitM) | Koneksi HTTP tanpa enkripsi | android:usesCleartextTraffic="false" | Tinggi |
| 5 | Log Aplikasi | Eksposur data sensitif | Log debug bocor di production | Batasi log dengan kDebugMode | Sedang |
