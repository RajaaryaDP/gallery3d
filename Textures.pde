PImage texBatik;
PImage texPlanet;
PImage texBatu;
PGraphics texLantai;

void initTextures() {
  texBatik = buatTeksturBatik(200);
  texPlanet = buatTeksturPlanet(200);
  texBatu = buatTeksturBatu(200);
  texLantai = buatTeksturLantai(256);
}

PImage buatTeksturBatik(int sz) {
  PImage img = createImage(sz, sz, RGB);
  img.loadPixels();
  for (int y = 0; y < sz; y++) {
    for (int x = 0; x < sz; x++) {
      float pola = sin((x + y) * 0.14) * cos((x - y) * 0.14);
      if (x < 10 || y < 10 || x > sz - 10 || y > sz - 10) {
        img.pixels[y * sz + x] = color(215, 170, 75);
      } else if (pola > 0.25) {
        img.pixels[y * sz + x] = color(220, 175, 80);
      } else if (pola < -0.25) {
        img.pixels[y * sz + x] = color(28, 52, 96);
      } else {
        img.pixels[y * sz + x] = color(62, 38, 30);
      }
    }
  }
  img.updatePixels();
  return img;
}

PImage buatTeksturPlanet(int sz) {
  PImage img = createImage(sz, sz, RGB);
  img.loadPixels();
  noiseSeed(12);
  for (int y = 0; y < sz; y++) {
    for (int x = 0; x < sz; x++) {
      float n = noise(x * 0.035, y * 0.035);
      if (y < 16 || y > sz - 16) {
        img.pixels[y * sz + x] = color(235, 245, 255);
      } else if (n < 0.48) {
        img.pixels[y * sz + x] = color(25, 105, 185);
      } else if (n < 0.65) {
        img.pixels[y * sz + x] = color(65, 155, 85);
      } else {
        img.pixels[y * sz + x] = color(185, 165, 120);
      }
    }
  }
  img.updatePixels();
  return img;
}

PImage buatTeksturBatu(int sz) {
  PImage img = createImage(sz, sz, RGB);
  img.loadPixels();
  noiseSeed(24);
  for (int y = 0; y < sz; y++) {
    int baris = y / 25;
    int geser = (baris % 2 == 0) ? 0 : 25;
    for (int x = 0; x < sz; x++) {
      boolean garis = (y % 25 < 3) || ((x + geser) % 50 < 3);
      if (garis) {
        img.pixels[y * sz + x] = color(128, 108, 82);
      } else {
        float variasi = noise(x * 0.08, y * 0.08) * 38;
        img.pixels[y * sz + x] = color(206 + variasi, 178 + variasi, 130 + variasi);
      }
    }
  }
  img.updatePixels();
  return img;
}

PGraphics buatTeksturLantai(int sz) {
  PGraphics pg = createGraphics(sz, sz);
  pg.beginDraw();
  pg.background(36, 42, 56);
  pg.noStroke();
  int petak = sz / 8;
  for (int y = 0; y < 8; y++) {
    for (int x = 0; x < 8; x++) {
      pg.fill((x + y) % 2 == 0 ? color(42, 49, 65) : color(34, 40, 54));
      pg.rect(x * petak, y * petak, petak, petak);
    }
  }
  pg.stroke(56, 65, 84);
  pg.strokeWeight(1);
  for (int i = 0; i <= sz; i += petak) {
    pg.line(i, 0, i, sz);
    pg.line(0, i, sz, i);
  }
  pg.endDraw();
  return pg;
}

void gambarLantaiGaleri() {
  pushStyle();
  noStroke();
  specular(55, 62, 76);
  shininess(12);

  pushMatrix();
  translate(0, 96, 0);
  fill(34, 40, 54);
  box(830, 14, 390);
  popMatrix();

  noTint();
  textureMode(NORMAL);
  beginShape(QUADS);
  texture(texLantai);
  normal(0, -1, 0);
  vertex(-412, 88.6, -192, 0, 0);
  vertex( 412, 88.6, -192, 1, 0);
  vertex( 412, 88.6,  192, 1, 1);
  vertex(-412, 88.6,  192, 0, 1);
  endShape();
  popStyle();
}
