# GDD GATE 1: CHITIN CROWN — BANGUN KERAJAAN SERANGGA

> **Status Dokumen:** GDD Gate 1 Final (Basis: Konsep Rombak — Bangun Kerajaan Serangga)  
> **Siap Audit:** Muse (Bug Hunter) & Persetujuan Implementasi Alex (Game Director)  
> **Peringatan Keras:** Dokumen ini **HANYA** untuk Prototype Gate 1. Tidak ada implementasi kode, tidak ada perluasan ke run penuh 15 ronde, dan tidak ada kerajaan lain sebelum Gate 1 lulus uji di **Infinix HOT 50** serta mendapat izin eksplisit Alex.

---

## 1. Grid `3×3` Wilayah Pemain, Menetap & Tumpuk Level

- **Ukuran Grid Wilayah Pemain:** **3 Kolom (A, B, C) × 3 Baris (1, 2, 3)** = **9 Petak**.
  - Baris `3` = garis terdepan menghadap Medan Tengah/Rival; Baris `1` = garis paling belakang.
  - Pada Gate 1, seluruh **9 petak terbuka** sejak Ronde 1.
- **Batas Per Petak:** Maksimal **1 Plot Koloni** (`Bangunan` ATAU `Pasukan/Sarang`).
- **Menetap Antar-Ronde:** Seluruh plot yang ditaruh di grid `3×3` **tetap menetap antar-ronde** hingga akhir Mini-Run (kecuali diganti lewat *Kompos & Ganti*).
- **Tumpuk Kartu Sama Naik Level (`Lv.1 -> Lv.2`):**
  - Menaruh kartu dengan **ID yang sama persis** ke atas plot yang sudah ada menaikkan level plot menjadi **Lv.2** (maksimal Lv.2 di Gate 1).
  - Menaruh kartu sama ke plot yang sudah **Lv.2** ditolak oleh UI.
- **Aturan Petak Penuh & Kompos/Ganti Petak:**
  - Jika seluruh 9 petak terisi dan pemain ingin menaruh kartu plot baru (bukan tumpuk Lv.2), pemain dapat men-drag kartu ke petak lama untuk memicu **Kompos & Ganti** (konfirmasi 1-tap). Plot lama dihapus permanen dari wilayah dan diganti plot baru **Lv.1** sesuai biaya Nektar kartu baru.

---

## 2. Siklus Kartu, Nektar & Kocok Ulang (Gate 1)

1. **Deck Awal Semut (*Formica Ignis*):** **12 Kartu** (terdiri dari 8 jenis kartu Semut; 4 kartu punya salinan kembar agar mekanik tumpuk Lv.2 dapat diuji).
2. **Nektar:** Setiap ronde dimulai dengan **3 Nektar** penuh. Sisa Nektar yang tidak terpakai **hangus** saat `TEMPUR` ditekan.
3. **Tarik Kartu & Sisa Tangan:**
   - Tiap ronde tarik **4 kartu** dari *Draw Pile*.
   - Saat `TEMPUR` ditekan, kartu sisa di tangan masuk ke *Discard Pile*.
   - Jika *Draw Pile* habis saat menarik, seluruh *Discard Pile* langsung dikocok ulang secara deterministik menggunakan **Run Seed (`SEED: #XXXXXX`)**.
4. **Kartu Menetap vs Kartu Dekrit:**
   - Kartu `Bangunan` / `Pasukan-Sarang` yang ditaruh atau ditumpuk di wilayah **keluar dari siklus deck** dan menetap di papan (merampingkan deck secara alami).
   - Kartu `Dekrit/Perintah` (*Jejak Feromon*) masuk ke *Discard Pile* setelah dipakai.
   - *(Jika total Draw + Discard < 4 kartu di ronde akhir, pemain menarik seluruh kartu tersisa tanpa error.)*
5. **Kartu Curian Masuk Deck:**
   - Setiap menang Ronde 1, 2, 3, dan 4, pemain memilih **1 dari 3 Kartu Curian (*Arachnid & Mantis*)** yang langsung masuk ke *Discard Pile* untuk berputar di ronde berikutnya.

---

## 3. Daftar Kartu Inti Gate 1 Persis (8 Semut + 4 Curian)

### A. 8 Jenis Kartu Semut (*Formica Ignis* — Total 12 Kartu Awal)

