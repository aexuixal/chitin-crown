# KONSEP ROMBAK: CHITIN CROWN — BANGUN KERAJAAN SERANGGA

> **Status Dokumen:** Konsep Rombak Arah Baru (Siap Penilaian Alex & Audit Muse / Bug Hunter)  
> **Catatan Penting:** Dokumen GDD Gate 1 arena lajur sebelumnya **dibatalkan**. Dokumen ini adalah **Konsep Rombak**, **BUKAN GDD Final** dan **BUKAN Spesifikasi Implementasi**. Tidak ada GDD final maupun kode sebelum konsep rombak ini disetujui Alex dan diaudit Muse.

---

## 0. Visi Inti Rombak: Dari "Papan Duel" ke "Bangun Kerajaan Ekosistem"

**CHITIN CROWN** adalah game *roguelite deckbuilding auto-battler* bertema **membangun wilayah kerajaan serangga**.  
Pemain tidak sekadar melempar pasukan ke arena sekali pakai, melainkan **membangun wilayah koloni yang menetap antar-ronde**: menaruh sarang, kelenjar jaring, kebun jamur, dan pasukan, menumpuk kartu yang sama untuk menaikkan levelnya, lalu **mencuri kartu dari kerajaan rival** yang dikalahkan untuk menciptakan **kerajaan campuran dengan sinergi biologis yang gila**.

---

## 1. Wilayah Kerajaan (Papan, Petak Terbatas, Menetap & Tumpuk Level)

- **Bentuk & Ukuran Papan:** Grid **4×4 (16 Petak)** untuk wilayah kerajaan pemain.
  - **Awal Run:** **3×3 (9 Petak Tengah)** terbuka; **7 petak pinggir** terkunci oleh batu/akar dan dapat dibuka bertahap selama run lewat hadiah ronde atau kartu penggali terowongan.
  - **Kapasitas Petak:** Setiap petak menampung **1 Plot Koloni** (1 Bangunan/Sarang ATAU 1 Pasukan/Regu).
- **Menetap Antar-Ronde:**
  - Semua bangunan dan pasukan yang sudah ditempatkan di grid **MENETAP antar-ronde** hingga akhir run (kecuali hancur permanen oleh efek tertentu, dimakan oleh unit Pemakan Bangunan/Kanibal, atau sengaja dikomposkan oleh pemain).
  - Setiap awal pertempuran, pasukan yang berasal dari petak wilayahmu (dan yang ditetaskan oleh bangunanmu) maju bertempur otomatis melawan wilayah Kerajaan Rival; setelah ronde selesai, wilayahmu kembali utuh untuk ronde berikutnya.
- **Tumpuk Kartu Naik Level (*Molting Stack*):**
  - Menaruh kartu **yang sama persis** ke atas petak yang sudah berisi kartu tersebut akan **menumpuknya untuk naik level (`Lv.1 -> Lv.2 -> Lv.3 / Imago`)**.
  - Naik level bukan sekadar angka: jumlah pasukan per petak bertambah dan perilaku biologisnya berevolusi (misal *Sarang Laba-Laba Lv.2* menebar jaring beracun; *Kamar Telur Semut Lv.2* menetaskan *Semut Tentara*, bukan sekadar Pekerja).
- **Jika Petak Penuh:** Pemain tidak bisa menaruh kartu baru di petak kosong, tetapi masih bisa **menumpuk** kartu yang sama, memainkan kartu **Dekrit/Feromon**, atau **Mengganti (Kompos)** petak lama dengan kartu baru.

---

## 2. Pilihan Kerajaan Serangga (4 Kerajaan Awal)

