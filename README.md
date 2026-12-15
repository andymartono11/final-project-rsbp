# Final Project RSBP 2026 — Kelompok 13 (Pasangan C)

**Studi Komparatif Model Representasi Pengetahuan pada Domain Legalitas Kayu dan Rantai Kustodi SVLK**

Mata Kuliah: Rekayasa Sistem Berbasis Pengetahuan (Kelas E)  
Dosen Pengampu: Nurul Fajrin Ariyani, S.Kom., M.Sc.

## Anggota Kelompok 13

| NRP | Nama | Fokus Kontribusi |
| :--- | :--- | :--- |
| 5025241238 | Malvin Jonathan | Skema konsep & relasi bersama; rule rekursif & negation-as-failure di Prolog; matriks CQ & analisis perbandingan |
| 5025241191 | Antonius Andy Martono | Fakta & rule dasar Prolog (CQ1–CQ4); pengujian seluruh query Prolog dan dokumentasi hasil |
| 5025241244 | Sinurat, Federico | Skrip Cypher idempotent (`CONSTRAINT` + `MERGE`, pola `:Class`/`:Individual`); query Cypher CQ1–CQ4 |
| 5025241230 | Mohammad Najib Bahrudin | Akuisisi pengetahuan dari regulasi SVLK & daftar individu; query Cypher CQ5–CQ8; laporan & dokumentasi repositori |

---

## Pasangan Model yang Dibandingkan (Pasangan C)
1. **Model 1 — Rule-Based System (`SWI-Prolog`)**: `prolog/svlk.pl`
2. **Model 2 — Knowledge Graph (`Neo4j + Cypher`)**: `neo4j/svlk.cypher`

Kedua model merepresentasikan domain yang **identik** dengan penamaan yang konsisten: **27 kelas (4 level hierarki)**, **59 individu**, dan **10 tipe relasi domain** (+ `:IS_A` dan `:INSTANCE_OF`).

---

## Struktur Repositori

```text
rsbp/
├── FP_RSBP_2026_Rilis (2).pdf   # Ketentuan Final Project RSBP 2026
├── ProposalFP_Kelompok13.pdf    # Proposal Domain & CQ Kelompok 13
├── README.md                    # Dokumentasi repositori & panduan eksekusi
├── prolog/
│   ├── svlk.pl                  # Basis pengetahuan SWI-Prolog (fakta + 14 rules)
│   ├── queries.pl               # Skrip pengujian otomatis CQ1–CQ8
│   └── results.txt              # Hasil eksekusi aktual CQ1–CQ8 di SWI-Prolog
├── neo4j/
│   ├── svlk.cypher              # Skrip build Knowledge Graph (CONSTRAINT + MERGE idempotent)
│   ├── queries.cypher           # Daftar query Cypher CQ1–CQ8 + verifikasi idempotency
│   └── screenshots/             # Tangkapan layar hasil query di Neo4j Browser
└── docs/
    ├── laporan_kelompok13.md    # Laporan lengkap Final Project (≤10 halaman)
    └── panduan_demo.md          # Skrip demo 20 menit & latihan modifikasi langsung
```

---

## Cara Menjalankan

### 1. Model SWI-Prolog

**Opsi A — Terminal Lokal (SWI-Prolog CLI):**
```bash
# Menjalankan seluruh pengujian CQ1–CQ8 sekaligus:
swipl -q -s prolog/queries.pl -g run_all_cqs -t halt

# Masuk mode interaktif (untuk demo & live modification):
swipl prolog/svlk.pl
```
Contoh query interaktif di prompt `?-`:
```prolog
?- sertifikat_pemegang_izin(P, S, No, Exp, Status).
?- asal_hutan_kayu(produk_meja_jati_01, H).
?- jalur_angkut(tpn_kaltim_01, pelabuhan_tanjung_emas, Jalur).
?- produk_ekspor_legal(P).
?- boleh_deklarasi_mandiri(P).
?- memuat_spesies_cites(B, Sp).
?- asal_usul_tidak_pasti(B, Alasan).
?- belum_memenuhi_syarat_ekspor(E, Alasan).
```
> **Tips Live Modification saat Demo:** Setelah mengedit `prolog/svlk.pl`, cukup ketik `make.` di prompt `swipl` untuk me-reload perubahan tanpa keluar dari terminal.

**Opsi B — SWISH (Browser, tanpa instalasi):**
1. Buka `https://swish.swi-prolog.org/` → klik **Create a Program**.
2. Salin seluruh isi `prolog/svlk.pl` ke panel kiri.
3. Ketik query pada panel kanan bawah lalu klik **Run!**.

---

### 2. Model Neo4j + Cypher

1. Buka **Neo4j Desktop 2** (atau Neo4j AuraDB), buat/jalankan database lokal (Neo4j 5.x), lalu buka **Neo4j Browser**.
2. Di pengaturan Neo4j Browser (ikon gerigi / Settings), centang **Enable multi statement query editor** agar seluruh isi `neo4j/svlk.cypher` dapat dijalankan sekaligus *(atau jalankan Blok 1 Constraint terlebih dahulu, lalu Blok 2–4 Data)*.
3. Salin dan jalankan isi `neo4j/svlk.cypher`.
4. Jalankan ulang `neo4j/svlk.cypher` sekali lagi untuk membuktikan sifat **idempotent** (`MERGE`): jalankan query verifikasi awal di `neo4j/queries.cypher` dan pastikan jumlah tetap **27 `:Class`** dan **59 `:Individual`**.
5. Jalankan query **CQ1–CQ8** dari `neo4j/queries.cypher` satu per satu dan simpan tangkapan layar hasilnya di `neo4j/screenshots/`.
