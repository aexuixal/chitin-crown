# KONSEP GAME: CHITIN CROWN (Takhta Kitin) — REVISI 2 (PASCA-DISKUSI AUDIT)

> **Status Dokumen:** Revisi 2 — Pasca-Diskusi Muse (Bug Hunter) | Siap Penilaian Alex & Audit Ulang Muse  
> **Catatan Penting:** Dokumen ini adalah **Konsep Revisi**, **BUKAN GDD Final** dan **BUKAN Spesifikasi Implementasi**. Tidak ada kode atau GDD final sebelum Alex menyetujui konsep ini.

---

## BAGIAN I: TANGGAPAN DESAINER ATAS VONIS & SARAN MUSE (BUG HUNTER)

| No | Celah & Saran Muse | Keputusan Desainer | Alasan & Penutup Celah |
| :-: | :--- | :--- | :--- |
| 1 | **Deck awal 10 kartu = semua kartu pasti keluar (deckbuilding tipis).**<br>*Saran:* Deck awal 12–14 kartu. | **SETUJU (12 Kartu)** | Dengan **12 kartu** (tarik 5 di G1 + 5 di G2), selalu ada **2 kartu yang tidak keluar**. Ini menciptakan ketegangan *draw*, membuat *Kompos* & *Feromon Panik* (tarik kartu) bermakna, tanpa membuat deck awal terlalu gemuk untuk mini-run 3 pertempuran. |
| 2 | **Gate 1 hanya Semut; janji pilih kerajaan belum terbukti.**<br>*Saran:* Hadiah kartu Simbiosis dari kerajaan musuh. | **SETUJU (Modifikasi)** | Menambah 2 kerajaan penuh di Gate 1 akan merusak fokus uji HP. Solusinya: di Pool Hadiah Pertempuran 1, pemain mendapat **1 Kartu Simbiosis dari *Arachnid & Mantis*** (*Belalang Muda* ber-tag `Kanibal` atau *Laba-Laba Penenun*) agar sensasi lintas-kerajaan langsung teruji di Gate 1. |
| 3 | **Lajur lurus kaku tanpa jarak jauh/petak khusus.**<br>*Saran:* Petak khusus + 1 unit jarak jauh/pindah lajur. | **SETUJU** | Ditambahkan **2 Petak Medan Alami** di Gate 1 (*Tetes Gula* dan *Semak Daun*) + **1 Unit Jarak 2** (*Semut Penyemprot Asam*) di Pool Hadiah agar pemain tidak sekadar adu tabrak lurus. |
| 4 | **Pasukan selamat antar-gelombang bisa snowball.**<br>*Saran:* Cegah snowball antar-gelombang. | **SETUJU** | Terapkan **Kelelahan Tempur (-2 HP, min sisa 1 HP)** pada seluruh unit non-struktur yang selamat dari G1 -> G2, tanpa pemulihan HP gratis. Pasukan sisa G1 tetap berguna (atau jadi umpan *Kanibal*), tapi tidak bisa menimbun HP penuh terus-menerus. |
| 5 | **Gotong bangkai jadi pabrik Semut Tentara gratis.**<br>*Saran:* Batasi per gelombang atau lemahkan hasil tetasan. | **SETUJU KEDUANYA** | Pekerja hanya bisa menggotong **maksimal 1× per gelombang**, dan hasil tetasannya diturunkan menjadi **Larva Tentara (`HP 3 / ATK 1`)**—cukup untuk tekanan jumlah atau umpan *Kanibal*, bukan pabrik tank gratis. |
| 6 | **Kanibal hanya terasa di musuh.**<br>*Saran:* Kartu kanibal sebagai hadiah langka pemain. | **SETUJU** | Dimasukkan langsung ke Pool Hadiah Gate 1 lewat kartu Simbiosis **Belalang Muda (`Kanibal`)** sehingga pemain merasakan sendiri dilema mengorbankan Pekerja/Larva miliknya sendiri. |
| 7 | **Deterministik penuh + niat terlihat membuat battle terpecahkan sebelum `TEMPUR`.** | **SETUJU SEBAGIAN** | Simulasi tetap **100% deterministik** (agar adil dan bebas bug), tetapi **formasi musuh Gelombang 2 disembunyikan saat G1** (pemain hanya melihat preview tipe ancaman G2, bukan petak pastinya). Jadi G1 bisa dihitung, namun G2 tetap menuntut adaptasi nyata. |
| 8 | **Run penuh 21–24 menit terlalu panjang.**<br>*Saran:* Target 15–18 menit pada kecepatan `1×`. | **SETUJU** | Jumlah node dipangkas menjadi **4 Node per Babak** (2 Pertempuran + 1 Non-Tempur + 1 Boss). Total run penuh 3 Babak turun menjadi **~16,2 menit pada `1×` Speed** (~12–13 menit pada `2×` Speed). |

