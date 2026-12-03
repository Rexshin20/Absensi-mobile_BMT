# Migrasi API Absensi BMT ke Laptop Baru

API backend-nya adalah project **Laravel** di `D:\Absensi Bmt`, bukan di folder
Flutter `absensi-mobile`. Repo GitHub-nya: `https://github.com/Rexshin20/Absensi-Bmt.git`.

## File yang sudah disiapkan

| File | Isi |
| --- | --- |
| `api-backend-portable.zip` | Source Laravel lengkap (tanpa `vendor`, `.git`, `node_modules`, cache/log). Ukuran ~5 MB. |
| `api-backend-code.md` | Semua source API (route, controller, model, service, config, migration, seeder) dalam satu file Markdown. Ini yang enak dipakai buat AI agent. |
| `absensi_bmt.sql` | **Belum ada.** Database belum ke-export karena MySQL sedang mati. Export dulu, lihat langkah di bawah. |

> Zip sudah berisi `.env` dan `storage\app\firebase\service-account.json`, jadi
> konfigurasi lama ikut terbawa. Tapi `DB_PASSWORD` di laptop baru bisa beda —
> sesuaikan di `.env`.

## 1. Export database di laptop lama (wajib)

1. Buka **Laragon**, klik **Start All** (biar MySQL jalan).
2. Buka **phpMyAdmin** -> pilih database `absensi_bmt` -> tab **Export** -> **Go**.
3. Simpan hasilnya sebagai `absensi_bmt.sql`.

Atau lewat terminal setelah MySQL jalan:

```powershell
& 'D:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysqldump.exe' `
  --user=root --host=127.0.0.1 --port=3306 `
  --no-tablespaces --single-transaction --default-character-set=utf8mb4 `
  --result-file='D:\absensi-mobile\absensi_bmt.sql' absensi_bmt
```

## 2. Siapkan laptop baru

Install dulu:

- **PHP 8.1 / 8.2 / 8.3** (butuh ekstensi `pdo_mysql`, `mbstring`, `gd`, `zip`, `dom`)
- **Composer**
- **MySQL / MariaDB** — paling gampang pakai **Laragon**
- (opsional) **Flutter SDK** + **Android SDK**, kalau mau build APK juga

## 3. Pasang API

```powershell
# 1. Ekstrak zip ke folder baru, misalnya D:\Absensi Bmt
# 2. Masuk ke foldernya
cd 'D:\Absensi Bmt'

# 3. Install dependency (vendor tidak ikut zip)
composer install

# 4. Kalau .env tidak ada, buat dari contohnya
copy .env.example .env
php artisan key:generate

# 5. Buat database kosong di MySQL
mysql -u root -e "CREATE DATABASE absensi_bmt CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

# 6. Import data lama
cmd /c "mysql -u root absensi_bmt < D:\absensi-mobile\absensi_bmt.sql"

# 7. Terapkan migration terbaru (termasuk kolom Dinas Luar)
php artisan migrate

# 8. Tautkan folder foto absen
php artisan storage:link

# 9. Bersihkan cache lama
php artisan config:clear
php artisan cache:clear

# 10. Jalankan server
php artisan serve --host=0.0.0.0 --port=8000
```

Cek cepat: buka `http://127.0.0.1:8000`. Kalau halaman admin muncul, API sehat.

## 4. Sesuaikan `.env`

Buka `.env` lalu pastikan bagian ini cocok dengan laptop baru:

```dotenv
APP_URL=http://127.0.0.1:8000

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=absensi_bmt
DB_USERNAME=root
DB_PASSWORD=        # isi kalau MySQL baru pakai password
```

Kalau `.env` hilang, salin dari `.env.example`, lalu jalankan
`php artisan key:generate`.

## 5. Jalankan aplikasi Flutter

```powershell
cd D:\absensi-mobile
flutter pub get

# Uji di browser
flutter run -d chrome

# Build APK dengan alamat API yang benar
flutter build apk --debug --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

Kalau pakai HP lewat kabel USB:

```powershell
adb reverse tcp:8000 tcp:8000
```

Kalau alamat server beda (misalnya HTTPS domain), ganti nilai `API_BASE_URL`.
Di HP, `127.0.0.1` hanya jalan kalau `adb reverse` aktif.

## 6. Push notification (opsional)

File `storage\app\firebase\service-account.json` sudah ikut di zip. Kalau file
itu tidak ada, notifikasi push mati tapi aplikasi tetap jalan normal.

## Catatan penting

- Script di `tools\*.cmd` masih menulis path lama (`D:\android-sdk`, `D:\flutter`,
  `D:\Absensi Bmt`). Edit dulu sebelum dipakai di laptop baru.
- Jangan commit `.env` atau `service-account.json` ke GitHub.
- Kalau repo GitHub-nya masih bisa diakses dari laptop baru, cara paling bersih
  sebenarnya: `git clone https://github.com/Rexshin20/Absensi-Bmt.git`, lalu
  `composer install`. Zip ini berguna kalau mau langsung jalan tanpa clone.
- Kalau login gagal setelah migrasi, kemungkinan token lama di HP sudah tidak
  valid. Logout / hapus data aplikasi, lalu login ulang.
