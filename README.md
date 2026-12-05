# Cyber Threat Arc Map

Proyek Processing untuk memvisualisasikan catatan serangan pada peta dunia. Proyek ini memiliki dua sketch terpisah: versi 2D dan versi globe 3D.

## Struktur proyek

```text
CyberThreatArcMap2D/
  CyberThreatArcMap2D.pde
  AttackArc.pde
  data/
    threat_data.csv
    world_dark.png

CyberThreatArcMap3D/
  CyberThreatArcMap3D.pde
  AttackArc.pde
  data/
    threat_data.csv
    world_dark.png
```

Setiap folder adalah sketch mandiri dan menyimpan asetnya sendiri.

## Menjalankan

1. Buka folder versi yang ingin dijalankan di Processing IDE.
2. Buka file utama yang namanya sama dengan folder:
   - 2D: `CyberThreatArcMap2D/CyberThreatArcMap2D.pde`
   - 3D: `CyberThreatArcMap3D/CyberThreatArcMap3D.pde`
3. Jalankan sketch menggunakan tombol **Run**.

Sketch 3D memakai renderer `P3D`.

## Perbedaan versi

- **2D** menampilkan peta dunia datar, lokasi asal, target Jakarta, arc serangan, feed, dan timeline.
- **3D** menampilkan globe bertekstur dengan lokasi dan rute serangan pada permukaannya, serta feed dan timeline.

## Kontrol

- Tekan **spasi** untuk menjeda atau melanjutkan pemutaran.
- Pada versi 3D, **seret mouse** untuk memutar globe.
- Pada versi 3D, **scroll mouse** untuk memperbesar atau memperkecil globe (zoom 0,6× sampai 2×).

## Data

Kedua sketch membaca `data/threat_data.csv`, dengan kolom:

`timestamp, ip, country, city, lat, lon`

Koordinat asal diambil dari CSV; target server ditetapkan di Jakarta. Baris data diputar bergantian dengan jeda sekitar 1200 ms. Timestamp hanya ditampilkan sebagai informasi—pemutaran bukan berdasarkan jarak waktu sebenarnya. Dataset bertanggal 2005, sehingga visualisasi ini merupakan simulasi, bukan feed serangan langsung atau geocoding real-time.

`data/world_dark.png` digunakan sebagai gambar peta; pada versi 3D, gambar tersebut menjadi tekstur globe.

## Catatan

CSV berisi alamat IP. Samarkan atau ganti data tersebut sebelum membagikan proyek secara publik jika diperlukan.
