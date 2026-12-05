PImage worldMap;
Table logTable;
ArrayList<AttackArc> activeArcs = new ArrayList<AttackArc>();
ArrayList<String> recentLogs = new ArrayList<String>();

final float GLOBE_RADIUS = 235;
final int LATITUDE_STEPS = 48;
final int LONGITUDE_STEPS = 96;

int currentRow = 0;
int lastPlayedRow = -1;
int lastSpawnTime = 0;
int spawnInterval = 1200;
boolean isPaused = false;

float targetLat = -6.2088;
float targetLon = 106.8456;
float globeRotation = -HALF_PI;
float globeTilt = -0.12;
float simulationTime = 0;
float zoomScale = 1.0;
float targetZoom = 1.0;

void setup() {
  size(1200, 650, P3D);
  smooth();
  textureMode(IMAGE);
  sphereDetail(8);

  worldMap = loadImage("world_dark.png");
  if (worldMap == null) {
    throw new RuntimeException("Could not load data/world_dark.png");
  }

  logTable = loadTable("threat_data.csv", "header");
  if (logTable == null) {
    throw new RuntimeException("Could not load data/threat_data.csv");
  }
}

void draw() {
  background(10, 14, 23);

  simulationTime += 1;
  globeRotation += 0.0015;
  zoomScale = lerp(zoomScale, targetZoom, 0.1);

  if (!isPaused && logTable.getRowCount() > 0 &&
      millis() - lastSpawnTime >= spawnInterval) {
    spawnNextAttack();
    lastSpawnTime = millis();
  }

  for (int i = activeArcs.size() - 1; i >= 0; i--) {
    activeArcs.get(i).update();
  }

  pushMatrix();
  translate(width * 0.5, (height - 50) * 0.5, 0);
  scale(zoomScale);
  rotateX(globeTilt);
  rotateY(globeRotation);
  drawTexturedGlobe();
  drawTargetServer();

  for (int i = activeArcs.size() - 1; i >= 0; i--) {
    AttackArc arc = activeArcs.get(i);
    arc.display(globeRotation, globeTilt);
    if (arc.isFinished()) {
      activeArcs.remove(i);
    }
  }
  popMatrix();

  hint(DISABLE_DEPTH_TEST);
  drawHUD();
  drawTimeline();
  hint(ENABLE_DEPTH_TEST);
}

void drawTexturedGlobe() {
  noStroke();
  fill(10, 14, 23);

  for (int latIndex = 0; latIndex < LATITUDE_STEPS; latIndex++) {
    float upperLat = HALF_PI - PI * latIndex / LATITUDE_STEPS;
    float lowerLat = HALF_PI - PI * (latIndex + 1) / LATITUDE_STEPS;

    beginShape(TRIANGLE_STRIP);
    for (int lonIndex = 0; lonIndex <= LONGITUDE_STEPS; lonIndex++) {
      float lon = -PI + TWO_PI * lonIndex / LONGITUDE_STEPS;
      oceanVertex(upperLat, lon);
      oceanVertex(lowerLat, lon);
    }
    endShape();
  }

  fill(255);

  for (int latIndex = 0; latIndex < LATITUDE_STEPS; latIndex++) {
    float upperLat = HALF_PI - PI * latIndex / LATITUDE_STEPS;
    float lowerLat = HALF_PI - PI * (latIndex + 1) / LATITUDE_STEPS;

    beginShape(TRIANGLE_STRIP);
    texture(worldMap);
    for (int lonIndex = 0; lonIndex <= LONGITUDE_STEPS; lonIndex++) {
      float lon = -PI + TWO_PI * lonIndex / LONGITUDE_STEPS;
      globeVertex(upperLat, lon);
      globeVertex(lowerLat, lon);
    }
    endShape();
  }
}

void oceanVertex(float lat, float lon) {
  float radius = GLOBE_RADIUS - 1;
  vertex(
    radius * cos(lat) * sin(lon),
    -radius * sin(lat),
    radius * cos(lat) * cos(lon)
  );
}

void globeVertex(float lat, float lon) {
  float x = GLOBE_RADIUS * cos(lat) * sin(lon);
  float y = -GLOBE_RADIUS * sin(lat);
  float z = GLOBE_RADIUS * cos(lat) * cos(lon);
  float u = (lon + PI) / TWO_PI * worldMap.width;
  float v = (HALF_PI - lat) / PI * worldMap.height;
  vertex(x, y, z, u, v);
}

