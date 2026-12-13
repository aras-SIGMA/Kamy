# Implementation Plan: kamy dev — Flutter + Laravel

## Overview

Bangun aplikasi pencatatan kosakata dengan **Flutter** (Android + iOS, development lewat Chrome) dan backend **Laravel** minimal 4 endpoint memakai **SQLite lokal**. Navigasi hanya 3 tab: `Beranda · Profil · Hari ini`, dengan Profil di tengah. Aturan domain (5 kata/hari, cerita, tes, utang ≤10/kedaluwarsa 3 hari, streak) jadi otoritas Laravel. Personalisasi disimpan lokal via `shared_preferences`. Rujuk `SPEC.md` dan `design.md`.

## Architecture Decisions

- **Laravel authoritative.** Flutter mengirim aksi (`PUT /api/days/{date}`, `POST /api/quiz/answer`) lalu merender state dari `GET /api/state`. Tidak ada duplikasi aturan streak/utang di Dart.
- **4 endpoint saja:** `GET /api/state`, `PUT /api/days/{date}`, `POST /api/quiz/answer`, `GET /api/health`. Cerita diedit lewat `PUT` yang sama. Preferensi tidak menambah endpoint.
- **SQLite lokal** (`database/database.sqlite`), bukan cloud. Schema: `days` (tanggal unik, cerita), `words` (5 per hari, urutan, kalimat), `debts` (aktif), `archive` (kedaluwarsa), `meta` (streak + tanggal terakhir lengkap).
- **Urutan proses harian di server:** arsipkan utang kedaluwarsa → ambil state → nilai jawaban → tambah utang jika salah → arsipkan tertua jika aktif > 10 → update streak hanya jika 5 kata lengkap.
- **3 tab, Profil di tengah.** `Hari ini` = wizard 3 langkah (Input → Cerita → Tes) dengan indikator segmen; `Beranda` memuat ringkasan + daftar utang/arsip yang bisa dibuka.
- **State Flutter sederhana:** `ChangeNotifier` + `ValueNotifier` dari SDK, tanpa package state management tambahan.
- **Dependensi minimal:** Dart `http` + `shared_preferences`; PHP bawaan Laravel. Font memakai `system-ui` dulu (bundling `Plus Jakarta Sans` menyusul, butuh aset → Ask first).
- **CORS dev:** Laravel mengizinkan origin `http://localhost:*` karena Flutter dijalankan di Chrome. Tidak dipakai di produksi.

## Dependency Graph

```
T1 Laravel scaffold + CORS + health
  └─ T2 schema & model
       └─ T3 service domain (streak, utang, tes)
            ├─ T4 endpoint state + days
            │    └─ T5 endpoint quiz
  └─ T6 Flutter scaffold + 3 tab
       └─ T7 API client + state
            ├─ T8 Beranda + Profil + preferensi lokal
            │    └─ T10 theming & personalisasi
            └─ T9 wizard Hari ini (T5, T8)
```

## Task List

### Phase 1: Backend Foundation

- [ ] **T1 — Scaffold Laravel, CORS, SQLite, health** (M)
  - Buat `kamy-api/` via Composer, atur `.env` SQLite, `config/cors.php`, `routes/api.php` dengan `GET /api/health`, feature test.
  - Acceptance: `php artisan serve` jalan; `GET /api/health` → 200; ada header CORS untuk origin `http://localhost`.
  - Verify: `php artisan test --filter=HealthTest`; `curl http://localhost:8000/api/health`.
  - Files: `kamy-api/config/cors.php`, `routes/api.php`, `tests/Feature/HealthTest.php`, `.env.example`, `README.md`. Depends: none.

- [ ] **T2 — Schema & model** (M)
  - Migration `days`, `words`, `debts`, `archive`, `meta`; model `Day`, `Debt`; feature test tulis/baca.
  - Acceptance: 1 hari bisa menyimpan 5 word + cerita; duplikat tanggal ditolak; utang & arsip tersimpan terpisah.
  - Verify: `php artisan test --filter=StateTest`.
  - Files: 5 migration + model + test (≤5 file inti). Depends: T1.

