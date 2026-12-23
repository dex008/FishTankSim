# Referensi Teknis TankSim — Fish Tank Simulator

Status: Stage 54 (Desember 2026). Dokumen ini menjelaskan arsitektur, data,
sistem runtime, test, dan proses build. Untuk cara bermain lihat
[PANDUAN_PENGGUNA_TANKSIM.md](PANDUAN_PENGGUNA_TANKSIM.md).

---

## 1. Stack & lokasi repo

- Engine: **Godot 4.8 stable**, GDScript, renderer `gl_compatibility`
  (`project.godot` memakai compatibility untuk desktop dan mobile).
- Repo: `C:\Users\eddys\TankSim`; branch `main`.
- Proyek Godot: `godot/` (res://).
- Output build:
  - Windows: `godot/build/windows/TankSimGodotPrototype.exe`, `.pck`,
    `.console.exe` (gitignored).
  - Android: `godot/build/android/TankSimGodotPrototype-debug.apk`.
  - Distribusi: `dist/TankSimGodot-0.2.3-windows-x64.zip`,
    `dist/TankSimGodot-0.2.3-debug.apk`, `dist/SHA256SUMS.txt`.
- Scratch/QA sementara: `_molly_tmp/` (tidak di-commit).

## 2. Peta file utama

| File | Tanggung jawab |
|---|---|
| `main.gd` | Root scene. Input kamera/tap, runtime world binding, semua UI panel/overlay, action handlers, settings, library UI. |
| `scripts/data.gd` | Konstanta statis: preset tank, makanan, efek pakan, substrat, filter, lampu, CO₂, tanaman, stage hidup, waktu, label. |
| `scripts/model.gd` | Logika murni tanpa scene: record tank, sanitize/normalize, save/load, backup, tick kimia, feeding, water change, lifecycle, breeding/genetika, Care XP, misi? (misi di main; data misi di sim). |
| `scripts/world.gd` | Scene 3D: tank, substrat, hardscape, tanaman, ikan, makanan, filter, lampu, caustics/ray/particles, update gerak ikan, mood bubble, filter flow. |
| `scripts/molly_hybrid_visual.gd` | Visual hybrid molly: kit mesh, atlas, material shader, fin anchors, swim uniforms, eye shader, recipe → parameter. |
| `scripts/sound_manager.gd` | `TSSound`: ambient loop + pool SFX + enabled/volume. |
| `shaders/molly_hybrid.gdshader` | Vertex swim/root-inverse deformation + procedural colour/pola + atlas alpha/PBR. |
| `shaders/molly_eye.gdshader`, `molly_visual.gdshader`, `molly_fish.gdshader` | Material pendukung/legacy. |
| `shaders/plant_sway.gdshader` | Plant sway vertex shader. |
| `tools/test_*.gd` | 14 suite test headless (lihat §9). |
| `assets/` | Model/tekstur hybrid molly, ikon UI, action icons, audio WAV, material. |
| `docs/` | Dokumen per stage + panduan ini. |

## 3. Fase inisialisasi (`main.gd`)

1. `_ready()`: set `_lib_path`, baca env QA (`GODOT_LIBRARY_PATH`,
   `GODOT_CAPTURE`, `GODOT_CAPTURE_AFTER`, `GODOT_UI_STATE`,
   `GODOT_DEBUG_PRESET`, `GODOT_DEBUG_LIGHT`), load library.
2. `sanitize_record` semua tank; `TSModel.migrate_starter_rosters(library)`
   (sekali: tank rosterVersion<2 dengan >4 ikan → reset ke 2 pasang) dan save.
3. Pilih active tank valid; `_setup_env_camera()`, buat `world_root`, `_setup_ui()`,
   `_setup_dialogs()`, `_load_graphics_settings()`, buat `TSSound`, lalu
   `_bind_runtime(rec0)`.
4. `_bind_runtime()` membuat/menyiapkan `TSWorld`, memanggil `build(rec)` /
   `sync_from_record`, set `_last_care_level`, `_layout_ui.call_deferred()`,
   `_apply_graphics_settings()`, `_refresh_missions_panel()` (hide bila
   `guide_closed`).
5. Loop `_process` melakukan tick simulasi sesuai akumulasi waktu nyata ×
   `time_scale`, update world, panel stats, Fish Card, dll.

## 4. Model data

### 4.1 Library & record

`library = {version, activeTankId, tanks: [record...]}` disimpan JSON di
`user://tanksim_library.json` (`TSModel.LIBRARY_PATH`). Backup memakai format
`fishtanksim-backup` dan envelope metadata.

Record tank berisi:

```text
id, name, presetId, aquascape, createdAt, updatedAt, layoutSeed,
fish,                   # legacy counts {angel, platy, tetra}; fish_count() pakai individuals bila ada
sim,                    # kimia + peralatan + state game
plantHealth,            # {spesies: 0..1}
individuals,            # array individu (sumber kebenaran ikan)
customLayout,           # opsional array item aquascape editor {id,kind,type,x,z,yaw,scale,seed}
simTimeHours, births, deaths, careXP, careLevel, rehomed, removed
```

`sim` berisi antara lain: `temp, ph, o2, co2, nh3, no2, no3, fert, rootTabs,
foodClock, light, filter, air, co2On, lightDim, substrate, filterType,
co2System, lightModel, missions, breedPair, breedingLog, discovered,
rosterVersion`.

### 4.2 Individual

```text
id, template (0..12), name, sex ("M"/"F"), stage (fry/juvenile/subadult/adult),
age_days, length, adult_length, health, alive, parents [id...],
generation, gravid_days (0..3), gravid_sire, breed_cooldown, lifespan_days,
color_boost, growth_boost, satiety (0..1),
condition (""|ich|finrot|dropsy), disease_days, treatment_days,
genome {loci:{color:[a,b], pattern:[a,b], tail:[a,b], dorsal:[a,b], body:[a,b], size:[x,y]}}
```

- `template` adalah hasil `resolve_template_from_loci(genome.loci)` yang
  dipakai `TSWorld._spawn_fish()`. `individual_loci(ind)` mengembalikan lokus
  tervalidasi; genome v1 `{alleles:[expressed,hidden]}` di-upgrade ke lokus
  dengan `_loci_from_template_pair()`.
- Stage thresholds: `<3 fry, <7 juvenile, <12 subadult, >=12 adult`.
- Bobot bioload: fry .18, juvenile .45, subadult .76, adult 1.0.

### 4.3 Starter roster (`_make_starter_individuals`)

Jika `total > 0`, selalu 4 adult (2M+2F):

| Nama | template | sex | alleles | length |
|---|---:|---|---|---:|
| Molly 01 | 0 | F | [0, 5] | 0.64 |
| Molly 02 | 1 | M | [1, 4] | 0.60 |
| Molly 03 | 4 | M | [4, 3] | 0.60 |
| Molly 04 | 2 | F | [2, 6] | 0.62 |

`create_tank_record` memanggil `update_discoveries(record)` lalu set
`sim.rosterVersion=2`. `reset_starter_roster` mengganti individuals, mereset
births/deaths, menghapus `breedPair`, `breedingLog`, `discovered`, dan
menandai `rosterVersion=2`. Tombol **Reset fish** di kartu My Tanks memanggil
ini; `migrate_starter_rosters(library)` menjalankan sekali saat startup untuk
tank lama.

### 4.4 Add fish

`TSModel.add_fish(record, template_index=-1, sex_override="", age_days=30.0)`:
`stage_for_age`/`length_for_age`, membuat genome homozigot `[ti, ti]`, health
.95, generation 0. UI Add fish memilih 13 template + slider umur 0–60 hari,
preview load/capacity memakai `TSData.STAGE_WEIGHT`.

## 5. Simulasi & gameplay

### 5.1 Kimia air (`TSModel.tick_sim`)

Dipanggil tiap tick dari main dengan `(record, dims, step)`. Faktor:
filter flow/bio/mech, substrat (`ph/kh/nh3/no3/tds`), aquascape chemistry,
tanaman (CO₂/NO₃/O₂ + decay), lampu, aerator, overstock, waktu. Mengembalikan
`{plants:{factors, avg, label}, fishStatus, fishColor}`. Tick kimia memakai
substep; mode 1s=6h adalah perkiraan.

### 5.2 Feeding & water change

- `TSModel.feed(record, food_kind="mix")`: menaikkan NH₃/NO₃ sesuai volume
  (faktor 36/water_l clamp .45..2.2), `foodClock=1`, boost color/growth/
  health/satiety per `FOOD_EFFECTS` (fallback mixed). `main._on_feed_pressed`
  memanggil `world.add_food(food_choice)` (mesh pakan 3D) dan sinkronisasi.
- `TSModel.water_change(record, percent)`: fraksi clamp .05..0.90; kali
  `(1-frac)` untuk `nh3,no2,no3,fert,rootTabs,foodClock`; O₂→7.9, CO₂→3, pH→7,
  temp→25.2 dengan lerp parsial. +18 XP.

### 5.3 Lifecycle & kesehatan

`TSModel.advance_life(record, days)`:
- umur, stage, panjang target per stage, health (+.012/day normal, turun saat
  overstock/usai/kelaparan), satiety `-= days*(.20+.03*over)`, ambang lapar .25
  (penalti hingga .28/day di nol), kematian health<=0.
- `events = {births, deaths, stage_ups, changed, over, birth_details}`.
- breeding: lihat §5.4.
- kooldown dan gravid diperbarui; `simTimeHours += days*24`.
- Roster kapasitas: `TSModel.stocking_status` (lihat `lifecycle_capacity_stage31.md`).

### 5.4 Genetika & breeding

- `set_breed_pair(record, sire_id, dam_id)` memvalidasi adult M/F hidup, health
  batas (sire>.45, dam>.55), menyimpan `sim.breedPair={sire,dam}`; bila dam
  belum gravid/cooldown, mulai `gravid_days=.001`, `gravid_sire=sire`.
- `clear_breed_pair(record)` erase pair.
- Di `advance_life`, saat kelahiran: sire dicari dari `gravid_sire` lebih dulu,
  lalu pair aktif (jika dam cocok), lalu fallback hash. Anak:
  - pilih satu alel dari masing-masing parent (`allele_s`, `allele_d`),
    ekspresi salah satu 50/50 (`template`),
  - `genome.alleles=[allele_s,allele_d]`, sex 50/50 hash, generation
    max(parent gen)+1, parents `[dam_id, sire_id]`,
  - boost anak = boost dam × .5, panjang dewasa rata-rata parent, kesehatan .9,
    satiety 1, lifespan 80..99.
- Litter `clampi(2 + int(health*4) - int(over*5), 1, 7)`; gestasi 3 hari;
  setelah lahir dam cooldown 4 hari, health -0.06.
- Bila `breedPair` aktif, auto-pair hanya untuk dam itu dengan sire pilihan;
  betina lain tidak auto-pair. Tanpa pair, adult sehat auto-pair.
- `breedingLog` (cap 20) mencatat `{day, dam, sire, dam_id, sire_id, litter,
  generation}`; UI menampilkan 5 terakhir.
- `update_discoveries(record)` menandai template semua ikan hidup ke
  `sim.discovered`; dipanggil saat create, kelahiran, reset, dan saat membuka
  Breeder/Collection.

### 5.5 Daily Care & ekonomi (Stage 57)
- `TSModel.ensure_daily_missions(record, date)` membuat 3 misi harian dari hash
  tanggal (feed target2 reward15, water target1 reward20, satu rotasi
  dose/add/birth). State `sim.dailyDate/dailyMissions/dailyProgress/
  dailyBonusClaimed/coins/careStreak/lastClaimDayNum`.
- `daily_progress(record,key,amount,date)` dipanggil dari feed, water change,
  add fish, fertilizer/root tabs, dan kelahiran.
- `daily_claim(record,index,date)` memvalidasi progress, menambah koin + bonus
  semua misi (+20) + streak bonus (min(streak×2,20)); streak memakai nomor hari
  UTC dari tanggal misi.
- `SHOP_ITEMS` dan `buy_shop_item`: polish 30 (NH3/NO2 ×.6, NO3 ×.7, O2 +.6),
  tonic 35 (health +.10 semua hidup), colorboost 40 (colour/growth +.05).
- UI Daily di title bar: `_open_daily_panel`, `_ensure_daily_panel`,
  `_refresh_daily_panel` (rebuild baris misi+shop), `_on_daily_claim`,
  `_on_daily_buy`, `_daily_after_action`. Refresh otomatis saat tanggal berubah
  di `_tick_active`.

### 5.6 Fish Health & Treatments (Stage 58)
- `DISEASES` (ich .03/hari 2h, finrot .045/hari 2h, dropsy .065/hari 3h);
  `TREATMENT_COST=15`. Individu punya `condition`, `disease_days`,
  `treatment_days`; `sim.healthLog` menyimpan maks 30 event.
- `advance_life`: risiko penyakit dari overstock/health/satiety/NH3/NO2 dengan
  roll hash deterministik per hari; tanpa treatment health turun per hari;
  treatment menaikkan health .022/hari dan menyembuhkan saat habis.
- `treat_fish(record,id)` validasi + potong 15 koin + set treatment_days.
- Fish Card `_treat_fish_from_card` / tombol Treat; mood 3D world menampilkan
  ICH/FIN ROT/DROPSY/treating; `_mood_for_ind` di kartu.

### 5.7 Photo Mode (Stage 59)
- `photo_mode` + `photo_bar` (hud_root). `_open_photo_mode` menyembunyikan semua
  child hud_root yang terlihat kecuali photo_bar dan mencatatnya di
  `photo_hidden`; `_close_photo_mode` restore. `_process` skip tick simulasi
  dan idle auto-hide saat photo_mode.
- Preset kamera `_photo_camera_preset(front/side/top/close)` mengubah yaw/pitch/
  dist; `_toggle_photo_orbit` mengatur auto_orbit.
- `_take_photo` async: hide bar → await 2× RenderingServer.frame_post_draw →
  capture viewport image → simpan PNG ke `user://photos/` → restore bar dan
  status path. QA env `GODOT_UI_STATE=photo` memicu ini.

### 5.8 Journal & Achievements (Stage 60)
- `sim.journal` (maks150 `{day,text}`) via `TSModel.journal_add`; `sim.stats`
  lifetime counters via `TSModel.bump_stat` (feeds, waters, added, treatments,
  photos). Dipanggil dari model (feed/water_change/add_fish/treat/pair/births/
  deaths/daily claim/shop) dan main (photo saved).
- `ACHIEVEMENTS` 14 definisi `{id,title,desc,reward}`; `_achievement_met`
  memeriksa syarat, `check_achievements` menandai `sim.achievements[id]`,
  menambah `sim.coins`, journal, dan return daftar baru. Dipicu di
  `_tick_active`, treatment, daily claim/buy, photo, dan saat membuka panel.
- UI `_open_journal_panel` / `_ensure_journal_panel` / `_refresh_journal_panel`:
  kolom journal & achievement dengan wrapper ScrollContainer fixed 388×410
  (desktop) / 440×520 (mobile); `_check_achievements_now` menampilkan pesan,
  SFX level_up, update stats, persist.

### 5.9 Cozy Breeder Orders & Reputation (Stage 61)
- `REP_THRESHOLDS [0,40,100,180,300]`, `REP_TITLES [New Keeper, Local
  Supplier, Trusted Breeder, Aquascape Star, Master Hatchery]`;
  `reputation_level(record)` → `{level,title,rep,next}`.
- `order_slots(record) = 2 + min(2, level-1)`; `shop_discount` Lv2 .15,
  Lv3 .25, Lv4+ .35; `discounted_cost(record,base)` dipakai `buy_shop_item`
  dan `treat_fish`.
- `ensure_orders(record,date)` membuat 4 order harian deterministik:
  first order target starter `[0,1,2,4]`, sisanya rotasi
  `ORDER_ALL_TARGETS`. `_make_order` menyusun `req` dari `TEMPLATE_TRAITS`
  (warna, pola, body, tail/dorsal hanya jika non-default, sex untuk starter
  map, stage adult, min_health .75, count 1/2) + reward coins/rep.
- `order_matches(ind,req)` mencocokkan traits `traits_from_loci(individual_loci)`;
  `deliver_order(record,index,ind_id)` validasi slot/ikan, set ikan
  `alive=false, delivered=true`, tambah `delivered_count`, bayar coins+rep,
  update `ordersCompleted`, `stats.delivered`, journal.
- UI:
  - `_ensure_goal_card`/`_refresh_goal_card`/`_goal_card_relayout`: Goal Card
    persistent top-center (`goal_user_moved`, `goal_hidden`), tombol deliver
    memakai meta `order_index`.
  - `_ensure_orders_panel`/`_open_orders_panel`/`_close_orders_panel`/
    `_refresh_orders_panel`: summary + ProgressBar `orders_rep_bar` + 4 baris
    order, slot lock.
  - `_start_order_delivery(index)` membuka fish chooser mode `deliver`;
    `_open_fish_chooser` memfilter `order_matches`; `_on_fish_chosen` mode
    deliver memanggil `deliver_order`, sync world, refresh UI, cek achievement.

### 5.10 Tank Economy (Stage 62)
- **Fish Shop**: `FISH_BASE_PRICES[13]` (per template) + `fish_price(template,
  age) = round(base*(0.60+0.80*clamp(age/60,0,1)))`. `buy_fish(record,ti,age,
  sex_override)` cek koin → potong → `add_fish` → rename `Bought ...` →
  `stats.bought_fish++` + journal; return `{ok,ind,cost,coins}` atau gagal.
  UI Add Fish (`_ensure_add_fish_panel` / `_refresh_add_fish_preview` /
  `_confirm_add_fish`): daftar tipe + harga, `add_fish_sex_opt`,
  `add_fish_price_label`, tombol disabled bila koin kurang; sukses memotong
  koin dan memicu progress `add`.
- **Ornament Shop**: `TSData.ORNAMENT_ORDER` + `TSData.ORNAMENTS` (label,
  price, desc); `sim.ownedOrnaments`; `owns_ornament`, `buy_ornament(record,
  id)` validasi + potong koin + append + `stats.bought_ornaments++` + journal.
  UI `_open_ornament_shop` / `_ensure_ornament_shop_panel` /
  `_refresh_ornament_shop` / `_on_buy_ornament`; title button `Decor`.
- **Editor**: `_populate_editor_palette` membangun ulang palet 19 item dasar +
  item kind `ornament` milik pemain (label ★); `_open_editor` memanggilnya.
  `_sanitize_custom_layout` mengizinkan kind `ornament` dengan whitelist
  `TSData.ORNAMENTS`.
- **World**: `_build_custom_aquascape` cabang `kind=="ornament"` →
  `_make_ornament(type,seed)` (helper `_ornament_add/_ornament_box/
  _ornament_cyl/_ornament_sphere`), mesh prosedural 3D untuk amphora, lantern,
  bridge, crystal, chest; posisi y=`height_design(x,z)`, yaw & scale layout.
- **Order gifts**: `_make_order` menambah `bonus_ornament` deterministik;
  `deliver_order` saat `delivered` penuh: jika belum punya → append ke
  `ownedOrnaments` + journal + return `bonus_ornament/bonus_ornament_label`;
  jika sudah punya → +35 coins + journal + return `bonus_extra_coins`.
  Goal Card & Orders menampilkan gift; `_on_fish_chosen` mode deliver
  menambahkan teks gift pada message.
- QA `GODOT_UI_STATE`: `fishshop`, `ornaments`, `ornamentdemo` (5 ornamen
  ditempatkan via customLayout) untuk screenshot desktop.

### 5.11 Focus Mode & Guided Path (Stage 63)
- Preferensi `focus_mode` disimpan di `user://tanksim_ui.cfg` via
  `_load_ui_prefs`/`_save_ui_prefs` (default true bila belum ada file).
- `_build_focus_ui` membuat: `focus_dock` (message `focus_msg_label` + Feed/
  Water/Orders/Shop/Tools), `guide_card` (`guide_step_label`, `guide_title_label`,
  `guide_desc_label`, `guide_cta_btn`, Nanti), dan `focus_tools_panel`
  (`focus_tools_box`). `_set_msg` juga memperbarui `focus_msg_label`.
- `_set_focus_mode(on, save)`:
  Fokus → sembunyikan `title_full_buttons` (10 tombol judul lama), `stats_panel`,
  `setup_panel`, `missions_panel`, `zoom_hbox`; tampilkan dock. Lengkap →
  sebaliknya; missions ikut `sim.missions.guide_closed`. `focus_tools_btn` dan
  Tools drawer tetap tersedia di kedua mode.
- `_toggle_focus_tools`, `_refresh_focus_tools` (3 bagian:
  `_add_focus_tool_section`), `_focus_tools_action(kind)`: stats/setup toggle;
  all existing handlers; `mode` memanggil `_set_focus_mode(not focus_mode)`.
- `_guide_blocked` true saat photo/editor/library atau stats/setup/tools tampil.
  `_refresh_guide_card` selalu memperbarui label/langkah/reward; visibilitas
  hanya saat Fokus, tidak `guide_hidden`, dan tidak terblokir.
  `_on_guide_cta_pressed` menjalankan aksi CTA; `_hide_guide_card`.
- Model: `GUIDE_STEPS` (11 `{id,title,desc,cta,action,reward}`), `guide_flag`,
  `_guide_met`, `guide_current`, `check_guide` (berurutan; tambah coins,
  `stats.guide_steps`, journal). Field: `sim.guideDone`, `sim.guideFlags`.
- Hook: `_tick_active` memanggil `_check_guide_now`; flag fishcard di
  `_open_fish_card`; journal di `_open_journal_panel`; `stats.daily_claims` di
  `TSModel.daily_claim`; delivery order; buy ornament; `stats.ornaments_placed`
  di `_editor_add_item` kind ornament; `_confirm_breed_pair`; photo saved.
  `_open_editor`/Photo ikut menyembunyikan dan memulihkan dock/guide.
- QA `GODOT_UI_STATE=tools` memanggil `_toggle_focus_tools.call_deferred()`.

## 6. World 3D (`scripts/world.gd`)

- `TSWorld.build(record)` membangun tank: kaca, substrat ber-height map
  (`height_design`), hardscape, tanaman, equipment, lampu, caustics, ray,
  aerator/CO₂/dust particles.
- `_spawn_fish()`: untuk tiap individual memilih template hybrid (0..12),
  override sex/stage/gonopodium, boost warna, `_make_hybrid_fish()` membuat
  `MollyHybridVisual` + `Label3D MoodBubble` (billboard, ukuran pixel .0017,
  outline 10, no_depth_test).
- `sync_individuals(rebuild)` memperbarui umur/panjang/scale atau rebuild saat
  changed/rebuild.
- `_update_fish(delta, elapsed)` gerak sekolah, makan, collision rock, swim
  loop: `f.hybrid.set_swim_loop(phase + f.phase, swim_amp, stress)`.
- `_update_fish_mood_bubbles()` tiap .35 s: STARVING/ hungry/ sick/ GRAVID/
  crowded dari record; label hanya tampil untuk state itu.
- `_make_filter(kind)` membuat geometri + `CPUParticles3D filter-flow` per
  filter di `filter_flow_nodes`; `set_filter`/`set_filter_flow(on)` mengatur
  emitting berdasarkan tipe aktif + `sim.filter`.
- `apply_lighting`, `set_graphics_effects`, caustics/ray dll mengikuti
  `TSData.LIGHTS` (1 cone hanya nanoClip & pendant; lainnya wash/glow).
- Tanaman: `_build_aquascape` layout per gaya; `_mesh_montecarlo` conform
  substrat per leaf (Stage 44); `_update_plants_anim` mengirim waktu/gust + tint.
- Aquascape Editor v1 (Stage 55): `record["customLayout"]` (rock/wood/plant),
  `_build_custom_aquascape` + `rebuild_custom_aquascape`; custom nodes ada di
  `custom_nodes`; `_add_plant_abs` return Node3D. UI panel/palet di main.gd
  (`_open_editor`, `_editor_press/_drag_to/_release_drag`, `_editor_action`);
  `_unhandled_input` mengintersep klik/touch saat `editor_active` (wheel zoom
  tetap jalan). `_sanitize_custom_layout` whitelist tipe + clamp + max 80 item.

### 6.1 Shader hybrid — catatan penting

- Vertex memakai root-inverse uniform (`uRootInvRowX/Y/Z`, `uRootInvOrigin`)
  dari `MollyHybridVisual._update_root_uniforms()` agar koordinat lokal untuk
  wave konsisten dengan world transform.
- **Alpha body:** `float soft_alpha = texture(uDetailTex, UV).a;` — JANGAN
  pakai `textureLod(uDetailTex, UV, 1.0).a` karena atlas detail diimpor tanpa
  mipmap (`mipmaps/generate=false`); di Android GLES ini menyebabkan badan ikan
  berlubang/pecah (Stage 51).
- Static preview `uSwimAmp=0`; runtime `swim_amp=(.16+throttle*.55)*1.45`.
- 13 template labels di `TSWorld._hybrid_templates()`.

## 7. UI

- `_setup_ui()` membangun `ui_root/hud_root`, title bar (`tank_select`,
  My Tanks, Graphics, Missions, Breed, help), stats, setup, care, fish chooser,
  missions, level overlay, zoom/wake, library overlay, menerapkan
  `_scale_ui_fonts(self)` dan `_hook_button_sounds(hud_root)`.
- Panel mengambang: header `gui_input` → `_on_drag_header_gui_input` set
  `_drag_panel` + offset; `_input` memindahkan panel dengan mouse/touch.
  `stats_user_moved`, `setup_user_moved`, `missions_user_moved` mencegah
  `_layout_ui` reset posisi. Collapse: hide body VBox, reset size ke combined
  minimum. **Penting:** header harus di luar body VBox (bug Stage37/39).
- `_layout_ui()`: stats kiri (16, top_y), setup di bawah stats bila cukup atau
  di kanan `right_x`; missions kanan atas; care di `right_x`; skala mobile
  `top_y=136`, width mobile stats/setup 390, missions 470, care 450.
- `_scale_ui_fonts(node)`: rekursif mengalikan `font_size` efektif dengan
  `ui_scale` (1.55 Android, 1.0 desktop), metadata `_ts_font_scaled` mencegah
  dobel. Dipanggil ulang untuk overlay dinamis (Add fish, fish chooser rows,
  Fish Card, Breed, Collection, Pedigree, graphics, care rows, library).
- Overlay:
  - `fish_chooser` (Rehome/Remove) — daftar ikan hidup + thumbnail, GRAVID tag.
  - `add_fish_panel` — 13 tipe + slider umur 0–60, preview kapasitas; panel
    fit viewport (Stage43).
  - `fish_card` — compact, info + rename + pedigree; manual wrap
    `_wrap_card_text` karena autowrap label Godot bisa meledakkan min-height.
  - `breed_panel` — pasangan, forecast, log, collection.
  - `collection_panel` — grid 13 strain; `pedigree_panel` — pohon keluarga.
  - `graphics_overlay` — preset grafis + audio toggle/volume.
  - `care_level_overlay` — level up; `care_panel` — report tanaman.
  - `library_overlay`/`library_card` — My Tanks.
- Tap ikan: `_unhandled_input` membedakan klik/tap (ambang 8 px mouse / 10 px
  touch) dari drag orbit; `_pick_fish_at` memproyeksikan posisi global ikan
  via `camera.unproject_position`, radius max(30px, 5.5% sisi pendek), lalu
  `_open_fish_card(id)`.
- Missions: data di `sim.missions = {feed,water,add,plants,fry,bonus,
  guide_closed}`. `_complete_mission` memberi +15 XP, bonus +50; panel render
  NEXT THINGS TO DO, FRY WATCH (`_breeding_watch_text`), tombol
  `Close guide ×`.
- Care: `_update_stats_ui` mendeteksi kenaikan `careLevel` via
  `_last_care_level` → `_show_care_level_up`; title `TSModel.care_title`;
  `_tank_grade_text` menghitung grade dari kimia/tanaman/ikan.
- Graphics: `_graphics_presets` = Performance/Balanced/High; `_apply_graphics_settings`
  **selalu set `viewport.scaling_3d_scale=1.0`**, MSAA High 4× hanya non-mobile
  (Android cap 2×), shadow & `world.set_graphics_effects`, audio. Config
  `user://tanksim_graphics.cfg` keys graphics/preset/effects, audio/enabled/volume.

## 8. Audio (`TSSound`)

- Preload ambient + 6 SFX WAV di `assets/audio/` (procedural, mono 22.05 kHz).
- `_ambient` loop forward memakai `AudioStreamWAV.loop_mode/loop_begin/loop_end` dihitung
  dari panjang × mix_rate; 8 pooled `AudioStreamPlayer` untuk SFX.
- `set_enabled`, `set_volume`; sound settings disimpan di config yang sama.
- Trigger di main: feed (`feed_plop`), water change (`water_change`), level-up
  (`level_up`), fry birth (`fry_birth`), hunger pertama (`hunger_chime`), klik
  UI (`_hook_button_sounds` rekursif), mission completion.

## 9. Test suite (14)

Semua dijalankan headless:
```powershell
$godot = 'C:\Users\eddys\Godot\Godot_v4.8-stable_win64_console.exe'
& $godot --headless --path C:\Users\eddys\TankSim\godot --script res://tools/test_ui.gd
```

| Suite | Fokus | Hasil terakhir |
|---|---|---:|
| test_core | record, sanitize, backup, library, preset | PASS |
| test_world | build world semua preset, filter flow (5 emitter) | PASS |
| test_ui | UI: panel, actions, time, add fish, chooser, mission, card, breed, settings | PASS |
| test_molly | legacy molly visual/catalog | 789/0 |
| test_molly_hybrid | hybrid asset/recipe/shader/parameters | 552/0 |
| test_hybrid_tank | roster 4 adult, hybrid scene, swim integration, balloon mix | 24/0 |
| test_lighting_equipment | lampu/filter/CO₂/aerator/parameter | 37/0 |
| test_hybrid_swim | swim shader math/path | 46/0 |
| test_hybrid_pectoral | pectoral scull/fin | 39/0 |
| test_hybrid_fin_flex | fin flex/secondary motion | 30/0 |
| test_hybrid_triposr_core | core/safety mesh (TripoSR) | 21/0 |
| test_aquascape_interactions | rock colliders, plant sway, fish count 4, collision | 11/0 |
| test_feeding_behavior | 8 food behaviour/eating claim/consume | 13/0 |
| test_lifecycle | capacity, chemistry, time, satiety, stages, birth, pair/genome/log | 30/0 |

Catatan: test_ui menguji collapse/expand dengan memanggil sinyal tombol header
sungguhan; fish card memakai ukuran compact ≤380×430; dominan invariant
important agar regresi UI tidak lolos palsu. Setiap perubahan model/lifecycle
jalankan semua suite loop (Stage 52 sempat lupa test lain, lalu diperbaiki;
selalu cek exit code tiap suite, bukan hanya yang terakhir).

## 10. Export & release

Urutan baku tiap stage:
1. Jalankan 14 suite; semua exit 0.
2. Export Windows:
```powershell
& $godot --headless --path C:\Users\eddys\TankSim\godot --export-debug "Windows Desktop" C:\Users\eddys\TankSim\godot\build\windows\TankSimGodotPrototype.exe
```
3. Export Android:
```powershell
& $godot --headless --path C:\Users\eddys\TankSim\godot --export-debug "Android" C:\Users\eddys\TankSim\godot\build\android\TankSimGodotPrototype-debug.apk
```
4. Copy APK ke `dist/TankSimGodot-0.2.3-debug.apk`; rebuild ZIP Windows berisi
   `TankSimGodotPrototype.exe`, `.pck`, `.console.exe`; regenerate
   `dist/SHA256SUMS.txt`.
5. ADB install `adb install -r dist/TankSimGodot-0.2.3-debug.apk` (jika device
   terhubung; catat bila tidak terpasang—jangan mengklaim terpasang).
6. Commit kode/docs/artefak, push `main`, launch Windows exe (catat PID), kill
   instance lama bila dobel.
7. Update `godot/docs/hybrid_phase2_status.md` dan `godot/README.md` dengan
   tautan dokumen stage.

Catatan environment:
- Godot: `C:\Users\eddys\Godot\Godot_v4.8-stable_win64_console.exe`.
- Python: `C:\Users\eddys\.dsh\dsh-runtimes\dsh-primary-runtime\dependencies\python\python.exe`.
- ADB: `C:\Android\Sdk\platform-tools\adb.exe`; perangkat TECNO LJ8k serial
  `150092555N005111` (bisa terputus; ADB device harus dicek).
- Setelah menambah `class_name` baru (mis. `TSSound`) jalankan
  `--headless --import` agar cache class terdaftar sebelum test.

## 11. Dokumentasi per stage

Semua tautan ada di [hybrid_phase2_status.md](hybrid_phase2_status.md).
Ringkasan topik penting:

- Akuaskap & visual: `stage24_ui_lighting_physics.md`,
  `aquascape_presets_stage25.md`, `aquascape_interactions_stage26.md`,
  `plant_flex_stage27.md`, `light_emitters_stage28.md`,
  `plants_rooted_fix_stage44.md`.
- Pakan & siklus: `feeding_stage29.md`, `feeding_variety_stage30.md`,
  `lifecycle_capacity_stage31.md`, `water_care_gamify_stage32.md`,
  `fish_chooser_stage33.md`, `slow_time_starvation_stage34.md`,
  `time_cap_stage41.md`, `starter_two_pairs_stage52.md`.
- UI/QA: `floating_ui_graphics_stage35.md`, `mobile_ui_graphics_fix_stage36.md`,
  `setup_panel_reopen_fix_stage37.md`, `time_button_visibility_stage38.md`,
  `stats_panel_header_fix_stage39.md`, `add_fish_type_age_stage40.md`,
  `add_fish_close_fix_stage43.md`, `mobile_ui_graphics_fix_stage36.md`,
  `android_fonts_body_fix_stage51.md`.
- Gameplay: `onboarding_missions_stage45.md`,
  `missions_complete_frywatch_stage46.md`,
  `care_rewards_celebration_stage48.md`, `fish_card_mood_stage49.md`,
  `fish_card_compact_stage50.md`, `breeder_mode_v1_stage53.md`,
  `genetics_collection_stage54.md`.
- Audio/filter flow: `sound_filterflow_stage42.md`.
- Rilis/aset: `release_stage23.md`, `android_stage22_verification.md`,
  `base_asset_spec_v1.md`, `genetics_spec_v1.md`, `molly_breeding_plan.md`.

## 12. Batasan & backlog teknis

- Genetika v2: 5 lokus diploid + size QTL, `cross_forecast` enumerasi 1024
  kombinasi untuk persentase fenotipe; visual masih template terdekat (belum
  pigmen kontinu/mutasi de novo). Lihat `genetics_v2_stage56.md`.
- Belum ada editor penempatan aquascape (hanya preset/layout prosedural).
- Hanya molly (13 template); belum ada spesies lain.
- Kimia pada timescale tinggi memakai chunk `advance_life`/tick; perkiraan.
- Audio masih synth/prosedural lokal; tidak ada musik.
- `textureLod` LOD mipmap di shader hybrid dilarang untuk alpha (lihat §6.1).
- Font scaling Android memakai multiplier global; penambahan panel baru wajib
  memanggil `_scale_ui_fonts` setelah dibuat.
- Bila mengubah roster default, perbarui `starter_two_pairs_stage52.md`, test
  roster (core/lifecycle/UI/hybrid_tank/lighting/aquascape), dan
  `rosterVersion`/migrasi.
- Rehome/remove belum punya alur adopsi detail; masih langsung dari chooser.
