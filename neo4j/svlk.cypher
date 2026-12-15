// ==============================================================================
// FINAL PROJECT RSBP 2026 - KELOMPOK 13 (PASANGAN C)
// Domain  : Legalitas Kayu dan Rantai Kustodi SVLK
// Model 2 : Knowledge Graph (Neo4j + Cypher) - Pola :Class / :Individual (TM-09)
// Catatan : Skrip 100% IDEMPOTENT (memakai CONSTRAINT + MERGE).
//           Aman dijalankan ulang berkali-kali tanpa duplikasi node/relasi.
//           Di Neo4j Browser, aktifkan "Enable multi statement query editor"
//           atau jalankan Blok 1 (Constraint) lalu Blok 2 (Data).
// ==============================================================================

// ------------------------------------------------------------------------------
// BLOK 1: CONSTRAINT KEUNIKAN NAMA (Neo4j 5.x)
// ------------------------------------------------------------------------------
CREATE CONSTRAINT class_nama_unique IF NOT EXISTS
FOR (c:Class) REQUIRE c.nama IS UNIQUE;

CREATE CONSTRAINT individual_nama_unique IF NOT EXISTS
FOR (i:Individual) REQUIRE i.nama IS UNIQUE;

// ------------------------------------------------------------------------------
// BLOK 2: TAKSONOMI KELAS (:Class dan :IS_A - 27 Kelas, 4 Level)
// ------------------------------------------------------------------------------
UNWIND [
  'Entitas',
  'PelakuUsaha', 'ObjekKayu', 'Dokumen', 'TitikSimpul', 'AsalHutan', 'Spesies',
  'PemegangIzinHutan', 'IndustriPengolahan', 'Pedagang',
  'KayuBulat', 'KayuOlahan', 'ProdukJadi',
  'DokumenAngkutan', 'Sertifikat', 'DokumenEkspor',
  'TempatPengumpulan', 'TempatPenampungan',
  'HutanNegara', 'HutanHak',
  'SpesiesNonCITES', 'SpesiesCITES',
  'PBPHHutanNegara', 'PemasokHutanHak', 'IndustriPrimer', 'EksportirProdukKayu', 'PedagangKayuHak'
] AS namaKelas
MERGE (:Class {nama: namaKelas});

// Relasi hierarki :IS_A (SubKelas -> SuperKelas)
UNWIND [
  ['PelakuUsaha', 'Entitas'],
  ['ObjekKayu', 'Entitas'],
  ['Dokumen', 'Entitas'],
  ['TitikSimpul', 'Entitas'],
  ['AsalHutan', 'Entitas'],
  ['Spesies', 'Entitas'],

  ['PemegangIzinHutan', 'PelakuUsaha'],
  ['IndustriPengolahan', 'PelakuUsaha'],
  ['Pedagang', 'PelakuUsaha'],

  ['KayuBulat', 'ObjekKayu'],
  ['KayuOlahan', 'ObjekKayu'],
  ['ProdukJadi', 'ObjekKayu'],

  ['DokumenAngkutan', 'Dokumen'],
  ['Sertifikat', 'Dokumen'],
  ['DokumenEkspor', 'Dokumen'],

  ['TempatPengumpulan', 'TitikSimpul'],
  ['TempatPenampungan', 'TitikSimpul'],

  ['HutanNegara', 'AsalHutan'],
  ['HutanHak', 'AsalHutan'],

  ['SpesiesNonCITES', 'Spesies'],
  ['SpesiesCITES', 'Spesies'],

  ['PBPHHutanNegara', 'PemegangIzinHutan'],
  ['PemasokHutanHak', 'PemegangIzinHutan'],
  ['IndustriPrimer', 'IndustriPengolahan'],
  ['EksportirProdukKayu', 'IndustriPengolahan'],
  ['PedagangKayuHak', 'Pedagang']
] AS pair
MATCH (sub:Class {nama: pair[0]}), (sup:Class {nama: pair[1]})
MERGE (sub)-[:IS_A]->(sup);

