PShape shapeKubus;
PShape shapeBola;
PShape shapePiramida;
PShape shapePedestal;

// Membangun 4 bentuk 3D utama sekali saja saat setup() lalu menyimpannya ke PShape.
// Alur: set warna dasar putih tanpa garis tepi -> buat kubus dan bola lengkap dengan tekstur serta kilapnya -> buat piramida dan dudukan.
void initModels() {
  pushStyle();
  fill(255);
  noStroke();

  // Kubus batik dibuat dari primitif BOX dengan kilap sedang seperti kayu pernis (shininess 22).
  shapeKubus = createShape(BOX, 105);
  shapeKubus.setTexture(texBatik);
  shapeKubus.setSpecular(color(145, 130, 105));
  shapeKubus.setShininess(22);

  // Bola planet dibuat dari primitif SPHERE dengan kilap tinggi seperti permukaan licin (shininess 52).
  shapeBola = createShape(SPHERE, 66);
  shapeBola.setTexture(texPlanet);
  shapeBola.setSpecular(color(240, 245, 255));
  shapeBola.setShininess(52);

  shapePiramida = buatPiramida(120, 125, texBatu);
  shapePedestal = buatPedestal();
  popStyle();
}

// Membuat satu dudukan pameran bertingkat dari gabungan 3 kotak.
// Alur: buat wadah GROUP -> tambah kotak alas di bawah, badan di tengah, dan bibir atas -> matikan warna bawaan agar bisa diganti saat dipilih.
PShape buatPedestal() {
  PShape grup = createShape(GROUP);

  PShape alas = createShape(BOX, 142, 10, 142);
  alas.setStroke(false);
  alas.translate(0, 17, 0);
  grup.addChild(alas);

  PShape badan = createShape(BOX, 126, 30, 126);
  badan.setStroke(false);
  badan.translate(0, -1, 0);
  grup.addChild(badan);

  PShape bingkaiAtas = createShape(BOX, 134, 6, 134);
  bingkaiAtas.setStroke(false);
  bingkaiAtas.translate(0, -19, 0);
  grup.addChild(bingkaiAtas);

  // Matikan warna bawaan PShape agar warna dudukan bisa dicerahkan halus lewat fill() saat objek dipilih.
  grup.disableStyle();
  return grup;
}

// Membuat piramida manual karena Processing tidak punya primitif piramida bawaan.
// Alur: hitung ukuran dan arah permukaan (normal) -> susun 4 sisi segitiga bertekstur -> susun 1 alas persegi -> gabungkan ke satu GROUP.
PShape buatPiramida(float lebar, float tinggi, PImage tex) {
  // Hitung setengah lebar, posisi puncak/alas, serta arah normal miring bernilai panjang 1 untuk perhitungan cahaya.
  float s = lebar * 0.5;
  float atas = -tinggi * 0.5;
  float bawah = tinggi * 0.5;
  float len = sqrt(s * s + tinggi * tinggi);
  float ny = -s / len;
  float nz = tinggi / len;

  PShape grup = createShape(GROUP);

  // Bentuk 4 sisi segitiga miring (depan, kanan, belakang, kiri) dan tempelkan tekstur batu dengan UV 0..1.
  PShape sisi = createShape();
  sisi.beginShape(TRIANGLES);
  sisi.noStroke();
  sisi.fill(255);
  sisi.textureMode(NORMAL);
  sisi.texture(tex);

  // Titik tiap segitiga diurutkan searah jarum jam agar sisi luar menghadap depan dan terkena cahaya dengan benar.
  sisi.normal(0, ny, nz);
  sisi.vertex(0, atas, 0, 0.5, 0);
  sisi.normal(0, ny, nz);
  sisi.vertex(s, bawah, s, 1, 1);
  sisi.normal(0, ny, nz);
  sisi.vertex(-s, bawah, s, 0, 1);

  sisi.normal(nz, ny, 0);
  sisi.vertex(0, atas, 0, 0.5, 0);
  sisi.normal(nz, ny, 0);
  sisi.vertex(s, bawah, -s, 1, 1);
  sisi.normal(nz, ny, 0);
  sisi.vertex(s, bawah, s, 0, 1);

  sisi.normal(0, ny, -nz);
  sisi.vertex(0, atas, 0, 0.5, 0);
  sisi.normal(0, ny, -nz);
  sisi.vertex(-s, bawah, -s, 1, 1);
  sisi.normal(0, ny, -nz);
  sisi.vertex(s, bawah, -s, 0, 1);

  sisi.normal(-nz, ny, 0);
  sisi.vertex(0, atas, 0, 0.5, 0);
  sisi.normal(-nz, ny, 0);
  sisi.vertex(-s, bawah, s, 1, 1);
  sisi.normal(-nz, ny, 0);
  sisi.vertex(-s, bawah, -s, 0, 1);
  sisi.endShape();
  // Atur kilap rendah (shininess 4) agar permukaan batu terlihat kasar dan tidak mengkilap.
  sisi.setSpecular(color(35, 32, 28));
  sisi.setShininess(4);
  grup.addChild(sisi);

  // Bentuk penutup bagian bawah (alas persegi) dengan arah normal menghadap ke bawah.
  PShape alas = createShape();
  alas.beginShape(QUADS);
  alas.noStroke();
  alas.fill(255);
  alas.textureMode(NORMAL);
  alas.texture(tex);
  alas.normal(0, 1, 0);
  alas.vertex(-s, bawah, s, 0, 0);
  alas.vertex(s, bawah, s, 1, 0);
  alas.vertex(s, bawah, -s, 1, 1);
  alas.vertex(-s, bawah, -s, 0, 1);
  alas.endShape();
  alas.setSpecular(color(35, 32, 28));
  alas.setShininess(4);
  grup.addChild(alas);

  return grup;
}

