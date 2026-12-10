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

// Menyiapkan 4 pilihan warna RGB untuk lampu titik (Putih, Emas, Biru Sian, Magenta).
// Alur: dipanggil sekali dari setup() karena fungsi color() baru aman dipakai setelah program berjalan.
void initPalette() {
  warnaLampu = new int[] {
    color(255, 250, 240),
    color(255, 205, 110),
    color(90, 220, 255),
    color(245, 110, 255)
  };
}

// Mengembalikan seluruh kondisi aplikasi ke posisi semula (dipanggil saat mulai dan saat tombol R ditekan).
// Alur: pilih ulang Kubus Batik (indeks 0) -> kembalikan rotasi dan fokus ketiga objek -> nyalakan semua lampu ke setelan awal.
void resetState() {
  objekTerpilih = 0;
  autoRotasi = true;
  zoomZ = 0;

  // Atur ulang sudut awal tiap objek, hanya objek ke-0 yang langsung fokus (1.0).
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

// Memperbarui semua angka animasi berdasarkan selisih waktu (dt) agar kecepatan konsisten di semua laptop.
// Alur: jika tidak dijeda, tambah waktu melayang, putar ketiga objek, dan gerakkan orbit lampu -> lalu geser nilai fokus secara halus.
void updateSimulasi(float dt) {
  if (autoRotasi) {
    waktuAnimasi += dt;

    // Objek yang sedang dipilih berputar lebih cepat (0.95) dibanding dua objek lain (0.45).
    for (int i = 0; i < 3; i++) {
      float omega = (i == objekTerpilih) ? 0.95 : 0.45;
      rotY[i] = (rotY[i] + omega * dt) % TWO_PI;
    }

    // Geser sudut orbit lampu titik hanya jika lampu titik dan orbit sama-sama menyala.
    if (lampuPoint && orbitLampu) {
      sudutLampu = (sudutLampu + 1.15 * dt) % TWO_PI;
    }
  }

  // Geser nilai fokus pelan-pelan mendekati 1 (jika dipilih) atau 0 (jika tidak) memakai lerp agar transisi mulus.
  for (int i = 0; i < 3; i++) {
    float target = (i == objekTerpilih) ? 1.0 : 0.0;
    fokus[i] = lerp(fokus[i], target, min(1.0, dt * 7.5));
  }
}

// Mengubah angka progres linear (0 sampai 1) menjadi kurva gerakan yang cepat di awal lalu melambat di akhir.
// Alur: kunci nilai di rentang 0..1 agar aman, lalu hitung hasil lengkungan kuadratnya.
float easeOutQuad(float t) {
  float c = constrain(t, 0.0, 1.0);
  return 1.0 - (1.0 - c) * (1.0 - c);
}
