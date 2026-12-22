# Stage 56 — Genetics v2 (multi-locus + quantitative size + probability forecast)

Date: 2026-12-22. Meningkatkan Genetics v1 (dua alel template) menjadi model
lima lokus diploid + satu lokus kuantitatif.

## Lokus & dominansi
- `color`: silver < sakura < gold < sunkist < platinum < blue (alel dengan rank
  lebih tinggi diekspresikan).
- `pattern`: dalmatian (0) < calico (1) < solid (2); pola calico membuat warna
  efektif `calico` untuk pemilihan visual.
- `tail`: lyre (0) < veil (1) < round (2).
- `dorsal`: sail (0) < short (2).
- `body`: `balloon` dominan terhadap `normal` (cukup satu alel balloon).
- `size`: QTL kuantitatif aditif (dua alel float 0..1 per parent); alel anak
  satu dari tiap parent; memengaruhi `adult_length` anak
  (`avg_parent_length × (0.88 + 0.24 × size_score)` clamp .45..78).
- Semua lokus diwarisi independen: satu alel acak dari sire + satu dari dam
  per lokus (berbasis hash per anak/lokus). Sex tetap 50/50.
- Tidak ada mutasi de novo di v2; carrier resesif muncul lewat kombinasi.

## Starter pairs (heterozigot)
| Ikan | color | pattern | tail | dorsal | body | size |
|---|---|---|---|---|---|---|
| Molly 01 F | platinum/sakura | solid/calico | round/veil | short/sail | balloon/normal | .45/.55 |
| Molly 02 M | blue/gold | solid/dalmatian | round/lyre | short/short | balloon/normal | .50/.60 |
| Molly 03 M | gold/silver | solid/dalmatian | round/veil | short/sail | normal/normal | .50/.55 |
| Molly 04 F | sunkist/gold | solid/calico | round/lyre | short/sail | balloon/balloon | .45/.50 |

Add fish membuat lokus homozigot dari template yang dipilih.
`custom`/legacy v1 genome `{alleles:[expressed, hidden]}` otomatis di-upgrade
ke pasangan lokus dari traits template expressed/hidden (`_loci_from_template_pair`).
Sanitize memvalidasi semua nilai alel, clamps size.

## Resolver fenotipe
`traits_from_loci(loci)` → `{color, pattern, tail, dorsal, body}`;
`resolve_template_from_loci(loci)` memilih template 0..12 dengan skor traits
(color 3, pattern 3, tail 2, dorsal 2, body 2; tie-break indeks kecil).
Template adalah visual terdekat; genotipe lengkap tetap tersimpan di
`genome.loci`.

## Forecast persentase
`TSModel.cross_forecast(sire, dam)`:
- Menghasilkan semua gamet 2^5 = 32 per parent untuk 5 lokus (duplikat tetap
  dihitung sebagai probabilitas), 1024 kombinasi offspring.
- Mengelompokkan hasil berdasarkan template fenotipe dan menghitung persentase
  (`chance` 0..1, `percent` 0..100; total 100%).
- `size_score` rata-rata alel size keempat parent → label small/medium/large.
- UI Breed Forecast menampilkan `Genetics (5 loci): <tipe> <persen>, ... · sex
  50/50 · growth QTL: <size_label>`.
- Fish Card menampilkan lokus lengkap: `colour a/b · pattern a/b · tail a/b ·
  dorsal a/b · body a/b · size x.xx/y.yy`.

## Test
Lifecycle 31/0: anak mewarisi satu alel per lokus dari tiap parent; forecast
memiliki ≥2 outcome dan total persentase 100 ±0.01. UI/core lolos. Semua 14
suite dijalankan ulang; Windows/Android rebuilt.
