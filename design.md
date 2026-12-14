# Design System Specification

> Sumber: visual reference berupa tiga mockup mobile. Dokumen ini hanya mengekstrak **gaya, token, dan anatomi komponen generik** — tidak menyerap fungsi, teks, atau alur aplikasi dari gambar.
>
> **Perubahan 2026-12-13:** tema default adalah **terang** (keputusan pengguna), dengan tema gelap sebagai opsi. Token di bawah memakai tema terang; varian gelap tercantum di bagian 2.
>
> **Perubahan 2026-12-14 (menggantikan bagian yang bertentangan):** arah visual bergeser ke **frosted glass**: latar `#F7F9FD`, aksi `#2A63F5`, kartu biru/oranye/ungu/toa; gelap `#0F1428`/`#1A2140`/`#151B33`. Judul aplikasi & headline memakai **Space Grotesk**, teks isi Kosakata memakai **Manrope**. Bottom bar melayang dengan **permukaan kaca**: overlay `color-frost-overlay` ≈ 70% + `ImageFilter.blur` sigma `18`; tinggi `80px`, radius `AppRadius.large`. Shell memuat **4 tab** (Beranda, Kosakata, Rangkai, Profil) dan tidak punya tombol tambahan di tengah. Blur dipakai hanya pada permukaan persisten/kartu utama, bukan setiap item daftar. Implementasi: `lib/widgets/frosted_card.dart`, token `AppColors.frostOverlay`/`frostOverlayDark`, `AppPalette.frostOverlay`/`frostBlur`. Log performa: `kamy_app/PERF.md`.

## 1. Overview and Aesthetic Direction

- **Style Archetype**: Mobile UI terang Hangat dengan aksen lime bervolume tinggi + kartu pastel; varian gelap tersedia.
- **Core Mood**: Playful, lembut, ringan, dan tegas — satu warna aksi memberi hierarki tanpa perlu banyak dekorasi.
- **Primary Viewport & Density**: Mobile compact, satu kolom, padding horizontal ~20–24px, lebar logis maksimal ~430px.
- **Ciri khas**: Bentuk sangat membulat (pill), latar off-white hangat, permukaan putih, satu warna aksi (lime), kartu pastel datar dengan ilustrasi goresan tangan, dan latar kanvas kuning pucat dengan coretan bintang **hanya sebagai latar presentasi mockup, bukan warna aplikasi**.

## 2. Color Palette (Semantic Tokens)

Nilai adalah perkiraan terdekat; gunakan token, bukan hex literal di kode. Tema terang = default.

| Token Name | Light (default) | Role / Usage |
| :--- | :--- | :--- |
| `color-bg-base` | `#FAFBF5` | Latar utama layar |
| `color-surface-raised` | `#FFFFFF` | Baris, ubin opsi, tombol ikon, kartu standar |
| `color-surface-subtle` | `#F0F2E9` | Panel sekunder, bar navigasi bawah |
| `color-surface-inverse` | `#FFFFFF` | Permukaan gelembung di atas kartu pastel |
| `color-primary` | `#D7F56C` | State aktif/terpilih, tombol aksi utama |
| `color-primary-pressed` | `#C4E85A` | State tekan primer |
| `color-primary-disabled` | `#E6E8DD` | State nonaktif |
| `color-text-primary` | `#1A1C14` | Judul & teks utama |
| `color-text-on-primary` | `#111111` | Teks di atas aksen lime |
| `color-text-muted` | `#5E6354` | Teks pendukung, caption, placeholder |
| `color-text-on-pastel` | `#1A1A1A` | Teks di atas permukaan pastel |
| `color-text-muted-on-pastel` | `#4A4A4A` | Teks sekunder di atas permukaan pastel |
| `color-border` | `#E3E7D7` | Outline & pemisah |
| `color-status-danger` | `#C2413B` | Aksi destruktif & pesan galat |
| `color-pastel-pink` | `#F6CFE2` | Permukaan kartu aksen 1 |
| `color-pastel-lime` | `#E3F79C` | Permukaan kartu aksen 2 |
| `color-pastel-mint` | `#BFF0DE` | Permukaan kartu aksen 3 |
| `color-pastel-lavender` | `#DED8FA` | Permukaan kartu aksen 4 |

**Varian gelap** (override token yang sama; pastel & primary tidak berubah):

| Token | Dark |
| :--- | :--- |
| `color-bg-base` | `#111111` |
| `color-surface-raised` | `#262626` |
| `color-surface-subtle` | `#1B1B1B` |
| `color-surface-inverse` | `#FFFFFF` |
| `color-primary-disabled` | `#3A3A3A` |
| `color-text-primary` | `#FFFFFF` |
| `color-text-muted` | `#9A9A9A` |
| `color-border` | `#333333` |
| `color-status-danger` | `#F87171` |

