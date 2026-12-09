# Penjelasan `Textures.pde`

File ini membuat 4 tekstur secara prosedural (digambar langsung lewat kode, tanpa file `.jpg`/`.png` eksternal) dan merender lantai galeri bertekstur UV.

## 1. `initTextures()` (Baris 1-11)
Dipanggil sekali di `setup()`. Menyimpan hasil 3 gambar `PImage` (`texBatik`, `texPlanet`, `texBatu`, masing-masing 200x200 piksel) dan 1 kanvas offscreen `PGraphics` (`texLantai`, 256x256 piksel).

Kenapa ada dua tipe (`PImage` dan `PGraphics`)?
- **`PImage`** cocok saat kita ingin menghitung warna piksel satu per satu pakai rumus matematika/noise lewat array `pixels[]`.
- **`PGraphics`** cocok saat kita ingin menggambar bentuk 2D seperti kotak dan garis (`rect()`, `line()`) ke kanvas tersembunyi lalu dipakai sebagai tekstur.

## 2. Tiga Generator Tekstur `PImage` (Baris 13-75)
Ketiganya memakai alur yang sama: `createImage(sz, sz, RGB)` -> `loadPixels()` -> isi warna tiap piksel pada indeks `y * sz + x` -> `updatePixels()`.

- **`buatTeksturBatik(int sz)` (Baris 13-32):**
  - Menghitung gelombang silang `pola = sin((x + y) * 0.14) * cos((x - y) * 0.14)`.
  - Tepi 10 piksel diberi warna emas (bingkai), bagian tengah dibagi 3 warna berdasarkan nilai `pola` (emas, biru indigo, cokelat sogan).
- **`buatTeksturPlanet(int sz)` (Baris 34-54):**
  - Memakai `noise(x * 0.035, y * 0.035)` (Perlin noise bawaan Processing) yang menghasilkan nilai acak halus antara `0..1` seperti peta elevasi.
  - `noiseSeed(12)` mengunci pola acak supaya bentuk benua selalu sama setiap kali program dijalankan.
  - Bagian atas & bawah (`y < 16` atau `y > sz - 16`) dijadikan kutub es putih; sisanya dibagi berdasarkan ketinggian `n`: `< 0.48` biru samudra, `< 0.65` hijau daratan, selebihnya cokelat pegunungan.
- **`buatTeksturBatu(int sz)` (Baris 56-75):**
  - Membagi tinggi gambar per 25 piksel (`baris = y / 25`). Baris ganjil digeser 25 piksel (`geser`) agar sambungan bata selang-seling seperti tembok asli.
  - Jika piksel berada di pinggir bata (`y % 25 < 3` atau `(x + geser) % 50 < 3`), warnai semen gelap; sisanya warna batu pasir ditambah sedikit variasi `noise()` agar tidak terlihat polos.

## 3. Tekstur & Render Lantai Galeri (Baris 77-122)
- **`buatTeksturLantai(int sz)` (Baris 77-97):**
  - Membuat kanvas `PGraphics` berukuran 256x256, menggambar ubin 8x8 kotak bergantian dua warna gelap (`(x + y) % 2 == 0`), lalu menggambar garis nat ubin dengan `pg.line(...)`.
  - Semua perintah gambar `PGraphics` wajib berada di antara `pg.beginDraw()` dan `pg.endDraw()`.
- **`gambarLantaiGaleri()` (Baris 99-122):**
  - `pushStyle()` / `popStyle()`: menjaga pengaturan warna dan material agar tidak bocor ke objek lain.
  - `specular(55, 62, 76)` dan `shininess(12)`: memberi kilap tipis pada lantai.
  - `box(830, 14, 390)` pada `y = 96`: membentuk ketebalan badan panggung lantai.
  - **UV mapping permukaan atas lantai (Baris 112-120):**
    - `textureMode(NORMAL)` membuat koordinat tekstur memakai rentang `0` sampai `1` (bukan jumlah piksel).
    - `normal(0, -1, 0)` menandakan permukaan lantai menghadap ke atas (`-Y`), sehingga lampu dari atas dapat menerangi lantai.
    - 4 titik `vertex(x, y, z, u, v)` pada `y = 88.6` (sedikit di atas permukaan `box` agar tidak beradu/kedip atau *z-fighting*) memetakan pojok tekstur `(0,0)`, `(1,0)`, `(1,1)`, `(0,1)` ke 4 sudut lantai.

## Contoh Modifikasi Cepat Saat UAS
- **Mengubah peta benua planet:** ganti angka `noiseSeed(12)` di baris 37 (misal menjadi `99`).
- **Mengubah jumlah ubin lantai:** ubah angka `8` di baris 82-84 menjadi misal `12`.
- **Membuat lantai lebih mengkilap:** naikkan `shininess(12)` di baris 103 menjadi `40` dan naikkan nilai `specular`.

## Pertanyaan yang Sering Ditanya Dosen
- **Apa itu koordinat UV dan `textureMode(NORMAL)`?** UV adalah koordinat 2D pada gambar tekstur (`u` horizontal, `v` vertikal). Dengan `NORMAL`, nilainya selalu `0` sampai `1` sehingga tidak tergantung resolusi gambar teksturnya.
- **Kenapa tekstur dibuat di `setup()`, bukan di `draw()`?** Loop piksel `200x200` berarti 40.000 iterasi per tekstur. Kalau ditaruh di `draw()`, FPS akan jatuh drastis.
- **Kenapa `normal(0, -1, 0)` bernilai negatif?** Di sistem koordinat Processing, sumbu `Y` positif mengarah ke bawah, jadi arah tegak lurus ke atas adalah `-1`.
