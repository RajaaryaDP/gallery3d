# Penjelasan `gallery3d.pde`

File utama ini mengatur alur jalannya program dari awal sampai selesai, menghitung waktu antar-frame (`dt`), memposisikan panggung 3D, dan menyalakan ketiga jenis lampu.

## 1. `setup()` (Baris 1-12)
Fungsi ini hanya berjalan **sekali** saat program dibuka. Tugasnya menyiapkan semua aset berat di awal supaya tidak membebani frame rate (FPS) saat aplikasi berjalan.

- `size(1050, 660, P3D)`: membuka jendela 1050x660 piksel dalam mode 3D (`P3D`).
- `sphereDetail(28)`: mengatur kehalusan bola (`28` segmen). Makin besar angkanya makin mulus, tapi makin berat untuk dirender.
- `initPalette()`, `initTextures()`, `initModels()`, `initHUD()`, `resetState()`: memanggil inisialisasi warna lampu, tekstur, bentuk 3D, font HUD, dan nilai awal dari file tab lain.
- `waktuLalu = millis()`: mencatat waktu awal (dalam milidetik) untuk bahan hitung delta time di `draw()`.

## 2. `draw()` (Baris 14-34)
Fungsi ini berjalan berulang terus-menerus (sekitar 60 kali per detik) mengikuti pola `Update -> Render 3D -> Render HUD`.

- **Hitung delta time (`dt`) (Baris 15-17):**
  ```java
  int kini = millis();
  float dt = min((kini - waktuLalu) / 1000.0, 0.05);
  waktuLalu = kini;
  ```
  `dt` adalah selisih waktu dari frame sebelumnya ke frame sekarang dalam satuan detik. Batas `min(..., 0.05)` mencegah objek meloncat jauh kalau komputer sempat lag.
- `updateSimulasi(dt)` dan `updateKursor()`: menggerakkan animasi berdasarkan `dt` (di `State.pde`) dan mengubah bentuk kursor jika diarahkan ke objek (di `Input.pde`).
- `background(20, 25, 35)`: menghapus gambar frame sebelumnya dengan warna latar gelap ruang galeri agar tidak meninggalkan jejak.
- **Transformasi panggung 3D (Baris 24-31):**
  - `pushMatrix()` / `popMatrix()`: mengurung pergeseran panggung agar tidak memengaruhi HUD 2D.
  - `translate(width * 0.5, height * 0.5 + 62, zoomZ)`: memindahkan titik tengah `(0, 0, 0)` ke tengah layar agak ke bawah, lalu maju/mundur sesuai `zoomZ` dari scroll mouse.
  - `rotateX(-0.20)`: memiringkan kamera sedikit ke bawah agar permukaan lantai dan pedestal terlihat jelas.
  - Urutan gambar di dalam panggung: `aturPencahayaan()` dulu (wajib sebelum menggambar objek agar lampu berefek), lalu `gambarLantaiGaleri()`, lalu `gambarSemuaObjek()`.
- `gambarHUD()` (Baris 33): digambar paling akhir di luar `popMatrix()` agar teks selalu berada di lapisan paling depan.

## 3. `aturPencahayaan()` (Baris 36-73)
Mengatur 3 sumber cahaya sesuai kondisi tombol ON/OFF dan tingkat `kecerahan`.

- `noLights()`: mereset lampu dari frame sebelumnya.
- `lightSpecular(spec, spec, spec)`: mengaktifkan pantulan kilap putih pada permukaan objek yang punya `specular` dan `shininess`.
- **Ambient Light (Baris 42-45):** cahaya merata dari segala arah tanpa sumber titik. Gunanya supaya sisi belakang objek tetap terlihat samar, tidak hitam pekat.
- **Directional Light (Baris 47-50):** cahaya searah seperti matahari/lampu sorot jauh. Arah vektor `(-0.5, 0.8, -0.6)` berarti cahaya datang dari kanan atas depan menuju kiri bawah belakang.
- **Point Light (Baris 52-72):** cahaya seperti bohlam yang memancar dari satu titik koordinat `(lx, ly, lz)`.
  - Posisi bohlam berputar membentuk elips di atas panggung memakai `cos(sudutLampu) * 305` (sumbu X) dan `sin(sudutLampu) * 185 + 35` (sumbu Z) pada ketinggian `ly = -135` (nilai Y negatif di Processing artinya ke atas).
  - Baris 64-71 menggambar bola kecil `sphere(10)` di titik lampu memakai `emissive(r, g, b)` supaya bola terlihat menyala sendiri, lalu wajib direset `emissive(0)` agar objek lain tidak ikut menyala.

## Contoh Modifikasi Cepat Saat UAS
- **Mengubah ukuran jendela:** ubah angka di `size(1050, 660, P3D)` (baris 2).
- **Membuat sudut pandang lebih menunduk:** ganti `rotateX(-0.20)` menjadi misal `rotateX(-0.35)` (baris 26).
- **Memperlebar orbit lampu titik:** perbesar angka `305` dan `185` pada baris 58 dan 60.

## Pertanyaan yang Sering Ditanya Dosen
- **Kenapa pakai `dt`, bukan langsung tambah sudut tiap frame?** Karena kecepatan FPS tiap laptop berbeda. Dengan `omega * dt`, kecepatan putar tetap konsisten per detik walau FPS naik-turun.
- **Kenapa `aturPencahayaan()` dipanggil sebelum `gambarLantaiGaleri()`?** Di Processing `P3D`, lampu hanya memengaruhi objek yang digambar setelah lampu dinyalakan.
- **Apa bedanya `directionalLight` dan `pointLight`?** `directionalLight` cuma punya arah (sinarnya sejajar dari tempat jauh), sedangkan `pointLight` punya koordinat posisi `(x, y, z)` dan memancar ke segala arah dari titik itu.
