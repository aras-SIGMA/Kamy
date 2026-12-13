# Spec: kamy dev — Buku Harian 5 Kata

> [!info] Perubahan stack 2026-12-13
> UI awalnya direncanakan PWA React. **Diganti Flutter**; web ditunda. Backend Laravel PHP dengan penyimpanan lokal. `tasks/plan.md` dan `tasks/todo.md` belum direplan — akan diperbarui setelah desain disetujui.

## ASSUMPTIONS I'M MAKING

1. UI: **Flutter** (Dart 3.13.3, Flutter 3.47.3 terpasang). Target **Android + iOS sekalian**; rilis web masih ditunda.
2. Backend: **Laravel** di PHP 8.3.37, berjalan lokal (`php artisan serve`), database **SQLite lokal** (`database/database.sqlite`). Tidak ada cloud DB.
3. API sengaja sedikit: sekitar 4 endpoint — `GET /api/state`, `PUT /api/days/{date}`, `POST /api/quiz/answer`, `GET /api/health`. Bukan REST CRUD lengkap.
4. **Development di browser**: jalankan Flutter dengan `flutter run -d chrome`. Ini hanya untuk development — artefak rilis tetap Android + iOS, web tidak dikirim. Flutter browser berbicara ke Laravel di `http://localhost:8000` (butuh CORS di Laravel untuk dev).
5. **Composer dipasang global** via `winget install Composer.Composer`, lalu dipakai untuk `composer create-project` / `composer install`.
6. Bahasa antarmuka: Indonesia. Pengenal kode: Inggris.
7. Hari = tanggal lokal perangkat (`YYYY-MM-DD`), bukan UTC.
8. Sumber aturan: `Stefano-vault/Ideas/Kamy.md` + `Kamy - Variasi.md`, dengan 3 keputusan 2026-12-13 (bahasa campur, utang diarsipkan, streak dari 5 kata baru) + 5 keputusan lanjutan yang sudah diputus di bawah.

Koreksi sekarang atau aku lanjut dengan asumsi ini.

## Objective

Kamy membantu pengguna menyimpan kosakata dari banyak bahasa supaya **benar-benar nempel**, lewat ritual harian:

1. Tiap hari catat **5 kata baru** (bahasa bebas, boleh campur dalam sehari).
2. Tiap kata langsung dipakai dalam **1 kalimat buatan sendiri** (boleh receh).
3. Kalimat-kalimat dirangkai jadi **1 cerita hari ini** yang bisa diedit.
4. Besok, cerita kemarin jadi tes: **1 kata dihilangkan**, pengguna mengisi.
5. Kata yang gagal jadi **utang**, dibawa hari ini. Maks 10, kedaluwarsa 3 hari lalu diarsipkan.
6. **Streak** bertambah hanya jika hari itu ada 5 kata baru; putus tidak me-reset ke 0.

Sukses = dipakai rutin. Bukan diukur dari grafik atau jumlah kata.

### Acceptance criteria

- [ ] Pengguna bisa membuat hari dengan 5 kata + 5 kalimat di Android tanpa akun.
- [ ] Bahasa tiap kata bebas; tidak ada validasi "satu bahasa per hari".
- [ ] Cerita hari ini dibuat otomatis dari kalimat yang ditulis, lalu bisa diedit.
- [ ] Hari berikutnya menampilkan tes isi-kata dari cerita kemarin.
- [ ] Jawaban salah menambah utang; jawaban benar tidak.
- [ ] Utang maksimal 10; utang berusia > 3 hari pindah ke arsip.
- [ ] Streak +1 hanya untuk hari dengan 5 kata baru lengkap; hari kosong tidak menurunkan streak.
- [ ] Data tersimpan di SQLite lokal dan tetap ada setelah aplikasi ditutup.
- [ ] Halaman Profil/Preferensi bisa mengubah pengaturan personal tanpa mengubah aturan inti (5 kata, batas utang, streak).

## Tech Stack

