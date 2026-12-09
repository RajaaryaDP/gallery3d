# Penjelasan `Models.pde` Bagian 1 (Baris 1-116)

Bagian pertama `Models.pde` bertugas **membangun seluruh bentuk 3D dan materialnya sekali saja saat `setup()`**, lalu menyimpannya ke objek `PShape` agar rendering tiap frame tetap ringan.

## 1. `initModels()` (Baris 1-24)
Menyiapkan 4 variabel `PShape`: `shapeKubus`, `shapeBola`, `shapePiramida`, dan `shapePedestal`.

- `fill(255)` dan `noStroke()`: warna dasar putih penting agar gambar tekstur yang ditempel tampil sesuai warna aslinya (tidak menggelap), dan `noStroke()` menghilangkan garis kerangka kotak/segitiga.
- **Kubus Batik (Baris 11-14):**
  - `createShape(BOX, 105)` membuat kubus 105x105x105.
  - `setTexture(texBatik)` menempelkan tekstur batik ke seluruh sisi kubus.
  - `setSpecular(color(145, 130, 105))` dan `setShininess(22)` memberi material kayu pernis (kilap sedang).
- **Bola Planet (Baris 16-19):**
  - `createShape(SPHERE, 66)` membuat bola berjari-jari 66 (kehalusannya mengikuti `sphereDetail(28)` di `gallery3d.pde`).
  - `setSpecular(color(240, 245, 255))` dan `setShininess(52)` memberi kilap tajam seperti permukaan licin/kaca.
- Baris 21-22 memanggil `buatPiramida(...)` dan `buatPedestal()`.

Kenapa memakai `setSpecular()` dan `setShininess()` milik `PShape`? Karena pada `PShape` yang disimpan (*retained mode*), properti material disimpan di dalam shape-nya sendiri, bukan dibaca dari fungsi global `specular()` saat `draw()`.

## 2. `buatPedestal()` (Baris 26-47)
Contoh **pemodelan hierarkis (`PShape GROUP`)** sesuai materi Pertemuan 14.

- `PShape grup = createShape(GROUP)`: membuat wadah kosong untuk menggabungkan beberapa bentuk jadi satu kesatuan.
- 3 bagian kotak (`alas` lebar 142, `badan` lebar 126, `bingkaiAtas` lebar 134) digeser posisi vertikalnya dengan `translate(0, y, 0)` lokal lalu digabung lewat `grup.addChild(...)`.
- **`grup.disableStyle()` (Baris 45):** baris penting. Secara default `PShape` mengunci warna bawaannya. Dengan mematikan style bawaan, `gambarSemuaObjek()` di Bagian 2 bisa mengganti warna pedestal secara halus memakai `fill(lerpColor(...))` saat objek dipilih.

## 3. `buatPiramida(float lebar, float tinggi, PImage tex)` (Baris 49-116)
Processing tidak punya fungsi primitif `pyramid()`, jadi piramida dibangun manual dari titik-titik (`vertex`) lalu dibungkus dalam `createShape(GROUP)` berisi 2 anak: `sisi` (4 segitiga miring) dan `alas` (1 persegi bawah).

- **Ukuran & titik (Baris 50-52):**
  - `s = lebar * 0.5` adalah setengah lebar alas (`60`), `atas = -tinggi * 0.5` adalah titik puncak (`-62.5`), `bawah = tinggi * 0.5` adalah posisi alas (`+62.5`).
- **Normalisasi vektor normal miring (Baris 53-55):**
  - Sisi piramida miring, sehingga arah tegak lurus permukaannya mengarah keluar dan sedikit ke atas (`-Y`).
  - `len = sqrt(s * s + tinggi * tinggi)` adalah panjang vektor miring. Membagi `-s / len` (`ny`) dan `tinggi / len` (`nz`) membuat panjang vektor normal tepat = `1` (vektor satuan). Ini syarat perhitungan cahaya $I = \max(0, N \cdot L)$.
- **4 sisi segitiga + UV + urutan vertex (Baris 59-97):**
  - `sisi.beginShape(TRIANGLES)` menggambar 4 sisi (depan, kanan, belakang, kiri), masing-masing 3 `vertex(x, y, z, u, v)`.
  - Koordinat UV tiap segitiga: puncak di `(0.5, 0)`, sudut kanan bawah di `(1, 1)`, sudut kiri bawah di `(0, 1)`.
  - **Urutan vertex (Baris 66-93):** titik tiap segitiga ditulis searah jarum jam pada sistem koordinat Processing (`Y` ke bawah) agar sisi luar dikenali OpenGL sebagai muka depan (*front face*). Jika urutannya terbalik, OpenGL membalik normalnya dan piramida menjadi gelap tidak terkena lampu directional/point.
  - Material diset matte kasar: `setSpecular(color(35, 32, 28))` dan `setShininess(4)`.
- **Alas piramida (Baris 99-113):**
  - Memakai `QUADS` dengan `normal(0, 1, 0)` (menghadap ke bawah) dan material batu yang sama, lalu digabung lewat `grup.addChild(alas)`.

## Contoh Modifikasi Cepat Saat UAS
- **Mengubah ukuran kubus/bola/piramida:** ubah angka `105` (baris 11), `66` (baris 16), atau `120, 125` (baris 21).
- **Membuat piramida mengkilap seperti kaca:** ubah `setSpecular` menjadi `color(240)` dan `setShininess(60)` di baris 95-96 dan 111-112.
- **Menambah hiasan di pedestal:** buat satu `PShape` kotak baru di `buatPedestal()` lalu panggil `grup.addChild(...)`.

## Pertanyaan yang Sering Ditanya Dosen
- **Apa keuntungan memakai `PShape` daripada memanggil `box()`/`beginShape()` langsung di `draw()`?** Geometri dikirim dan disimpan sekali di memori GPU saat `setup()`, jadi `draw()` tinggal memanggil `shape(...)` dan FPS lebih stabil.
- **Kenapa material Kubus, Bola, dan Piramida berbeda?** Untuk membuktikan efek parameter material di P13: `shininess` tinggi (`52` pada Bola) menghasilkan pantulan kilap sempit dan tajam, sedangkan `shininess` rendah + `specular` kecil (`4` pada Piramida) menghasilkan permukaan batu matte.
- **Kenapa `buatPedestal()` memakai `createShape(GROUP)`?** Agar 3 kotak penyusun pedestal bisa digambar dan digeser sekaligus sebagai satu objek hierarkis.
