# PAKET SERAH TERIMA AUDIT GATE 1: CHITIN CROWN

> **Versi Aplikasi:** `0.1.0+1` (Prototype Gate 1 — Bangun Kerajaan Serangga)  
> **Seed Pengujian Deterministik:** `SEED: #482910`  
> **APK Release:** `/home/antigravity/kerajaan-serangga/chitin_crown/build/app/outputs/flutter-apk/app-release.apk`  
> **Ukuran & SHA-256 APK:** `43 MB` (`44.9 MB` Flutter report) | `3ad874c1d8404286e4900fb4405c4499aab54b53e330501e`

---

## 1. Status Terpisah (Jujur & Terverifikasi)

| Tahap | Status | Keterangan |
| :--- | :---: | :--- |
| **Implementasi Gate 1** | **SELESAI** | Seluruh modul GDD Gate 1 + 5 koreksi wajib sudah diimplementasikan. |
| **Pengujian Teknis (Simulasi & Build)** | **LULUS** | `5/5` test (`flutter test`) lulus dan `app-release.apk` berhasil dibangun. |
| **Pengujian HP Fisik (Infinix HOT 50)** | **BELUM DIUJI** | Menunggu audit Bug Hunter (Muse) *clean minimum* sebelum diuji langsung oleh Alex di Infinix HOT 50 (tidak mengklaim seru atau lulus HP). |
| **Penilaian Alex & Audit Muse** | **MENUNGGU** | Berhenti di Gate 1; tidak ada kode lanjutan yang dibuat. |

---

## 2. Penguncian 5 Koreksi Wajib

1. **Log Tiap Ronde (`RoundAuditLog`):** Tersedia di mesin simulasi dan dapat dibuka/disalin kapan saja lewat tombol **`Log`** di header kanan atas layar. Mencatat plot pemain/rival, level, kartu curian terambil/terpasang, sisa HP plot, kondisi menang (`Hancur Total` atau `Persentase HP Waktu Habis`), dan sisa Nyawa Koloni.
2. **Aturan Pemulihan Plot Gate 1:** Ditampilkan eksplisit di layar pasca-ronde dan di dalam log (*"Aturan Prototype Gate 1: Plot wilayahmu yang hancur otomatis dipulihkan untuk ronde berikutnya."*) agar tidak terasa sebagai bug.
3. **Kunci Kanibal:** `Altar Belalang Pengantin` memakan **1 pasukan pertama** dari plot tetangga ortogonal (`Depan > Kiri > Kanan > Belakang`) berbiaya `1`. Pasukan sisa dari plot tetangga itu tetap maju bertempur, dan plot tetangga tetap utuh di wilayah. Peringatan kanibal menampilkan koordinat plot, nama unit yang dimakan, bonus `+HP/+ATK`, dan sisa pasukan plot asal sebelum `TEMPUR`.
4. **Kunci Antrean Pasukan Kedua (`SpawnQueueEntry`):** Satu aturan pasti—Pasukan #1 muncul di petak plot asalnya pada Tick 0; Pasukan #2/#3 masuk antrean plot asal dan otomatis muncul di petak plot asal segera setelah petak tersebut kosong (setelah Pasukan #1 maju) selama plot asal masih hidup.
5. **Penanda Niat Rival Pra-Tempur:** Menampilkan badge **`LMP`** (Pelompat), **`JRG`** (Jaring), **`KNB`** (Kanibal), serta strip peringatan teks target yang terancam sebelum `TEMPUR` ditekan.

---

## 3. Hasil Test Deterministik (`flutter test`)

Perintah: `flutter test` — **5/5 LULUS**:
1. `gate1_deterministic_test.dart #1`: Simulasi pertempuran deterministik menghasilkan tick, pemenang, kondisi menang, highlights, dan sisa HP plot 100% identik pada seed & formasi yang sama.
2. `gate1_deterministic_test.dart #2`: Aturan Kanibal memakan 1 unit dari plot tetangga (`(1,2)`), menyisakan 1 Pekerja pada plot asal, memberi `+4 HP / +1 ATK` ke Belalang, dan membiarkan plot asal utuh.
3. `gate1_deterministic_test.dart #3`: Antrean spawn deterministik memunculkan Tentara #1 di `(0,2)`, lalu Tentara #2 otomatis muncul di `(0,2)` pada Tick 4 tepat setelah Tentara #1 maju ke `(0,3)`.
4. `gate1_deterministic_test.dart #4`: Simulasi lengkap Mini-Run 5 ronde pada `SEED: #482910` menghasilkan 5 `RoundAuditLog` lengkap.
5. `widget_test.dart`: Smoke test UI `ChitinCrownApp` merender layar Portrait Gate 1 (`CHITIN CROWN` & tombol `TEMPUR`).

