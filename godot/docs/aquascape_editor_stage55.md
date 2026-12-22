# Stage 55 — Aquascape Editor v1

Date: 2026-12-22. Fitur kreatif berikutnya setelah Breeding/Genetics v1.

## Yang ditambahkan
- Tombol **Editor** di title bar membuka panel **AQUASCAPE EDITOR** (bisa
  di-drag, ada tombol Done).
- Palet scroll 2 kolom berisi:
  - 5 batu: Seiryu cragged, Dragon, Lava, Manten, Ryuoh.
  - 4 kayu: Driftwood, Spider wood, Manzanita, Malaysian driftwood.
  - 10 tanaman: Bucephalandra, Java fern, Anubias, Java moss, Cryptocoryne,
    Vallisneria, Egeria densa, Amazon frogbit, Rotala, Monte Carlo.
- Mode edit:
  - Pilih objek di palet, lalu **tap/klik di dalam tank** untuk menaruh.
  - Tap objek yang sudah ada untuk memilih; **drag** objek untuk memindah
    mengikuti ray ke bidang substrat.
  - Tombol **Rotate −45° / +45°**, **Scale −10% / +10%**, **Delete selected**,
    **Clear all**.
  - Objek baru memakai seed dan skala awal (batu 0.9, lainnya 1.0).
  - Panel HUD kiri/kanan disembunyikan selama mode edit agar tank lega; saat
    Done/Keluar dipulihkan.
- Data custom layout disimpan per tank di `record["customLayout"]` (array item
  `{id, kind, type, x, z, yaw, scale, seed}`), dinormalisasi/di-sanitize di
  `TSModel._sanitize_custom_layout` (kind rock/wood/plant + whitelist tipe,
  clamp posisi/skala, maksimal 80 item).
- `TSWorld._build_aquascape` memakai custom layout bila ada; jika kosong tetap
  memakai layout prosedural preset (`_aquascape_layout`).
  `TSWorld._build_custom_aquascape` membuat ulang batu (dengan rock collider),
  kayu, dan tanaman (termasuk sway) dari data.
- `TSWorld.rebuild_custom_aquascape()` membuang root aquascape lama, clear
  plant_sway/rock_colliders/custom_nodes, lalu build ulang. Setelah drag
  selesai layout di-rebuild agar collider & posisi sesuai.
- `_add_plant_abs` sekarang mengembalikan holder Node3D agar custom builder
  dapat melacak node.
- Monte Carlo custom memakai cluster kecil 70 helai yang conform substrat
  (center_x/center_z/scale_val/abs_y). Frogbit custom memakai floating surface.
- Input editor di `_unhandled_input`: intercept klik/touch hanya saat
  `editor_active`; wheel zoom tetap bisa. Tap dideteksi dengan proyeksi node
  custom (lift berbeda untuk rock/wood/plant). Ray-ground memakai
  `camera.project_ray_origin/normal`, plane tinggi substrat tengah, lalu
  `aquascape_root.to_local` dan clamp batas tank.
- Clear all mengembalikan layout prosedural preset tank. Start tank switch
  menutup editor.

## Test
UI suite: editor opens with ≥19 palette buttons & hides stats; place rock
(customLayout 1, world.custom_nodes 1); Rotate updates yaw; place Rotala
(customLayout 2, custom_nodes 2); Clear all returns empty custom + world nodes
and procedural preset; Done restores HUD. Semua 14 suite dijalankan ulang;
Windows/Android rebuilt.