| Kerajaan | Kelebihan | Kelemahan | Bangunan Khas | Pasukan Khas | Gaya Bermain |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. Formica Ignis**<br>*(Semut Api & Tukang)* | Ekspansi petak cepat, beranak-pinak dari bangkai, bonus koneksi antar-petak (*Feromon*). | Individu rapuh terhadap serangan area/racun; boros ruang petak. | • *Kamar Telur Ratu* (tetaskan semut tiap ada bangkai)<br>• *Terowongan Feromon* (+kecepatan ke petak sebelah) | • *Pekerja Penggotong*<br>• *Semut Pintu* (blokade)<br>• *Semut Peledak Asam* | Banjiri wilayah dengan sarang beranak, buka petak pinggir cepat, dan menangkan perang jumlah. |
| **2. Coleoptera Bastion**<br>*(Kumbang & Rayap Kayu)* | Kitin tebal (Armor), **Metamorfosis** (Larva lemah -> Imago raksasa), dan pasukan **Pemakan Bangunan**. | Lambat di ronde awal, rentan jaring, butuh perlindungan untuk larva. | • *Gundukan Kayu Lapuk* (percepat metamorfosis petak sebelah)<br>• *Benteng Kitin* (beri Armor sekitar) | • *Larva Kayu* (evolusi)<br>• *Kumbang Badak* (dorong)<br>• *Rayap Pemakan Sarang* | Bertahan di awal sambil membesarkan larva, lalu hancurkan bangunan ekonomi rival. |
| **3. Arachnid & Mantis**<br>*(Laba-Laba & Belalang Sembah)* | **Jaring** (jerat darat & terbang), racun, dan **Kanibal** (makan pasukan sebelah untuk tumbuh ekstrem). | Populasi tipis; jika algojo kanibal atau sarang jaring tumbang, koloni rapuh. | • *Kelenjar Jaring* (sebar jaring ke depan)<br>• *Altar Belalang* (gandakan bonus kanibal) | • *Laba-Laba Penenun*<br>• *Belalang Pengantin* (`Kanibal`)<br>• *Laba-Laba Pelompat* | Jadikan petak sebelah sebagai "umpan ternak" untuk membesarkan 1–2 algojo kanibal raksasa. |
| **4. Luminis Hive**<br>*(Lebah, Tawon & Kunang-Kunang)* | Pasukan **Terbang**, ekonomi **Madu** (heal & lengket), dan manipulasi **Cahaya vs Gelap**. | Kitin tipis; lebah penyengat gugur setelah menyerang (butuh sarang penetas ulang). | • *Sisir Madu* (heal sekutu sebelah & lengketkan musuh)<br>• *Lentera Kunang* (tarik ngengat/usir unit gelap) | • *Lebah Penyengat* (terbang)<br>• *Kunang-Kunang*<br>• *Ngengat Malam* | Kendalikan tempo lewat madu lengket, serangan udara, dan jebakan cahaya malam. |

---

## 3. Deckbuilding, Mencuri Kartu Rival & Sinergi Gila

- **Deck Awal Tiap Kerajaan:** **10 Kartu Dasar** (campuran 4 Bangunan/Sarang, 4 Pasukan, 2 Dekrit/Feromon).
- **Cara Mendapat & Mencuri Kartu (Inti Kegilaan Run):**
  - Setiap kali **menang ronde melawan Kerajaan Rival**, pemain memilih **1 dari 3 Kartu milik Kerajaan Rival tersebut** untuk **dicuri masuk ke deck-mu**!
  - Contoh sinergi campuran:
    - Main *Arachnid* -> curi *Kamar Telur Semut* -> taruh tepat di sebelah *Belalang Pengantin*. Tiap ronde kamar semut menetaskan umpan gratis yang langsung dimakan Belalangmu!
    - Main *Semut* -> curi *Sisir Madu Lebah* -> taruh di belakang *Semut Pintu* agar barikade semutmu terus sembuh sambil memperlambat penyerang.
    - Main *Kumbang* -> curi *Lentera Kunang-Kunang* -> tarik pasukan malam musuh tepat ke jalur tabrakan *Kumbang Badak*!
- **Membuang & Menumpuk Kartu:**
  - Kartu yang sama ditumpuk di papan untuk naik level (sekaligus mengurangi kepadatan deck saat dipakai).
  - Kartu yang tidak diinginkan bisa dibuang permanen di **Pasar Jamur (Kompos)** atau lewat event pengorbanan.

---

## 4. Loop Ronde, Nyawa, Boss & Lama Run Mobile

- **Struktur 1 Run Penuh:** **15 Ronde** (3 Babak × 5 Ronde).
  - Ronde 1–4: Lawan Rival I -> **Ronde 5: Mini-Boss I**.
  - Ronde 6–9: Lawan Rival II -> **Ronde 10: Mini-Boss II**.
  - Ronde 11–14: Lawan Rival III -> **Ronde 15: Boss Akhir (Ratu Kebun)**.
