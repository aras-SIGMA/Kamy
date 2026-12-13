# kamy dev

Buku harian kosakata pribadi. Laravel menjadi sumber aturan; Flutter menampilkan alur yang sama.

## Alur saat ini

- Navigasi: **Beranda · Kosakata · Rangkai · Profil**.
- **Kosakata**: kata disimpan manual berisi bahasa, kata, pengertian, dan contoh penggunaan. Streak naik saat entri ke-5 pada tanggal lokal perangkat tersimpan.
- **Protect**: 5 kali per bulan dipakai otomatis untuk hari dengan kurang dari 5 kata (termasuk 0 kata). Kuota di-reset tiap bulan; bila habis, streak kembali ke 0.
- **Rangkai**: kata dipilih manual dari pustaka, lalu disusun jadi cerita. Tes mengambil salah satu kata dari cerita yang disusun hari itu; kata jawaban tidak ditampilkan.
- **Utang**: salah jawab masuk utang maksimal 10; jawaban benar menghapus utang kata tersebut; utang lebih dari 3 hari diarsipkan.
- Preferensi tema, lokal, ukuran teks, dan aksen disimpan lokal via `shared_preferences`, bukan di cloud.

Tanggal memakai tanggal lokal perangkat berformat `YYYY-MM-DD`.

## API

Tepat empat endpoint:

- `GET /api/health`
- `GET /api/state`
- `PUT /api/days/{date}` dengan payload `{'word': {...}}` untuk menambah kata, atau `{'word_ids': [...], 'story': '...'}` untuk menyimpan Rangkai
- `POST /api/quiz/answer` dengan payload `{'answer': '...'}`

## Menjalankan

```bash
cd kamy-api
php artisan migrate --no-interaction
php artisan serve --host=127.0.0.1 --port=8000
```

```bash
cd kamy_app
flutter run -d chrome
```

Build Android: `cd kamy_app && flutter build apk --release`. Rilis iOS dan web ditunda.

## Verifikasi

```bash
cd kamy-api && php artisan test --compact && vendor/bin/pint --dirty --format agent
cd kamy_app && flutter analyze && flutter test
```

Sumber keputusan: `SPEC.md`, `design.md`, dan `tasks/todo.md`.