---

## 4. Log Lengkap Mini-Run 5 Ronde (`SEED: #482910`)

```text
=== RONDE 1: Pos Penjaga Pinggir ===
Hasil: MENANG (Persentase HP Waktu Habis) | Nyawa Koloni: 3
HP Plot Pemain: 14/22 | HP Plot Rival: 0/16
Plot Pemain: Sarang Tentara Lv.2 (A,3) (14/14), Sarang Pekerja Lv.1 (B,3) (0/8)
Plot Rival: Sarang Laba Kecil Lv.1 (A,6) (0/8), Kantung Penenun Lv.1 (B,6) (0/8)
Aturan Prototype Gate 1: Plot pemain yang hancur otomatis dipulihkan untuk ronde berikutnya.
 - Sarang Laba Kecil Rival di (A,6) hancur!
 - Kantung Penenun Rival di (B,6) hancur!
 - Sarang Pekerja Pemain di (B,3) hancur!

=== RONDE 2: Jebakan Benang ===
Hasil: MENANG (Persentase HP Waktu Habis) | Nyawa Koloni: 3
HP Plot Pemain: 21/36 | HP Plot Rival: 0/26
Plot Pemain: Sarang Tentara Lv.2 (A,3) (13/14), Sarang Pekerja Lv.1 (B,3) (8/8), Barikade Ranting Lv.1 (C,3) (0/14)
Plot Rival: Kantung Penenun Lv.1 (A,6) (0/8), Kantung Penenun Lv.1 (C,6) (0/8), Kelenjar Jaring Lv.1 (B,7) (0/10)
Aturan Prototype Gate 1: Plot pemain yang hancur otomatis dipulihkan untuk ronde berikutnya.
 - Kantung Penenun Rival di (A,6) hancur!
 - Kelenjar Jaring Rival di (B,7) hancur!
 - Kantung Penenun Rival di (C,6) hancur!
 - Barikade Ranting Pemain di (C,3) hancur!

=== RONDE 3: Serbuan Pelompat ===
Hasil: KALAH (Persentase HP Waktu Habis) | Nyawa Koloni: 2
HP Plot Pemain: 0/48 | HP Plot Rival: 0/28
Plot Pemain: Sarang Tentara Lv.2 (A,3) (0/14), Sarang Pekerja Lv.1 (B,3) (0/8), Barikade Ranting Lv.1 (C,3) (0/14), Kamar Telur Lv.1 (A,2) (0/12)
Plot Rival: Barikade Sutra Lv.1 (B,6) (0/12), Sarang Pelompat Lv.1 (A,7) (0/8), Sarang Pelompat Lv.1 (C,7) (0/8)
Aturan Prototype Gate 1: Plot pemain yang hancur otomatis dipulihkan untuk ronde berikutnya.
 - Barikade Ranting Pemain di (C,3) hancur!
 - Barikade Sutra Rival di (B,6) hancur!
 - Sarang Pelompat Rival di (A,7) hancur!
 - Sarang Tentara Pemain di (A,3) hancur!
 - Sarang Pelompat Rival di (C,7) hancur!

=== RONDE 4: Ekspansi Sindikat ===
Hasil: MENANG (Persentase HP Waktu Habis) | Nyawa Koloni: 2
HP Plot Pemain: 22/66 | HP Plot Rival: 6/40
Plot Pemain: Sarang Tentara Lv.2 (A,3) (0/14), Sarang Pekerja Lv.1 (B,3) (0/8), Barikade Ranting Lv.1 (C,3) (0/14), Kamar Telur Lv.1 (A,2) (12/12), Kantung Penenun Lv.1 (B,2) (0/8), Terowongan Feromon Lv.1 (C,2) (10/10)
Plot Rival: Kelenjar Jaring Lv.1 (A,6) (0/10), Sarang Laba Kecil Lv.1 (B,6) (0/8), Kelenjar Jaring Lv.1 (C,6) (0/10), Altar Belalang Lv.1 (B,7) (6/12)
Kanibal: Rival Altar Belalang di (B,7) memakan 1 Laba Kecil dari (B,6) (+4 HP, +2 ATK; sisa pasukan plot asal: 1).
Aturan Prototype Gate 1: Plot pemain yang hancur otomatis dipulihkan untuk ronde berikutnya.
 - Rival Altar Belalang di (B,7) memakan 1 Laba Kecil dari (B,6) (+4 HP, +2 ATK; sisa pasukan plot asal: 1).
 - Kelenjar Jaring Rival di (A,6) hancur!
 - Sarang Pekerja Pemain di (B,3) hancur!
 - Kantung Penenun Pemain di (B,2) hancur!
 - Sarang Laba Kecil Rival di (B,6) hancur!

=== RONDE 5: Perjamuan Matriarch Belalang (Mini-Boss) ===
Hasil: KALAH (Persentase HP Waktu Habis) | Nyawa Koloni: 1
HP Plot Pemain: 0/86 | HP Plot Rival: 46/66
Plot Pemain: Sarang Tentara Lv.2 (A,3) (0/14), Sarang Pekerja Lv.2 (B,3) (0/12), Barikade Ranting Lv.1 (C,3) (0/14), Kamar Telur Lv.1 (A,2) (0/12), Kantung Penenun Lv.1 (B,2) (0/8), Terowongan Feromon Lv.1 (C,2) (0/10), Pos Semut Pintu Lv.1 (A,1) (0/16)
Plot Rival: Sarang Laba Kecil Lv.2 (A,6) (0/12), Sarang Laba Kecil Lv.2 (B,6) (12/12), Kelenjar Jaring Lv.1 (C,6) (10/10), Sarang Pelompat Lv.1 (A,7) (0/8), Altar Belalang Lv.2 (B,7) (16/16), Sarang Pelompat Lv.1 (C,7) (8/8)
Kanibal: Rival Altar Belalang di (B,7) memakan 1 Laba Kecil Lv2 dari (B,6) (+6 HP, +3 ATK; sisa pasukan plot asal: 2).
 - Rival Altar Belalang di (B,7) memakan 1 Laba Kecil Lv2 dari (B,6) (+6 HP, +3 ATK; sisa pasukan plot asal: 2).
 - Terowongan Feromon Pemain di (C,2) hancur!
 - Barikade Ranting Pemain di (C,3) hancur!
 - Pekerja menggotong bangkai -> Kamar Telur menetaskan Larva Tentara!
 - Pos Semut Pintu Pemain di (A,1) hancur!
```