---

## BAGIAN II: DOKUMEN KONSEP TERKUNCI (REVISI 2)

### 0. Platform & Layar
- **Orientasi:** **PORTRAIT (9:16)**, 100% Offline, Touch-First (Infinix HOT 50).
- **Zona Layar:** 45% Atas (Grid 4×6) | 15% Tengah (Nektar, Gelombang, HP Ratu, `1×`/`2×`, `Pause`, `TEMPUR`) | 40% Bawah (5 Kartu Tangan).

### 1. Aturan Grid 4×6, Kapasitas Petak & Nektar
1. **Grid:** 4 Kolom (A–D) × 6 Baris (1–6). Baris 1–3 Zona Pemain; Baris 4–6 Zona Musuh. Ratu/Sarang berada di garis belakang di luar grid.
2. **Batas Per Petak:** Maksimal **1 Unit** + **1 Efek Lantai/Struktur**. Unit `Terbang` boleh melintasi unit darat/struktur, tetapi tidak boleh berhenti di petak terisi unit lain.
3. **Petak Penuh:** Jika 12 petak Zona Pemain penuh, kartu Pasukan/Struktur ditolak; hanya kartu `Perintah` yang bisa dimainkan.
4. **Nektar:** **4 Nektar** penuh tiap gelombang; sisa hangus saat `TEMPUR`.
5. **Kartu Sisa Tangan:** Masuk ke *Discard Pile* saat `TEMPUR` ditekan.

### 2. Siklus Deck & Deck Thinning (Gate 1)
1. **Deck Awal:** **12 Kartu** (*Formica Ignis*).
2. **Tarik Kartu:** Gelombang 1 tarik **5 kartu**; Gelombang 2 tarik **5 kartu baru** (2 kartu tersisa di *Draw Pile* tidak keluar pada battle 2 gelombang kecuali ada efek tarik).
3. **Kocok Ulang:** Jika *Draw Pile* kosong saat harus menarik kartu, *Discard Pile* langsung dikocok ulang.
4. **Hadiah & Thinning Gate 1:**
   - Menang Battle 1: Pilih **1 dari 3 Kartu** (2 Semut + 1 Simbiosis *Arachnid/Mantis*) atau **Lewati (Skip)**.
   - Menang Battle 2: Pilih **Kompos 1 Kartu** (buang permanen) atau **Molting 1 Kartu** (upgrade Instar II).

### 3. Aturan Tempur Deterministik & Transisi Gelombang
1. **Jeda Aksi Berbasis Tick (`0,5 detik` per tick pada `1×`):**
   - `Cepat`: beraksi tiap **2 tick (1,0 dtk)**.
   - `Normal`: beraksi tiap **3 tick (1,5 dtk)**.
   - `Lambat`: beraksi tiap **4 tick (2,0 dtk)**.
   - Seri kecepatan: **baris terdepan lebih dulu, lalu kiri ke kanan (A -> D)**.
