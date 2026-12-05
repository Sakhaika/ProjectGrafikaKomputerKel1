class AttackArc {
  float x1, y1, x2, y2;
  float cx1, cy1, cx2, cy2;
  float t = 0.0;
  float speed = 0.012;
  float alpha = 255;

  AttackArc(float x1, float y1, float x2, float y2) {
    this.x1 = x1;
    this.y1 = y1;
    this.x2 = x2;
    this.y2 = y2;
    
    // Hitung titik kontrol lengkungan ke atas proporsional dengan jarak
    float dist = dist(x1, y1, x2, y2);
    float arcHeight = dist * 0.35;
    cx1 = lerp(x1, x2, 0.25);
    cy1 = min(y1, y2) - arcHeight;
    cx2 = lerp(x1, x2, 0.75);
    cy2 = min(y1, y2) - arcHeight;
  }

  void update() {
    if (t < 1.0) {
      t += speed;
      if (t > 1.0) t = 1.0;
    } else {
      alpha -= 6; // Perlahan memudar setelah mencapai target
    }
  }

  void display() {
    // Gambar garis lengkung lintasan
    noFill();
    stroke(255, 50, 90, alpha * 0.6);
    strokeWeight(1.5);
    bezier(x1, y1, cx1, cy1, cx2, cy2, x2, y2);
    
    // Titik asal serangan
    fill(255, 80, 100, alpha);
    noStroke();
    ellipse(x1, y1, 5, 5);
    
    // Animasi paket serangan yang meluncur di sepanjang garis
    if (t < 1.0) {
      float f = easeInOutCubic(t);
      float px = bezierPoint(x1, cx1, cx2, x2, f);
      float py = bezierPoint(y1, cy1, cy2, y2, f);
      fill(255, 220, 100);
      ellipse(px, py, 7, 7);
    } else {
      // Efek ledakan/radar kecil saat tiba di server target
      noFill();
      stroke(255, 50, 90, alpha);
      float rippleSize = map(alpha, 255, 0, 5, 35);
      ellipse(x2, y2, rippleSize, rippleSize);
    }
  }

  // Ease-in-out cubic: lambat di awal dan akhir, cepat di tengah
  float easeInOutCubic(float t) {
    float f;
    if (t < 0.5) {
      f = 4 * pow(t, 3);
    } else {
      f = 1 - pow(-2 * t + 2, 3) / 2;
    }
    return f;
  }

  boolean isFinished() {
    return alpha <= 0;
  }
}
