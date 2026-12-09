final float[] ROT_X_AWAL = { 0.25, 0.15, 0.20 };
final float[] POSISI_X = { -235, 0, 235 };
final String[] NAMA_OBJEK = { "Kubus Batik", "Bola Planet", "Piramida Batu" };
final String[] MATERIAL_OBJEK = {
  "Kayu pernis (shininess 22)",
  "Permukaan licin (shininess 52)",
  "Batu matte (shininess 4)"
};
final String[] NAMA_WARNA = { "Putih", "Emas", "Biru Sian", "Magenta" };

final float ZOOM_MIN = -250;
final float ZOOM_MAX = 180;
final float CERAH_MIN = 0.2;
final float CERAH_MAX = 1.3;
final float ROT_X_BATAS = 1.2;

int[] warnaLampu;
float[] rotX = new float[3];
float[] rotY = new float[3];
float[] fokus = new float[3];
float[] layarX = new float[3];
float[] layarY = new float[3];

int objekTerpilih;
boolean autoRotasi;
boolean pakaiOrtho;
float zoomZ;

boolean lampuAmbient;
boolean lampuDirectional;
boolean lampuPoint;
boolean orbitLampu;
float kecerahan;
float sudutLampu;
int indexWarna;

int waktuLalu;
float waktuAnimasi;

void initPalette() {
  warnaLampu = new int[] {
    color(255, 250, 240),
    color(255, 205, 110),
    color(90, 220, 255),
    color(245, 110, 255)
  };
}

void resetState() {
  objekTerpilih = 0;
  autoRotasi = true;
  pakaiOrtho = false;
  zoomZ = 0;

  for (int i = 0; i < 3; i++) {
    rotX[i] = ROT_X_AWAL[i];
    rotY[i] = 0;
    fokus[i] = (i == 0) ? 1.0 : 0.0;
  }

  lampuAmbient = true;
  lampuDirectional = true;
  lampuPoint = true;
  orbitLampu = true;
  kecerahan = 0.85;
  sudutLampu = 0;
  indexWarna = 0;
  waktuAnimasi = 0;
}

void updateSimulasi(float dt) {
  if (autoRotasi) {
    waktuAnimasi += dt;
    for (int i = 0; i < 3; i++) {
      float omega = (i == objekTerpilih) ? 0.95 : 0.45;
      rotY[i] = (rotY[i] + omega * dt) % TWO_PI;
    }
    if (lampuPoint && orbitLampu) {
      sudutLampu = (sudutLampu + 1.15 * dt) % TWO_PI;
    }
  }

  // Smoothly interpolate focus lift, depth, and scale when switching exhibits.
  for (int i = 0; i < 3; i++) {
    float target = (i == objekTerpilih) ? 1.0 : 0.0;
    fokus[i] = lerp(fokus[i], target, min(1.0, dt * 7.5));
  }
}

float easeOutQuad(float t) {
  float c = constrain(t, 0.0, 1.0);
  return 1.0 - (1.0 - c) * (1.0 - c);
}