---

## 5. Daftar File & Fitur Nyata

- `lib/main.dart`: Entrypoint aplikasi Portrait terkunci (`DeviceOrientation.portraitUp`).
- `lib/models/cards.dart`: Katalog eksak 8 jenis kartu Semut (`12` kartu awal) + 4 kartu curian *Arachnid/Mantis* + 2 plot khusus Rival.
- `lib/models/battle_models.dart`: Model Grid `3×8`, `PlotInstance`, `UnitInstance`, `SpawnQueueEntry`, `CannibalWarning`, `RivalIntentMarker`, `RoundAuditLog`.
- `lib/engine/seed_rng.dart`: PRNG deterministik 32-bit (Mulberry32).
- `lib/engine/rival_formations.dart`: Formasi eksak Rival 5 Ronde (termasuk Mini-Boss Ronde 5).
- `lib/engine/battle_sim.dart`: Mesin tempur deterministik (`0.5s` tick), `SpawnQueue` pasti, Kanibal terkunci, Jaring, Pelompat, Peledak, Gotong Bangkai + Kamar Telur, dan analisis pra-tempur.
- `lib/engine/game_state.dart`: Siklus Mini-Run 5 Ronde, Nektar `3/3`, tumpuk `Lv.2`, Kompos & Ganti saat `9/9` penuh, curi 1 dari 3 kartu Rival, dan pencatatan `RoundAuditLog`.
- `lib/engine/sfx.dart`: Umpan balik taktil Android (`SystemSound` + `HapticFeedback`).
- `lib/ui/game_screen.dart`: UI Portrait satu jempol (Rival `3×3`, peringatan Kanibal/Niat, Pemain `3×3`, kartu tangan, arena tempur `3×8`, ringkasan sebab-akibat, layar curi kartu, dan modal Log Audit).
- `assets/sprites/*.png`: 25 sprite pixel-art `32×32 px` *nearest-neighbor* dengan outline `#1A141E`.
- `test/gate1_deterministic_test.dart` & `test/widget_test.dart`: 5 test otomatis.

---

## 6. Hal yang Belum Selesai / Sengaja Dibatasi Sesuai Gate 1

1. **Uji Perangkat Fisik Infinix HOT 50:** Belum dilakukan (menunggu audit Muse terlebih dahulu, lalu diuji Alex beserta perekaman layar).
2. **Audio Foley WAV Khusus:** Saat ini memakai `SystemSound` + `HapticFeedback` bawaan Android; efek suara WAV khusus serangga belum ditambahkan di Gate 1.
3. **Fitur di Luar Gate 1 (Dilarang & Tidak Dibuat):** Kerajaan lain (*Coleoptera*, *Luminis*), Run 15 ronde, Grid `4×4` terkunci, Toko lengkap/Amber/Relik, Progresi Meta, Monetisasi, dan Multiplayer.
