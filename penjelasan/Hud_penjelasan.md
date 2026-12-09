# Penjelasan `HUD.pde`

HUD (*Head-Up Display*) adalah lapisan teks dan panel informasi 2D yang menempel rata di atas layar 3D. File ini menampilkan nama objek terpilih, profil material, FPS, panduan kontrol, dan status seluruh lampu.

## 1. `initHUD()` (Baris 1-5)
Dipanggil sekali di `setup()`.
- `hudFont = createFont("SansSerif", 18, true)`: membuat font vektor halus berukuran `18` dengan anti-aliasing aktif (`true`). Tanpa baris ini, font default Processing akan terlihat pecah/buram saat teks judul dibesarkan ke `textSize(18)`.

## 2. `gambarHUD()` (Baris 7-22)
Menyiapkan kondisi agar gambar 2D bisa tampil rapi di atas scene `P3D`. Urutan baris di sini mengikuti pola standar materi Pertemuan 13 dan 15:

1. `hint(DISABLE_DEPTH_TEST)`: mematikan pengecekan kedalaman 3D (*depth buffer*) sementara. Tanpa ini, objek 3D yang dekat kamera bisa menimpa dan menutupi teks HUD.
2. `camera()`: mereset sudut kamera ke posisi datar 2D normal.
3. `noLights()` dan `emissive(0)`: mematikan pengaruh lampu 3D agar teks dan kotak HUD warnanya selalu konstan dan tidak ikut gelap saat lampu dimatikan.
4. `pushStyle()` dan `textFont(hudFont)`: mengisolasi gaya warna/perataan teks dan memakai font halus tadi.
5. Memanggil `gambarPanelObjek()` (kiri atas) dan `gambarPanelLampu()` (kanan atas).
6. `popStyle()` lalu **`hint(ENABLE_DEPTH_TEST)`**: wajib mengaktifkan lagi *depth test* di akhir supaya rendering 3D pada frame berikutnya tidak berantakan.

## 3. `gambarPanelObjek()` (Baris 24-61)
Menggambar kotak info kiri atas pada posisi `(20, 20)` berukuran `410 x 142` dengan sudut membulat `8` piksel (`rect(x, y, w, h, 8)`).

- Latar kotak memakai warna gelap semi-transparan `fill(15, 20, 30, 228)` dan garis tepi `stroke(124, 143, 166)` agar kontras teks selalu tinggi dan mudah dibaca.
- Menampilkan data langsung dari state aktif (tidak ada angka palsu):
  - `FPS: nf(frameRate, 1, 1)` (rata kanan): memantau performa real-time (1 angka di belakang koma).
  - Judul objek aktif: `NAMA_OBJEK[objekTerpilih]` dan urutan `(1/3)`, `(2/3)`, atau `(3/3)`.
  - `MATERIAL_OBJEK[objekTerpilih]`: menampilkan jenis material dan nilai `shininess` objek aktif.
  - Status animasi: teks `AKTIF` (hijau muda) atau `JEDA` (merah muda) sehingga status tetap terbaca lewat teks maupun warna.
  - Dua baris petunjuk kontrol di bawah (`Klik / [1-3]`, `Drag / Panah`, `Scroll`, `[R]`).

## 4. `gambarPanelLampu()` dan `gambarBarisStatus()` (Baris 63-110)
Menggambar kotak kontrol lampu di kanan atas pada posisi `(width - 350, 20)` berukuran `330 x 178`.

- **`gambarBarisStatus(label, nilai, aktif, x, y, w)` (Baris 101-110):** fungsi pembantu agar tidak menulis ulang kode `textAlign` dan `fill` berulang-ulang untuk 4 baris lampu.
  - Sisi kiri (`textAlign(LEFT, TOP)`) menampilkan nama kontrol (`[A] Ambient Light`, `[D] Directional Light`, `[L] Point Light`, `[O] Orbit Point Light`).
  - Sisi kanan (`textAlign(RIGHT, TOP)`) menampilkan teks `ON` (hijau muda) atau `OFF` (merah muda) berdasarkan boolean `aktif`.
- Dua baris terakhir menampilkan warna lampu aktif (`NAMA_WARNA[indexWarna]`) dan persentase kecerahan (`round(kecerahan * 100) + "%"`). `round()` dipakai agar tampil bilangan bulat rapi (`85%`), bukan desimal panjang.

## Contoh Modifikasi Cepat Saat UAS
- **Mengubah posisi panel kiri ke pojok kiri bawah:** ubah `int y = 20;` di baris 26 menjadi `int y = height - 162;` (ingat juga sesuaikan batas `y` di `diDalamHUD()` pada `Input.pde`).
- **Mengubah warna aksen judul HUD:** ganti `fill(245, 196, 105)` di baris 37 dan 76.
- **Menambah info sudut rotasi objek di HUD:** tambah baris `text("RotY: " + round(degrees(rotY[objekTerpilih])), x + 16, y + 138);` dan perbesar tinggi `h` kotak sedikit.

## Pertanyaan yang Sering Ditanya Dosen
- **Kenapa harus pakai `hint(DISABLE_DEPTH_TEST)` lalu `hint(ENABLE_DEPTH_TEST)`?** Supaya HUD 2D selalu digambar di depan objek 3D tanpa tertutup geometri, lalu *depth test* dinyalakan lagi agar frame 3D berikutnya tetap tahu objek mana yang di depan dan di belakang.
- **Kenapa di `gambarHUD()` ada `noLights()`?** Supaya teks dan panel HUD tidak ikut gelap ketika semua lampu 3D (`A`, `D`, `L`) dimatikan oleh pengguna.
- **Untuk apa menampilkan `frameRate` (FPS)?** Untuk memantau kelancaran rendering real-time (materi Pertemuan 11 & 15, target stabil 30-60 FPS).
