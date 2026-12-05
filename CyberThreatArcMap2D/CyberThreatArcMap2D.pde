PImage worldMap;
Table logTable;
ArrayList<AttackArc> activeArcs = new ArrayList<AttackArc>();
ArrayList<String> recentLogs = new ArrayList<String>();

int currentRow = 0;
int lastSpawnTime = 0;
int spawnInterval = 1200; // Munculkan serangan baru setiap 1200 ms
boolean isPaused = false;

// Koordinat Target Server (Contoh: Jakarta, Indonesia)
float targetLat = -6.2088;
float targetLon = 106.8456;
float targetX, targetY;

void setup() {
  size(1200, 650); // 600px untuk peta + 50px di bawah untuk timeline bar
  smooth();
  
  worldMap = loadImage("world_dark.png");
  if (worldMap == null) {
    throw new RuntimeException("Could not load data/world_dark.png");
  }

  logTable = loadTable("threat_data.csv", "header");
  if (logTable == null) {
    throw new RuntimeException("Could not load data/threat_data.csv");
  }

  // Konversi koordinat Jakarta ke piksel layar
  targetX = map(targetLon, -180, 180, 0, width);
  targetY = map(targetLat, 90, -90, 0, height - 50);
}

void draw() {
  background(10, 14, 23);
  
  // 1. Gambar Peta Dunia
  tint(255, 220);
  image(worldMap, 0, 0, width, height - 50);
  noTint();
  
  // 2. Gambar Titik Target Server (Jakarta)
  drawTargetServer();
  
  // 3. Jalankan Pembacaan Log Berdasarkan Waktu
  if (!isPaused && logTable.getRowCount() > 0) {
    if (millis() - lastSpawnTime > spawnInterval) {
      spawnNextAttack();
      lastSpawnTime = millis();
    }
  }
  
  // 4. Update & Gambar Semua Garis Lengkung Serangan
  for (int i = activeArcs.size() - 1; i >= 0; i--) {
    AttackArc arc = activeArcs.get(i);
    arc.update();
    arc.display();
    if (arc.isFinished()) {
      activeArcs.remove(i);
    }
  }
  
  // 5. Gambar Panel Info (HUD) & Timeline Bar di Bawah
  drawHUD();
  drawTimeline();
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

  float startX = map(lon, -180, 180, 0, width);
  float startY = map(lat, 90, -90, 0, height - 50);
  
  activeArcs.add(new AttackArc(startX, startY, targetX, targetY));
  
  // Simpan 6 log terbaru untuk ditampilkan di layar
  recentLogs.add(0, "[" + ts + "]  " + ip + "  (" + city + ", " + country + ")");
  if (recentLogs.size() > 6) {
    recentLogs.remove(recentLogs.size() - 1);
  }
  
  currentRow = (currentRow + 1) % logTable.getRowCount();
}

void drawTargetServer() {
  float pulse = sin(frameCount * 0.1) * 6;
  noFill();
  stroke(0, 255, 180, 150);
  strokeWeight(2);
  ellipse(targetX, targetY, 18 + pulse, 18 + pulse);
  
  fill(0, 255, 180);
  noStroke();
  ellipse(targetX, targetY, 6, 6);
}

void drawHUD() {
  // Kotak semi-transparan di kiri bawah peta
  fill(10, 15, 28, 200);
  stroke(0, 200, 255, 80);
  strokeWeight(1);
  rect(15, height - 195, 480, 130, 6);
  
  fill(0, 220, 255);
  textSize(13);
  String status = isPaused ? "PAUSED" : "PLAYING";
  text("LIVE THREAT FEED  |  " + status + "  |  SPACE: PAUSE/PLAY", 28, height - 175);
  
  fill(220);
  textSize(11);
  for (int i = 0; i < recentLogs.size(); i++) {
    text(recentLogs.get(i), 28, height - 155 + (i * 17));
  }
}

void drawTimeline() {
  // Latar belakang timeline bar
  fill(18, 24, 38);
  noStroke();
  rect(0, height - 50, width, 50);
  
  int total = logTable.getRowCount();
  float progressX = map(currentRow, 0, total, 20, width - 20);
  
  // Garis trek timeline
  stroke(60, 80, 110);
  strokeWeight(3);
  line(20, height - 25, width - 20, height - 25);
  
  // Garis progres aktif
  stroke(255, 60, 100);
  line(20, height - 25, progressX, height - 25);
  
  // Penanda posisi & teks timestamp aktif
  fill(255, 60, 100);
  noStroke();
  ellipse(progressX, height - 25, 10, 10);
  
  if (total > 0) {
    String activeTime = logTable.getRow(currentRow).getString("timestamp");
    fill(255);
    textSize(12);
    text("Log Timeline: " + activeTime + "  (" + (currentRow + 1) + "/" + total + ")", 20, height - 34);
  }
}

void keyPressed() {
  if (key == ' ') {
    isPaused = !isPaused;
  }
}