| No | Nama Kartu | Jml | Tipe | Biaya | HP Plot | Pasukan & Stat (`HP/ATK/Speed`) | Perilaku Biologis & Efek `Lv.2` |
| :-: | :--- | :-: | :--- | :-: | :-: | :--- | :--- |
| 1 | **Sarang Semut Pekerja** | 2 | Pasukan-Sarang | 1 | 8 | **2 Pekerja** (`4/1/Normal`) | Pekerja menggotong `Bangkai` (maks 1×/ronde/pekerja) ke wilayah; jika ada *Kamar Telur*, tetaskan 1 *Larva Tentara* (`3/1/Cepat`). **Lv.2:** HP Plot `12`, **3 Pekerja** (`5/2`). |
| 2 | **Sarang Semut Tentara** | 2 | Pasukan-Sarang | 1 | 10 | **2 Tentara** (`6/2/Normal`) | Petarung lajur jarak 1. **Lv.2:** HP Plot `14`, **3 Tentara** (`8/3`). |
| 3 | **Kamar Telur Ratu** | 2 | Bangunan | 2 | 12 | — | Setiap ada `Bangkai` digotong masuk ATAU sekutu mati di petak tetangga ortogonal, tetaskan 1 *Larva Tentara* (`3/1/Cepat`) di lajurnya (maks 2/ronde). **Lv.2:** HP Plot `16`, tetaskan *Semut Tentara* (`6/2`), maks 3/ronde. |
| 4 | **Terowongan Feromon** | 1 | Bangunan | 1 | 10 | — | Pasukan dari petak tetangga ortogonal mendapat `+1 ATK`. **Lv.2:** HP Plot `14`, beri `+2 ATK` & `Speed +1 tingkat`. |
| 5 | **Pos Semut Pintu** | 1 | Pasukan-Tank | 2 | 16 | **1 Semut Pintu** (`14/1/Lambat`) | Menjaga garis depan kolomnya, kebal dorong. **Lv.2:** HP Plot `22`, Semut Pintu (`20/2`, `Armor 1`). |
| 6 | **Sarang Semut Peledak** | 1 | Pasukan-Sarang | 2 | 8 | **1 Peledak** (`5/2/Cepat`) | Saat mati: ledakan `4 damage` ke petak depan & kiri-kanan + **menghancurkan Jaring**. **Lv.2:** HP Plot `12`, **2 Peledak**. |
| 7 | **Barikade Ranting** | 1 | Bangunan | 1 | 14 | — | Struktur pelindung lajur di wilayah. **Lv.2:** HP Plot `22`, memantulkan `1 damage` tiap diserang. |
| 8 | **Jejak Feromon** | 2 | Dekrit | 1 | — | — | Pilih 1 baris atau 1 kolom wilayah: seluruh pasukan dari baris/kolom tersebut mendapat `+2 ATK` pada ronde ini. |

### B. 4 Jenis Kartu Curian (*Arachnid & Mantis* — Pool Rampasan)

| No | Nama Kartu | Tipe | Biaya | HP Plot | Pasukan & Stat (`HP/ATK/Speed`) | Perilaku Biologis & Efek `Lv.2` |
| :-: | :--- | :--- | :-: | :-: | :--- | :--- |
| 1 | **Kelenjar Jaring** | Bangunan | 1 | 10 | — | Awal tempur menebarkan `Jaring` di petak Medan Tengah terdepan kolomnya (menjerat unit pertama 2 detik, termasuk `Terbang`). **Lv.2:** HP Plot `14`, tebar Jaring di kolomnya + 1 kolom kanan/kiri. |
| 2 | **Altar Belalang Pengantin** | Pasukan-Kanibal | 2 | 12 | **1 Belalang** (`9/3/Normal`) | `Kanibal`: tepat saat `TEMPUR`, memakan 1 pasukan dari petak tetangga ortogonal (`Depan > Kiri > Kanan > Belakang`) berbiaya plot `1` dan menyerap `+HP` & `+ATK` unit tersebut. **Lv.2:** HP Plot `16`, serap `1,5× HP/ATK`. |
| 3 | **Sarang Pelompat** | Pasukan-Sarang | 2 | 8 | **2 Pelompat** (`5/3/Cepat`) | Melompati baris depan musuh langsung menuju unit/plot paling belakang di lajurnya. **Lv.2:** HP Plot `12`, **3 Pelompat** (`6/4`). |
| 4 | **Kantung Telur Penenun** | Pasukan-Sarang | 1 | 8 | **1 Penenun** (`6/1/Normal`) | Menaruh `1 Jaring` di petak tempat ia pertama kali bertemu musuh. **Lv.2:** HP Plot `12`, **2 Penenun**. |