PVector geoPoint(float lat, float lon, float radius) {
  float latRadians = radians(lat);
  float lonRadians = radians(lon);
  float cosLat = cos(latRadians);
  return new PVector(
    radius * cosLat * sin(lonRadians),
    -radius * sin(latRadians),
    radius * cosLat * cos(lonRadians)
  );
}

void drawTargetServer() {
  PVector target = geoPoint(targetLat, targetLon, GLOBE_RADIUS + 5);
  if (!isPointVisible(target, globeRotation, globeTilt)) {
    return;
  }

  float pulse = 13 + sin(simulationTime * 0.1) * 5;
  pushMatrix();
  translate(target.x, target.y, target.z);
  faceSurface(targetLat, targetLon);
  noFill();
  stroke(0, 255, 180, 190);
  strokeWeight(2);
  ellipse(0, 0, pulse, pulse);
  fill(0, 255, 180);
  noStroke();
  sphere(4);
  popMatrix();
}

void faceSurface(float lat, float lon) {
  rotateY(radians(lon));
  rotateX(radians(lat));
}

boolean isPointVisible(PVector point, float rotationY, float rotationX) {
  float zAfterY = -point.x * sin(rotationY) + point.z * cos(rotationY);
  float zAfterX = point.y * sin(rotationX) + zAfterY * cos(rotationX);
  return zAfterX > 0;
}

void spawnNextAttack() {
  TableRow row = logTable.getRow(currentRow);
  float lat = row.getFloat("lat");
  float lon = row.getFloat("lon");

  if (Float.isNaN(lat) || Float.isNaN(lon) ||
      lat < -90 || lat > 90 || lon < -180 || lon > 180) {
    throw new RuntimeException("Invalid latitude/longitude in CSV data row " +
      (currentRow + 2));
  }

  String ts = row.getString("timestamp");
  String ip = row.getString("ip");
  String country = row.getString("country");
  String city = row.getString("city");

  activeArcs.add(new AttackArc(
    lat, lon, targetLat, targetLon, GLOBE_RADIUS
  ));

  recentLogs.add(0, "[" + ts + "]  " + ip + "  (" + city + ", " + country + ")");
  if (recentLogs.size() > 6) {
    recentLogs.remove(recentLogs.size() - 1);
  }

  lastPlayedRow = currentRow;
  currentRow = (currentRow + 1) % logTable.getRowCount();
}

void drawHUD() {
  fill(10, 15, 28, 220);
  stroke(0, 200, 255, 100);
  strokeWeight(1);
  rect(15, height - 195, 510, 130, 6);

  fill(0, 220, 255);
  textSize(13);
  String status = isPaused ? "PAUSED" : "PLAYING";
  text("LIVE THREAT FEED  |  " + status +
    "  |  SPACE: PAUSE/PLAY  |  DRAG: ROTATE  |  SCROLL: ZOOM", 28, height - 175);

  fill(220);
  textSize(11);
  for (int i = 0; i < recentLogs.size(); i++) {
    text(recentLogs.get(i), 28, height - 155 + (i * 17));
  }
}

void drawTimeline() {
  fill(18, 24, 38);
  noStroke();
  rect(0, height - 50, width, 50);

  int total = logTable.getRowCount();
  float progressX = 20;
  if (total > 0 && lastPlayedRow >= 0) {
    progressX = map(lastPlayedRow + 1, 0, total, 20, width - 20);
  }

  stroke(60, 80, 110);
  strokeWeight(3);
  line(20, height - 25, width - 20, height - 25);

  stroke(255, 60, 100);
  line(20, height - 25, progressX, height - 25);

  fill(255, 60, 100);
  noStroke();
  ellipse(progressX, height - 25, 10, 10);

  fill(255);
  textSize(12);
  if (total > 0 && lastPlayedRow >= 0) {
    String activeTime = logTable.getRow(lastPlayedRow).getString("timestamp");
    text("Log Timeline: " + activeTime + "  (" +
      (lastPlayedRow + 1) + "/" + total + ")", 20, height - 34);
  } else {
    text("Log Timeline: waiting for first record", 20, height - 34);
  }
}

void keyPressed() {
  if (key == ' ') {
    isPaused = !isPaused;
    lastSpawnTime = millis();
  }
}

void mouseWheel(MouseEvent event) {
  float e = event.getCount();
  targetZoom = constrain(targetZoom - e * 0.01, 0.6, 2.0);
}

void mouseDragged() {
  if (mouseY < height - 50) {
    globeRotation += (mouseX - pmouseX) * 0.01;
    globeTilt = constrain(
      globeTilt - (mouseY - pmouseY) * 0.01,
      -1.2,
      1.2
    );
  }
}