2. **Fase Pra-Tempur (Saat `TEMPUR` ditekan):**
   1. Efek kartu `Perintah/Feromon`.
   2. Efek awal gelombang (misal *Penenun* menaruh `Jaring`).
   3. Efek `Kanibal`: cek 4 petak ortogonal (**Depan -> Kiri -> Kanan -> Belakang**); makan sekutu berbiaya Nektar lebih rendah.
3. **Gerak, Terhalang Sekutu, & Jarak Serang:**
   - `Melee` (Jarak 1): Serang musuh tepat di depan -> jika kosong maju 1 petak -> jika terhalang sekutu darat, **berhenti menunggu**.
   - `Jarak 2`: Menembak hingga 2 petak di depan di lajur yang sama (bisa melewati 1 petak sekutu di depannya).
   - `Serangan ke Ratu`: Jika unit berada di baris ujung lawan dan petak depannya kosong, unit menyerang **Ratu/Sarang** sebesar ATK-nya per siklus serang (unit tetap bertahan di papan).
   - `Semut Pintu` vs `Barikade Ranting`: *Semut Pintu* adalah unit Tank diam (menyerang balik, kena Kelelahan `-2 HP`); *Barikade* adalah Struktur murni (`ATK 0`, kebal Kelelahan).
4. **Jaring di Petak Terisi:**
   - Jika `Jaring` ditaruh di petak yang sudah berisi unit lawan -> unit langsung **Terjerat (2 detik)** dan jaring langsung terpakai/putus.
   - Jika ditaruh di petak yang berisi efek lantai lain -> `Jaring` baru **menimpa** efek lantai lama.
5. **Jalur Gotong Bangkai (*Semut Pekerja Penggotong*):**
   - Maksimal **1× menggotong per Pekerja per gelombang**.
   - Jika ada bangkai di petaknya atau 1 petak depan, Pekerja mengambilnya (*Menggotong*), lalu mundur 1 petak/siklus ke arah Baris 1 (**bertukar posisi** dengan sekutu darat jika terhalang di belakang).
   - Tiba di Baris 1: menaruh bangkai dan menetaskan **1 Larva Tentara (`HP 3 / ATK 1`)**. Jika mati di jalan, bangkai jatuh kembali.
6. **Feromon Panik Saat Deck Kosong:**
   - Jika *Draw Pile* & *Discard Pile* keduanya kosong saat memainkan *Feromon Panik*, efek `Cepat` tetap berlaku, sedangkan efek tarik kartu hangus aman tanpa error.
7. **Akhir Gelombang 1 -> Awal Gelombang 2:**
   - G1 selesai jika musuh G1 habis ATAU batas waktu gelombang (**20 detik `1×`**) tercapai.
   - Bangkai sisa menghilang. Unit selamat ditarik kembali ke posisi sejajar di Zona Pemain (Baris 1–3) yang kosong dan terkena **Kelelahan `-2 HP` (min sisa `1 HP`)**.
   - Musuh G2 muncul di petak kosong Zona Musuh (Baris 4–6; jika penuh, geser ke petak kosong terdekat; maks 12 unit musuh).

### 4. Petak Medan Alami (Gate 1) & Penanda Niat
- **2 Petak Medan Alami (muncul 2 petak acak per arena di baris tengah 2–5):**
  1. **Tetes Gula:** Unit pertama yang menginjak mendapat `+1 ATK` permanen untuk battle itu, lalu tetes gula habis.
  2. **Semak Daun:** Memberi `Armor 1` (mengurangi 1 damage tiap serangan) selama unit berdiri di atasnya.
- **Penanda Niat & Peringatan Kanibal:** Ikon niat musuh + garis putus-putus merah peringatan `Kanibal` tampil sebelum `TEMPUR`. Musuh G2 hanya menampilkan **ringkasan jumlah ancaman** saat G1, bukan posisi pastinya.