---

## 4. Formasi Wilayah Rival Eksak (5 Ronde Mini-Run) & Kondisi Menang/Kalah

- **Nyawa Koloni Pemain:** **3 Nyawa Ratu** (`-1` tiap kalah ronde; `0` = Kalah Mini-Run).
- **Wilayah Rival (`3×3` — Kolom A–C, Baris 4–6; Baris 4 paling depan):**
  - **Ronde 1 ("Pos Penjaga Pinggir"):** `Kantung Telur Penenun Lv.1` di `(B,4)` | `Sarang Laba-Laba Kecil* Lv.1` di `(A,4)` *(2 Laba-Laba Kecil `4/2/Cepat`, HP Plot `8`)*.
  - **Ronde 2 ("Jebakan Benang"):** `Kelenjar Jaring Lv.1` di `(B,5)` | `Kantung Telur Penenun Lv.1` di `(A,4)` & `(C,4)`.
  - **Ronde 3 ("Serbuan Pelompat"):** `Barikade Sutra* Lv.1` (`HP Plot 12`) di `(B,4)` | `Sarang Pelompat Lv.1` di `(A,5)` & `(C,5)`.
  - **Ronde 4 ("Ekspansi Sindikat"):** `Kelenjar Jaring Lv.1` di `(A,4)` & `(C,4)` | `Altar Belalang Lv.1` di `(B,5)` | `Sarang Laba-Laba Kecil Lv.1` di `(B,4)` *(umpan Kanibal!)*.
  - **Ronde 5 — MINI-BOSS ("Perjamuan Matriarch Belalang"):** `Altar Belalang Lv.2` di `(B,5)` | `Sarang Laba-Laba Kecil Lv.2` di `(A,4)` & `(B,4)` *(umpan Kanibal!)* | `Kelenjar Jaring Lv.1` di `(C,4)` | `Sarang Pelompat Lv.1` di `(A,5)` & `(C,5)`.
- **Menang / Kalah Ronde:**
  - **Menang Ronde:** Seluruh unit & plot Rival hancur lebih dulu, **ATAU** saat batas waktu **30 detik (`1×`)** habis, persentase sisa total HP Plot Pemain **>** persentase sisa total HP Plot Rival.
  - **Kalah Ronde:** Seluruh unit & plot Pemain hancur lebih dulu, **ATAU** waktu habis dengan persentase sisa HP Plot Pemain **≤** Rival (`-1 Nyawa Ratu`).
  - **Menang Mini-Run:** Menang Ronde 5 dengan sisa Nyawa ≥ 1.

---

## 5. Aturan Pertempuran Otomatis dari Wilayah Kerajaan (Deterministik)

- **Papan Tempur Gabungan:** **3 Kolom (A–C) × 8 Baris** = `3 Baris Wilayah Pemain (1–3)` + `2 Baris Medan Netral (M1–M2)` + `3 Baris Wilayah Rival (4–6)`.
- **Urutan Pra-Tempur (Saat `TEMPUR` Ditekan):**
  1. Aktifkan Dekrit (*Jejak Feromon*) & Efek Bangunan pasif (*Terowongan Feromon*, *Kelenjar Jaring*).
  2. Eksekusi `Kanibal` (*Altar Belalang*): cek tetangga ortogonal (`Depan > Kiri > Kanan > Belakang`) untuk memakan pasukan biaya `1`.
  3. Pasukan keluar dari plot masing-masing ke petak awal lajurnya (jika 1 plot mengeluarkan >1 pasukan, pasukan kedua antre 1 petak di belakang/samping atau menunggu 1 tick di plot asal).
- **Tick Deterministik (`0,5 dtk` pada `1×`, `0,25 dtk` pada `2×`):**
  - `Cepat`: tiap **2 tick (1,0 dtk)** | `Normal`: tiap **3 tick (1,5 dtk)** | `Lambat`: tiap **4 tick (2,0 dtk)**.
  - Tie-breaker: baris terdepan dulu, lalu Kolom `A -> C`.