- **Loop per Ronde:**
  1. **Tarik Kartu & Nektar:** Tarik **4 kartu** dari deck, terima **3 Nektar** ronde.
  2. **Bangun Kerajaan:** Taruh bangunan/pasukan baru di grid 4×4, tumpuk kartu sama untuk naik level, atau mainkan Dekrit. (Semua petak lama **tetap menetap**).
  3. **Pertempuran Otomatis:** Pasukanmu bertempur otomatis melawan wilayah Kerajaan Rival.
  4. **Rampasan / Nyawa:** Menang = pilih **1 kartu curian dari kerajaan rival** (+ kesempatan buka 1 petak pinggir di ronde tertentu). Kalah = kehilangan **1 Nyawa Koloni** (mulai dengan **3 Nyawa Ratu**).
  5. **Toko / Dekrit / Kejadian:** Muncul tiap 3 ronde (Pasar Jamur untuk Kompos/Relik, atau Dilema Ekosistem).
- **Lama 1 Run (Hitungan Realistis):**
  - 1 Ronde (Susun 25 dtk + Tempur 15 dtk + Pilih Rampasan 10 dtk) = **~50 detik**.
  - 15 Ronde × 50 dtk (~12,5 menit) + Event/Boss (~2,5 menit) = **~15 menit pada `1×` Speed** (~11 menit pada `2×` Speed).

---

## 5. Keputusan Sebelum Pertempuran & Keterbacaan Sebab Menang/Kalah

- **Keputusan Pemain Sebelum `TEMPUR`:**
  1. **Penataan Ruang (Adjacency):** Memutuskan petak mana bertetangga dengan siapa (karena efek bangunan, kanibal, madu, dan cahaya bekerja berdasarkan petak sekitar!).
  2. **Prioritas Tumpuk vs Ekspansi:** Memperkuat satu petak ke Lv.2/Lv.3 atau membuka lini baru.
  3. **Membaca Wilayah Rival:** Wilayah lawan tampil jelas sebelum `TEMPUR` beserta ikon perilaku (*Kanibal*, *Pemakan Bangunan*, *Jaring*, *Terbang*).
- **Anti-Acak & Sebab-Akibat:** Simulasi pertempuran **100% deterministik** berbasis posisi petak, kecepatan tetap, dan prioritas target. Pasca-ronde muncul **Ringkasan 3 Poin Sebab-Akibat** (contoh: *"Rayap lawan menghancurkan Sisir Madu di kiri -> pasukan depan kehabisan heal"*).

---

## 6. Perilaku Serangga Mengubah Keputusan (Bukan Reskin Manusia)

Setiap mekanik berasal langsung dari biologi serangga:
1. **Beranak & Bangkai:** Kematian meninggalkan bangkai yang digotong Pekerja ke *Kamar Telur* untuk menetaskan pasukan baru.
2. **Koloni (Adjacency):** Bangunan hanya memengaruhi petak terhubung/sekitarnya—memaksa desain tata ruang sarang yang cerdas.
3. **Jaring:** Menjerat pasukan darat maupun terbang yang melintas; bisa dirusak oleh semut peledak/pemotong.
4. **Metamorfosis:** Menaruh Larva adalah investasi—lemah 1 ronde, lalu berevolusi jadi Kumbang raksasa jika bertahan.
5. **Kanibal:** Predator memakan sekutu di petak sebelahnya sebelum/saat tempur; salah taruh posisi berarti memangsa pasukan pentingmu sendiri!
6. **Memakan Bangunan:** Rayap & Larva Kayu memprioritaskan menyerang bangunan ekonomi/sarang lawan sebelum pasukan—memaksa pemain melindungi bangunan berharga dengan unit tank di baris depan.
7. **Madu:** Menyembuhkan sekutu di petak sekitar, tapi melengketkan/memperlambat siapa pun yang melewatinya.
8. **Cahaya Malam & Kabur ke Gelap:** Di ronde malam atau di dekat *Lentera Kunang-Kunang*, unit *Nocturnal* panik kabur menjauh ke petak gelap, sedangkan Ngengat justru tertarik mengerubungi cahaya.

---

## 7. Visual Pixel Art, Orientasi Layar & Performa Infinix HOT 50

- **Keputusan Orientasi:** **PORTRAIT (9:16)** — paling masuk akal untuk kontrol satu jempol di HP 6.78".
- **Tata Letak Portrait Saat Bermain:**
  - **35% Atas:** Preview / Wilayah Kerajaan Rival (terbaca jelas tanpa scroll).
  - **40% Tengah:** Wilayah Kerajaan Pemain (Grid 3×3 / 4×4) yang nyaman disentuh jempol.
  - **25% Bawah:** 4 Kartu Tangan + Nektar + tombol `TEMPUR` di kanan bawah.
  - *(Saat `TEMPUR`, area atas & tengah menyatu menampilkan bentrokan pasukan kedua kerajaan!)*
