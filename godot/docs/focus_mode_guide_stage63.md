# Stage 63 — Mode Fokus, Tools Drawer & Panduan Bertahap

Date: 2026-12-23. Mengurangi kepadatan HUD dan mengubah misi menjadi pengajaran
langkah-demi-langkah yang terasa seperti game.

## Kenapa menu terasa terlalu banyak
Semua fitur (stats kimia, setup, 12 ikon aksi, misi, breeding, editor, toko,
daily, journal, foto, pengaturan) tampil bersamaan di level yang sama. Pemain
tidak punya satu fokus visual. Solusinya bukan menghapus fitur, tetapi
**progressive disclosure**:
- default **Mode Fokus** hanya menampilkan hal yang dibutuhkan sekarang;
- fitur lain berada di satu **Tools** drawer dan panel bisa dibuka/tutup;
- **Panduan** mengajarkan satu langkah berikutnya beserta hadiah koin.

## Mode Fokus vs Mode Lengkap
- Preferensi disimpan di `user://tanksim_ui.cfg` (`[ui] focus_mode`), default
  `true` bila file belum ada (install baru/upgrade otomatis Fokus).
- Mode Fokus:
  - title bar hanya menampilkan **tank selector + Tools ▾**; 10 tombol lama
    (`My Tanks, Graphics, Missions, Breed, Editor, Daily, Photo, Journal,
    Orders, Decor`) disembunyikan (`title_full_buttons`);
  - `stats_panel`, `setup_panel`, `missions_panel`, `zoom_hbox` disembunyikan;
  - tampil **Goal Card** customer order di atas tengah;
  - tampil **Coach Card Panduan** di kiri atas;
  - tampil **dock bawah**: pesan terakhir + tombol besar **Feed, Water, Orders,
    Shop, Tools**;
  - `Tools` drawer tetap ada di kedua mode.
- Mode Lengkap: seluruh tombol, stats, setup, missions, dan zoom kembali
  seperti sebelumnya; dock/coach disembunyikan. Bisa berpindah bolak-balik via
  drawer **Tampilan: Fokus ↔ Lengkap** tanpa kehilangan progres.
- Menu bisa tampil/tidak:
  - `Tools ▾` → grid panel Care & Critters / Tank & Breeding / App;
  - **Water Lab (stats)** dan **Tank Setup** toggle sementara di Mode Fokus
    (menutupnya mengembalikan Coach Card);
  - **Tampilkan Panduan** memunculkan kembali coach setelah tombol **Nanti**;
  - semua panel modal tetap punya tombol Close sendiri.

## Panduan Bertahap (`TSModel.GUIDE_STEPS`, 11 langkah)
State per tank: `sim.guideDone` (array id selesai), `sim.guideFlags`
(`fishcard`, `journal`), `sim.stats.guide_steps`. `check_guide(record)` maju
berurutan; langkah pertama yang belum memenuhi syarat menghentikan penilaian.
Setiap langkah selesai langsung memberi koin dan dicatat di journal.

| # | id | Judul | Syarat | CTA | Reward |
|---|---|---|---|---:|---:|
| 1 | feed | Beri makan pertama | `stats.feeds >= 1` | Feed sekarang | 20 |
| 2 | water | Segarkan air | `stats.waters >= 1` | Ganti air | 20 |
| 3 | fishcard | Kenali ikanmu | flag `fishcard` (membuka Fish Card) | Lihat ikan pertama | 15 |
| 4 | daily | Ambil hadiah Daily | `stats.daily_claims >= 1` | Buka Daily | 25 |
| 5 | orders | Kirim ikan ke pelanggan | `ordersCompleted >= 1` | Buka Orders | 25 |
| 6 | fishshop | Beli ikan pertama | `stats.bought_fish >= 1` | Buka Fish Shop | 35 |
| 7 | decor | Dapatkan ornamen | `ownedOrnaments` tidak kosong / `bought_ornaments >= 1` | Buka Decor | 25 |
| 8 | editor | Pasang ornamenmu | `stats.ornaments_placed >= 1` (menaruh item ornament di editor) | Buka Editor | 30 |
| 9 | breed | Pilih pasangan breeding | `sim.breedPair` terisi atau `births>=1` | Buka Breed | 35 |
| 10 | photo | Abadikan akuariummu | `stats.photos >= 1` | Buka Photo Mode | 20 |
| 11 | journal | Lihat perjalananmu | flag `journal` (membuka Journal) | Buka Journal | 15 |

