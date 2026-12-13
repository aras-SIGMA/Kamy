# kamy_app

UI Flutter untuk **kamy dev**. Aturan bisnis berada di Laravel (`../kamy-api`).

## Menjalankan

```bash
cd ../kamy-api
php artisan migrate --no-interaction
php artisan serve --host=127.0.0.1 --port=8000
```

```bash
cd kamy_app
flutter run -d chrome
```

Flutter memanggil `http://localhost:8000/api` secara default (lihat `ApiClient.defaultBaseUrl`).

## Build

```bash
flutter build apk --release
```

Target rilis adalah Android. Rilis iOS dan web ditunda.

## Verifikasi

```bash
flutter analyze
flutter test
```

Alur utama: tambah 5 kata di tab **Kosakata**, lalu pilih kata dan simpan cerita di tab **Rangkai**, lalu jawab tes yang muncul dari cerita hari itu. Preferensi tersimpan lokal perangkat.
