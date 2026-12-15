# Panduan Demo TM-16 (20 Menit) — Kelompok 13 (Pasangan C)

## Checklist Sebelum Giliran Demo
Pastikan semua perangkat lunak **sudah terbuka dan berjalan** sebelum giliran dimulai:
1. **SWI-Prolog** (pilih salah satu, disarankan siapkan keduanya):
   - **Lokal (Terminal)**: jalankan `swipl prolog/svlk.pl` di folder proyek (aman jika Wi-Fi kampus lambat).
   - **SWISH (Browser)**: buka `https://swish.swi-prolog.org/`, tempel isi `prolog/svlk.pl` di panel kiri.
2. **Neo4j Desktop 2 + Neo4j Browser**:
   - Database sudah berstatus **Running**.
   - Skrip `neo4j/svlk.cypher` sudah dijalankan (27 `:Class`, 59 `:Individual`).
   - Buka file `neo4j/queries.cypher` di editor terpisah agar tinggal copy-paste cepat.

---

## 1. Presentasi (7 Menit)
Pembagian poin ringkas (4–5 slide maksimal):
1. **Slide 1 — Domain & Sumber Regulasi (1 menit)**: Legalitas kayu & rantai kustodi SVLK (Kepmen LHK SK.9895/2022 Lampiran 6, Permenhut No. 24/2025, Portal SILK, LPVI MUTU & TUV).
2. **Slide 2 — Skema Bersama & 8 CQ (1,5 menit)**: 27 kelas (4 level), 59 individu, 10 relasi domain, 4 skenario uji (legal penuh, komposit, pengecualian CITES/sanksi, informasi tidak lengkap).
3. **Slide 3 — Arsitektur Kedua Model (1,5 menit)**:
   - SWI-Prolog: 14 rules (rekursif, `forall`, default/exception, NAF `\+`).
   - Neo4j: pola `:Class`/`:Individual` (TM-09), constraint unik, `MERGE` idempotent, `IS_A*0..`, `shortestPath`.
4. **Slide 4 — Matriks CQ & Temuan Utama Perbandingan (2 menit)**:
   - Rule rekursif vs *variable-length path* (CQ3: perlu `Visited` manual di Prolog vs `shortestPath` + visualisasi graf di Neo4j).
   - Komposisi rule & *maintainability* (CQ4 & CQ8: 10 baris modular di Prolog vs duplikasi logika >45 baris di Cypher).
5. **Slide 5 — Rekomendasi (1 menit)**: Prolog unggul untuk mesin validasi kepatuhan regulasi yang sering berubah; Neo4j unggul untuk skala jaringan nasional, *path finding*, dan audit visual.

---

## 2. Demo Langsung (5 Menit)
Wajib menjalankan **minimal 3 CQ di kedua model** (termasuk minimal 1 CQ inferensi). Rekomendasi 4 CQ terbaik untuk didemokan:

1. **CQ3 (Inferensi — Rekursif vs Variable-Length Path & Path Finding)**:
   - **Prolog**:
     ```prolog
     ?- asal_hutan_kayu(produk_meja_jati_01, H).
     ?- jalur_angkut(tpn_kaltim_01, pelabuhan_tanjung_emas, Jalur).
     ```
     *Soroti*: `produk_meja_jati_01` melacak 2 asal hutan berbeda (`hutan_hak_jateng_01` & `hutan_negara_kaltim_01`); jalur angkut melintasi 6 simpul.
   - **Neo4j**: Jalankan **CQ3a** dan **CQ3b** dari `neo4j/queries.cypher` → tampilkan tampilan **Graph** pada CQ3b agar dosen langsung melihat rantai 6 simpul secara visual!

2. **CQ4 (Inferensi — Validasi Seluruh Rantai Pasok)**:
   - **Prolog**: `?- produk_ekspor_legal(P).` → hanya `produk_panel_meranti_01` dan `produk_meja_jati_01` yang lolos (`produk_kursi_campuran_01` gugur karena salah satu cabangnya `ko_campuran_01` berasal dari `kb_misteri_01`).
   - **Neo4j**: Jalankan **CQ4** → tunjukkan hasil sama + kolom `simpulBermasalah`.

3. **CQ5 (Inferensi — Default & Exception)**:
   - **Prolog**: `?- boleh_deklarasi_mandiri(P).` lalu `?- tidak_boleh_deklarasi_mandiri(kth_ramin_barat, Alasan).` dan `?- tidak_boleh_deklarasi_mandiri(kth_sengketa_jatim, Alasan).`
   - **Neo4j**: Jalankan **CQ5** → tunjukkan pewarisan `IS_A*0..` dengan `ORDER BY jarakKelas ASC` + override pengecualian.

4. **CQ8 (Informasi Tidak Lengkap — NAF `\+` vs `NOT EXISTS`)**:
   - **Prolog**: `?- belum_memenuhi_syarat_ekspor(E, Alasan).`
   - **Neo4j**: Jalankan **CQ8** → tunjukkan `pt_ekspor_baru` (tanpa fakta sertifikat), `pt_ekspor_nusantara` (sertifikat kedaluwarsa), dan `pt_ekspor_tunas` (sertifikat aktif tapi produk tidak legal).

---

