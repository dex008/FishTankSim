# Stage 59 — Photo Mode & Tank Snapshot

Date: 2026-12-22. Mode foto untuk mengabadikan tank tanpa HUD.

## Fitur
- Tombol **Photo** di title bar membuka Photo Mode.
- Saat aktif:
  - semua child `hud_root` yang terlihat (title bar, panel stats/setup/misi,
    toolbar ikon, zoom, wake label, overlay lain) disembunyikan dan dicatat di
    `photo_hidden`; hanya `photo_bar` yang tampil.
  - `photo_mode=true`; `_process` melewati tick simulasi (`last_tick_ms`
    di-reset) sehingga ikan/plant tetap beranimasi tetapi umur, satiety, kimia,
    dan breeding berhenti. Auto-hide idle juga dinonaktifkan.
  - drag / wheel / pinch tetap mengontrol kamera.
- Toolbar foto (panel bawah tengah):
  - **Front / Side / Top / Close** — preset yaw/pitch/dist kamera.
  - **Auto orbit** — toggle orbit otomatis saat foto.
  - **Take photo** — menyimpan screenshot PNG.
  - **Exit** — restore semua HUD yang tadinya terlihat, simulasi lanjut.
- `_take_photo()` (async):
  - menyembunyikan `photo_bar` selama 2 frame `RenderingServer.frame_post_draw`
    agar toolbar tidak masuk ke hasil,
  - mengambil `get_viewport().get_texture().get_image()`,
  - membuat folder `user://photos` dan menyimpan
    `tanksim_<nama_tank_snakecase>_<unix_time>_<seq>.png`,
  - menampilkan path hasil (atau error) di status toolbar dan menyimpan
    `last_photo_path`; toolbar ditampilkan kembali.
- QA hook: `GODOT_UI_STATE=photo` membuka Photo Mode dan menjadwalkan
  `_take_photo.call_deferred()`.
- Di Android path foto berada di penyimpanan aplikasi (`user://photos`),
  path absolut ditampilkan di toolbar.

## Verifikasi
- UI test: Photo Mode aktif, `photo_bar` terlihat, `title_block` tersembunyi;
  preset kamera & toggle auto orbit; Exit memulihkan HUD.
- Render desktop 1280×720 dengan `GODOT_UI_STATE=photo`: log
  `[tanksim] photo saved: .../userdata/.../photos/tanksim_my_40_l_planted_tank_...png`
  dan file PNG ada (279 KB).
- Semua 14 suite dijalankan ulang; Windows/Android rebuilt.
