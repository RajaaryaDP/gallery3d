// Dijalankan sekali saat program dibuka.
// Alur: buka jendela 3D dan atur kehalusan bola, lalu siapkan warna lampu, tekstur, model 3D, font HUD, kondisi awal, dan waktu mulai.
void setup() {
  size(1050, 660, P3D);
  surface.setTitle("Galeri 3D Interaktif - UAS Grafika Komputer");
  sphereDetail(28);

  // Semua aset berat dibuat sekali di awal agar FPS tetap lancar saat program berjalan.
  initPalette();
  initTextures();
  initModels();
  initHUD();
  resetState();
  waktuLalu = millis();
}

// Dijalankan berulang terus-menerus tiap frame.
// Alur: hitung selisih waktu (dt) -> perbarui animasi dan kursor -> bersihkan layar -> posisikan panggung 3D -> nyalakan lampu lalu gambar lantai dan objek -> gambar HUD di paling depan.
void draw() {
  // Hitung jeda waktu dari frame sebelumnya (detik), dibatasi 0.05 agar gerakan tidak loncat saat lag.
  int kini = millis();
  float dt = min((kini - waktuLalu) / 1000.0, 0.05);
  waktuLalu = kini;

  updateSimulasi(dt);
  updateKursor();

  background(20, 25, 35);

  // Simpan posisi awal, geser panggung ke tengah layar sesuai zoom, lalu miringkan sedikit ke bawah agar lantai terlihat.
  pushMatrix();
  translate(width * 0.5, height * 0.5 + 62, zoomZ);
  rotateX(-0.20);

  // Lampu harus dinyalakan sebelum lantai dan objek digambar supaya cahayanya berefek.
  aturPencahayaan();
  gambarLantaiGaleri();
  gambarSemuaObjek();
  popMatrix();

  // HUD digambar paling akhir di luar panggung 3D agar teks selalu berada di lapisan depan.
  gambarHUD();
}

// Mengatur seluruh sumber cahaya ruang galeri tiap frame.
// Alur: matikan lampu lama -> atur kilap cahaya -> nyalakan ambient, directional, dan point light sesuai tombol ON/OFF -> gambar bola kecil di posisi lampu titik.
void aturPencahayaan() {
  noLights();

  // Atur kekuatan pantulan kilap putih untuk objek yang permukaannya mengkilap.
  float spec = 235 * kecerahan;
  lightSpecular(spec, spec, spec);

  // Lampu merata dari segala arah agar sisi belakang objek tidak hitam pekat.
  if (lampuAmbient) {
    float a = 78 * kecerahan;
    ambientLight(a, a, a + 10);
  }

  // Lampu searah dari kanan atas depan, seperti sinar matahari atau lampu sorot jauh.
  if (lampuDirectional) {
    float d = 175 * kecerahan;
    directionalLight(d, d, d * 0.96, -0.5, 0.8, -0.6);
  }

  // Lampu titik berwarna seperti bohlam yang bergerak mengelilingi panggung membentuk elips.
  if (lampuPoint) {
    int c = warnaLampu[indexWarna];
    float r = red(c) * kecerahan;
    float g = green(c) * kecerahan;
    float b = blue(c) * kecerahan;

    // Hitung koordinat posisi bohlam berdasarkan sudut orbit (cos untuk kiri-kanan, sin untuk depan-belakang).
    float lx = cos(sudutLampu) * 305;
    float ly = -135;
    float lz = sin(sudutLampu) * 185 + 35;

    pointLight(r, g, b, lx, ly, lz);

    // Gambar bola lampu bercahaya di titik sumber cahaya, lalu matikan emissive agar objek lain tidak ikut menyala.
    pushMatrix();
    translate(lx, ly, lz);
    noStroke();
    emissive(r, g, b);
    fill(c);
    sphere(10);
    emissive(0);
    popMatrix();
  }
}
