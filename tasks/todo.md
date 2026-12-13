# Todo: kamy dev (Flutter + Laravel)

Sumber: `SPEC.md`, `design.md`. Rincian: `tasks/plan.md`.

## Phase 1: Backend Foundation

- [x] **T1 — Scaffold Laravel, CORS, SQLite, health** (M, none)
  - Acceptance: `GET /api/health` → 200 + header CORS untuk `http://localhost`.
  - Verify: `php artisan test --filter=HealthTest`; curl.
  - Files: `kamy-api/config/cors.php`, `routes/api.php`, `tests/Feature/HealthTest.php`, `.env.example`, `README.md`.

- [x] **T2 — Schema & model** (M, T1)
  - Acceptance: hari + 5 word + cerita; utang & arsip terpisah; tanggal unik.
  - Verify: `php artisan test --filter=StateTest`.
  - Files: 5 migrasi + `app/Models/Day.php`, `Debt.php`, `tests/Feature/StateTest.php`.

- [x] **T3 — Service domain Laravel** (M, T2)
  - Acceptance: streak monoton; utang 3 hari aktif/ke-4 arsip; ke-11 arsip tertua; fallback kalimat asli.
  - Verify: `php artisan test --filter='StreakServiceTest|DebtServiceTest|QuizServiceTest'`.
  - Files: `app/Services/StreakService.php`, `DebtService.php`, `QuizService.php`, `tests/Feature/StreakServiceTest.php`, `DebtServiceTest.php`, `tests/Unit/QuizServiceTest.php`.

### Checkpoint: Backend
- [x] `php artisan test` hijau; 4 endpoint terdaftar; CORS aktif.
- [ ] Review manusia.

## Phase 2: Flutter Foundation

- [x] **T4 — Endpoint state & days** (M, T3)
  - Acceptance: `GET /api/state` lengkap; `PUT /api/days/{date}` simpan 5 kata + cerita + streak.
  - Verify: `php artisan test --filter='StateEndpointTest|DayEndpointTest'`.
  - Files: `StateController.php`, `DayController.php`, `routes/api.php`, `tests/Feature/DayEndpointTest.php`.

- [x] **T5 — Endpoint quiz** (S, T4)
  - Acceptance: salah → utang; benar → tidak; respons state terbaru.
  - Verify: `php artisan test --filter=QuizEndpointTest`.
  - Files: `QuizController.php`, `routes/api.php`, `tests/Feature/QuizEndpointTest.php`.

- [x] **T6 — Scaffold Flutter + 3 tab** (S, none)
  - Acceptance: 3 tab Beranda · **Profil (tengah)** · Hari ini; Profil tidak di ujung.
  - Verify: `flutter analyze && flutter test`; `flutter run -d chrome`.
  - Files: `kamy_app/pubspec.yaml`, `lib/main.dart`, `lib/app.dart`, `test/widget/navigation_test.dart`.

- [x] **T7 — API client & state Flutter** (S, T4, T5, T6)
  - Acceptance: fetch/save/answer; error tidak crash; state refresh.
  - Verify: `flutter test test/data`; `flutter analyze`.
  - Files: `lib/data/api_client.dart`, `lib/data/app_state.dart`, `test/data/api_client_test.dart`.

### Checkpoint: Foundation Flutter
- [x] `flutter analyze && flutter test` + `php artisan test` hijau.
- [x] Chrome bisa panggil API (CORS terbukti).

## Phase 3: Fitur Inti

- [x] **T8 — Beranda + Profil + preferensi lokal** (M, T7)
  - Acceptance: ringkasan progres/streak + utang/arsip; grup preferensi; bertahan setelah restart.
  - Verify: `flutter test test/widget`; manual restart.
  - Files: `lib/screens/home_screen.dart`, `profile_screen.dart`, `lib/data/preferences.dart`, `test/widget/home_test.dart`.

- [x] **T9 — Wizard Hari ini: Input → Cerita → Tes** (M, T5, T8)
  - Acceptance: 5 kata campur bahasa + kalimat; cerita digabung & diedit; tes dari cerita kemarin; benar/salah ke endpoint benar.
  - Verify: `flutter test test/widget`; manual dua hari di Chrome.
  - Files: `lib/screens/today_screen.dart`, `lib/widgets/step_input.dart`, `step_story.dart`, `step_quiz.dart`, `test/widget/today_test.dart`.

### Checkpoint: Alur Inti
- [ ] Acceptance criteria `SPEC.md` terpenuhi manual.
- [ ] Review manusia.

## Phase 4: Finishing

- [x] **T10 — Theming & personalisasi penuh** (S, T8, T9)
  - Acceptance: default terang; gelap via token; aksen/ukuran teks/bahasa sistem mengikuti preferensi; kontras ≥ 4,5:1.
  - Verify: `flutter test test/widget/theme_test.dart`; manual toggle.
  - Files: `lib/theme/app_theme.dart`, `lib/widgets/settings_tile.dart`, `lib/screens/profile_screen.dart`, `test/widget/theme_test.dart`.

## Phase 5: Alur Pustaka Kosakata (menggantikan T9)

- [x] **N1 — Schema & domain services baru** (M): `words` jadi pustaka (kata, bahasa, pengertian, contoh, tanggal); `days` menyimpan cerita + pilihan kata; meta menyimprotect bulanan. Streak naik di entri ke-5; protect otomatis <5 kata; reset bulanan.
- [x] **N2 — Endpoint & state baru** (M): tetap 4 endpoint — `GET /health`, `GET /state`, `PUT /days/{date}` (payload `word` untuk tambah kata atau `word_ids`+`story` untuk Rangkai), `POST /quiz/answer`; state memuat pustaka, protect, cerita, tes, utang, arsip.
- [x] **N3 — Tab Kosakata** (M): form kata + bahasa + pengertian + contoh; daftar entri; simpan lewat API; tunjukkan progres 5 kata harian.
- [x] **N4 — Tab Rangkai** (M): pilih kata dari pustaka, susun/simpan cerita, lalu tes dari kata dalam cerita; konfirmasi netral; utang tetap dari backend.
- [x] **N5 — Navigasi & verifikasi** (S): 4 tab `Beranda · Kosakata · Rangkai · Profil`; Beranda tampilkan protect; test + manual Chrome; pint & analyze hijau.

## Phase 6: Finishing

- [x] **T11 — Dokumentasi & build artefak** (XS, N5)
  - Acceptance: README jalankan Chrome/build APK; iOS butuh macOS dicatat.
  - Verify: `flutter build apk --release`.
  - Files: `README.md`, `kamy_app/README.md`.

- [x] **T12 — Perbaikan finding review kode** (M, N5): satu sumber tanggal lokal via header `X-Local-Date`, tolak tanggal di luar jendela ±1 hari dan payload campuran, settlement satu query agregat, `quiz.word` tidak dikirim API, utang kata sama digabung, urutan `word_ids` dipakai `pick()`, pesan lama dibersihkan, `ListenableBuilder`, `SPEC.md` diselaraskan.
  - Verify: `php artisan test --compact` (61 test), `flutter analyze`, `flutter test` (47 test).

### Checkpoint: Complete
- [x] `php artisan test && flutter analyze && flutter test && flutter build apk --release` hijau.
- [ ] Success criteria `SPEC.md` centang.
- [ ] Siap review pengguna.
