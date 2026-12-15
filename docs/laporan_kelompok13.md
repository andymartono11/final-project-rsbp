# Laporan Final Project Rekayasa Sistem Berbasis Pengetahuan

**Studi Komparatif Model Representasi Pengetahuan: Rule-Based (SWI-Prolog) vs Knowledge Graph (Neo4j + Cypher) pada Domain Legalitas Kayu dan Rantai Kustodi SVLK**

| | |
| :--- | :--- |
| **Kelompok** | Kelompok 13 (Kelas E) |
| **Pasangan Model** | Pasangan C — SWI-Prolog & Neo4j + Cypher |
| **Dosen Pengampu** | Nurul Fajrin Ariyani, S.Kom., M.Sc. |
| **Anggota** | Malvin Jonathan (5025241238), Antonius Andy Martono (5025241191), Sinurat, Federico (5025241244), Mohammad Najib Bahrudin (5025241230) |

---

## 1. Deskripsi Domain dan Sumber Pengetahuan

Domain yang dimodelkan adalah **legalitas kayu dan rantai kustodi (Chain of Custody)** menurut **Sistem Verifikasi Legalitas dan Kelestarian (SVLK)** di Indonesia. Model mencakup asal kayu (*Hutan Negara* dan *Hutan Hak*), titik simpul pengangkutan kayu sejak tempat pengumpulan di hutan hingga pelabuhan ekspor (5–6 simpul), pelaku usaha di setiap simpul, transformasi kayu (*Kayu Bulat* → *Kayu Olahan* → *Produk Jadi*), dokumen angkutan dan sertifikat yang menyertai setiap perpindahan, serta aturan regulasi mengenai kelayakan **Deklarasi Mandiri (DKP)**, **pengecualian spesies CITES**, dan **syarat penerbitan Dokumen Ekspor (V-Legal)**. Aspek keuangan/PNBP, prosedur audit lapangan LPVI, perhitungan neraca volume numerik, serta kelestarian hutan di luar legalitas berada di luar ruang lingkup model.

Pengetahuan diakuisisi dari empat sumber resmi:
1. **Keputusan Menteri LHK No. SK.9895/MenLHK-PHL/BPPHH/HPL.3/12/2022 (Lampiran 6)**: aturan penerbitan dokumen, klausa Deklarasi Mandiri (DKP) bagi kayu hutan hak, pengecualian spesies CITES, dan larangan penerbitan.
2. **Peraturan Menteri Kehutanan No. 24 Tahun 2025**: peristilahan mutakhir (*S-Legalitas*, *LPVI*, *Portal SILK*).
3. **Portal SILK Kementerian Kehutanan**: struktur pelaku usaha dan jenis dokumen angkutan/ekspor (*SKSHHK*, *SKSHHKO*, *SAKR*, *DKP*, *Dokumen V-Legal*).
4. **Pengumuman publik LPVI (MUTU Certification dan TUV Rheinland)**: rujukan format nomor sertifikat S-Legalitas dan masa berlakunya.

Karena tidak tersedia registri rantai pasok publik yang dapat diunduh langsung, individu disusun sebagai **dataset skenario bersama** yang identik pada kedua model, terdiri atas **27 kelas (4 level hierarki)**, **59 individu**, dan **10 tipe relasi domain** dengan tanggal acuan evaluasi **`2026-12-15`**.

---

## 2. Rancangan Kedua Model

### 2.1 Skema Bersama (Konsistensi Penamaan)

Hierarki konsep terdiri dari 4 level dengan akar `Entitas`:
* `PelakuUsaha`: `PemegangIzinHutan` (`PBPHHutanNegara`, `PemasokHutanHak`), `IndustriPengolahan` (`IndustriPrimer`, `EksportirProdukKayu`), `Pedagang` (`PedagangKayuHak`).
* `ObjekKayu`: `KayuBulat`, `KayuOlahan`, `ProdukJadi`.
* `Dokumen`: `DokumenAngkutan`, `Sertifikat`, `DokumenEkspor`.
* `TitikSimpul`: `TempatPengumpulan`, `TempatPenampungan`.
* `AsalHutan`: `HutanNegara`, `HutanHak`.
* `Spesies`: `SpesiesNonCITES`, `SpesiesCITES`.

