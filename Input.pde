boolean dragAktif = false;

boolean diDalamHUD(float mx, float my) {
  boolean panelKiri = (mx >= 20 && mx <= 430 && my >= 20 && my <= 162);
  boolean panelKanan = (mx >= width - 350 && mx <= width - 20 && my >= 20 && my <= 198);
  return panelKiri || panelKanan;
}

int cariObjekDiKursor(float mx, float my) {
  for (int i = 0; i < 3; i++) {
    if (dist(mx, my, layarX[i], layarY[i]) < 85) {
      return i;
    }
  }
  return -1;
}

void updateKursor() {
  if (!diDalamHUD(mouseX, mouseY) && cariObjekDiKursor(mouseX, mouseY) >= 0) {
    cursor(HAND);
  } else {
    cursor(ARROW);
  }
}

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

void mouseReleased() {
  dragAktif = false;
}

void mouseDragged() {
  if (!dragAktif) return;
  rotY[objekTerpilih] = (rotY[objekTerpilih] + (mouseX - pmouseX) * 0.012) % TWO_PI;
  rotX[objekTerpilih] = constrain(rotX[objekTerpilih] + (mouseY - pmouseY) * 0.012, -ROT_X_BATAS, ROT_X_BATAS);
}

void mouseWheel(MouseEvent event) {
  zoomZ = constrain(zoomZ - event.getCount() * 25, ZOOM_MIN, ZOOM_MAX);
}

void keyPressed() {
  if (key == '1') {
    objekTerpilih = 0;
  } else if (key == '2') {
    objekTerpilih = 1;
  } else if (key == '3') {
    objekTerpilih = 2;
  } else if (key == TAB) {
    objekTerpilih = (objekTerpilih + 1) % 3;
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
    indexWarna = (indexWarna + 1) % warnaLampu.length;
  } else if (key == 'p' || key == 'P') {
    pakaiOrtho = !pakaiOrtho;
  } else if (key == '+' || key == '=') {
    kecerahan = constrain(kecerahan + 0.1, CERAH_MIN, CERAH_MAX);
  } else if (key == '-' || key == '_') {
    kecerahan = constrain(kecerahan - 0.1, CERAH_MIN, CERAH_MAX);
  } else if (key == '[') {
    zoomZ = constrain(zoomZ - 25, ZOOM_MIN, ZOOM_MAX);
  } else if (key == ']') {
    zoomZ = constrain(zoomZ + 25, ZOOM_MIN, ZOOM_MAX);
  } else if (key == 'r' || key == 'R') {
    resetState();
  } else if (key == CODED) {
    // Keyboard rotation alternative so every camera/exhibit action works without a mouse.
    if (keyCode == LEFT) rotY[objekTerpilih] -= 0.15;
    else if (keyCode == RIGHT) rotY[objekTerpilih] += 0.15;
    else if (keyCode == UP) rotX[objekTerpilih] = constrain(rotX[objekTerpilih] - 0.12, -ROT_X_BATAS, ROT_X_BATAS);
    else if (keyCode == DOWN) rotX[objekTerpilih] = constrain(rotX[objekTerpilih] + 0.12, -ROT_X_BATAS, ROT_X_BATAS);
  }
}
