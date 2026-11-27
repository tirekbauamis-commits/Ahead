# Backend API AHEAD

Backend AHEAD dibuat dengan PHP native dan MySQL. API menangani autentikasi, data mata pelajaran/materi/ujian, ringkasan dashboard, serta chat AHEAD AI melalui Gemini Cloud. Ikuti panduan lengkap aplikasi pada [README utama](../README.md).

## Persiapan

- PHP CLI tersedia di terminal atau melalui Laragon.
- MySQL aktif.
- Database `ahead_db` sudah dibuat dari `sql/schema.sql`.

Salin berkas contoh konfigurasi lalu isi nilai lokal:

```powershell
Copy-Item .env.example .env
```

Atur `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`, dan `JWT_SECRET` di `.env`. Untuk AHEAD AI, isi `GEMINI_API_KEY` dengan API key dari Google AI Studio; `GEMINI_MODEL` dapat dibiarkan pada nilai contoh. Jangan masukkan `.env` ke Git atau mengunggah API key ke repositori publik.

Cara praktis mengisi key tanpa menampilkannya di layar: dari folder proyek jalankan `powershell -ExecutionPolicy Bypass -File .\SETUP_GEMINI_KEY.ps1`. Setelah itu jalankan ulang `JALANKAN_AHEAD.bat` agar API memakai konfigurasi baru.

## Menjalankan API

Dari direktori utama proyek:

```powershell
php -S 127.0.0.1:8000 -t backend/public
```

Pemeriksaan kesehatan API:

```text
GET http://127.0.0.1:8000/health
```

Launcher aplikasi `JALANKAN_AHEAD.bat` dan `JALANKAN_AHEAD_HP.bat` juga menyiapkan API bersama MySQL dan Flutter.

## Endpoint

| Method | Path | Kegunaan |
| --- | --- | --- |
| `GET` | `/health` | Memeriksa status backend |
| `POST` | `/auth/register` | Membuat akun |
| `POST` | `/auth/login` | Login email/password |
| `POST` | `/auth/google` | Memverifikasi token Google |
| `POST` | `/auth/logout` | Mengakhiri sesi token |
| `POST` | `/password/forgot` | Membuat token reset password |
| `POST` | `/password/reset` | Mengganti password dengan token |
| `GET` | `/me` | Mengambil profil pengguna aktif |
| `GET` | `/state` | Mengambil cache aktivitas dan profil yang tersimpan pada akun |
| `POST` | `/state` | Menyinkronkan profil, progres, materi tersimpan, latihan, ujian, catatan, dan aktivitas |
| `GET` | `/subjects` | Mengambil daftar mata pelajaran |
| `GET` | `/materials` | Mengambil daftar materi |
| `GET` | `/exams` | Mengambil daftar ujian |
| `GET` | `/dashboard` | Mengambil ringkasan dashboard |
| `POST` | `/ai/chat` | Mengirim pertanyaan dan konteks percakapan ke Gemini |

Endpoint yang memerlukan sesi memakai token autentikasi yang diterbitkan saat login.

## Integrasi dan batas fitur

- **Database:** skema tabel ada di `sql/schema.sql`; nama database default `ahead_db`.
- **Google Sign-In:** route `/auth/google` memverifikasi `id_token` dengan `GOOGLE_CLIENT_ID`. Login Google perlu Client ID OAuth resmi yang sesuai platform.
- **Reset password:** `/password/forgot` saat ini membuat token reset. Pada mode lokal respons menyertakan `dev_token`; kode belum mengirim email. Pengiriman email membutuhkan integrasi SMTP.
- **AHEAD AI:** `/ai/chat` memakai Gemini Interactions API dari backend. AHEAD AI dapat menjawab pertanyaan umum lintas topik, memahami konteks 12 pesan terakhir, dan menjaga API key di server. Riwayat yang dikirim ke Gemini dibatasi pada percakapan aktif dan permintaan memakai `store: false`; salinan percakapan tetap disimpan oleh aplikasi AHEAD sesuai penyimpanan akun. API key harus diisi pada `.env` lokal dan tidak boleh dimasukkan ke Flutter atau Git.
- **Sinkronisasi akun:** Flutter menyimpan cache di perangkat dan mengirim perubahan akun ke `/state` setelah aktivitas saat token API aktif. Saat login, perubahan tertunda dari cache lokal dikirim; jika tidak ada perubahan lokal tertunda, data akun server dipulihkan. Jika API tidak tersedia, perubahan tetap tersimpan lokal dengan status tertunda dan dikirim lagi pada aktivitas berikutnya atau saat login API berikutnya. Jadwal ujian juga memakai endpoint `/schedules`.
- **Fallback aplikasi:** akun offline tetap hanya tersimpan pada perangkat sampai pengguna masuk kembali melalui API.

Lihat `../SETUP_GOOGLE_LOGIN.md` untuk langkah konfigurasi OAuth dan [README utama](../README.md) untuk menjalankan versi Web atau Android.
