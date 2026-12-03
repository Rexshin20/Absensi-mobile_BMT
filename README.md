# Absensi Mobile

Aplikasi Flutter absensi karyawan BMT Cinde Barokah.

## Menjalankan di browser

Pastikan Google Chrome terpasang, lalu dari folder proyek jalankan:

```powershell
flutter pub get
flutter run -d chrome
```

Jika API Laravel berjalan di alamat selain `http://127.0.0.1:8000/api`, atur
alamatnya saat menjalankan aplikasi:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

## Cara absen

1. Masuk ke akun karyawan.
2. Buka menu **Absen**.
3. Izinkan kamera dan lokasi, lalu pastikan GPS aktif.
4. Ambil foto selfie.
5. Pilih jenis absen: **Kantor** (harus di dalam radius) atau **Dinas Luar**.
6. Jika memilih **Dinas Luar**, isi keterangan lokasi bila perlu. Absen tetap
   diterima di mana pun selama GPS aktif, dan koordinat lokasi ikut tersimpan.
7. Tekan **Kirim Absen**.

Absen dilakukan satu kali sehari dan tidak ada absen pulang. Pada mode Kantor,
tombol kirim baru aktif jika lokasi berada di dalam radius kantor. Pada mode
Dinas Luar, tombol aktif selama lokasi GPS berhasil dibaca.

Halaman login dan tampilan aplikasi bisa dicoba di browser. Untuk login dan
absen sungguhan, API harus aktif dan mengizinkan request dari origin aplikasi
(CORS). Fitur kamera dan lokasi juga memerlukan izin browser; browser biasanya
hanya mengizinkannya di `localhost` atau koneksi HTTPS. Pengujian browser tidak
menggantikan pengujian di HP Android, terutama untuk perilaku kamera, GPS, dan
izin perangkat.