Total reward panduan 265 koin; cukup untuk membeli ikan dan ornamen sehingga
pemain belajar urutan: rawat → Daily → order → beli ikan → ornamen → editor →
breed → foto → journal. Setelah semua selesai coach menampilkan pesan bebas
bermain dan CTA Journal.

## UI / hooks
- `_build_focus_ui` membuat `focus_dock`, `guide_card`, `focus_tools_panel`.
- `_set_focus_mode(on, save)` menerapkan visibilitas; `_load_ui_prefs` /
  `_save_ui_prefs` menyimpan preferensi.
- `_toggle_focus_tools`, `_refresh_focus_tools`, `_focus_tools_action(kind)`
  untuk semua aksi Tools termasuk toggle stats/setup, mode, dan guide.
- `_refresh_guide_card` selalu memperbarui label; tampil hanya jika fokus, tidak
  disembunyikan, dan tidak terhalang editor/photo/stats/setup/tools/library.
- `_on_guide_cta_pressed` memanggil aksi yang sesuai; hook progres ada di
  `_tick_active` (guide check), `_open_fish_card` (flag fishcard),
  `_open_journal_panel` (flag journal), `_on_daily_claim`, `_on_fish_chosen`
  delivery, `_on_buy_ornament`, `_editor_add_item` (ornaments_placed),
  `_confirm_breed_pair`, `_take_photo`, `_close_photo_mode`.
- `_set_msg` mencerminkan pesan ke `focus_msg_label` di dock.
- `focus_dock`/`guide_card`/`focus_tools_panel` ikut disembunyikan saat membuka
  Editor atau Photo Mode dan dipulihkan saat ditutup.
- QA hook `GODOT_UI_STATE=tools` membuka Tools drawer setelah mode diterapkan.

## Test & QA
- Lifecycle **52/0** termasuk 4 check baru: panduan mulai dari feed tanpa
  hadiah; feed menyelesaikan langkah 1 (+20 koin); flag fishcard tidak
  dilompati sebelum water; water lalu fishcard selesai berurutan (+20+15).
- UI test (regresi lama dijalankan di Mode Lengkap): saat akhir diuji Mode
  Fokus:
  - dock + coach tampil; stats/setup/missions/tombol judul ekstra/zoom
    tersembunyi;
  - coach mulai “1 / 11 — Beri makan pertama”;
  - CTA Feed memberi koin dan maju ke “Segarkan air”; CTA Water maju ke
    “Kenali ikanmu”; CTA fishcard membuka Fish Card dan maju ke “Daily”;
  - Tools drawer menampilkan grup tools dan menyembunyikan coach;
  - Tools > Water Lab menampilkan stats sementara; mematikannya mengembalikan
    coach; Nanti menyembunyikan coach; Tools > Tampilkan Panduan
    mengembalikannya;
  - toggle Mode Lengkap memulihkan semua panel/tombol; toggle kembali ke Fokus
    menyembunyikan HUD padat lagi.
- Screenshot desktop 1280×720 dengan install baru (file cfg UI belum ada)
  memverifikasi default Fokus: title bar tank+Tools, coach kiri atas, Goal
  Card tengah atas, dock bawah; serta Tools drawer berisi semua panel.
- Semua 14 suite dijalankan ulang; Windows/Android rebuilt.
