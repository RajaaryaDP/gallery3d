PFont hudFont;

// Menyiapkan font halus ukuran 18 sekali di awal agar tulisan judul HUD tetap tajam dan tidak pecah.
void initHUD() {
  hudFont = createFont("SansSerif", 18, true);
}

// Menggambar lapisan info 2D (HUD) di atas layar 3D setiap frame.
// Alur: matikan cek kedalaman 3D -> reset kamera ke 2D dan matikan lampu -> gambar panel kiri dan kanan -> aktifkan lagi cek kedalaman untuk frame 3D berikutnya.
void gambarHUD() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();
  emissive(0);
  pushStyle();
  if (hudFont != null) {
    textFont(hudFont);
  }

  gambarPanelObjek();
  gambarPanelLampu();

  popStyle();
  hint(ENABLE_DEPTH_TEST);
}

// Menggambar kotak informasi di pojok kiri atas.
// Alur: gambar latar kotak gelap bergaris tepi -> tulis judul dan FPS -> tulis nama objek aktif, material, status jeda animasi, serta daftar kontrol.
void gambarPanelObjek() {
  int x = 20;
  int y = 20;
  int w = 410;
  int h = 142;

  // Kotak gelap semi-transparan dengan garis tepi agar tulisan selalu kontras dan mudah dibaca.
  fill(15, 20, 30, 228);
  stroke(124, 143, 166);
  strokeWeight(1);
  rect(x, y, w, h, 8);
  noStroke();

  textAlign(LEFT, TOP);
  fill(245, 196, 105);
  textSize(12);
  text("GALERI 3D INTERAKTIF", x + 16, y + 12);

  textAlign(RIGHT, TOP);
  fill(203, 213, 225);
  text("FPS: " + nf(frameRate, 1, 1), x + w - 16, y + 12);

  textAlign(LEFT, TOP);
  fill(248, 250, 252);
  textSize(18);
  text(NAMA_OBJEK[objekTerpilih] + " (" + (objekTerpilih + 1) + "/3)", x + 16, y + 32);

  fill(203, 213, 225);
  textSize(12);
  text("Material: " + MATERIAL_OBJEK[objekTerpilih], x + 16, y + 58);

  // Status animasi ditandai lewat teks (AKTIF/JEDA) sekaligus warna hijau/merah muda.
  String statusGerak = autoRotasi ? "AKTIF" : "JEDA";
  fill(autoRotasi ? color(110, 231, 183) : color(252, 165, 165));
  text("Animasi [Spasi]: " + statusGerak, x + 16, y + 80);

  fill(203, 213, 225);
  text("Pilih: Klik / [1-3] |  Putar: Drag / Panah", x + 16, y + 102);
  text("Zoom: Scroll |  Reset: [R]", x + 16, y + 120);
}

// Menggambar kotak pengaturan lampu di pojok kanan atas.
// Alur: gambar latar kotak -> tulis judul -> cetak 4 baris status ON/OFF lampu memakai fungsi bantu -> tampilkan nama warna dan persentase kecerahan.
void gambarPanelLampu() {
  int w = 330;
  int h = 178;
  int x = width - w - 20;
  int y = 20;

  fill(15, 20, 30, 228);
  stroke(124, 143, 166);
  strokeWeight(1);
  rect(x, y, w, h, 8);
  noStroke();

  textAlign(LEFT, TOP);
  fill(245, 196, 105);
  textSize(12);
  text("PENGATURAN LAMPU", x + 16, y + 12);

  gambarBarisStatus("[A] Ambient Light", lampuAmbient ? "ON" : "OFF", lampuAmbient, x, y + 36, w);
  gambarBarisStatus("[D] Directional Light", lampuDirectional ? "ON" : "OFF", lampuDirectional, x, y + 58, w);
  gambarBarisStatus("[L] Point Light", lampuPoint ? "ON" : "OFF", lampuPoint, x, y + 80, w);
  gambarBarisStatus("[O] Orbit Point Light", orbitLampu ? "ON" : "OFF", orbitLampu, x, y + 102, w);

  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  textSize(12);
  text("[W] Warna Point Light", x + 16, y + 124);
  fill(248, 250, 252);
  textAlign(RIGHT, TOP);
  text(NAMA_WARNA[indexWarna], x + w - 16, y + 124);

  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  text("[+/-] Kecerahan", x + 16, y + 148);
  fill(248, 250, 252);
  textAlign(RIGHT, TOP);
  text(round(kecerahan * 100) + "%", x + w - 16, y + 148);
}

// Fungsi bantu untuk mencetak satu baris status agar tidak mengulang kode teks berkali-kali.
// Alur: cetak nama tombol rata kiri, lalu cetak status ON (hijau) atau OFF (merah muda) rata kanan.
void gambarBarisStatus(String label, String nilai, boolean aktif, int x, int y, int w) {
  textSize(12);
  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  text(label, x + 16, y);

  fill(aktif ? color(110, 231, 183) : color(252, 165, 165));
  textAlign(RIGHT, TOP);
  text(nilai, x + w - 16, y);
}
