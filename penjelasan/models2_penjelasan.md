# Penjelasan `Models.pde` Bagian 2 (Baris 118-182)

Bagian kedua `Models.pde` berjalan di **setiap frame (`draw()`)**. Tugasnya memposisikan 3 pedestal dan 3 objek pameran, menerapkan transformasi (translasi, skala, rotasi), animasi melayang, efek seleksi, dan bayangan semu.

## 1. `gambarSemuaObjek()` (Baris 118-168)
Memakai loop `for (int i = 0; i < 3; i++)` untuk menggambar objek ke-0 (Kubus), ke-1 (Bola), dan ke-2 (Piramida).

- **Menyiapkan nilai fokus (Baris 120-121):**
  - `float e = easeOutQuad(fokus[i])`: mengubah nilai `fokus[i]` (`0..1`) menjadi kurva easing halus (`0` saat tidak dipilih, `1` saat penuh dipilih).
  - `boolean dipilih = (i == objekTerpilih)`: penanda apakah objek ini yang sedang aktif.
- **Isolasi transformasi luar (Baris 123-124):**
  - `pushMatrix()` menyimpan posisi koordinat awal panggung (ditutup oleh `popMatrix()` di baris 166), agar perpindahan objek `i` tidak menggeser objek berikutnya.
  - `translate(POSISI_X[i], 0, lerp(0, 48, e))`: menggeser ke kiri/tengah/kanan (`-235`, `0`, `235`) dan memajukan objek sejauh `48` ke arah kamera secara halus saat dipilih.
- **Pedestal dan cincin fokus (Baris 127-143):**
  - Memakai `pushMatrix()` bersarang di dalam objek agar pedestal tetap diam dan tidak ikut berputar/membesar bersama objek di atasnya.
  - `translate(0, 68, 0)` menaruh pedestal di atas lantai.
  - `fill(lerpColor(color(58, 65, 80), color(94, 108, 132), e))`: warna pedestal mencerah halus saat dipilih (bisa jalan karena `disableStyle()` pada Bagian 1).
  - Jika `e > 0.05` (baris 135-142), cincin kuningan `ellipse(0, 0, 124, 124)` digambar di atas pedestal dengan `rotateX(HALF_PI)` agar rata mendatar (`90` derajat), dan tingkat transparansinya mengikuti `235 * e`.
- **Animasi melayang & bayangan (Baris 145-147):**
  - `melayang = sin(waktuAnimasi * 2.4 + i) * 7.0`: gelombang sinus membuat objek naik-turun `7` piksel secara halus; `+ i` membuat fase naik-turun tiap objek sedikit berbeda supaya tidak bergerak serempak kaku.
  - `angkat = lerp(0, -12, e)`: saat dipilih, objek sedikit terangkat ke atas (`-12` di sumbu Y).
  - `gambarBayanganSemu(melayang + angkat)` digambar sebelum objek naik ke atas.
- **Konversi koordinat 3D ke 2D layar (Baris 149-151):**
  - Setelah `translate(0, -35 + melayang + angkat, 0)` membawa origin tepat ke pusat objek, `screenX(0, 0, 0)` dan `screenY(0, 0, 0)` mencatat letak 2D objek di layar ke `layarX[i]` dan `layarY[i]`. Data inilah yang dipakai `Input.pde` agar objek 3D bisa diklik langsung oleh mouse.
- **Transformasi skala, rotasi, dan render (Baris 153-166):**
  - **`scale(lerp(1.0, 1.18, e))`**: memperbesar objek terpilih menjadi `1.18` kali secara halus (memenuhi syarat transformasi skala UAS).
  - `rotateX(rotX[i])` lalu `rotateY(rotY[i])`: memutar objek sesuai animasi `dt` atau geseran drag/panah.
  - Baris 159-165 memilih `shape(shapeKubus)`, `shape(shapeBola)`, atau `shape(shapePiramida)` sesuai indeks `i`.

## 2. `gambarBayanganSemu(float offsetY)` (Baris 170-182)
Menggambar elips gelap semi-transparan di permukaan atas pedestal (`y = 44.5`) tepat di bawah objek yang melayang.

- `rotateX(HALF_PI)` merebahkan lingkaran `ellipse` ke bidang horizontal (XZ).
- `float s = constrain(map(offsetY, -20, 10, 0.78, 1.05), 0.72, 1.08)`: saat objek naik lebih tinggi (`offsetY` makin negatif), skala elips mengecil (`0.78`) dan membesar kembali saat turun (`1.05`).
- **Penting untuk tanya jawab (P13):** ini adalah **bayangan semu**, bukan *shadow mapping* fisik. Posisinya selalu tepat di bawah objek dan tidak bergeser mengikuti posisi lampu.

## Contoh Modifikasi Cepat Saat UAS
- **Memperbesar efek skala objek terpilih:** ganti `1.18` di baris 153 menjadi `1.35`.
- **Membuat efek melayang lebih tinggi:** ganti angka `* 7.0` di baris 145 menjadi `* 15.0`.
- **Mengubah warna cincin fokus:** ubah angka RGB `245, 196, 105` di baris 139.

## Pertanyaan yang Sering Ditanya Dosen
- **Kenapa `pushMatrix()` / `popMatrix()` harus dipakai di dalam loop?** Tanpa `pushMatrix()`/`popMatrix()`, `translate()` dan `scale()` objek 1 akan menumpuk dan merusak posisi serta ukuran objek 2, objek 3, dan pedestal.
- **Kenapa `translate()` ditaruh sebelum `rotateX()`/`rotateY()`?** Transformasi bersifat non-komutatif (urutan berpengaruh). `translate()` dulu memindahkan titik poros ke posisi objek agar objek berputar di tempatnya sendiri, bukan mengorbit sudut layar.
- **Apakah elips gelap di pedestal itu shadow mapping?** Bukan. Renderer standar `P3D` tidak otomatis membuat bayangan fisik; elips semi-transparan itu hanya bayangan semu untuk memberi kesan kedalaman.
