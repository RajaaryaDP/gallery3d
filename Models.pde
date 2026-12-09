PShape shapeKubus;
PShape shapeBola;
PShape shapePiramida;
PShape shapePedestal;

void initModels() {
  pushStyle();
  fill(255);
  noStroke();

  shapeKubus = createShape(BOX, 105);
  shapeKubus.setTexture(texBatik);
  shapeKubus.setSpecular(color(145, 130, 105));
  shapeKubus.setShininess(22);

  shapeBola = createShape(SPHERE, 66);
  shapeBola.setTexture(texPlanet);
  shapeBola.setSpecular(color(240, 245, 255));
  shapeBola.setShininess(52);

  shapePiramida = buatPiramida(120, 125, texBatu);
  shapePedestal = buatPedestal();
  popStyle();
}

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

  // Disable retained fill so selection focus can tint the pedestal smoothly.
  grup.disableStyle();
  return grup;
}

PShape buatPiramida(float lebar, float tinggi, PImage tex) {
  float s = lebar * 0.5;
  float atas = -tinggi * 0.5;
  float bawah = tinggi * 0.5;
  float len = sqrt(s * s + tinggi * tinggi);
  float ny = -s / len;
  float nz = tinggi / len;

  PShape grup = createShape(GROUP);

  PShape sisi = createShape();
  sisi.beginShape(TRIANGLES);
  sisi.noStroke();
  sisi.fill(255);
  sisi.textureMode(NORMAL);
  sisi.texture(tex);

  // Order vertices clockwise in Y-down space so cross product matches outward normals.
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
  sisi.setSpecular(color(35, 32, 28));
  sisi.setShininess(4);
  grup.addChild(sisi);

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

void gambarSemuaObjek() {
  for (int i = 0; i < 3; i++) {
    float e = easeOutQuad(fokus[i]);
    boolean dipilih = (i == objekTerpilih);

    pushMatrix();
    translate(POSISI_X[i], 0, lerp(0, 48, e));

    // Pedestal and focus ring
    pushMatrix();
    translate(0, 68, 0);
    noStroke();
    fill(lerpColor(color(58, 65, 80), color(94, 108, 132), e));
    specular(70, 75, 85);
    shininess(10);
    shape(shapePedestal);

    if (e > 0.05) {
      translate(0, -23.5, 0);
      rotateX(HALF_PI);
      noFill();
      stroke(245, 196, 105, int(235 * e));
      strokeWeight(dipilih ? 3 : 2);
      ellipse(0, 0, 124, 124);
    }
    popMatrix();

    float melayang = sin(waktuAnimasi * 2.4 + i) * 7.0;
    float angkat = lerp(0, -12, e);
    gambarBayanganSemu(melayang + angkat);

    translate(0, -35 + melayang + angkat, 0);
    layarX[i] = screenX(0, 0, 0);
    layarY[i] = screenY(0, 0, 0);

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

void gambarBayanganSemu(float offsetY) {
  // Visual grounding ellipse only, not physical shadow mapping (per P13 limits).
  pushStyle();
  pushMatrix();
  translate(0, 44.5, 0);
  rotateX(HALF_PI);
  noStroke();
  float s = constrain(map(offsetY, -20, 10, 0.78, 1.05), 0.72, 1.08);
  fill(8, 12, 20, 125);
  ellipse(0, 0, 86 * s, 86 * s);
  popMatrix();
  popStyle();
}