## 3. Persiapan Modifikasi Langsung (3 Menit)
Dosen akan meminta menambah 1 individu/fakta/rule baru lalu menjalankan ulang query terdampak dan menjelaskan **mengapa hasilnya berubah atau tidak berubah**. Berikut 3 skenario yang sangat mungkin diminta:

### Skenario A — Menambah S-Legalitas Aktif untuk `pt_ekspor_baru`
* **Perubahan di Prolog** (`prolog/svlk.pl`):
  ```prolog
  instance_of(sert_slk_007, 'Sertifikat').
  atribut(sert_slk_007, nomorDokumen, 'SLK-MUTU-007/2026').
  atribut(sert_slk_007, masaBerlaku, '2029-01-01').
  memiliki_sertifikat(pt_ekspor_baru, sert_slk_007).
  ```
  Simpan file → ketik `make.` di prompt `swipl` → jalankan ulang `?- belum_memenuhi_syarat_ekspor(pt_ekspor_baru, Alasan).`
* **Perubahan di Neo4j**:
  ```cypher
  MERGE (s:Individual {nama: 'sert_slk_007'})
  SET s.nomorDokumen = 'SLK-MUTU-007/2026', s.masaBerlaku = '2029-01-01'
  WITH s
  MATCH (c:Class {nama: 'Sertifikat'}), (e:Individual {nama: 'pt_ekspor_baru'})
  MERGE (s)-[:INSTANCE_OF]->(c)
  MERGE (e)-[:MEMILIKI_SERTIFIKAT]->(s);
  ```
  Jalankan ulang **CQ8**.
* **Penjelasan Mengapa Berubah Sebagian (Jebakan Keren!)**: Kekurangan `"Tidak memiliki sertifikat S-Legalitas"` **hilang**, TETAPI `pt_ekspor_baru` **tetap belum memenuhi syarat ekspor** karena satu-satunya produknya (`produk_kerajinan_01`) masih memakai hulu `kb_misteri_01` yang tidak legal!

### Skenario B — Pemasok `kth_jati_makmur` Ditambahkan Batch Spesies CITES
* **Perubahan di Prolog**:
  ```prolog
  dipasok_oleh(kb_gaharu_01, kth_jati_makmur).
  ```
  Ketik `make.` → jalankan `?- boleh_deklarasi_mandiri(kth_jati_makmur).` (menjadi `false`!) dan `?- produk_ekspor_legal(produk_meja_jati_01).` (ikut gugur menjadi `false`!).
* **Penjelasan**: Karena aturan `pengecualian_deklarasi_mandiri/2` aktif pada `kth_jati_makmur`, maka `dkp_001` pada `kb_jati_01` otomatis menjadi tidak sah dan merambat (*cascade*) menggugurkan legalitas `produk_meja_jati_01` di CQ4!

### Skenario C — Melengkapi Asal Hutan & Dokumen pada `kb_misteri_01`
* **Perubahan**: tambahkan `dipanen_dari(kb_misteri_01, hutan_negara_kaltim_01)` dan `disertai_dokumen(kb_misteri_01, skshhk_001)` (di Prolog & Neo4j).
* **Penjelasan**:
  - **CQ3 berubah**: `produk_kerajinan_01` kini bisa dilacak ke `hutan_negara_kaltim_01`, dan `produk_kursi_campuran_01` kini punya 2 asal hutan (`hutan_hak_jateng_01` dan `hutan_negara_kaltim_01`).
  - **CQ7 berubah**: alasan `"Asal hutan tidak tercatat"` hilang dari `kb_misteri_01`, `ko_campuran_01`, dan `produk_kerajinan_01`.
  - **CQ4 TIDAK berubah**: `produk_kerajinan_01` tetap tidak legal karena pemasoknya `pt_hutan_riau` sertifikatnya masih kedaluwarsa (`2025-06-15`) dan `produk_kerajinan_01` sendiri belum memiliki Dokumen Ekspor.

---

## 4. Antisipasi Tanya Jawab (5 Menit)
* **"Kenapa pakai `MERGE` bukan `CREATE` di Neo4j?"** → Supaya skrip bersifat *idempotent* (aman dijalankan ulang tanpa menduplikasi node/relasi), diperkuat dengan `CREATE CONSTRAINT ... IS UNIQUE`.
* **"Kenapa di Prolog butuh `Visited` pada `jalur_angkut/3`?"** → Prolog melakukan *depth-first search*; jika graf pengangkutan punya siklus (A→B→A), rekursi naif akan *infinite loop / stack overflow*. Neo4j menangani ini otomatis lewat *relationship isomorphism* dan `shortestPath`.
* **"Bagaimana cara membuktikan pewarisan kelas di Neo4j?"** → Melalui pola `(:Individual)-[:INSTANCE_OF]->(:Class)-[:IS_A*0..]->(:Class {nama: '...'})`, misalnya query `PemegangIzinHutan` otomatis menangkap individu `PBPHHutanNegara` dan `PemasokHutanHak`.
* **"Mengapa CQ8 di Cypher jauh lebih panjang dari Prolog?"** → Karena Cypher adalah bahasa query graf tanpa mekanisme definisi *rule* tersimpan yang bisa dipanggil ulang (*composable predicates*), sehingga logika legalitas rantai dan pengecualian DKP harus dituliskan ulang di dalam query CQ8.