Relasi utama antarentitas: `diangkutKe` / `:DIANGKUT_KE` (transitif, 6 simpul di Jalur Kaltim–Jepara–Tanjung Emas), `diolahMenjadi` / `:DIOLAH_MENJADI` (transitif, termasuk produk komposit multi-sumber), `dipanenDari` / `:DIPANEN_DARI`, `disertaiDokumen` / `:DISERTAI_DOKUMEN`, `dikelolaOleh` / `:DIKELOLA_OLEH`, `memilikiSertifikat` / `:MEMILIKI_SERTIFIKAT`, `berjenisSpesies` / `:BERJENIS_SPESIES`, beserta relasi pendukung `dipasokOleh`, `diproduksiOleh`, dan `beradaDi`.

Skenario data dirancang menguji seluruh aspek regulasi:
1. **Rantai Legal Penuh**: `produk_panel_meranti_01` (Hutan Negara Kaltim, SKSHHK/SKSHHKO/V-Legal, S-Legalitas aktif) dan `produk_meja_jati_01` (produk komposit dari Hutan Hak Jateng memakai DKP sah + Meranti Kaltim).
2. **Pengecualian CITES & Individu**: `kb_ramin_01` (*Gonystylus bancanus*, Apendiks II CITES) dari Hutan Hak Kalbar yang memakai `dkp_002` secara tidak sah, `kb_gaharu_01` (*Aquilaria malaccensis*) tanpa dokumen angkutan, serta `kth_sengketa_jatim` yang dibekukan secara individual meski berkelas `PemasokHutanHak`.
3. **Informasi Tidak Lengkap**: `kb_misteri_01` tanpa fakta `dipanenDari` dan tanpa `disertaiDokumen` yang mengalir ke `ko_campuran_01`, `produk_kerajinan_01`, dan satu cabang produk komposit `produk_kursi_campuran_01`; serta `pt_ekspor_baru` yang belum memiliki fakta S-Legalitas sama sekali, `pt_ekspor_nusantara` dengan sertifikat kedaluwarsa (`2025-11-30`), dan `pt_ekspor_tunas` dengan sertifikat aktif namun produknya tidak legal.

### 2.2 Implementasi Model 1 — Rule-Based (SWI-Prolog)
Berkas `prolog/svlk.pl` memuat fakta taksonomi (`subkelas/2`), **59 individu** (`instance_of/2` + `atribut/3`), relasi domain, serta **14 rules inferensi** yang mencakup:
* **Rule Rekursif**: `subkelas_transitif/2`, `asal_hutan_kayu/2`, `jalur_angkut/3` (dengan daftar `Visited` anti-siklus), `memuat_spesies_cites/2`, `rantai_legal/1` (kombinasi rekursi + `forall/2`), dan `memiliki_hulu_tanpa_asal/1`.
* **Default & Exception**: `default_deklarasi_kelas/2` (diambil dari kelas paling spesifik lewat `cari_default_kelas/2` + cut `!`) yang dapat ditimpa oleh `pengecualian_deklarasi_mandiri/2` menggunakan *negation-as-failure* (`\+`).
* **Negation-as-Failure (`\+`) untuk Informasi Tidak Lengkap**: `asal_usul_tidak_pasti/2` (CQ7) dan `belum_memenuhi_syarat_ekspor/2` (CQ8).

### 2.3 Implementasi Model 2 — Knowledge Graph (Neo4j + Cypher)
Berkas `neo4j/svlk.cypher` memodelkan pengetahuan dengan pola **`:Class` / `:Individual`** sesuai materi TM-09:
* **Constraint Keunikan**: `CREATE CONSTRAINT ... IF NOT EXISTS` pada `(:Class).nama` dan `(:Individual).nama`.
* **Idempotency**: seluruh pembuatan **27 node `:Class`**, **59 node `:Individual`**, relasi `:IS_A`/`:INSTANCE_OF`, dan 10 tipe relasi domain menggunakan `MERGE` sehingga skrip dapat dijalankan ulang tanpa duplikasi.
* **Fitur Query Cypher (`neo4j/queries.cypher`)**: pewarisan kelas lewat `[:IS_A*0..]`, mekanisme default & exception (memilih `:Class` terdekat via `ORDER BY length(path) ASC` lalu menguji properti `pengecualianDeklarasi` dan `EXISTS`), transitivitas (`[:DIOLAH_MENJADI*0..]`, `[:DIANGKUT_KE*1..]`), pencarian jalur (`shortestPath`), serta pengecekan ketiadaan pola (`NOT EXISTS { ... }`).

