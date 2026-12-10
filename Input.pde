boolean dragAktif = false;

// Mengecek apakah kursor berada di dalam kotak HUD kiri atau kanan.
// Alur: bandingkan posisi (mx, my) dengan batas kotak kiri dan kanan, lalu kembalikan true jika menyentuh salah satunya.
boolean diDalamHUD(float mx, float my) {
  boolean panelKiri = (mx >= 20 && mx <= 430 && my >= 20 && my <= 162);
  boolean panelKanan = (mx >= width - 350 && mx <= width - 20 && my >= 20 && my <= 198);
  return panelKiri || panelKanan;
}

// Mencari objek 3D mana yang sedang ditunjuk kursor mouse di layar.
// Alur: cek satu per satu jarak mouse ke titik layar (layarX, layarY) ketiga objek -> jika < 85 piksel kembalikan nomornya, jika tidak kembalikan -1.
int cariObjekDiKursor(float mx, float my) {
  for (int i = 0; i < 3; i++) {
    if (dist(mx, my, layarX[i], layarY[i]) < 85) {
      return i;
    }
  }
  return -1;
}

// Mengganti bentuk ikon kursor tiap frame sebagai petunjuk objek bisa diklik.
// Alur: jika kursor di luar HUD dan mengenai salah satu objek, ubah jadi tangan (HAND); jika tidak, kembalikan ke panah (ARROW).
void updateKursor() {
  if (!diDalamHUD(mouseX, mouseY) && cariObjekDiKursor(mouseX, mouseY) >= 0) {
    cursor(HAND);
  } else {
    cursor(ARROW);
  }
}

// Dijalankan sekali saat tombol mouse ditekan.
// Alur: jika klik di atas HUD abaikan -> jika di area 3D aktifkan status drag -> jika klik tepat mengenai objek, jadikan objek tersebut pilihan aktif.
void mousePressed() {
  if (diDalamHUD(mouseX, mouseY)) {
    dragAktif = false;
    return;
  }
  dragAktif = true;
  int kena = cariObjekDiKursor(mouseX, mouseY);
  if (kena >= 0) {
    objekTerpilih = kena;
  }
}

// Dijalankan saat tombol mouse dilepas untuk menghentikan mode geser (drag).
void mouseReleased() {
  dragAktif = false;
}

// Dijalankan terus saat mouse digeser sambil ditahan.
// Alur: hanya jalan jika drag dimulai di area 3D -> geseran horizontal memutar rotY, geseran vertikal memutar rotX dengan batas agar tidak terbalik.
void mouseDragged() {
  if (!dragAktif) return;
  rotY[objekTerpilih] = (rotY[objekTerpilih] + (mouseX - pmouseX) * 0.012) % TWO_PI;
  rotX[objekTerpilih] = constrain(rotX[objekTerpilih] + (mouseY - pmouseY) * 0.012, -ROT_X_BATAS, ROT_X_BATAS);
}

// Dijalankan saat roda scroll mouse diputar untuk mendekatkan atau menjauhkan panggung.
// Alur: ubah jarak zoomZ sebesar 25 per guliran, lalu kunci di rentang ZOOM_MIN sampai ZOOM_MAX.
void mouseWheel(MouseEvent event) {
  zoomZ = constrain(zoomZ - event.getCount() * 25, ZOOM_MIN, ZOOM_MAX);
}

// Dijalankan setiap ada tombol keyboard yang ditekan untuk mengubah state aplikasi.
// Alur: cek angka 1-3 (pilih objek) -> Spasi (jeda) -> A/D/L/O/W/+/- (pengaturan lampu) -> R (reset) -> tombol panah (putar objek tanpa mouse).
void keyPressed() {
  if (key == '1') {
    objekTerpilih = 0;
  } else if (key == '2') {
    objekTerpilih = 1;
  } else if (key == '3') {
    objekTerpilih = 2;
  } else if (key == ' ') {
    autoRotasi = !autoRotasi;
  } else if (key == 'a' || key == 'A') {
    lampuAmbient = !lampuAmbient;
  } else if (key == 'd' || key == 'D') {
    lampuDirectional = !lampuDirectional;
  } else if (key == 'l' || key == 'L') {
    lampuPoint = !lampuPoint;
  } else if (key == 'o' || key == 'O') {
    orbitLampu = !orbitLampu;
  } else if (key == 'w' || key == 'W') {
    // Modulo (%) membuat urutan warna kembali ke 0 setelah mencapai warna terakhir.
    indexWarna = (indexWarna + 1) % warnaLampu.length;
  } else if (key == '+' || key == '=') {
    kecerahan = constrain(kecerahan + 0.1, CERAH_MIN, CERAH_MAX);
  } else if (key == '-' || key == '_') {
    kecerahan = constrain(kecerahan - 0.1, CERAH_MIN, CERAH_MAX);
  } else if (key == 'r' || key == 'R') {
    resetState();
  } else if (key == CODED) {
    // Tombol panah dibaca lewat keyCode untuk memutar objek terpilih lewat keyboard tanpa mouse.
    if (keyCode == LEFT) rotY[objekTerpilih] -= 0.15;
    else if (keyCode == RIGHT) rotY[objekTerpilih] += 0.15;
    else if (keyCode == UP) rotX[objekTerpilih] = constrain(rotX[objekTerpilih] - 0.12, -ROT_X_BATAS, ROT_X_BATAS);
    else if (keyCode == DOWN) rotX[objekTerpilih] = constrain(rotX[objekTerpilih] + 0.12, -ROT_X_BATAS, ROT_X_BATAS);
  }
}