**Kontras (WCAG AA):**
- Terang: `#1A1C14` di atas `#FAFBF5` ≈ 16:1; `#5E6354` di atas `#FAFBF5` ≈ 6,3:1.
- `#111111` di atas `#D7F56C` ≈ 13:1 — aman untuk tombol/state aktif di kedua tema.
- Gelap: `#FFFFFF` di atas `#111111` ≈ 18,9:1; `#9A9A9A` di atas `#111111` ≈ 6,5:1.
- `#4A4A4A` di atas pastel ≈ ≥ 5:1 — aman untuk teks sekunder kartu.

`color-reference-canvas` (`#F5F4D6`) **hanya** latar mockup; jangan dipakai sebagai latar aplikasi.

## 3. Typography

- **Font Family**
  - Primary: `Plus Jakarta Sans`, `Nunito Sans`, `system-ui`, `sans-serif`
  - Karakter: geometris membulat, ujung huruf lunak, bukan serif.
- **Type Scale**
  - `Display / H1`: `28px` (weight 700, line-height 1.2, letter-spacing -0.01em)
  - `Heading / H2`: `22px` (weight 700, line-height 1.25)
  - `Subheading / H3`: `18px` (weight 600, line-height 1.3)
  - `Body Regular`: `15px` (weight 400, line-height 1.45)
  - `Body Medium`: `15px` (weight 600, line-height 1.45)
  - `Button Label`: `15px` (weight 600)
  - `Caption / Small`: `12px` (weight 500, line-height 1.35)

Judul memakai huruf besar di awal kalimat, bukan ALL CAPS. Satu elemen bold per layar, sisanya regular/medium. Ukuran teks bisa dinaikkan lewat preferensi (scale 0.9 / 1.0 / 1.15) tanpa mengubah proporsi skala ini.

## 4. Spacing and Layout Architecture

- **Base Grid Unit**: 4px; skala 4 / 8 / 12 / 16 / 20 / 24 / 32 / 48.
  - `space-xs`: 4px
  - `space-sm`: 8px
  - `space-md`: 12px
  - `space-lg`: 16px
  - `space-xl`: 20px
  - `space-2xl`: 24px
  - `space-3xl`: 32px
- **Container & Grid Rules**: satu kolom; padding horizontal `20–24px`; jarak antar baris daftar `12px`; jarak antar grup besar `24–32px`.
- **Safe Area**: hormati status bar & home indicator; konten tidak menempel ke tepi atas/bawah.
- **Section Spacing**: `24px` antar blok besar, `16px` antara judul dan isi.

## 5. Shape, Elevation, and Borders

- **Border Radii**
  - Small (chip, gelembung, ubin opsi): `8–12px`
  - Medium (kartu): `16–20px`
  - Large (panel bawah, modal): `20–24px`
  - Pill (baris daftar, tombol, avatar, indikator): `9999px`
- **Borders**: `1px solid color-border` pada permukaan raised di tema terang; tema gelap boleh tanpa border karena beda isi cukup.
- **Shadows / Elevation**
  - Terang — Flat: `none`; Raised: `0 8px 20px rgba(0,0,0,0.08)`; Floating: `0 12px 28px rgba(0,0,0,0.12)`.
  - Gelap — Flat: `none`; Raised: `0 8px 20px rgba(0,0,0,0.25)`; Floating: `0 12px 28px rgba(0,0,0,0.35)`.
- Ilustrasi berupa goresan garis tipis (~1,5px) dengan warna gelap di atas pastel; hindari efek blur/gradien berat.

## 6. Generic Component Specifications

### Buttons
- **Primary**: Background `color-primary`, teks `color-text-on-primary`, tinggi `52px`, lebar penuh, radius `9999px`, label `Button Label`.
- **Pressed**: `color-primary-pressed`.
- **Disabled**: Background `color-primary-disabled`, teks `color-text-muted`.
- **Secondary / Outline**: Background transparan, border `1px solid color-border`, teks `color-text-primary`.
- **Icon Button**: Lingkaran `40px`, background `color-surface-raised`, ikon `20px` stroke `1.5–2px`, warna `color-text-primary`.

### Progress & Status Indicators
- **Track**: garis `2px`, segmen selesai `color-text-primary`, segmen tersisa `color-border`, radius penuh.
- **Counter**: angka `Caption` + ikon kecil `16px`, warna `color-text-primary`, berdampingan dengan track.

### Form Controls
- **Text Input / Select Trigger**: tinggi `48px`, background `color-surface-raised`, border `1px solid color-border` (tema terang), radius `12px`, padding `12px 16px`, teks `color-text-primary`, placeholder `color-text-muted`.
- **Selection Row**: tinggi `52px`, radius `9999px`, leading ikon/avatar bundar `28px`, label `Body Medium`; state terpilih memakai `color-primary` + `color-text-on-primary`.
- **Option Tile**: radius `12px`, tinggi `56px`, background `color-surface-raised`, label terpusat; state terpilih `color-primary`.
- **Focus State**: outline `2px solid color-primary`, offset `2px`; fokus harus selalu terlihat.