---

## 3. Analisis Perbandingan

### 3.1 Matriks Competency Questions (CQ1–CQ8) × Model

| CQ | Pertanyaan | Model 1 (SWI-Prolog) | Model 2 (Neo4j + Cypher) | Catatan |
| :--- | :--- | :--- | :--- | :--- |
| **CQ1** | Sertifikat apa yang dimiliki pemegang izin tertentu dan sampai kapan masa berlakunya? | **Penuh** (`sertifikat_pemegang_izin/5` + `adalah_kelas/2`). Hasil: `pt_rimba_borneo` (`sert_slk_001`, `2027-03-01`, aktif); `pt_hutan_riau` (`sert_slk_002`, `2025-06-15`, kedaluwarsa). | **Penuh** (`MATCH (p)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(:Class {nama:'PemegangIzinHutan'})` + `[:MEMILIKI_SERTIFIKAT]`). Hasil identik. | Hasil sama; keduanya memanfaatkan pewarisan kelas (`subkelas_transitif` vs `IS_A*0..`). |
| **CQ2** | Dokumen angkutan apa yang menyertai suatu batch kayu? | **Penuh** (`dokumen_angkutan_batch/4`). Hasil: 7 pasangan batch–dokumen (`kb_meranti_01`→`skshhk_001`, dst.). | **Penuh** (`MATCH (b)-[:DISERTAI_DOKUMEN]->(d)` dengan filter `:IS_A*0..` ke `DokumenAngkutan`). Hasil identik. | Hasil sama; pencarian fakta langsung dengan filter kelas induk. |
| **CQ3** | Dari asal hutan mana saja kayu pada suatu produk ekspor berasal, baik langsung maupun melalui rantai pengolahan? | **Penuh** (rule rekursif `asal_hutan_kayu/2` & `jalur_angkut/3`). Hasil: `produk_panel_meranti_01`→`[hutan_negara_kaltim_01]`; `produk_meja_jati_01`→`[hutan_hak_jateng_01, hutan_negara_kaltim_01]`; `produk_lantai_ramin_01`→`[hutan_hak_kalbar_01]`; `produk_kursi_campuran_01`→`[hutan_hak_jateng_01]`; `produk_kerajinan_01`→tidak ditemukan. Rute angkut 6 simpul Kaltim→Tanjung Emas ditemukan. | **Penuh** (*variable-length path* `[:DIOLAH_MENJADI*0..]` & `shortestPath((asal)-[:DIANGKUT_KE*1..]->(tujuan))`). Hasil identik, sekaligus mengembalikan daftar lengkap `nodes(jalur)` dan visualisasi graf. | Hasil sama, tetapi mekanisme inferensi berbeda: rekursi logika (harus menjaga siklus manual) vs traversal path bawaan graf. |
| **CQ4** | Produk ekspor mana yang seluruh rantai pasoknya legal? | **Penuh** (rule rekursif `rantai_legal/1` + `forall/2`). Hasil legal: `produk_panel_meranti_01`, `produk_meja_jati_01`. Gagal: `produk_lantai_ramin_01`, `produk_kerajinan_01`, `produk_kursi_campuran_01`. | **Penuh** (ekspansi `[:DIOLAH_MENJADI*0..]` + `EXISTS` + `ALL(x IN detailRantai WHERE x.legal = true)`). Hasil identik, plus daftar `simpulBermasalah`. | **Perbedaan arsitektural signifikan**: Prolog ringkas dan modular via komposisi rule; Cypher harus mengulang seluruh logika legalitas & DKP di dalam satu query panjang. |
| **CQ5** | Pemasok mana yang boleh memakai deklarasi mandiri dan mana yang tidak? | **Penuh** (`boleh_deklarasi_mandiri/1` & `tidak_boleh_deklarasi_mandiri/2`). Boleh: `kth_jati_makmur`, `ud_kayu_rakyat`. Tidak boleh: `kth_ramin_barat` (CITES), `kth_sengketa_jatim` (sanksi individu), dan 7 pelaku non-hutan-hak. | **Penuh** (`IS_A*0..` diurutkan `length(path) ASC` untuk default kelas terdekat + `pengecualianDeklarasi` + `EXISTS` CITES/HutanNegara). Hasil identik. | Penanganan *default & exception* di Prolog bersifat deklaratif dan dapat dipanggil ulang rule lain; di Cypher harus dihitung ulang per query. |
| **CQ6** | Batch mana yang memuat spesies CITES sehingga deklarasi mandiri tidak berlaku? | **Penuh** (rule rekursif `memuat_spesies_cites/2`). Hasil: `kb_gaharu_01`, `kb_ramin_01`, `ko_ramin_01`, `produk_lantai_ramin_01`. | **Penuh** (`MATCH (b)<-[:DIOLAH_MENJADI*0..]-(sumber)-[:BERJENIS_SPESIES]->(sp)` ke `SpesiesCITES`). Hasil identik. | Propagasi CITES dari kayu bulat ke produk jadi sangat alami di kedua model. |
| **CQ7** | Batch mana yang asal-usulnya tidak dapat dipastikan dari dokumen yang tersedia? | **Penuh** (*negation-as-failure* `\+ asal_hutan_kayu`, `\+ disertai_dokumen`, `memiliki_hulu_tanpa_asal`). Hasil: `kb_gaharu_01`, `kb_misteri_01`, `ko_campuran_01`, `produk_kerajinan_01`, `produk_kursi_campuran_01`, `produk_lantai_ramin_01`. | **Penuh** (`NOT EXISTS { ... }` dan pengecekan cabang `KayuBulat` tanpa `:DIPANEN_DARI`). Hasil identik. | Keduanya mengasumsikan dunia tertutup pada data yang tersimpan, namun sintaks `NOT EXISTS` di Cypher memetakan ketiadaan edge secara eksplisit. |
| **CQ8** | Eksportir mana yang belum memenuhi syarat penerbitan dokumen ekspor? | **Penuh** (`belum_memenuhi_syarat_ekspor/2` dengan `\+`). Memenuhi: `pt_furniture_jepara`. Belum memenuhi: `pt_ekspor_baru` (tanpa S-Legalitas & tanpa produk legal), `pt_ekspor_nusantara` (sertifikat kedaluwarsa & produk tidak legal), `pt_ekspor_tunas` (sertifikat aktif tetapi produknya tidak legal). | **Penuh** (`OPTIONAL MATCH` + `EXISTS` + `ALL`/`ANY` dengan duplikasi logika legalitas rantai). Hasil identik. | **Kontras maintainability terbesar**: Prolog hanya ~10 baris karena memanggil ulang `produk_ekspor_legal/1`; Cypher >45 baris karena tidak memiliki mekanisme *rule reuse*. |