- **Gaya Pixel Art:** *Crisp Chunky Pixel Art* (32×32 / 48×48 px, *nearest-neighbor*, outline gelap `#1A141E`), siluet kontras, palet warna terkunci per kerajaan, nol blur/gradasi AI slop. Target **60 FPS stabil** di Infinix HOT 50 dengan *draw call batching* per petak.

---

## 8. Monetisasi

- **Premium Sekali Bayar (*Try-Before-You-Buy*):** Gratis mencoba 1 Kerajaan awal, lalu **1× pembayaran** untuk membuka seluruh 4 Kerajaan dan mode penuh.
- **Ekspansi & Kosmetik:** DLC Kerajaan baru di masa depan (misal *Kerajaan Capung & Nyamuk Rawa*) dan skin visual papan/Ratu. **100% Bebas Pay-to-Win, bebas gacha, bebas iklan paksa.**

---

## 9. Prototype Gate 1 Paling Kecil (Membuktikan Konsep Bangun Kerajaan)

- **Ruang Lingkup Gate 1:**
  - **1 Kerajaan Pemain:** *Formica Ignis* (Semut).
  - **1 Kerajaan Rival:** *Arachnid & Mantis* (Laba-Laba & Belalang Sembah).
  - **Wilayah Grid:** **3×3 (9 Petak)** yang menetap antar-ronde + fitur **tumpuk kartu sama naik ke Lv.2**.
  - **Kartu Inti:** 8 kartu Semut (campuran Bangunan, Pasukan, Feromon) + 4 kartu curian dari *Arachnid & Mantis* (termasuk *Kelenjar Jaring* dan *Belalang Pengantin* `Kanibal`).
  - **Mini-Run:** **5 Ronde** (Ronde 1–4 lawan Rival dengan peningkatan bertahap -> Ronde 5 Mini-Boss), termasuk **mencuri 1 kartu Rival** tiap menang ronde.
- **Syarat Lulus Gate 1:**
  1. Sensasi **"membangun kerajaan menetap + menumpuk level + mencuri kartu lawan jadi kombinasi gila"** terasa seru dalam 5 menit.
  2. Wilayah 3×3 pemain + wilayah rival + 4 kartu tangan muat bersih di layar Portrait Infinix HOT 50 tanpa salah sentuh jempol dan tanpa teks kekecilan.
  3. Sebab menang/kalah dan interaksi antar-petak terbaca jelas.
  4. Stabil ≥55–60 FPS di Infinix HOT 50.
- **Bukti HP Wajib:** Video *screen recording* 1 mini-run 5 ronde penuh di Infinix HOT 50 (dengan FPS counter & seed tercatat) + screenshot wilayah kerajaan campuran hasil curian.

---

## 10. Risiko Terbesar & Celah Desain

1. **Risiko "Kerajaan Manusia Ganti Gambar Serangga":**
   - *Celah:* Jika bangunan hanya "tambah +2 ATK" atau "hasilkan +1 koin", temanya jadi tempelan.
   - *Penutup:* Aturan ketat bahwa setiap kerajaan wajib punya minimal 2 mekanik biologis aktif yang memengaruhi ruang/posisi (bangkai, kanibal, jaring, makan bangunan, metamorfosis, cahaya).
2. **Risiko Snowball Wilayah Menetap:**
   - *Celah:* Pemain yang menang di ronde 1–3 sudah penuh bangunan Lv.2 dan tak terkalahkan di sisa run.
   - *Penutup:* Rival juga membangun wilayahnya secara progresif tiap ronde + adanya unit *Pemakan Bangunan* & efek ronde yang menguji ketahanan tata letak.
3. **Risiko Layar Portrait Terlalu Padat:**
   - *Celah:* Menampilkan wilayah Rival + wilayah Pemain + kartu tangan dalam satu layar Portrait bisa membuat ikon kekecilan di HP 6.78".
   - *Penutup:* Wajib diuji langsung di Infinix HOT 50 pada **Gate 1** dengan grid 3×3 dulu; jika terlalu padat saat Fase Bangun, wilayah Rival bisa diperkecil menjadi strip ringkas di atas dan baru membesar saat `TEMPUR`.