// Properti default pada tingkat :Class (untuk pola Default & Exception CQ5)
MATCH (c:Class {nama: 'PelakuUsaha'})     SET c.defaultDeklarasiMandiri = false;
MATCH (c:Class {nama: 'PemasokHutanHak'}) SET c.defaultDeklarasiMandiri = true;
MATCH (c:Class {nama: 'PedagangKayuHak'}) SET c.defaultDeklarasiMandiri = true;

// ------------------------------------------------------------------------------
// BLOK 3: INDIVIDU & ATRIBUT (59 :Individual - KONSISTEN DENGAN PROLOG)
// ------------------------------------------------------------------------------

// 3.1 Asal Hutan (4 individu)
UNWIND [
  {nama: 'hutan_negara_kaltim_01', kelas: 'HutanNegara', jenisHutan: 'Hutan Negara', lokasi: 'Kalimantan Timur'},
  {nama: 'hutan_negara_riau_01',   kelas: 'HutanNegara', jenisHutan: 'Hutan Negara', lokasi: 'Riau'},
  {nama: 'hutan_hak_jateng_01',    kelas: 'HutanHak',    jenisHutan: 'Hutan Hak',    lokasi: 'Jawa Tengah'},
  {nama: 'hutan_hak_kalbar_01',    kelas: 'HutanHak',    jenisHutan: 'Hutan Hak',    lokasi: 'Kalimantan Barat'}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.jenisHutan = row.jenisHutan,
    i.lokasi = row.lokasi
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.2 Spesies Kayu (5 individu)
UNWIND [
  {nama: 'spesies_meranti', kelas: 'SpesiesNonCITES', namaIlmiah: 'Shorea spp.',          statusCITES: 'Non-CITES'},
  {nama: 'spesies_jati',    kelas: 'SpesiesNonCITES', namaIlmiah: 'Tectona grandis',      statusCITES: 'Non-CITES'},
  {nama: 'spesies_sengon',  kelas: 'SpesiesNonCITES', namaIlmiah: 'Falcataria moluccana', statusCITES: 'Non-CITES'},
  {nama: 'spesies_ramin',   kelas: 'SpesiesCITES',    namaIlmiah: 'Gonystylus bancanus',  statusCITES: 'Apendiks II'},
  {nama: 'spesies_gaharu',  kelas: 'SpesiesCITES',    namaIlmiah: 'Aquilaria malaccensis', statusCITES: 'Apendiks II'}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.namaIlmiah = row.namaIlmiah,
    i.statusCITES = row.statusCITES
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.3 Pelaku Usaha (11 individu)
UNWIND [
  {nama: 'pt_rimba_borneo',      kelas: 'PBPHHutanNegara',     namaLengkap: 'PT Rimba Borneo Lestari',       pengecualian: false, alasan: null},
  {nama: 'pt_hutan_riau',        kelas: 'PBPHHutanNegara',     namaLengkap: 'PT Hutan Riau Makmur',          pengecualian: false, alasan: null},
  {nama: 'kth_jati_makmur',      kelas: 'PemasokHutanHak',     namaLengkap: 'KTH Jati Makmur Blora',         pengecualian: false, alasan: null},
  {nama: 'kth_ramin_barat',      kelas: 'PemasokHutanHak',     namaLengkap: 'KTH Ramin Barat Kapuas',        pengecualian: false, alasan: null},
  {nama: 'kth_sengketa_jatim',   kelas: 'PemasokHutanHak',     namaLengkap: 'KTH Sengketa Lestari Jatim',    pengecualian: true,  alasan: 'Status pembekuan izin / sengketa lahan'},
  {nama: 'ud_kayu_rakyat',       kelas: 'PedagangKayuHak',     namaLengkap: 'UD Kayu Rakyat Surakarta',      pengecualian: false, alasan: null},
  {nama: 'pt_sawmill_samarinda', kelas: 'IndustriPrimer',      namaLengkap: 'PT Sawmill Samarinda Sejahtera', pengecualian: false, alasan: null},
  {nama: 'pt_furniture_jepara',  kelas: 'EksportirProdukKayu', namaLengkap: 'PT Furniture Jepara Ekspor',    pengecualian: false, alasan: null},
  {nama: 'pt_ekspor_nusantara',  kelas: 'EksportirProdukKayu', namaLengkap: 'PT Ekspor Nusantara Timber',    pengecualian: false, alasan: null},
  {nama: 'pt_ekspor_baru',       kelas: 'EksportirProdukKayu', namaLengkap: 'PT Ekspor Baru Mandiri',        pengecualian: false, alasan: null},
  {nama: 'pt_ekspor_tunas',      kelas: 'EksportirProdukKayu', namaLengkap: 'PT Ekspor Tunas Karya',         pengecualian: false, alasan: null}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.namaLengkap = row.namaLengkap,
    i.pengecualianDeklarasi = row.pengecualian,
    i.alasanPengecualian = row.alasan
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.4 Titik Simpul Pengangkutan (10 individu)
UNWIND [
  {nama: 'tpn_kaltim_01',          kelas: 'TempatPengumpulan'},
  {nama: 'tpk_hutan_kaltim',       kelas: 'TempatPengumpulan'},
  {nama: 'tpk_antara_mahakam',     kelas: 'TempatPenampungan'},
  {nama: 'tpt_samarinda',          kelas: 'TempatPenampungan'},
  {nama: 'gudang_jepara',          kelas: 'TempatPenampungan'},
  {nama: 'pelabuhan_tanjung_emas', kelas: 'TempatPenampungan'},
  {nama: 'tpn_jateng_01',          kelas: 'TempatPengumpulan'},
  {nama: 'tpt_pedagang_solo',      kelas: 'TempatPenampungan'},
  {nama: 'tpn_kalbar_01',          kelas: 'TempatPengumpulan'},
  {nama: 'tpt_pontianak',          kelas: 'TempatPenampungan'}
] AS row
MERGE (i:Individual {nama: row.nama})
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.5 Objek Kayu / Batch (14 individu)
UNWIND [
  {nama: 'kb_meranti_01',            kelas: 'KayuBulat',  volume: 45.0, kodeHS: '4403.49'},
  {nama: 'ko_meranti_01',            kelas: 'KayuOlahan', volume: 28.5, kodeHS: '4407.25'},
  {nama: 'produk_panel_meranti_01',  kelas: 'ProdukJadi', volume: 20.0, kodeHS: '4412.31'},
  {nama: 'kb_jati_01',               kelas: 'KayuBulat',  volume: 18.0, kodeHS: '4403.49'},
  {nama: 'ko_jati_01',               kelas: 'KayuOlahan', volume: 12.0, kodeHS: '4407.29'},
  {nama: 'produk_meja_jati_01',      kelas: 'ProdukJadi', volume: 10.5, kodeHS: '9403.60'},
  {nama: 'kb_ramin_01',              kelas: 'KayuBulat',  volume: 12.0, kodeHS: '4403.49'},
  {nama: 'ko_ramin_01',              kelas: 'KayuOlahan', volume: 8.0,  kodeHS: '4407.29'},
  {nama: 'produk_lantai_ramin_01',   kelas: 'ProdukJadi', volume: 6.5,  kodeHS: '4409.29'},
  {nama: 'kb_gaharu_01',             kelas: 'KayuBulat',  volume: 2.5,  kodeHS: '1211.90'},
  {nama: 'kb_misteri_01',            kelas: 'KayuBulat',  volume: 15.0, kodeHS: '4403.99'},
  {nama: 'ko_campuran_01',           kelas: 'KayuOlahan', volume: 10.0, kodeHS: '4407.99'},
  {nama: 'produk_kerajinan_01',      kelas: 'ProdukJadi', volume: 5.0,  kodeHS: '4420.10'},
  {nama: 'produk_kursi_campuran_01', kelas: 'ProdukJadi', volume: 7.5,  kodeHS: '9401.69'}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.volume = row.volume,
    i.kodeHS = row.kodeHS
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.6 Sertifikat S-Legalitas (6 individu)
UNWIND [
  {nama: 'sert_slk_001', nomorDokumen: 'SLK-MUTU-001/2024', tanggalTerbit: '2024-03-01', masaBerlaku: '2027-03-01', penerbitLPVI: 'MUTU Certification'},
  {nama: 'sert_slk_002', nomorDokumen: 'SLK-TUV-002/2022',  tanggalTerbit: '2022-06-15', masaBerlaku: '2025-06-15', penerbitLPVI: 'TUV Rheinland'},
  {nama: 'sert_slk_003', nomorDokumen: 'SLK-MUTU-003/2024', tanggalTerbit: '2024-08-10', masaBerlaku: '2027-08-10', penerbitLPVI: 'MUTU Certification'},
  {nama: 'sert_slk_004', nomorDokumen: 'SLK-TUV-004/2025',  tanggalTerbit: '2025-01-20', masaBerlaku: '2028-01-20', penerbitLPVI: 'TUV Rheinland'},
  {nama: 'sert_slk_005', nomorDokumen: 'SLK-MUTU-005/2022', tanggalTerbit: '2022-11-30', masaBerlaku: '2025-11-30', penerbitLPVI: 'MUTU Certification'},
  {nama: 'sert_slk_006', nomorDokumen: 'SLK-TUV-006/2024',  tanggalTerbit: '2024-09-01', masaBerlaku: '2027-09-01', penerbitLPVI: 'TUV Rheinland'}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.nomorDokumen = row.nomorDokumen,
    i.tanggalTerbit = row.tanggalTerbit,
    i.masaBerlaku = row.masaBerlaku,
    i.penerbitLPVI = row.penerbitLPVI
WITH i
MATCH (c:Class {nama: 'Sertifikat'})
MERGE (i)-[:INSTANCE_OF]->(c);

// 3.7 Dokumen Angkutan (7 individu) & Dokumen Ekspor (2 individu)
UNWIND [
  {nama: 'skshhk_001',  kelas: 'DokumenAngkutan', jenisDokumen: 'SKSHHK',          nomorDokumen: 'SKSHHK-KT-2026-001',   tanggalTerbit: '2026-10-01', masaBerlaku: '2026-10-15'},
  {nama: 'skshhko_001', kelas: 'DokumenAngkutan', jenisDokumen: 'SKSHHKO',         nomorDokumen: 'SKSHHKO-SMD-2026-014', tanggalTerbit: '2026-10-20', masaBerlaku: '2026-11-05'},
  {nama: 'dkp_001',     kelas: 'DokumenAngkutan', jenisDokumen: 'DKP',             nomorDokumen: 'DKP-JTG-2026-009',     tanggalTerbit: '2026-10-05', masaBerlaku: '2026-11-05'},
  {nama: 'sakr_001',    kelas: 'DokumenAngkutan', jenisDokumen: 'SAKR',            nomorDokumen: 'SAKR-SLO-2026-021',    tanggalTerbit: '2026-10-18', masaBerlaku: '2026-11-01'},
  {nama: 'dkp_002',     kelas: 'DokumenAngkutan', jenisDokumen: 'DKP',             nomorDokumen: 'DKP-KLB-2026-004',     tanggalTerbit: '2026-09-10', masaBerlaku: '2026-10-10'},
  {nama: 'skshhko_002', kelas: 'DokumenAngkutan', jenisDokumen: 'SKSHHKO',         nomorDokumen: 'SKSHHKO-PTK-2026-007', tanggalTerbit: '2026-09-25', masaBerlaku: '2026-10-10'},
  {nama: 'skshhko_003', kelas: 'DokumenAngkutan', jenisDokumen: 'SKSHHKO',         nomorDokumen: 'SKSHHKO-RIU-2026-011', tanggalTerbit: '2026-10-12', masaBerlaku: '2026-10-27'},
  {nama: 'vlegal_001',  kelas: 'DokumenEkspor',   jenisDokumen: 'Dokumen V-Legal', nomorDokumen: 'VLG-ID-2026-00881',    tanggalTerbit: '2026-11-10', masaBerlaku: '2027-03-10'},
  {nama: 'vlegal_002',  kelas: 'DokumenEkspor',   jenisDokumen: 'Dokumen V-Legal', nomorDokumen: 'VLG-ID-2026-00882',    tanggalTerbit: '2026-11-15', masaBerlaku: '2027-03-15'}
] AS row
MERGE (i:Individual {nama: row.nama})
SET i.jenisDokumen = row.jenisDokumen,
    i.nomorDokumen = row.nomorDokumen,
    i.tanggalTerbit = row.tanggalTerbit,
    i.masaBerlaku = row.masaBerlaku
WITH i, row
MATCH (c:Class {nama: row.kelas})
MERGE (i)-[:INSTANCE_OF]->(c);

// ------------------------------------------------------------------------------
// BLOK 4: RELASI DOMAIN ANTARINDIVIDU (10 TIPE RELATIONSHIP)
// ------------------------------------------------------------------------------

// 4.1 :DIANGKUT_KE (Antartitik simpul - rantai 6 simpul di Jalur Kaltim)
UNWIND [
  ['tpn_kaltim_01',      'tpk_hutan_kaltim'],
  ['tpk_hutan_kaltim',   'tpk_antara_mahakam'],
  ['tpk_antara_mahakam', 'tpt_samarinda'],
  ['tpt_samarinda',      'gudang_jepara'],
  ['gudang_jepara',      'pelabuhan_tanjung_emas'],
  ['tpn_jateng_01',      'tpt_pedagang_solo'],
  ['tpt_pedagang_solo',  'gudang_jepara'],
  ['tpn_kalbar_01',      'tpt_pontianak'],
  ['tpt_pontianak',      'pelabuhan_tanjung_emas']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIANGKUT_KE]->(b);

// 4.2 :DIOLAH_MENJADI (Kayu sumber -> Kayu hasil)
UNWIND [
  ['kb_meranti_01',  'ko_meranti_01'],
  ['ko_meranti_01',  'produk_panel_meranti_01'],
  ['kb_jati_01',     'ko_jati_01'],
  ['ko_jati_01',     'produk_meja_jati_01'],
  ['ko_meranti_01',  'produk_meja_jati_01'],
  ['kb_ramin_01',    'ko_ramin_01'],
  ['ko_ramin_01',    'produk_lantai_ramin_01'],
  ['kb_misteri_01',  'ko_campuran_01'],
  ['ko_campuran_01', 'produk_kerajinan_01'],
  ['ko_jati_01',     'produk_kursi_campuran_01'],
  ['ko_campuran_01', 'produk_kursi_campuran_01']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIOLAH_MENJADI]->(b);

// 4.3 :DIPANEN_DARI (KayuBulat -> AsalHutan)
// Catatan: kb_misteri_01 sengaja tidak punya relasi ini (informasi tidak lengkap)
UNWIND [
  ['kb_meranti_01', 'hutan_negara_kaltim_01'],
  ['kb_jati_01',    'hutan_hak_jateng_01'],
  ['kb_ramin_01',   'hutan_hak_kalbar_01'],
  ['kb_gaharu_01',  'hutan_hak_kalbar_01']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIPANEN_DARI]->(b);

// 4.4 :DISERTAI_DOKUMEN (ObjekKayu -> Dokumen)
UNWIND [
  ['kb_meranti_01',           'skshhk_001'],
  ['ko_meranti_01',           'skshhko_001'],
  ['produk_panel_meranti_01', 'vlegal_001'],
  ['kb_jati_01',              'dkp_001'],
  ['ko_jati_01',              'sakr_001'],
  ['produk_meja_jati_01',     'vlegal_002'],
  ['kb_ramin_01',             'dkp_002'],
  ['ko_ramin_01',             'skshhko_002'],
  ['ko_campuran_01',          'skshhko_003']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DISERTAI_DOKUMEN]->(b);

// 4.5 :DIKELOLA_OLEH (TitikSimpul -> PelakuUsaha)
UNWIND [
  ['tpn_kaltim_01',          'pt_rimba_borneo'],
  ['tpk_hutan_kaltim',       'pt_rimba_borneo'],
  ['tpk_antara_mahakam',     'pt_rimba_borneo'],
  ['tpt_samarinda',          'pt_sawmill_samarinda'],
  ['gudang_jepara',          'pt_furniture_jepara'],
  ['pelabuhan_tanjung_emas', 'pt_furniture_jepara'],
  ['tpn_jateng_01',          'kth_jati_makmur'],
  ['tpt_pedagang_solo',      'ud_kayu_rakyat'],
  ['tpn_kalbar_01',          'kth_ramin_barat'],
  ['tpt_pontianak',          'pt_ekspor_nusantara']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIKELOLA_OLEH]->(b);

// 4.6 :MEMILIKI_SERTIFIKAT (PelakuUsaha -> Sertifikat)
// Catatan: pt_ekspor_baru sengaja tidak punya relasi sertifikat
UNWIND [
  ['pt_rimba_borneo',      'sert_slk_001'],
  ['pt_hutan_riau',        'sert_slk_002'],
  ['pt_sawmill_samarinda', 'sert_slk_003'],
  ['pt_furniture_jepara',  'sert_slk_004'],
  ['pt_ekspor_nusantara',  'sert_slk_005'],
  ['pt_ekspor_tunas',      'sert_slk_006']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:MEMILIKI_SERTIFIKAT]->(b);

// 4.7 :BERJENIS_SPESIES (ObjekKayu -> Spesies)
UNWIND [
  ['kb_meranti_01',            'spesies_meranti'],
  ['ko_meranti_01',            'spesies_meranti'],
  ['produk_panel_meranti_01',  'spesies_meranti'],
  ['kb_jati_01',               'spesies_jati'],
  ['ko_jati_01',               'spesies_jati'],
  ['produk_meja_jati_01',      'spesies_jati'],
  ['produk_meja_jati_01',      'spesies_meranti'],
  ['kb_ramin_01',              'spesies_ramin'],
  ['ko_ramin_01',              'spesies_ramin'],
  ['produk_lantai_ramin_01',   'spesies_ramin'],
  ['kb_gaharu_01',             'spesies_gaharu'],
  ['kb_misteri_01',            'spesies_sengon'],
  ['ko_campuran_01',           'spesies_sengon'],
  ['produk_kerajinan_01',      'spesies_sengon'],
  ['produk_kursi_campuran_01', 'spesies_jati'],
  ['produk_kursi_campuran_01', 'spesies_sengon']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:BERJENIS_SPESIES]->(b);

// 4.8 :DIPASOK_OLEH (KayuBulat/KayuOlahan -> PelakuUsaha)
UNWIND [
  ['kb_meranti_01',  'pt_rimba_borneo'],
  ['ko_meranti_01',  'pt_sawmill_samarinda'],
  ['kb_jati_01',     'kth_jati_makmur'],
  ['ko_jati_01',     'ud_kayu_rakyat'],
  ['kb_ramin_01',    'kth_ramin_barat'],
  ['kb_gaharu_01',   'kth_ramin_barat'],
  ['ko_ramin_01',    'pt_ekspor_nusantara'],
  ['kb_misteri_01',  'pt_hutan_riau'],
  ['ko_campuran_01', 'pt_hutan_riau']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIPASOK_OLEH]->(b);

// 4.9 :DIPRODUKSI_OLEH (ProdukJadi -> EksportirProdukKayu)
UNWIND [
  ['produk_panel_meranti_01',  'pt_furniture_jepara'],
  ['produk_meja_jati_01',      'pt_furniture_jepara'],
  ['produk_lantai_ramin_01',   'pt_ekspor_nusantara'],
  ['produk_kerajinan_01',      'pt_ekspor_baru'],
  ['produk_kursi_campuran_01', 'pt_ekspor_tunas']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:DIPRODUKSI_OLEH]->(b);

// 4.10 :BERADA_DI (ObjekKayu -> TitikSimpul)
UNWIND [
  ['kb_meranti_01',           'tpn_kaltim_01'],
  ['ko_meranti_01',           'tpt_samarinda'],
  ['produk_panel_meranti_01', 'pelabuhan_tanjung_emas'],
  ['kb_jati_01',              'tpn_jateng_01'],
  ['ko_jati_01',              'tpt_pedagang_solo'],
  ['produk_meja_jati_01',     'pelabuhan_tanjung_emas'],
  ['kb_ramin_01',             'tpn_kalbar_01'],
  ['ko_ramin_01',             'tpt_pontianak']
] AS pair
MATCH (a:Individual {nama: pair[0]}), (b:Individual {nama: pair[1]})
MERGE (a)-[:BERADA_DI]->(b);
