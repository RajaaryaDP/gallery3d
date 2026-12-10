PImage texBatik;
PImage texPlanet;
PImage texBatu;
PGraphics texLantai;

// Membuat seluruh tekstur sekali saja saat setup() lewat kode tanpa file gambar eksternal.
// Alur: buat tekstur batik, planet, dan batu (200x200), lalu buat pola ubin lantai (256x256).
void initTextures() {
  texBatik = buatTeksturBatik(200);
  texPlanet = buatTeksturPlanet(200);
  texBatu = buatTeksturBatu(200);
  texLantai = buatTeksturLantai(256);
}

// Membuat tekstur batik motif ceplok 4x4 + bingkai emas menggunakan PGraphics.
// Alur: isi latar cokelat -> loop 4x4 petak dan gambar 3 lingkaran konsentris di titik tengah (cx, cy) -> tambah bingkai emas di tepi.
PImage buatTeksturBatik(int sz) {
  PGraphics pg = createGraphics(sz, sz);
  pg.beginDraw();
  pg.background(62, 38, 30);          // Latar cokelat batik
  pg.noStroke();

  int jumlah = 4;
  float petak = sz / (float) jumlah;
  for (int y = 0; y < jumlah; y++) {
    for (int x = 0; x < jumlah; x++) {
      float cx = x * petak + petak * 0.5;
      float cy = y * petak + petak * 0.5;

      pg.fill(28, 52, 96);            // Lingkaran luar biru tua
      pg.ellipse(cx, cy, petak * 0.82, petak * 0.82);

      pg.fill(220, 175, 80);          // Motif tengah emas
      pg.ellipse(cx, cy, petak * 0.44, petak * 0.44);

      pg.fill(62, 38, 30);            // Titik pusat cokelat
      pg.ellipse(cx, cy, petak * 0.16, petak * 0.16);
    }
  }

  // Bingkai emas di tepi
  pg.noFill();
  pg.stroke(215, 170, 75);
  pg.strokeWeight(18);
  pg.rect(0, 0, sz, sz);

  pg.endDraw();
  return pg;
}

// Membuat tekstur permukaan planet berlapis menggunakan PGraphics.
// Alur: isi laut biru -> gambar elips benua hijau dan gurun cokelat -> tambah persegi putih di tepi atas dan bawah sebagai kutub.
PImage buatTeksturPlanet(int sz) {
  PGraphics pg = createGraphics(sz, sz);
  pg.beginDraw();
  pg.background(25, 105, 185);        // Laut biru
  pg.noStroke();

  // Daratan / benua hijau
  pg.fill(65, 155, 85);
  pg.ellipse(sz * 0.28, sz * 0.38, sz * 0.38, sz * 0.22);
  pg.ellipse(sz * 0.72, sz * 0.46, sz * 0.40, sz * 0.26);
  pg.ellipse(sz * 0.52, sz * 0.72, sz * 0.34, sz * 0.20);

  // Gurun cokelat di atas benua
  pg.fill(185, 165, 120);
  pg.ellipse(sz * 0.32, sz * 0.40, sz * 0.16, sz * 0.09);
  pg.ellipse(sz * 0.74, sz * 0.48, sz * 0.18, sz * 0.11);

  // Salju kutub utara dan selatan
  pg.fill(235, 245, 255);
  pg.rect(0, 0, sz, 18);
  pg.rect(0, sz - 18, sz, 18);

  pg.endDraw();
  return pg;
}

// Membuat tekstur dinding batu bata 8x4 berselang-seling menggunakan PGraphics.
// Alur: isi latar cokelat gelap sebagai celah nat -> gambar bata per baris (baris ganjil digeser setengah lebar) dengan dua gradasi warna.
PImage buatTeksturBatu(int sz) {
  PGraphics pg = createGraphics(sz, sz);
  pg.beginDraw();
  pg.background(128, 108, 82);        // Warna nat (celah antar bata)
  pg.noStroke();

  int baris = 8;
  int kolom = 4;
  int tinggi = sz / baris;
  int lebar = sz / kolom;
  int nat = 3;

  for (int b = 0; b < baris; b++) {
    int geser = (b % 2 == 0) ? 0 : lebar / 2;
    for (int k = -1; k <= kolom; k++) {
      boolean terang = ((b + k) % 2 == 0);
      pg.fill(terang ? color(222, 194, 146) : color(206, 178, 130));
      pg.rect(k * lebar + geser + nat, b * tinggi + nat, lebar - nat, tinggi - nat);
    }
  }

  pg.endDraw();
  return pg;
}

// Membuat gambar ubin lantai 8x8 menggunakan kanvas 2D tersembunyi (PGraphics).
// Alur: buka kanvas (beginDraw) -> gambar kotak selang-seling dua warna gelap -> gambar garis nat antar-ubin -> tutup kanvas (endDraw).
PGraphics buatTeksturLantai(int sz) {
  PGraphics pg = createGraphics(sz, sz);
  pg.beginDraw();
  pg.background(36, 42, 56);
  pg.noStroke();

  int petak = sz / 8;
  for (int y = 0; y < 8; y++) {
    for (int x = 0; x < 8; x++) {
      boolean terang = ((x + y) % 2 == 0);
      pg.fill(terang ? color(42, 49, 65) : color(34, 40, 54));
      pg.rect(x * petak, y * petak, petak, petak);
    }
  }

  // Tambah garis tipis pembatas ubin secara vertikal dan horizontal.
  pg.stroke(56, 65, 84);
  pg.strokeWeight(1);
  for (int i = 0; i <= sz; i += petak) {
    pg.line(i, 0, i, sz);
    pg.line(0, i, sz, i);
  }

  pg.endDraw();
  return pg;
}

// Menggambar lantai panggung galeri beserta permukaan ubin berteksturnya tiap frame.
// Alur: atur kilap tipis lantai -> gambar kotak badan lantai 3D -> tempelkan texLantai ke bidang datar di atasnya memakai koordinat UV 0..1.
void gambarLantaiGaleri() {
  pushStyle();
  noStroke();
  specular(55, 62, 76);
  shininess(12);

  // Badan lantai berupa balok tipis agar panggung terlihat punya ketebalan.
  pushMatrix();
  translate(0, 96, 0);
  fill(34, 40, 54);
  box(830, 14, 390);
  popMatrix();

  // Tempel tekstur ubin sedikit di atas balok (y = 88.6) dengan normal ke atas (-1) agar terkena cahaya dan tidak berkedip.
  float halfW = 412;
  float halfD = 192;
  float yAtas = 88.6;

  noTint();
  textureMode(NORMAL);
  beginShape(QUADS);
  texture(texLantai);
  normal(0, -1, 0);
  vertex(-halfW, yAtas, -halfD, 0, 0);
  vertex( halfW, yAtas, -halfD, 1, 0);
  vertex( halfW, yAtas,  halfD, 1, 1);
  vertex(-halfW, yAtas,  halfD, 0, 1);
  endShape();
  popStyle();
}