| Lapisan | Pilihan | Catatan |
|---|---|---|
| UI | Flutter 3.47.3 / Dart 3.13.3 | Android dulu, web ditunda |
| Backend | Laravel 12 (PHP 8.3.37) | `php artisan serve`, lokal |
| Database | SQLite | `database/database.sqlite`, lokal, bukan cloud |
| HTTP client | `http` package (atau Dio — diputus saat implementasi) | tanpa autentikasi |
| UI test | `flutter_test` (unit + widget) | di `kamy_app/test/` |
| API test | PHPUnit / Laravel test, SQLite in-memory | di `kamy-api/tests/` |
| Styling | Material 3, tema sendiri | tanpa package UI eksternal |

Versi pasti Laravel & package Dart dikunci saat implementasi.

## Commands

```bash
# Backend (kamy-api/)
composer install
cp .env.example .env
php artisan key:generate
New-Item -ItemType File database/database.sqlite   # sekali, kalau belum ada
php artisan migrate
php artisan serve --host=0.0.0.0 --port=8000
php artisan test                                   # test API

# Frontend (kamy_app/)
flutter pub get
flutter run                                        # emulator / perangkat
flutter test                                       # unit + widget test
flutter analyze
flutter build apk --release                        # artefak Android

# Verifikasi gabungan
cd kamy-api && php artisan test
cd ../kamy_app && flutter analyze && flutter test && flutter build apk --release
```

## Project Structure

```
./
├── SPEC.md, README.md
├── kamy_app/                 Flutter
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app.dart                 routing & tema
│   │   ├── models/                  DayEntry, WordEntry, Debt, StreakState
│   │   ├── data/                    api_client.dart, repository.dart
│   │   ├── domain/                  aturan murni: day, story, quiz (mirror/validasi UI)
│   │   ├── screens/                 hari ini, cerita, tes, utang/arsip
│   │   └── widgets/
│   ├── test/                        unit + widget test
│   └── pubspec.yaml
├── kamy-api/                 Laravel
│   ├── app/
│   │   ├── Http/Controllers/Api/    StateController, DayController, QuizController
│   │   ├── Models/                  Day, Word, Debt, ArchivedDebt
│   │   └── Services/                aturan domain (streak, utang, tes)
│   ├── database/migrations/
│   ├── database/database.sqlite     lokal, git-ignored
│   ├── routes/api.php
│   ├── tests/                       Unit + Feature
│   └── composer.json
└── tasks/
```

## Code Style

Contoh gaya Dart — fungsi murni, tanggal disuntikkan:

```dart
// kamy_app/lib/domain/streak.dart
int nextStreak(int current, String? lastCompletedDate, String today) {
  if (lastCompletedDate == today) return current;
  return current + 1; // hari kosong tidak menurunkan streak
}
```

Konvensi:

- Dart: `lowerCamelCase` fungsi/variabel, `UpperCamelCase` class & widget.
- PHP: PSR-12, `PascalCase` class, `camelCase` method.
- Identitas kode Inggris; teks pengguna Indonesia.
- Fungsi aturan murni: tidak memanggil `DateTime.now()` di dalamnya — tanggal jadi argumen agar bisa diuji.
- Tidak ada komentar kecuali menjelaskan *mengapa*.

## Testing Strategy

| Level | Fokus | Lokasi |
|---|---|---|
| Flutter unit | aturan hari, cerita, tes, streak, utang | `kamy_app/test/domain/` |
| Flutter widget | input 5 kata, cerita, tes, daftar utang | `kamy_app/test/widgets/` |
| Laravel feature | 4 endpoint + aturan utang/streak di DB SQLite in-memory | `kamy-api/tests/Feature/` |

- Cakupan: ≥ 80% untuk `lib/domain/` dan `app/Services/`.
- Skenario wajib: hari lengkap/tidak; 5 kata campur bahasa; utang ke-10/ke-11; hari ke-3 vs ke-4; skip hari; jawaban benar/salah; kata hilang dari cerita yang diedit.
- Tanggal selalu disuntikkan dalam test, termasuk lintas tengah malam.

## Boundaries

**Always**
- Update spec lebih dulu saat aturan/stack berubah.
- Jalankan `flutter analyze && flutter test && php artisan test` sebelum mengatakan selesai.
- Validasi input: kata & kalimat tidak kosong; panjang wajar.
- Simpan tanggal lokal perangkat.

**Ask first**
- Memasang Composer / menambah dependency Flutter atau Composer di luar daftar.
- Migrasi schema SQLite (naikkan versi).
- Menambah endpoint di luar 4 yang disepakati, termasuk endpoint preferensi.
- Mengubah aturan streak/utang/tes, termasuk lewat menu personalisasi.
- Membuka rilis web atau menambah sync/cloud/auth.

