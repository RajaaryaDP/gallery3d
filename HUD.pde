PFont hudFont;

void initHUD() {
  hudFont = createFont("SansSerif", 18, true);
}

void gambarHUD() {
  hint(DISABLE_DEPTH_TEST);
  // Restore default perspective and camera so HUD stays aligned in ortho mode.
  perspective();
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

void gambarPanelObjek() {
  int x = 20;
  int y = 20;
  int w = 410;
  int h = 142;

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

  String statusGerak = autoRotasi ? "AKTIF" : "JEDA";
  fill(autoRotasi ? color(110, 231, 183) : color(252, 165, 165));
  text("Animasi [Spasi]: " + statusGerak, x + 16, y + 80);

  fill(203, 213, 225);
  textAlign(RIGHT, TOP);
  text("Proyeksi [P]: " + (pakaiOrtho ? "Ortografis" : "Perspektif"), x + w - 16, y + 80);

  textAlign(LEFT, TOP);
  fill(203, 213, 225);
  text("Pilih: Klik / [1-3] / [Tab]  |  Putar: Drag / Panah", x + 16, y + 102);
  text("Zoom: Scroll / [ ]  |  Reset: [R]", x + 16, y + 120);
}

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

void gambarBarisStatus(String label, String nilai, boolean aktif, int x, int y, int w) {
  textSize(12);
  fill(203, 213, 225);
  textAlign(LEFT, TOP);
  text(label, x + 16, y);

  fill(aktif ? color(110, 231, 183) : color(252, 165, 165));
  textAlign(RIGHT, TOP);
  text(nilai, x + w - 16, y);
}
