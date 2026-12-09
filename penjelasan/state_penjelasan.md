# Penjelasan `State.pde`

File ini berfungsi sebagai pusat penyimpanan data aplikasi (posisi, sudut putar, status lampu, batas angka) serta tempat memperbarui animasi setiap frame dan mengembalikan kondisi awal saat reset.

## 1. Konstanta Data & Batas Nilai (Baris 1-15)
Kata kunci `final` menandakan nilai tetap yang tidak berubah saat program berjalan.

- `ROT_X_AWAL`, `POSISI_X`, `NAMA_OBJEK`, `MATERIAL_OBJEK`: array berisi 3 elemen yang sejajar berdasarkan indeks (`0` = Kubus Batik, `1` = Bola Planet, `2` = Piramida Batu).
  - `POSISI_X = { -235, 0, 235 }` meletakkan 3 pedestal sejajar: kiri, tengah, kanan.
- `NAMA_WARNA`: daftar 4 nama warna untuk lampu titik (`Putih`, `Emas`, `Biru Sian`, `Magenta`).
- **Batas (clamping) (Baris 11-15):**
  - `ZOOM_MIN = -250` sampai `ZOOM_MAX = 180`: mencegah panggung terlalu jauh atau menabrak kamera saat di-scroll.
  - `CERAH_MIN = 0.2` sampai `CERAH_MAX = 1.3`: mencegah lampu mati total (0%) atau terlalu silau.
  - `ROT_X_BATAS = 1.2` radian: mencegah objek berputar terbalik terlalu jauh saat di-drag ke atas/bawah.

## 2. Variabel State Aktif (Baris 17-37)
Variabel ini menyimpan kondisi aplikasi saat ini. Input dari `Input.pde` mengubah variabel di sini, lalu `Models.pde` dan `HUD.pde` membacanya untuk menggambar.

- `rotX[3]` dan `rotY[3]`: sudut rotasi masing-masing objek pada sumbu X (atas-bawah) dan Y (kiri-kanan).
- `fokus[3]`: angka antara `0.0` (tidak dipilih) sampai `1.0` (dipilih). Dipakai untuk menganimasikan efek maju, terangkat, dan membesar secara halus.
- `layarX[3]` dan `layarY[3]`: posisi 2D hasil proyeksi pusat tiap objek di layar, diisi oleh `Models.pde` dan dibaca `Input.pde` saat klik mouse.
- `objekTerpilih`, `autoRotasi`, `zoomZ`: menyimpan indeks objek aktif (`0..2`), status jeda/jalan animasi, dan jarak zoom.
- `lampuAmbient`, `lampuDirectional`, `lampuPoint`, `orbitLampu`, `kecerahan`, `sudutLampu`, `indexWarna`: seluruh status pencahayaan.
- `waktuLalu` dan `waktuAnimasi`: melacak waktu `millis()` terakhir dan total detik berjalan (hanya bertambah saat tidak dijeda).

## 3. `initPalette()` dan `resetState()` (Baris 39-67)
- `initPalette()`: mengisi array `warnaLampu` dengan 4 nilai RGB lewat fungsi `color(...)`. Ini diletakkan di fungsi (bukan di baris deklarasi atas) karena fungsi `color()` Processing baru aman dipanggil setelah `setup()` berjalan.
- `resetState()`: mengembalikan semua variabel ke kondisi awal saat startup atau ketika tombol `R` ditekan. Fokus indeks `0` (Kubus Batik) diset `1.0`, dua lainnya `0.0`, dan `rotX` dikembalikan ke nilai awal masing-masing di `ROT_X_AWAL`.

## 4. `updateSimulasi(float dt)` dan `easeOutQuad(float t)` (Baris 69-91)
- **Update saat `autoRotasi` aktif (Baris 70-79):**
  - `waktuAnimasi += dt`: menggerakkan efek melayang naik-turun di `Models.pde`. Saat `Spasi` ditekan (`autoRotasi = false`), ini ikut berhenti sehingga objek benar-benar diam.
  - `omega = (i == objekTerpilih) ? 0.95 : 0.45`: objek yang sedang dipilih berputar lebih cepat (`0.95 rad/s`) dibanding dua objek lain (`0.45 rad/s`). Operator `% TWO_PI` menjaga sudut tetap di rentang 1 putaran penuh (`0` sampai `6.28` radian).
  - `sudutLampu`: bertambah `1.15 * dt` rad/s selama `lampuPoint` dan `orbitLampu` aktif.
- **Interpolasi halus `lerp()` (Baris 82-85):**
  - `fokus[i] = lerp(fokus[i], target, min(1.0, dt * 7.5))`: setiap frame, nilai `fokus[i]` mendekati `1.0` (jika dipilih) atau `0.0` (jika tidak) secara bertahap, bukan langsung loncat.
- **`easeOutQuad(float t)` (Baris 88-91):**
  - Rumus `1 - (1 - c) * (1 - c)` membuat transisi bergerak cepat di awal lalu melambat halus di akhir (easing). `constrain(t, 0, 1)` memastikan nilai input tidak pernah keluar dari rentang `0..1`.

## Contoh Modifikasi Cepat Saat UAS
- **Mempercepat rotasi objek terpilih:** ubah angka `0.95` di baris 73 (misal menjadi `2.0`).
- **Membalik arah orbit lampu:** ganti `+ 1.15 * dt` di baris 77 menjadi `- 1.15 * dt`.
- **Menambah warna lampu baru:** tambah nama warna di `NAMA_WARNA` (baris 9) dan pasangan RGB-nya di `initPalette()` (baris 40-45).

## Pertanyaan yang Sering Ditanya Dosen
- **Apa fungsi `lerp()` dan `easeOutQuad()`?** `lerp(a, b, t)` menghitung nilai di antara `a` dan `b` untuk transisi halus. `easeOutQuad` mengubah progres linear menjadi melambat di akhir agar gerakan terasa lebih alami, tidak kaku.
- **Kenapa semua state dipisah ke `State.pde`?** Supaya data terpusat di satu tempat, reset tombol `R` cukup panggil satu fungsi `resetState()`, dan tab lain tinggal baca/ubah variabel yang sama.
