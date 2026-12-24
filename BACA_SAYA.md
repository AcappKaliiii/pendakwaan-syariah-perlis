# Aplikasi Pendakwaan Syariah Perlis (Flutter)

## Cara jalankan
1. Pasang Flutter SDK (versi terkini) dan Android Studio.
2. Dalam VS Code atau Android Studio, buka folder ini.
3. Di terminal:

       flutter create --platforms=android .
       flutter pub get
       flutter run

4. Untuk hasilkan APK: `flutter build apk --release`

Windows: jika diminta, hidupkan Developer Mode.

## Tambah PDF
Salin PDF ke `assets/pdf/<nama_negeri>/`, kemudian jalankan semula aplikasi
(stop dan run, bukan hot reload). Nama fail jadi tajuk; `_` dipaparkan sebagai ruang.
Gunakan nama fail ringkas, contoh: `Enakmen_Jenayah_Syariah.pdf`.
Tiada perubahan kod diperlukan.