- [ ] **T3 — Service domain Laravel** (M)
  - `StreakService` (monoton, 5 kata baru), `DebtService` (maks 10, 3 hari → arsip), `QuizService` (pilih kata dari tanggal, fallback kalimat asli), unit test.
  - Acceptance: skip hari tidak menurunkan streak; utang hari ke-3 aktif, ke-4 arsip; utang ke-11 arsip tertua; kata tidak di cerita → pakai kalimat asli.
  - Verify: `php artisan test --filter='StreakTest|DebtTest|QuizTest'`.
  - Files: `app/Services/StreakService.php`, `DebtService.php`, `QuizService.php`, `tests/Unit/StreakTest.php`, `tests/Unit/DebtTest.php`. Depends: T2.

### Checkpoint: Backend
- [ ] `php artisan test` hijau; 4 endpoint terdaftar; CORS aktif.
- [ ] Review manusia sebelum lanjut ke Flutter.

### Phase 2: Flutter Foundation

- [ ] **T4 — Endpoint state & days** (M)
  - `StateController`, `DayController`, daftar route, feature test state lengkap & upsert hari.
  - Acceptance: `GET /api/state` mengembalikan hari, streak, utang, arsip, quiz; `PUT /api/days/{date}` menyimpan 5 kata + cerita dan memperbarui streak jika lengkap.
  - Verify: `php artisan test --filter='StateEndpointTest|DayEndpointTest'`.
  - Files: `app/Http/Controllers/Api/StateController.php`, `DayController.php`, `routes/api.php`, `tests/Feature/DayEndpointTest.php`. Depends: T3.

- [ ] **T5 — Endpoint quiz** (S)
  - `QuizController`, route, feature test jawaban benar/salah.
  - Acceptance: salah → utang bertambah; benar → tidak; respons membawa state terbaru; batas & arsip mengikuti T3.
  - Verify: `php artisan test --filter=QuizEndpointTest`.
  - Files: `app/Http/Controllers/Api/QuizController.php`, `routes/api.php`, `tests/Feature/QuizEndpointTest.php`. Depends: T4.

- [ ] **T6 — Scaffold Flutter + 3 tab** (S)
  - `pubspec.yaml`, `lib/main.dart`, `lib/app.dart` (Material 3, bottom bar 3 item: Beranda · Profil · Hari ini), widget test navigasi.
  - Acceptance: aplikasi jalan di Chrome; 3 tab tampil dengan Profil di tengah; tidak ada tab keempat.
  - Verify: `flutter analyze && flutter test`; manual `flutter run -d chrome`.
  - Files: `kamy_app/pubspec.yaml`, `lib/main.dart`, `lib/app.dart`, `test/widget/navigation_test.dart`. Depends: none.

- [ ] **T7 — API client & state Flutter** (S)
  - `ApiClient` (`http`), `AppState` (`ChangeNotifier`), unit test parsing.
  - Acceptance: fetch state, simpan hari, kirim jawaban; error ditampilkan tanpa crash; state di-refresh setelah aksi.
  - Verify: `flutter test test/data`; `flutter analyze`.
  - Files: `lib/data/api_client.dart`, `lib/data/app_state.dart`, `test/data/api_client_test.dart`. Depends: T4, T5, T6.

### Checkpoint: Foundation Flutter
- [ ] `flutter analyze && flutter test` dan `php artisan test` hijau.
- [ ] Chrome bisa memanggil API Laravel (CORS terbukti).

### Phase 3: Fitur Inti