### 5. Hitungan Jujur Lama Run (Revisi)
- **Mini-Run Gate 1 (3 Pertempuran):** **~5 – 6 menit**.
- **Run Penuh (3 Babak × 4 Node = 12 Node):**
  - Per Babak: Pertempuran 1 (80 dtk) + Non-Tempur (35 dtk) + Pertempuran 2 (85 dtk) + Boss (125 dtk) = **325 detik (~5,4 menit)**.
  - Total 3 Babak = **~16,2 menit (`1×` Speed)** | **~12–13 menit (`2×` Speed)**.

### 6. Daftar Kartu Inti Gate 1 (Revisi 12 Kartu Awal)
**Deck Awal *Formica Ignis* (12 Kartu):**
1. **Semut Pekerja Penggotong (×3)** — Biaya `1` | HP `4` | ATK `1` | Normal | Gotong bangkai (maks 1×/gelombang) -> tetaskan *Larva Tentara* (`HP 3 / ATK 1`).
2. **Semut Tentara (×4)** — Biaya `1` | HP `6` | ATK `2` | Normal | Petarung dasar jarak 1.
3. **Semut Pintu (×1)** — Biaya `2` | HP `14` | ATK `1` | Lambat | Tank diam, memblokir lajur, kebal dorongan.
4. **Semut Peledak (×1)** — Biaya `2` | HP `5` | ATK `2` | Cepat | Mati -> 3 damage depan & kiri-kanan + hapus `Jaring`.
5. **Jejak Feromon (×1)** — Biaya `1` | `Perintah` | `+2 ATK` ke semua Semut di 1 baris pilihan (gelombang ini).
6. **Feromon Panik (×1)** — Biaya `1` | `Perintah` | Beri `Cepat` ke 1 unit dan tarik 1 kartu.
7. **Barikade Ranting (×1)** — Biaya `1` | `Struktur` | HP `10` | ATK `0` | Penghalang darat, kebal Kelelahan.

**Pool Hadiah Kartu Gate 1 (Pilih 1 dari 3 setelah Battle 1):**
1. **Semut Penyemprot Asam** — Biaya `2` | HP `5` | ATK `2` | Normal | **Jarak Serang 2** (bisa menembak melewati 1 sekutu).
2. **Semut Pemotong Jaring** — Biaya `2` | HP `7` | ATK `3` | Cepat | Kebal `Jaring` dan menghancurkan jaring yang diinjak.
3. **Belalang Muda *(Simbiosis Arachnid)*** — Biaya `2` | HP `8` | ATK `2` | Normal | `Kanibal`: sebelum tempur makan sekutu berbiaya `1` di sebelahnya -> serap `+HP` & `+ATK` unit tersebut.

**Musuh Gate 1 (*Arachnid & Mantis*):** *Laba-Laba Kecil* (1 | 4/2 | Cepat), *Laba-Laba Penenun* (2 | 6/1 | Normal, taruh Jaring), *Laba-Laba Pelompat* (2 | 5/3 | Cepat, lompat belakang), *Belalang Pengantin Mini-Boss* (3 | 14/3 | Normal, `Kanibal`).
**HP Ratu:** Pemain `20` | Musuh Biasa `12` | Mini-Boss `18`.

### 7. Syarat Lulus/Gagal & Bukti HP Gate 1
- **Lulus:** (1) Kontrol 1 jempol akurat di 4×6, (2) Sebab menang/kalah & peringatan Kanibal terbaca tanpa tutorial panjang, (3) Variasi deck 12 kartu & Simbiosis terasa bermakna dalam mini-run 5 menit, (4) Stabil ≥55–60 FPS di Infinix HOT 50.
- **Bukti Wajib:** Video *screen recording* 1 mini-run penuh dengan FPS counter di Infinix HOT 50 + screenshot penanda niat/kanibal pra-tempur & ringkasan pasca-gelombang.