---

### 3.2 Pembahasan Perbedaan Mendalam

#### 1. Rule Rekursif vs Variable-Length Path & Pencarian Jalur (CQ3)
Pada **CQ3**, pelacakan asal hutan (`diolahMenjadi`) dan rute pengangkutan 6 simpul (`diangkutKe`: `tpn_kaltim_01 → tpk_hutan_kaltim → tpk_antara_mahakam → tpt_samarinda → gudang_jepara → pelabuhan_tanjung_emas`) menunjukkan perbedaan mendasar cara eksekusi kedua model:
* **SWI-Prolog** menggunakan resolusi SLD (*depth-first search* dengan *backtracking*) atas klausa rekursif `asal_hutan_kayu/2` dan `jalur_angkut/3`. Untuk menghindari *infinite loop* apabila suatu saat terjadi siklus pada graf pengangkutan, pengembang **wajib menulis akumulator `Visited` secara manual** (`\+ member(Berikutnya, Visited)`). Selain itu, hasil penelusuran di Prolog bersifat *tuple* teks sehingga pemetaan topologi jaringan antar-simpul kurang intuitif secara visual.
* **Neo4j + Cypher** mengekspresikan transitivitas dan pencarian jalur secara deklaratif lewat *variable-length path* `[:DIOLAH_MENJADI*0..]` dan fungsi bawaan `shortestPath((a)-[:DIANGKUT_KE*1..]->(b))`. Mesin graf Neo4j secara bawaan menerapkan *relationship isomorphism* (tidak melewati edge yang sama dua kali dalam satu match) dan memanfaatkan *index-free adjacency* sehingga penelusuran banyak lompatan (*multi-hop*) serta pengembalian seluruh objek `jalur` (beserta visualisasi simpulnya) menjadi jauh lebih ringkas dan cepat.