// Menggambar ketiga dudukan beserta objek pamerannya di setiap frame.
// Alur per objek: simpan posisi -> geser ke kiri/tengah/kanan -> gambar dudukan dan cincin fokus -> gambar bayangan semu -> naik ke posisi objek -> catat titik klik layar -> perbesar, putar, dan cetak bentuk 3D -> kembalikan posisi.
void gambarSemuaObjek() {
  for (int i = 0; i < 3; i++) {
    // e adalah nilai slider halus 0 (tidak dipilih) sampai 1 (dipilih penuh).
    float e = easeOutQuad(fokus[i]);
    boolean dipilih = (i == objekTerpilih);

    // Isolasi posisi objek ke-i supaya pergeserannya tidak mengacaukan objek lain.
    pushMatrix();
    translate(POSISI_X[i], 0, lerp(0, 48, e));

    // Gambar dudukan di ruang sendiri agar dudukan tetap diam dan tidak ikut membesar atau berputar bersama objek.
    pushMatrix();
    translate(0, 68, 0);
    noStroke();
    fill(lerpColor(color(58, 65, 80), color(94, 108, 132), e));
    specular(70, 75, 85);
    shininess(10);
    shape(shapePedestal);

    // Saat objek mulai fokus (e > 0.05), gambar cincin kuning mendatar di atas dudukan yang transparansinya mengikuti e.
    if (e > 0.05) {
      translate(0, -23.5, 0);
      rotateX(HALF_PI);
      noFill();
      stroke(245, 196, 105, int(235 * e));
      strokeWeight(dipilih ? 3 : 2);
      ellipse(0, 0, 124, 124);
    }
    popMatrix();

    // Hitung gerak naik-turun melayang dan tambahan angkatan saat dipilih, lalu gambar bayangan semu di atas dudukan.
    float melayang = sin(waktuAnimasi * 2.4 + i) * 7.0;
    float angkat = lerp(0, -12, e);
    gambarBayanganSemu(melayang + angkat);

    // Pindahkan titik pusat ke tengah objek, lalu simpan posisi 2D-nya di layar agar bisa dideteksi saat diklik mouse.
    translate(0, -35 + melayang + angkat, 0);
    layarX[i] = screenX(0, 0, 0);
    layarY[i] = screenY(0, 0, 0);

    // Terapkan skala membesar saat fokus (1.0 ke 1.18) dan putar objek di tempatnya sendiri.
    scale(lerp(1.0, 1.18, e));
    rotateX(rotX[i]);
    rotateY(rotY[i]);

    noStroke();
    fill(255);
    if (i == 0) {
      shape(shapeKubus);
    } else if (i == 1) {
      shape(shapeBola);
    } else {
      shape(shapePiramida);
    }
    popMatrix();
  }
}

// Menggambar lingkaran gelap transparan di atas dudukan sebagai bayangan semu (bukan bayangan fisik dari arah lampu).
// Alur: geser ke permukaan atas dudukan -> rebahkan lingkaran 90 derajat -> kecilkan ukuran saat objek naik tinggi -> gambar elips.
void gambarBayanganSemu(float offsetY) {
  pushStyle();
  pushMatrix();
  translate(0, 44.5, 0);
  rotateX(HALF_PI);
  noStroke();
  // Ubah ketinggian objek menjadi skala bayangan: makin tinggi objek naik, bayangan makin mengecil.
  float s = constrain(map(offsetY, -20, 10, 0.78, 1.05), 0.72, 1.08);
  fill(8, 12, 20, 125);
  ellipse(0, 0, 86 * s, 86 * s);
  popMatrix();
  popStyle();
}
