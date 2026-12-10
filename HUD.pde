PFont hudFont; // Penampung font agar tidak dibuat ulang tiap frame

// Menyiapkan font halus ukuran 18 sekali di awal agar tulisan judul HUD tetap tajam dan tidak pecah.
void initHUD() {
  hudFont = createFont("SansSerif", 18, true); // Font dasar 18px, true = tepi huruf halus (anti-alias)
}

// Menggambar lapisan info 2D (HUD) di atas layar 3D setiap frame.
// Alur: matikan cek kedalaman 3D -> reset kamera ke 2D dan matikan lampu -> gambar panel kiri dan kanan -> aktifkan lagi cek kedalaman untuk frame 3D berikutnya.
void gambarHUD() {
  hint(DISABLE_DEPTH_TEST); // Matikan cek kedalaman 3D sementara agar HUD tidak tertutup objek 3D
  camera(); // Reset kamera ke mode 2D layar (0,0 di pojok kiri atas)
  noLights(); // Matikan lampu scene agar warna HUD tidak ikut gelap
  emissive(0); // Matikan efek pendar material dari objek 3D sebelumnya
  pushStyle(); // Simpan pengaturan warna/teks 3D agar tidak tertimpa HUD
  if (hudFont != null) {
    textFont(hudFont); // Aktifkan font HUD jika berhasil dimuat
  }

  gambarPanelObjek(); // Gambar panel info di kiri atas
  gambarPanelLampu(); // Gambar panel kontrol lampu di kanan atas

  popStyle(); // Kembalikan pengaturan warna/teks untuk frame 3D berikutnya
  hint(ENABLE_DEPTH_TEST); // Nyalakan lagi cek kedalaman untuk frame 3D berikutnya
}

// Menggambar kotak informasi di pojok kiri atas.
// Alur: gambar latar kotak gelap bergaris tepi -> tulis judul dan FPS -> tulis nama objek aktif, material, status jeda animasi, serta daftar kontrol.
void gambarPanelObjek() {
  int x = 20; // Jarak kotak dari tepi kiri layar
  int y = 20; // Jarak kotak dari tepi atas layar
  int w = 410; // Lebar kotak panel kiri
  int h = 142; // Tinggi kotak panel kiri

  fill(15, 20, 30, 228); // Warna latar biru gelap; 228 = tingkat transparansi (0-255)
  stroke(124, 143, 166); // Warna garis tepi kotak
  strokeWeight(1); // Ketebalan garis tepi 1px
  rect(x, y, w, h, 8); // Gambar kotak; 8 = kelengkungan sudut (0 = siku tajam)
  noStroke(); // Matikan garis tepi agar teks tidak ikut tergaris

  textAlign(LEFT, TOP); // Titik patokan teks di pojok kiri atas teks
  fill(245, 196, 105); // Warna emas untuk judul panel
  textSize(12); // Ukuran huruf kecil untuk header
  text("GALERI 3D INTERAKTIF", x + 16, y + 12); // Margin dalam 16px kiri, 12px atas

  textAlign(RIGHT, TOP); // Rata kanan agar angka FPS menempel di tepi kanan kotak
  fill(203, 213, 225); // Warna abu terang
  text("FPS: " + nf(frameRate, 1, 1), x + w - 16, y + 12); // Format frameRate jadi 1 angka di belakang koma

  textAlign(LEFT, TOP);
  fill(248, 250, 252); // Warna putih terang untuk nama objek
  textSize(18); // Ukuran huruf besar agar nama objek menonjol
  text(NAMA_OBJEK[objekTerpilih] + " (" + (objekTerpilih + 1) + "/3)", x + 16, y + 32); // +1 ubah indeks array 0-2 jadi 1-3

  fill(203, 213, 225);
  textSize(12);
  text("Material: " + MATERIAL_OBJEK[objekTerpilih], x + 16, y + 58); // Info material objek aktif

  String statusGerak = autoRotasi ? "AKTIF" : "JEDA"; // Tentukan teks status berdasarkan kondisi autoRotasi
  fill(autoRotasi ? color(110, 231, 183) : color(252, 165, 165)); // Hijau saat aktif, merah saat jeda
  text("Animasi [Spasi]: " + statusGerak, x + 16, y + 80);

  fill(203, 213, 225);
  text("Pilih: Klik / [1-3] |  Putar: Drag / Panah", x + 16, y + 102); // Panduan kontrol baris 1
  text("Zoom: Scroll |  Reset: [R]", x + 16, y + 120); // Panduan kontrol baris 2
}

// Menggambar kotak pengaturan lampu di pojok kanan atas.
// Alur: gambar latar kotak -> tulis judul -> cetak 4 baris status ON/OFF lampu memakai fungsi bantu -> tampilkan nama warna dan persentase kecerahan.
void gambarPanelLampu() {
  int w = 330; // Lebar panel kanan
  int h = 178; // Tinggi panel kanan
  int x = width - w - 20; // Posisi dinamis: selalu 20px dari tepi kanan jendela
  int y = 20;

  fill(15, 20, 30, 228); // Latar semi-transparan sama dengan panel kiri
  stroke(124, 143, 166);
  strokeWeight(1);
  rect(x, y, w, h, 8);
  noStroke();

  textAlign(LEFT, TOP);
  fill(245, 196, 105);
  textSize(12);
  text("PENGATURAN LAMPU", x + 16, y + 12);

  gambarBarisStatus("[A] Ambient Light", lampuAmbient ? "ON" : "OFF", lampuAmbient, x, y + 36, w); // Baris status tiap lampu, jarak vertikal 22px
  gambarBarisStatus("[D] Directional Light", lampuDirectional ? "ON" : "OFF", lampuDirectional, x, y + 58, w);
  gambarBarisStatus("[L] Point Light", lampuPoint ? "ON" : "OFF", lampuPoint, x, y + 80, w);
  gambarBarisStatus("[O] Orbit Point Light", orbitLampu ? "ON" : "OFF", orbitLampu, x, y + 102, w);

  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  textSize(12);
  text("[W] Warna Point Light", x + 16, y + 124);
  fill(248, 250, 252);
  textAlign(RIGHT, TOP);
  text(NAMA_WARNA[indexWarna], x + w - 16, y + 124); // Nama warna aktif rata kanan

  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  text("[+/-] Kecerahan", x + 16, y + 148);
  fill(248, 250, 252);
  textAlign(RIGHT, TOP);
  text(round(kecerahan * 100) + "%", x + w - 16, y + 148); // Ubah skala desimal kecerahan ke persen bulat
}

// Fungsi bantu untuk mencetak satu baris status agar tidak mengulang kode teks berkali-kali.
// Alur: cetak nama tombol rata kiri, lalu cetak status ON (hijau) atau OFF (merah muda) rata kanan.
void gambarBarisStatus(String label, String nilai, boolean aktif, int x, int y, int w) {
  textSize(12);
  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  text(label, x + 16, y); // Nama tombol dan lampu di sisi kiri

  fill(aktif ? color(110, 231, 183) : color(252, 165, 165)); // Hijau jika ON, merah jika OFF
  textAlign(RIGHT, TOP);
  text(nilai, x + w - 16, y); // Teks ON/OFF di sisi kanan
}