#### 2. Komposisi Aturan, Validasi Universal, dan Maintainability (CQ4, CQ5, CQ8)
Perbedaan paling krusial pada Pasangan C tampak pada **CQ4** (*seluruh rantai pasok legal*), **CQ5** (*default & exception DKP*), dan **CQ8** (*syarat penerbitan dokumen ekspor*):
* Di **SWI-Prolog**, aturan regulasi membentuk **hierarki predikat yang dapat dikomposisikan ulang (*composable rules*)**: `belum_memenuhi_syarat_ekspor/2` (CQ8) cukup memanggil `produk_ekspor_legal/1` (CQ4), yang memanggil `rantai_legal/1` (rekursif dengan `forall/2`), yang memanggil `boleh_deklarasi_mandiri/1` (CQ5) dan `memuat_spesies_cites/2` (CQ6). Jika Kementerian Kehutanan menerbitkan perubahan aturan—misalnya menambah satu syarat pengecualian DKP baru—pengembang cukup menambah **satu klausa di satu tempat** (`pengecualian_deklarasi_mandiri/2`), dan seluruh CQ (CQ4, CQ5, CQ8) otomatis mengikuti aturan baru tanpa perubahan query.
* Di **Neo4j + Cypher**, *property graph* menyimpan data dan struktur taksonomi (`:Class`, `:IS_A`), tetapi **tidak memiliki lapisan rule inferensi tersimpan** seperti Prolog. Akibatnya, definisi aturan bisnis yang berlapis (seperti kelayakan DKP dengan default kelas + pengecualian CITES + validasi seluruh cabang hulu pada produk komposit `produk_kursi_campuran_01`) harus **disalin ulang (*duplicated*) ke dalam query CQ4, CQ5, maupun CQ8**. Ketika regulasi SVLK berubah, seluruh query Cypher yang bergantung pada aturan tersebut harus diaudit dan diubah satu per satu, sehingga berisiko menimbulkan inkonsistensi (*rule drift*).
* Pada kasus **default & exception (CQ5)**, Prolog membutuhkan ketelitian terhadap *cut* (`!`) dan urutan klausa (kesalahan mengikat variabel sebelum *cut* dapat memicu *backtracking* keliru ke kelas induk), sedangkan Cypher mengandalkan pengurutan panjang jalur `ORDER BY length(path) ASC` diikuti `collect(...)[0]` untuk mengambil properti dari kelas terdekat—eksplisit, tetapi lebih panjang (*verbose*).

#### 3. Penanganan Informasi Tidak Lengkap (CQ7 & CQ8)
Baik SWI-Prolog (`\+`) maupun Neo4j (`NOT EXISTS`) beroperasi dalam asumsi praktis dunia tertutup atas data yang tersimpan (*Closed World Assumption* operasional): ketiadaan fakta `dipanen_dari(kb_misteri_01, _)` atau ketiadaan edge `(:MEMILIKI_SERTIFIKAT)` pada `pt_ekspor_baru` membuat sistem menyimpulkan status "tidak dapat dipastikan" / "belum memenuhi syarat". Perbedaannya, di Prolog *negation-as-failure* (`\+`) dapat diterapkan langsung pada **predikat hasil inferensi rekursif** seperti `\+ asal_hutan_kayu(Batch, _)` atau `\+ produk_ekspor_legal(Produk)`, sedangkan di Cypher `NOT EXISTS { ... }` hanya menguji ketiadaan pola graf sehingga kondisi majemuk yang melibatkan kuantifikasi universal harus dirakit lewat pipeline `OPTIONAL MATCH → WITH → ALL/ANY`.

---

### 3.3 Rekomendasi untuk Domain SVLK

