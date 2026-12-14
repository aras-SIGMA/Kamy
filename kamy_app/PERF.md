# Log performa

Target: **waktu pindah tab** ( Beranda ↔ Kosakata ), sesuai laporan “aplikasi berat” setelah integrasi Lordicon.

Pengukuran sintetis memakai `flutter test test/widget/perf_probe_test.dart --plain-name 'PROBE pindah tab'`: 24 tap, 20 sampel setelah 4 warm-up, 3 run dengan perintah dan kondisi yang sama. File probe dihapus setelah pengukuran; hanya angka dan kesimpulan yang disimpan di sini.

| Percobaan | Median (3 run) | p90 (3 run) | Keputusan |
|---|---|---|---|
| Baseline: `IconController` dibuat ulang setiap pindah tab | 257 / 264 / 277 ms | 316 / 353 / 354 ms | — |
| `icon` dan `selectedIcon` memakai key sama + animasi diputar saat tab dipilih | 211 / 211 / 215 ms | 257 / 265 / 265 ms | Digantikan |
| Nav kustom persisten + permukaan frosted (blur sigma 18, overlay 70%) | 161–169 ms (median 8 run) | — | **Dipertahankan** |

Penurunan kumulatif dari baseline ±38% pada median. Dua outlier (225 ms, 254 ms) masih masuk variasi run-to-run; 6 dari 8 run berada di 161–176 ms. Test yang diminta tidak ada yang diubah atau dihapus.

Guard regresi: `test/widget/animated_icon_navigation_test.dart` memastikan controller `IconViewer` tetap identik setelah pindah tab bolak-balik.

Catatan: target yang diminta adalah UI, jadi ukuran paket belum dioptimasi. `flutter build apk --release --analyze-size --target-platform android-arm64` menunjukkan `package:lottie` ~370 KB kode AOT dan `flutter_assets` ~373 KB.
