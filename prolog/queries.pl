% ==============================================================================
% DAFTAR QUERY COMPETENCY QUESTIONS (CQ1 - CQ8) - SWI-PROLOG
% Final Project RSBP 2026 - Kelompok 13 (Pasangan C)
%
% Cara menjalankan secara interaktif:
%   swipl prolog/svlk.pl
%   ?- sertifikat_pemegang_izin(P, S, No, Exp, Status).
%
% Cara menjalankan seluruh pengujian CQ1-CQ8 otomatis:
%   swipl -q -s prolog/queries.pl -g run_all_cqs -t halt
% ==============================================================================

:- consult('svlk.pl').

run_all_cqs :-
    writeln('======================================================================'),
    writeln('HASIL PENGUJIAN COMPETENCY QUESTIONS (CQ1 - CQ8) - MODEL SWI-PROLOG'),
    writeln('Domain: Legalitas Kayu dan Rantai Kustodi SVLK (Kelompok 13)'),
    writeln('======================================================================'),
    nl,
    run_stats,
    run_cq1,
    run_cq2,
    run_cq3,
    run_cq4,
    run_cq5,
    run_cq6,
    run_cq7,
    run_cq8.

run_stats :-
    findall(I, instance_of(I, _), Inds), length(Inds, NInd),
    findall(C, subkelas(C, _), SubCs), sort(['Entitas'|SubCs], AllCs), length(AllCs, NCls),
    format('[STATISTIK MODEL PROLOG] Jumlah Kelas: ~w | Jumlah Individu: ~w~n~n', [NCls, NInd]).

% CQ1: Sertifikat apa yang dimiliki pemegang izin tertentu dan sampai kapan masa berlakunya?
run_cq1 :-
    writeln('--- CQ1 (Fakta): Sertifikat Pemegang Izin Hutan & Masa Berlakunya ---'),
    forall(
        sertifikat_pemegang_izin(Pelaku, Sert, Nomor, MasaBerlaku, Status),
        format('  Pelaku: ~w | Sertifikat: ~w (~w) | Masa Berlaku: ~w | Status: ~w~n',
               [Pelaku, Sert, Nomor, MasaBerlaku, Status])
    ),
    writeln('  [Contoh query spesifik pt_rimba_borneo]:'),
    forall(
        sertifikat_pelaku(pt_rimba_borneo, Sert, Nomor, MasaBerlaku, Status),
        format('    -> ~w (~w), berlaku s.d. ~w [~w]~n', [Sert, Nomor, MasaBerlaku, Status])
    ),
    nl.

% CQ2: Dokumen angkutan apa yang menyertai suatu batch kayu?
run_cq2 :-
    writeln('--- CQ2 (Fakta): Dokumen Angkutan Penyerta Batch Kayu ---'),
    forall(
        dokumen_angkutan_batch(Batch, Dok, Jenis, Nomor),
        format('  Batch: ~w | Dokumen: ~w (~w - ~w)~n', [Batch, Dok, Jenis, Nomor])
    ),
    nl.

% CQ3: Dari asal hutan mana saja kayu pada suatu produk ekspor berasal, baik langsung maupun melalui rantai pengolahan?
run_cq3 :-
    writeln('--- CQ3 (Inferensi - Rekursif): Asal Hutan Produk Ekspor & Jalur Angkut ---'),
    forall(
        adalah_kelas(Produk, 'ProdukJadi'),
        (   setof(H, asal_hutan_kayu(Produk, H), DaftarHutan)
        ->  format('  Produk: ~w -> Asal Hutan: ~w~n', [Produk, DaftarHutan])
        ;   format('  Produk: ~w -> Asal Hutan: [TIDAK DITEMUKAN]~n', [Produk])
        )
    ),
    writeln('  [Jalur Pengangkutan 6 Simpul (tpn_kaltim_01 -> pelabuhan_tanjung_emas)]:'),
    forall(
        jalur_angkut(tpn_kaltim_01, pelabuhan_tanjung_emas, Jalur),
        (   length(Jalur, Panjang),
            format('    -> (~w simpul): ~w~n', [Panjang, Jalur])
        )
    ),
    nl.

% CQ4: Produk ekspor mana yang seluruh rantai pasoknya legal?
run_cq4 :-
    writeln('--- CQ4 (Inferensi - Validasi Rantai Rekursif): Produk Ekspor Rantai Legal ---'),
    writeln('  [LEGAL PENUH]:'),
    forall(
        produk_ekspor_legal(Produk),
        format('    + ~w~n', [Produk])
    ),
    writeln('  [TIDAK LEGAL / GAGAL VALIDASI RANTAI]:'),
    forall(
        (adalah_kelas(Produk, 'ProdukJadi'), \+ produk_ekspor_legal(Produk)),
        format('    - ~w~n', [Produk])
    ),
    nl.

% CQ5: Pemasok mana yang boleh memakai deklarasi mandiri dan mana yang tidak?
run_cq5 :-
    writeln('--- CQ5 (Inferensi, Pengecualian): Kelayakan Deklarasi Mandiri (DKP) ---'),
    writeln('  [BOLEH DEKLARASI MANDIRI]:'),
    forall(
        boleh_deklarasi_mandiri(Pelaku),
        format('    + ~w~n', [Pelaku])
    ),
    writeln('  [TIDAK BOLEH DEKLARASI MANDIRI]:'),
    forall(
        setof(Alasan, tidak_boleh_deklarasi_mandiri(Pelaku, Alasan), DaftarAlasan),
        format('    - ~w | Alasan: ~w~n', [Pelaku, DaftarAlasan])
    ),
    nl.

% CQ6: Batch mana yang memuat spesies CITES sehingga deklarasi mandiri tidak berlaku?
run_cq6 :-
    writeln('--- CQ6 (Inferensi, Pengecualian): Batch Memuat Spesies CITES ---'),
    forall(
        setof(Sp, memuat_spesies_cites(Batch, Sp), DaftarSp),
        (   atribut(Batch, kodeHS, HS),
            format('  Batch: ~w (HS ~w) | Spesies CITES: ~w -> Deklarasi Mandiri TIDAK BERLAKU~n',
                   [Batch, HS, DaftarSp])
        )
    ),
    nl.

% CQ7: Batch mana yang asal-usulnya tidak dapat dipastikan dari dokumen yang tersedia?
run_cq7 :-
    writeln('--- CQ7 (Informasi Tidak Lengkap - NAF \\+): Batch Asal-Usul Tidak Pasti ---'),
    forall(
        setof(Alasan, asal_usul_tidak_pasti(Batch, Alasan), DaftarAlasan),
        format('  Batch: ~w | Alasan: ~w~n', [Batch, DaftarAlasan])
    ),
    nl.

% CQ8: Eksportir mana yang belum memenuhi syarat penerbitan dokumen ekspor?
run_cq8 :-
    writeln('--- CQ8 (Informasi Tidak Lengkap - NAF \\+): Status Syarat Dokumen Ekspor ---'),
    writeln('  [MEMENUHI SYARAT]:'),
    forall(
        memenuhi_syarat_ekspor(Eks),
        format('    + ~w~n', [Eks])
    ),
    writeln('  [BELUM MEMENUHI SYARAT]:'),
    forall(
        setof(Alasan, belum_memenuhi_syarat_ekspor(Eks, Alasan), DaftarAlasan),
        format('    - ~w | Kekurangan: ~w~n', [Eks, DaftarAlasan])
    ),
    nl.