**Never**
- Mengirim data kosakata ke cloud / API eksternal.
- Menyimpan kredensial di repo.
- Menghapus test yang gagal tanpa persetujuan.
- Mulai coding sebelum desain & spec disetujui.

## Success Criteria

1. `flutter analyze && flutter test && flutter build apk --release` dan `php artisan test` hijau.
2. Alur manual di Android: isi 5 kata campur bahasa + 5 kalimat → cerita muncul & diedit → tutup app → buka lagi → data masih ada.
3. Besoknya: tes menampilkan satu kata dari cerita kemarin; salah → utang; benar → tidak.
4. Utang ke-11 mengarsipkan tertua; utang hari ke-4 otomatis masuk arsip.
5. Streak bertambah hanya setelah 5 kata lengkap; melewati satu hari tidak mengubah angkanya.
6. API hanya 4 endpoint; data hanya di SQLite lokal.

## Keputusan (2026-12-13)

**Aturan produk**
1. Cerita = 5 kalimat digabung berurutan, bisa diedit. Tidak diringkas jadi 3 kalimat.
2. Kata untuk tes besok dipilih dari tanggal (deterministik), bukan acak tiap buka.
3. Kalau kata tidak ada di cerita yang sudah diedit, tes memakai kalimat asli kata itu.
4. Utang ke-11: utang tertua diarsipkan supaya aktif tetap maks 10.
5. PWA dibatalkan; Flutter dipakai. (Keputusan PWA lama — manifest & service worker — gugur.)

**Stack**
6. UI Flutter; backend Laravel PHP; penyimpanan SQLite lokal.
7. Target rilis: **Android + iOS**. Versi web ditunda, tidak masuk implementasi.
8. API sengaja minimal, bukan CRUD REST lengkap.
9. **Aturan domain (streak, utang, tes) jadi otoritas di Laravel**; Flutter mengirim aksi dan menampilkan hasil.
10. **Development Flutter lewat Chrome** (`flutter run -d chrome`); rilis tetap Android + iOS. Laravel perlu mengizinkan CORS untuk `localhost` saat dev.
11. **Composer 2.11.4 dipasang global** di `C:\Users\Prasanto\bin` (composer.phar + composer.bat, PATH user diperbarui). Winget tidak menyediakan paket Composer.
12. **Halaman Profil/Preferensi** berisi personalisasi: nama tampilan + avatar, tema (terang/gelap), aksen warna, ukuran teks, **bahasa tampilan aplikasi** (`Ikuti sistem` / Indonesia / English), dan opsi ganti **bahasa sistem** sebagai preferensi UI. Ini berbeda dengan bahasa kata-kata yang dicatat (bebas/campur). Pengingat harian belum masuk.
13. **Preferensi disimpan lokal di perangkat** via Flutter `shared_preferences`. Tidak ada endpoint ke-5; SQLite Laravel tetap hanya untuk data aplikasi.
14. **Tema default terang** (`#FAFBF5`); tema gelap tersedia sebagai opsi. `design.md` sudah disesuaikan light-first.
15. **Navigasi utama hanya 3 tab** (minimalis), urutan kiri→kanan: `Beranda`, **`Profil` (tengah)**, `Hari ini`. Input, cerita, dan tes menjadi 3 langkah dalam satu tab `Hari ini` (wizard dengan indikator segmen), bukan halaman terpisah. Daftar utang/arsip menjadi bagian dari `Beranda` (section yang bisa dibuka), bukan tab keempat.
16. **iOS ditunda** (keputusan 2026-12-13): implementasi & verifikasi saat ini fokus backend Laravel + Flutter Chrome/Android. Artefak iOS menyusul di mesin macOS.

## Open Questions (untuk dibahas di sesi desain)

Layar yang disepakati (3 tab): `Beranda` · **`Profil` (tengah)** · `Hari ini`. Detail pengelompokan ada di keputusan 15.

**Open questions**

Tidak ada yang menghalangi desain saat ini. Yang sengaja belum masuk: pengingat/notifikasi harian (butuh izin platform), sinkron preferensi antar perangkat, dan ekspor/impor data.