- [ ] **T8 — Tab Beranda + Profil + preferensi lokal** (M)
  - `HomeScreen`, `ProfileScreen`, `Preferences` (`shared_preferences`), widget test.
  - Acceptance: Beranda menampilkan progres/streak + daftar utang/arsip yang bisa dibuka; Profil menampil grup Tampilan/Akun/Data; preferensi bertahan setelah restart.
  - Verify: `flutter test test/widget`; manual ubah preferensi → restart → tetap.
  - Files: `lib/screens/home_screen.dart`, `lib/screens/profile_screen.dart`, `lib/data/preferences.dart`, `test/widget/home_test.dart`. Depends: T7.

- [ ] **T9 — Tab Hari ini: wizard Input → Cerita → Tes** (M)
  - `TodayScreen`, `StepInput`, `StepStory`, `StepQuiz`, widget test alur.
  - Acceptance: 5 kata campur bahasa + 5 kalimat; cerita 5 kalimat digabung & diedit; tes besok menampilkan satu kata dari cerita kemarin; benar/salah memanggil endpoint yang tepat.
  - Verify: `flutter test test/widget`; manual dua hari berturut-turut di Chrome.
  - Files: `lib/screens/today_screen.dart`, `lib/widgets/step_input.dart`, `step_story.dart`, `step_quiz.dart`, `test/widget/today_test.dart`. Depends: T5, T8.

### Checkpoint: Alur Inti
- [ ] Seluruh acceptance criteria `SPEC.md` terpenuhi secara manual di Chrome.
- [ ] Review manusia sebelum finishing.

### Phase 4: Finishing

- [ ] **T10 — Theming & personalisasi penuh** (S)
  - `AppTheme` light/dark, `SettingsTile`, wiring preferensi (tema, aksen, ukuran teks, bahasa sistem), widget test.
  - Acceptance: default terang; opsi gelap mengubah token; aksen/ukuran teks/bahasa tampilan mengikuti preferensi; kontras ≥ 4,5:1.
  - Verify: `flutter test test/widget/theme_test.dart`; manual toggle tema.
  - Files: `lib/theme/app_theme.dart`, `lib/widgets/settings_tile.dart`, `lib/screens/profile_screen.dart`, `test/widget/theme_test.dart`. Depends: T8, T9.

- [ ] **T11 — Dokumentasi & build artefak** (XS)
  - README root + `kamy_app/README` singkat: cara jalankan Chrome, build APK, catatan iOS butuh macOS.
  - Acceptance: instruksi bisa diikuti orang lain; `flutter build apk --release` sukses.
  - Verify: `flutter build apk --release`; baca README.
  - Files: `README.md`, `kamy_app/README.md`. Depends: T10.

### Checkpoint: Complete
- [ ] `php artisan test && flutter analyze && flutter test && flutter build apk --release` hijau.
- [ ] Semua success criteria `SPEC.md` centang.
- [ ] Siap review pengguna.

## Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Build iOS tidak bisa di Windows | High | Android + Chrome di-build di sini; iOS butuh macOS/CI — dicatat di README, bukan dijanjikan hijau di mesin ini |
| CORS Chrome → Laravel | Medium | `config/cors.php` mengizinkan `http://localhost:*` untuk dev; diuji di checkpoint foundation |
| Aturan diduplikasi di Dart & PHP | High | Laravel otoritas; Flutter hanya kirim aksi + render state |
| Preferensi lokal vs data server | Low | `shared_preferences` hanya untuk tampilan; tidak disync, sesuai keputusan |
| Composer belum dikenali di terminal lama | Low | Sudah dipasang global; buka terminal baru |
| Font Plus Jakarta belum dibundling | Low | `system-ui` dulu; bundling menyusul dengan persetujuan |

## Open Questions

Tidak ada yang memblokir. Yang sengaja ditunda: pengingat/notifikasi harian, ekspor/impor data, sinkron preferensi, rilis web, dan bundling font.

## Catatan Eksekusi

Task list ada di `tasks/todo.md`. Phase 4 (Implement) baru dimulai setelah plan ini disetujui; satu task per giliran dengan test.
