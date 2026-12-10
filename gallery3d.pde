// Dijalankan sekali saat program dibuka.
// Alur: buka jendela 3D dan atur kehalusan bola, lalu siapkan warna lampu, tekstur, model 3D, font HUD, kondisi awal, dan waktu mulai.
void setup() {
  size(1050, 660, P3D); // Buka jendela ukuran 1050x660 piksel dalam mode 3D (P3D)
  surface.setTitle("Galeri 3D Interaktif - UAS Grafika Komputer"); // Ubah judul di bagian atas jendela aplikasi
  sphereDetail(28); // Atur kehalusan permukaan bola jadi 28 potongan (makin besar makin mulus)

  // Semua aset berat dibuat sekali di awal agar FPS tetap lancar saat program berjalan.
  initPalette(); // Siapkan daftar 4 pilihan warna untuk lampu titik
  initTextures(); // Buat semua gambar tekstur lewat kode (batik, planet, batu, lantai)
  initModels(); // Bangun bentuk 3D kubus, bola, piramida, dan dudukan sekali di awal
  initHUD(); // Muat font halus untuk kotak informasi 2D (HUD)
  resetState(); // Pasang posisi awal kamera, objek, dan seluruh lampu
  waktuLalu = millis(); // Catat waktu mulai (milidetik) sebagai patokan hitung delta time (dt)
}

// Dijalankan berulang terus-menerus tiap frame.
// Alur: hitung selisih waktu (dt) -> perbarui animasi dan kursor -> bersihkan layar -> posisikan panggung 3D -> nyalakan lampu lalu gambar lantai dan objek -> gambar HUD di paling depan.
void draw() {
  // Hitung jeda waktu dari frame sebelumnya (detik), dibatasi 0.05 agar gerakan tidak loncat saat lag.
  int kini = millis(); // Ambil waktu sekarang sejak program berjalan (dalam milidetik)
  float dt = min((kini - waktuLalu) / 1000.0, 0.05); // Ubah selisih waktu ke detik, mentok di 0.05 agar tidak loncat saat lag
  waktuLalu = kini; // Simpan waktu sekarang untuk dihitung di frame berikutnya

  updateSimulasi(dt); // Putar objek, gerakkan orbit lampu, dan haluskan fokus sesuai waktu dt
  updateKursor(); // Ubah ikon mouse jadi tangan jika mengarah ke objek yang bisa diklik

  background(20, 25, 35); // Cat ulang latar belakang gelap agar gambar frame lama terhapus bersih

  // Simpan posisi awal, geser panggung ke tengah layar sesuai zoom, lalu miringkan sedikit ke bawah agar lantai terlihat.
  pushMatrix(); // Simpan titik nol awal layar supaya pergeseran panggung tidak menular ke HUD
  translate(width * 0.5, height * 0.5 + 62, zoomZ); // Geser panggung ke tengah agak bawah, lalu maju/mundur sesuai zoom scroll
  rotateX(-0.20); // Miringkan panggung sedikit ke depan agar permukaan lantai dan dudukan terlihat jelas

  // Lampu harus dinyalakan sebelum lantai dan objek digambar supaya cahayanya berefek.
  aturPencahayaan(); // Nyalakan semua lampu yang aktif pada frame ini
  gambarLantaiGaleri(); // Gambar panggung lantai beserta tekstur ubinnya
  gambarSemuaObjek(); // Gambar 3 dudukan, bayangan semu, dan 3 objek pameran
  popMatrix(); // Kembalikan titik nol ke posisi awal layar sebelum menggambar HUD 2D

  // HUD digambar paling akhir di luar panggung 3D agar teks selalu berada di lapisan depan.
  gambarHUD(); // Gambar kotak info kiri dan kotak pengaturan lampu kanan di paling depan
}

// Mengatur seluruh sumber cahaya ruang galeri tiap frame.
// Alur: matikan lampu lama -> atur kilap cahaya -> nyalakan ambient, directional, dan point light sesuai tombol ON/OFF -> gambar bola kecil di posisi lampu titik.
void aturPencahayaan() {
  noLights(); // Matikan lampu frame sebelumnya supaya cahaya tidak menumpuk berulang

  // Atur kekuatan pantulan kilap putih untuk objek yang permukaannya mengkilap.
  float spec = 235 * kecerahan; // Hitung kekuatan kilap berdasarkan tingkat kecerahan aktif
  lightSpecular(spec, spec, spec); // Aktifkan pantulan kilap putih pada permukaan benda yang punya shininess

  // Lampu merata dari segala arah agar sisi belakang objek tidak hitam pekat.
  if (lampuAmbient) {
    float a = 78 * kecerahan; // Intensitas cahaya merata sesuai kecerahan
    ambientLight(a, a, a + 10); // Nyalakan cahaya ruangan tanpa arah (biru sedikit lebih tinggi)
  }

  // Lampu searah dari kanan atas depan, seperti sinar matahari atau lampu sorot jauh.
  if (lampuDirectional) {
    float d = 175 * kecerahan; // Intensitas cahaya searah sesuai kecerahan
    directionalLight(d, d, d * 0.96, -0.5, 0.8, -0.6); // Cahaya sejajar menuju kiri-bawah-belakang agar muncul sisi terang dan gelap
  }

  // Lampu titik berwarna seperti bohlam yang bergerak mengelilingi panggung membentuk elips.
  if (lampuPoint) {
    int c = warnaLampu[indexWarna]; // Ambil warna lampu titik yang sedang dipilih lewat tombol W
    float r = red(c) * kecerahan; // Komponen merah dikali tingkat kecerahan
    float g = green(c) * kecerahan; // Komponen hijau dikali tingkat kecerahan
    float b = blue(c) * kecerahan; // Komponen biru dikali tingkat kecerahan

    // Hitung koordinat posisi bohlam berdasarkan sudut orbit (cos untuk kiri-kanan, sin untuk depan-belakang).
    float lx = cos(sudutLampu) * 305; // Posisi X lampu bergerak ke kiri-kanan sejauh 305px
    float ly = -135; // Ketinggian lampu tetap di atas panggung (Y negatif = ke atas)
    float lz = sin(sudutLampu) * 185 + 35; // Posisi Z lampu bergerak maju-mundur membentuk jalur elips

    pointLight(r, g, b, lx, ly, lz); // Nyalakan lampu bohlam di koordinat (lx, ly, lz)

    // Gambar bola lampu bercahaya di titik sumber cahaya, lalu matikan emissive agar objek lain tidak ikut menyala.
    pushMatrix(); // Simpan titik nol panggung sebelum pindah ke posisi bohlam
    translate(lx, ly, lz); // Geser tepat ke koordinat posisi bohlam
    noStroke(); // Hilangkan garis jaring hitam pada bola agar mulus
    emissive(r, g, b); // Buat bola kecil tampak bercahaya sendiri sesuai warna lampu
    fill(c); // Beri warna dasar bola sesuai warna lampu terpilih
    sphere(10); // Gambar bola lampu ukuran jari-jari 10px
    emissive(0); // Wajib dimatikan lagi supaya lantai dan objek lain tidak ikut berpendar sendiri
    popMatrix(); // Kembalikan titik nol ke posisi panggung
  }
}
