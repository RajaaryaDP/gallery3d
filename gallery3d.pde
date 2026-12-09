void setup() {
  size(1050, 660, P3D);
  surface.setTitle("Galeri 3D Interaktif - UAS Grafika Komputer");
  sphereDetail(28);

  initPalette();
  initTextures();
  initModels();
  initHUD();
  resetState();
  waktuLalu = millis();
}

void draw() {
  int kini = millis();
  float dt = min((kini - waktuLalu) / 1000.0, 0.05);
  waktuLalu = kini;

  updateSimulasi(dt);
  updateKursor();

  background(20, 25, 35);
  aturProyeksi();

  pushMatrix();
  translate(width * 0.5, height * 0.5 + 62, zoomZ);
  rotateX(-0.20);

  aturPencahayaan();
  gambarLantaiGaleri();
  gambarSemuaObjek();
  popMatrix();

  gambarHUD();
}

void aturProyeksi() {
  if (pakaiOrtho) {
    float halfW = width * 0.52;
    float halfH = height * 0.52;
    ortho(-halfW, halfW, -halfH, halfH, -1500, 1500);
  } else {
    perspective();
  }
}

void aturPencahayaan() {
  noLights();

  float spec = 235 * kecerahan;
  lightSpecular(spec, spec, spec);

  if (lampuAmbient) {
    float a = 78 * kecerahan;
    ambientLight(a, a, a + 10);
  }

  if (lampuDirectional) {
    float d = 175 * kecerahan;
    directionalLight(d, d, d * 0.96, -0.5, 0.8, -0.6);
  }

  if (lampuPoint) {
    int c = warnaLampu[indexWarna];
    float r = red(c) * kecerahan;
    float g = green(c) * kecerahan;
    float b = blue(c) * kecerahan;

    float lx = cos(sudutLampu) * 305;
    float ly = -135;
    float lz = sin(sudutLampu) * 185 + 35;

    pointLight(r, g, b, lx, ly, lz);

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
