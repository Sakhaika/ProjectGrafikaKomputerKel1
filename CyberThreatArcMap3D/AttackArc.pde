class AttackArc {
  final int PATH_STEPS = 48;
  PVector[] path = new PVector[PATH_STEPS + 1];
  float progress = 0;
  float speed = 0.012;
  float alpha = 255;

  AttackArc(float startLat, float startLon, float endLat, float endLon,
            float globeRadius) {
    PVector start = geoPoint(startLat, startLon, 1);
    PVector end = geoPoint(endLat, endLon, 1);
    float dot = constrain(
      start.x * end.x + start.y * end.y + start.z * end.z,
      -1,
      1
    );
    float angle = acos(dot);
    float sinAngle = sin(angle);
    float arcHeight = min(48, angle * globeRadius * 0.18);

    for (int i = 0; i <= PATH_STEPS; i++) {
      float t = i / (float) PATH_STEPS;
      float x;
      float y;
      float z;

      if (abs(sinAngle) < 0.0001) {
        x = lerp(start.x, end.x, t);
        y = lerp(start.y, end.y, t);
        z = lerp(start.z, end.z, t);
      } else {
        float startWeight = sin((1 - t) * angle) / sinAngle;
        float endWeight = sin(t * angle) / sinAngle;
        x = start.x * startWeight + end.x * endWeight;
        y = start.y * startWeight + end.y * endWeight;
        z = start.z * startWeight + end.z * endWeight;
      }

      float magnitude = sqrt(x * x + y * y + z * z);
      float radius = globeRadius + 5 + sin(PI * t) * arcHeight;
      path[i] = new PVector(
        x / magnitude * radius,
        y / magnitude * radius,
        z / magnitude * radius
      );
    }
  }

  void update() {
    if (progress < 1) {
      progress = min(1, progress + speed);
    } else {
      alpha = max(0, alpha - 6);
    }
  }

  void display(float rotationY, float rotationX) {
    noFill();
    stroke(255, 50, 90, alpha * 0.65);
    strokeWeight(2);
    for (int i = 0; i < PATH_STEPS; i++) {
      PVector a = path[i];
      PVector b = path[i + 1];
      line(a.x, a.y, a.z, b.x, b.y, b.z);
    }

    PVector source = path[0];
    if (isPointVisible(source, rotationY, rotationX)) {
      drawMarker(source, 4, color(255, 80, 100, alpha));
    }

    if (progress < 1) {
      PVector packet = pointAt(easeInOutCubic(progress));
      if (isPointVisible(packet, rotationY, rotationX)) {
        drawMarker(packet, 5, color(255, 220, 100));
      }
    } else {
      PVector target = path[PATH_STEPS];
      if (isPointVisible(target, rotationY, rotationX)) {
        pushMatrix();
        translate(target.x, target.y, target.z);
        faceSurface(targetLat, targetLon);
        noFill();
        stroke(255, 50, 90, alpha);
        strokeWeight(2);
        float rippleSize = map(alpha, 255, 0, 8, 35);
        ellipse(0, 0, rippleSize, rippleSize);
        popMatrix();
      }
    }
  }

  PVector pointAt(float t) {
    float pathPosition = constrain(t, 0, 1) * PATH_STEPS;
    int startIndex = min(PATH_STEPS - 1, (int) pathPosition);
    float amount = pathPosition - startIndex;
    PVector start = path[startIndex];
    PVector end = path[startIndex + 1];
    return new PVector(
      lerp(start.x, end.x, amount),
      lerp(start.y, end.y, amount),
      lerp(start.z, end.z, amount)
    );
  }

  void drawMarker(PVector position, float markerSize, int markerColor) {
    pushMatrix();
    translate(position.x, position.y, position.z);
    noStroke();
    fill(markerColor);
    sphere(markerSize);
    popMatrix();
  }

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