- **Gerak, Target & Penghancuran Bangunan:**
  - Pasukan maju di lajur kolomnya melewati `M1–M2` menuju Wilayah Rival (`4–6`).
  - Jika bertemu pasukan musuh -> bertarung. Jika lajur pasukan musuh kosong -> pasukan maju ke Wilayah Rival dan **menyerang Plot Bangunan/Sarang Rival**.
  - Plot yang mencapai `0 HP` **hancur untuk ronde tersebut** (berhenti menetaskan/memberi buff).
- **Pemulihan Wilayah Pasca-Ronde:**
  - Setelah ronde selesai, seluruh plot wilayah Pemain yang hancur saat pertempuran **otomatis dipulihkan/dibangun ulang untuk ronde berikutnya** (mencegah *soft-lock* permanen selama masih punya Nyawa Ratu).
- **Ringkasan Sebab-Akibat:** Pasca-ronde tampil **3 poin ringkas** (misal *"Altar Belalang memakan Pekerja (+4/+1)"*, *"Pelompat melompati Barikade dan menghancurkan Kamar Telur"*).

---

## 6. Sinergi Antar-Petak & Peringatan Pra-Tempur

- **Visual Koneksi Sinergi:** Saat men-drag/tap plot di `3×3`, petak tetangga ortogonal yang menerima/memberi efek (*Terowongan Feromon*, *Kamar Telur*) menyala dengan **garis hijau/emas**.
- **Peringatan Kanibal Wajib:** Jika ada unit `Kanibal` (*Altar Belalang* Pemain atau Rival) yang siap memakan sekutu di petak sebelah, muncul **ikon rahang + garis putus-putus merah berkedip** sebelum tombol `TEMPUR` ditekan.

---

## 7. Layar Portrait Infinix HOT 50 (Kontrol Satu Jempol)

- **Orientasi:** **Portrait (9:16)**, 100% Offline, memakai **Run Seed (`SEED: #XXXXXX`)** yang terlihat di pojok atas.
- **Tata Letak:**
  - **35% Atas:** Wilayah Rival (`3×3`) + strip Medan Tengah (`3×2`) yang melebar mulus saat `TEMPUR`.
  - **40% Tengah:** Wilayah Pemain (`3×3`) dengan petak besar (~95dp) akurat untuk jempol.
  - **25% Bawah:** 4 Kartu Tangan + Nektar (`3/3`) + Nyawa (`3❤`) + tombol `TEMPUR` di kanan bawah.
- **Visual & Audio:** *Crisp Chunky Pixel Art* (32×32 / 48×48 px, *nearest-neighbor*, outline `#1A141E`), palet warna kontras, *Bug Foley* secukupnya (ketukan kitin, jaring, kunyahan kanibal), target **≥55–60 FPS stabil**.

---

## 8. Syarat Lulus/Gagal Gate 1 & Bukti HP Wajib

- **LULUS jika:** (1) Sensasi bangun wilayah menetap + tumpuk Lv.2 + curi kartu lawan menciptakan kombo seru dalam 5 ronde (~5 menit), (2) Grid `3×3` + Wilayah Rival + 4 kartu muat bersih di Portrait Infinix HOT 50 tanpa salah sentuh atau teks kekecilan, (3) Sebab menang/kalah & peringatan Kanibal terbaca jelas, (4) Stabil ≥55–60 FPS.
- **GAGAL jika:** Layar Portrait terasa terlalu sesak, pemain bingung membedakan bangunan vs pasukan, atau hasil tempur terasa acak.
- **Bukti HP Wajib:** Video *screen recording* 1 mini-run 5 ronde penuh di Infinix HOT 50 (tampil `SEED`, FPS counter, sentuhan jempol) + screenshot wilayah campuran hasil curian & ringkasan sebab-akibat.

---

## 9. Larangan Keras Gate 1

1. **DILARANG** membuat kerajaan lain (*Coleoptera*, *Luminis*) dapat dimainkan.
2. **DILARANG** mengimplementasikan Run Penuh 15 ronde, peta 3 Babak, atau petak terkunci `4×4`.
3. **DILARANG** membuat Toko lengkap, Amber, Relik, Progresi Meta, Monetisasi, Multiplayer, atau fitur apa pun di luar Konsep Rombak.