### Cards & Surface Containers
- **Standard Card**: background `color-surface-raised`, radius `16px`, padding `16–20px`, gap internal `12px`.
- **Accent Card**: background salah satu `color-pastel-*`, radius `20px`, padding `16–20px`, teks `color-text-on-pastel`, ilustrasi di kanan, bayangan `raised`.
- **Stacked Cards**: kartu-kartu pastel bertumpuk dengan rotasi kecil (~±3°) dan offset vertikal ~8px; tumpukan tidak boleh menghilangkan area sentuh tombol.
- **Bubble Panel**: background pastel, radius `16px`; gelembung internal `color-surface-inverse`, radius `12px`, avatar bundar `24px`.

### Navigation & Layout Shells
- **Top Bar**: tinggi `56px`, background `color-bg-base`, tombol kembali di kiri, kontrol opsional di kanan, tanpa border bawah.
- **Bottom Bar**: melayang, margin horizontal & bawah `16px`, tinggi `64px`, radius `24px`, background `color-surface-subtle`, bayangan `floating`; **3 item** tetap, urutan `kiri · tengah · kanan`. Item tengah diposisikan sebagai item navigasi biasa (bukan tombol melayang besar) agar tetap minimalis.
- **Active Nav Item**: lingkaran `44px` ber-background `color-primary`; item nonaktif ikon `color-text-muted`.

### Profile / Preferences Shell
- **Aplikasi 2026-12-14 (menggantikan pola lama yang bertentangan):** header terpusat `Profil` dengan dua tombol sirkular `40px` fungsional (edit nama, pengaturan tema); baris identitas avatar + nama + caption; satu kartu ringkasan frosted `profile-summary` dengan badge status; grup `INFORMASI PROFIL`, `PENGATURAN`, `DATA`; setiap preferensi adalah baris melingkar `56px` dengan ikon leading, label + nilai, chevron trailing. Tidak ada `Divider` di dalam grup — jarak antar baris `AppSpace.sm`. Blur hanya pada kartu ringkasan dan nav, bukan setiap baris.
- **Header**: avatar bundar `72px` (warna solid atau inisial), nama `H3`, caption di bawahnya; padding atas mengikuti safe area.
- **Preference Group**: judul grup `Caption` uppercase dengan letter-spacing `0.04em`, jarak antar grup `24px`.
- **Preference Row**: tinggi `56px`, background `color-surface-raised`, radius `12px`, label `Body Regular` di kiri, kontrol di kanan (toggle `44×28px`, select Chevron `20px`, atau slider).
- **Toggle**: off track `color-border`, on track `color-primary`, knob `color-surface-inverse`, radius penuh.
- **Select Row**: nilai terpilih ditampilkan `color-text-muted`, Chevron `color-text-muted`.
- **Destructive / Reset Row**: teks `color-status-danger` bila diperlukan; selalu minta konfirmasi sebelum aksi.

### Badges & Iconography
- **Badges / Pills**: padding `4px 10px`, font `12px`/weight 500, radius `9999px`; gunakan token status bila tersedia.
- **Icons**: stroke `1.5–2px`, ukuran `16px` (inline), `20px` (kontrol), `24px` (navigasi); warna mengikuti token teks.

## 7. AI Agent Guardrails (Rules for Consistency)

- **Feature-Agnostic Application**: Terapkan token & komponen ini ke layar apa pun tanpa membawa teks, judul, atau fungsi dari referensi visual.
- **Theme Switching**: Semua warna harus lewat token; beralih tema = ganti set token, bukan overwrite warna per widget. Pastel & `color-primary` identik di kedua tema.
- **Token Enforcement**: Selalu pakai token semantik (`color-primary`, `space-lg`, dll.), bukan hex/piksel acak. Mapping Flutter: `AppColors.primary`, `AppSpace.lg`, `AppRadius.pill`, `AppText.body`.
- **Spatial Consistency**: Semua jarak kelipatan 4px; padding layar 20/24px; jarak baris 12px.
- **Radius Harmony**: Anak elemen tidak boleh lebih membulat dari induknya kecuali pill/avatar; satu gaya radius per grup.
- **Hierarchy**: Satu aksi primer per layar (lime). Permukaan raised hanya untuk elemen interaktif, bukan untuk seluruh latar.
- **Canvas Rule**: `color-reference-canvas` dan coretan bintang **tidak boleh** muncul di aplikasi — itu latar mockup.
- **Accessibility**: Kontras teks ≥ 4,5:1 di kedua tema; state fokus terlihat; area sentuh minimal `44×44px`; teks tidak lebih kecil dari `12px`.
- **Aset Ilustrasi**: Bila dibutuhkan, pakai goresan garis sederhana berwarna gelap di atas pastel — bukan foto atau render 3D.