Untuk **domain Legalitas Kayu dan Rantai Kustodi SVLK**, **model yang lebih tepat sebagai mesin pengambil keputusan kepatuhan regulasi adalah Rule-Based (SWI-Prolog)** apabila prioritas utama sistem adalah **evaluasi aturan legalitas yang kompleks, berlapis, penuh pengecualian (DKP, CITES, larangan penerbitan), dan sering berubah mengikuti revisi Peraturan Menteri Kehutanan**. Pemeliharaan aturan (*rule maintainability*) di Prolog jauh lebih aman dan bersih karena setiap pasal regulasi direpresentasikan satu kali sebagai predikat modular yang langsung berefek ke seluruh query.

**Namun, Knowledge Graph (Neo4j + Cypher) justru lebih unggul** pada kondisi berikut:
1. **Skala jaringan rantai pasok nasional (Portal SILK)** dengan ratusan ribu hingga jutaan batch kayu, ribuan pelaku usaha, dan banyak titik simpul pengangkutan (*multi-hop path finding*, pencarian rute terpendek `shortestPath`, deteksi anomali topologi jaringan, dan audit visual rantai kustodi lintas pulau).
2. **Kebutuhan eksplorasi graf dan integrasi aplikasi produksi**: Neo4j menyediakan persistensi basis data transaksional ACID, constraint integritas skema, *idempotent upsert* (`MERGE`), serta antarmuka visualisasi graf yang langsung dapat dibaca auditor LPVI tanpa harus memahami sintaks logika predikat.

Dalam implementasi dunia nyata berskala besar, pendekatan paling ideal adalah **arsitektur hibrida**: Neo4j bertindak sebagai repositori graf rantai pasok dan penelusuran jalur (*traceability*), sedangkan mesin rule (Prolog / *rule engine*) mengeksekusi validasi kepatuhan regulasi yang dinamis di atas subgraf terkait.

---

## 4. Tabel Kontribusi Aktual

| NRP | Nama | Kontribusi Aktual |
| :--- | :--- | :--- |
| 5025241238 | Malvin Jonathan | Menyusun skema taksonomi 4 level dan konsistensi penamaan kedua model; merancang rule rekursif (`rantai_legal/1`, `jalur_angkut/3`), default/exception, dan NAF (`\+`) di `prolog/svlk.pl`; menyusun matriks CQ dan analisis perbandingan. |
| 5025241191 | Antonius Andy Martono | Mengimplementasikan fakta individu dan rule dasar Prolog (CQ1–CQ4); menyusun skrip pengujian `prolog/queries.pl`; menguji seluruh CQ1–CQ8 di SWI-Prolog dan mendokumentasikan `prolog/results.txt`. |
| 5025241244 | Sinurat, Federico | Membangun skrip Knowledge Graph `neo4j/svlk.cypher` dengan pola `:Class`/`:Individual`, constraint keunikan, dan `MERGE` idempotent; menyusun dan menguji query Cypher CQ1–CQ4 (inheritance, transitivity, path finding). |
| 5025241230 | Mohammad Najib Bahrudin | Melakukan akuisisi regulasi (SK.9895/2022 Lampiran 6, Permenhut No. 24/2025, SILK, LPVI) dan penyusunan 59 individu skenario; menyusun query Cypher CQ5–CQ8; menyusun laporan akhir dan dokumentasi repositori. |

---

## 5. Catatan Integritas Akademik (Penggunaan Alat Bantu AI)

Sesuai ketentuan integritas akademik Final Project RSBP 2026, kelompok mencatat bahwa alat bantu AI (Antigravity / Gemini) digunakan secara terbatas untuk:
1. Memverifikasi sintaks SWI-Prolog (penanganan *cut* pada pewarisan default dan pencegahan duplikasi solusi *backtracking*) serta sintaks Cypher Neo4j 5.x (`EXISTS { MATCH ... }`, `MERGE`, dan `CREATE CONSTRAINT`).
2. Membantu menyusun kerangka skrip pengujian otomatis (`prolog/queries.pl`), penataan format dokumentasi repositori, serta penyuntingan redaksi laporan.

Seluruh pemilihan domain SVLK, akuisisi regulasi, perancangan 8 Competency Questions, pemodelan konsep/relasi, skenario uji, serta analisis perbandingan telah ditelaah, diuji langsung, dan sepenuhnya dipahami serta dipertanggungjawabkan oleh seluruh anggota Kelompok 13.
