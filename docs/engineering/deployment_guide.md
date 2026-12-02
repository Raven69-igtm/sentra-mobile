# Panduan Online Gratis & Perbaikan Bug Berkelanjutan — SENTRA (Docker + CI/CD)

Panduan ini menjelaskan cara mengonlinekan Website Admin + API Laravel (`C:\Projects\Sentra`) dan Aplikasi Mobile Flutter (`c:\Projects\keloompok3C-Sentra-`) secara **100% gratis** menggunakan **Docker**, sekaligus tetap bisa **memperbaiki bug dengan aman** tanpa mengganggu pengguna.

---

## Ringkasan Komponen Docker (`C:\Projects\Sentra`)

File yang sudah disiapkan:
- `Dockerfile` — Build aset Vite + PHP 8.2-FPM lengkap dengan `pdo_mysql`, `gd` (ekspor Excel), `zip`, `bcmath`, `intl`, dan `opcache`.
- `docker/Dockerfile.ws` — Container ringan Node.js 20 khusus Chat WebSocket (`websocket-server.cjs`).
- `docker/Caddyfile` — Reverse proxy modern yang mengarahkan `/ws` → WebSocket dan `/` & `/api/*` → Laravel, dengan SSL HTTPS/WSS otomatis saat memakai domain.
- `docker-compose.yml` — Menjalankan 5 layanan utama (`caddy`, `app`, `ws`, `queue`, `db` MySQL 8.0) + 2 profil gratis **Cloudflare Tunnel**.
- `scripts/backup-db.sh` & `scripts/deploy.sh` — Backup otomatis MySQL + deploy 1 perintah.
- `.github/workflows/ci-deploy.yml` (Backend) & `.github/workflows/flutter-ci-build.yml` (Mobile) — Tes otomatis & build APK rilis gratis di GitHub Actions.

---

## Jalur Gratis A — Online Instan Hari Ini Tanpa Kartu Kredit (Docker + Cloudflare Tunnel)

Cocok untuk uji coba online bersama tim, dosen, penguji, atau demo lapangan dengan biaya **Rp 0**.

### 1. Jalankan Semua Container + Tunnel Gratis Tanpa Akun
Pastikan **Docker Desktop** menyala, lalu jalankan di PowerShell:

```powershell
cd C:\Projects\Sentra
docker compose --profile tunnel-quick up -d --build
```

### 2. Jalankan Migrasi Database (Sekali di Awal)
```powershell
docker compose exec app php artisan migrate --force
```
*(Opsional — jika ingin mengimpor data database MySQL lokal Anda ke container Docker:)*
```powershell
# Export dari Laragon lokal (saat Laragon menyala):
# C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysqldump.exe -uroot -proot sentra > sentra_lokal.sql
# Import ke container Docker:
Get-Content sentra_lokal.sql | docker compose exec -T db mysql -uroot -proot sentra
```

### 3. Ambil URL HTTPS Online Gratis Anda
Jalankan:
```powershell
docker compose logs tunnel-quick | Select-String "trycloudflare.com"
```
Akan muncul URL seperti:
```text
https://contoh-acak-sentra.trycloudflare.com
```
- **Website Admin**: langsung bisa dibuka dari HP/laptop siapa saja lewat URL HTTPS tersebut!
- **WebSocket Chat**: otomatis tersedia di `wss://contoh-acak-sentra.trycloudflare.com/ws`!
- **Hubungkan Aplikasi Mobile Flutter** ke URL online tersebut:
  ```powershell
  cd c:\Projects\keloompok3C-Sentra-
  flutter build apk --release `
    --dart-define=SENTRA_IS_LOCAL=false `
    --dart-define=SENTRA_API_ORIGIN=https://contoh-acak-sentra.trycloudflare.com `
    --dart-define=SENTRA_WS_URL=wss://contoh-acak-sentra.trycloudflare.com/ws
  ```

### (Opsional) Domain Tetap Gratis (Cloudflare Zero Trust Named Tunnel)
Agar URL tidak berubah setiap restart:
1. Buat akun gratis di https://one.dash.cloudflare.com/ → **Networks → Tunnels → Create a tunnel**.
2. Arahkan Public Hostname (mis. `sentra.pbltifnganjuk.com`) ke Service `http://caddy:80`.
3. Salin token tunnel ke `.env` (`CLOUDFLARE_TUNNEL_TOKEN=...`) lalu jalankan:
   ```powershell
   docker compose --profile tunnel up -d --build
   ```

---

## Jalur Gratis B — Online 24/7 di VPS Gratis (GitHub Student Pack — DigitalOcean \$200)

Cocok agar server menyala **24 jam penuh tanpa menyalakan Docker di laptop**.

### 1. Klaim VPS & Domain Gratis via GitHub Student Developer Pack
1. Daftar/verifikasi status mahasiswa di https://education.github.com/pack menggunakan email kampus (`.ac.id`) atau foto KTM aktif.
2. Setelah disetujui, klaim 2 benefit utama:
   - **DigitalOcean (\$200 kredit gratis selama 1 tahun)** → buat **1 Droplet**:
     - **Region:** Singapore (`SGP1` — paling dekat & cepat dari Indonesia)
     - **OS:** Ubuntu 24.04 LTS x64
     - **Ukuran:** Basic Regular **2 GB RAM / 1 vCPU / 50 GB SSD** (\$12/bulan — tertutup kredit \$200 selama 1 tahun penuh!)
     - **Authentication:** SSH Key (atau password sementara)
   - **Namecheap (Domain `.me` gratis 1 tahun)** *(atau gunakan domain yang sudah Anda miliki, mis. `sentra.pbltifnganjuk.com`)*:
     - Masuk ke DNS Management domain → buat **A Record**:
       - Host: `@` (atau `sentra`) → Value: `<IP_PUBLIC_DROPLET_ANDA>`

### 2. Setup 1-Perintah di VPS Ubuntu
Login SSH ke Droplet (`ssh root@<IP_VPS>`), lalu jalankan:
```bash
mkdir -p /opt/sentra
git clone -b rafi https://github.com/Raven69-igtm/sentra-website.git /opt/sentra
cd /opt/sentra
sudo bash scripts/setup-vps.sh
```
*(Skrip `scripts/setup-vps.sh` otomatis memasang Docker Engine + Compose, Swap 2 GB, Firewall UFW port 22/80/443, dan cron backup database harian pukul 02:00 WIB.)*

### 3. Konfigurasi `.env` Produksi & Nyalakan Container 24/7
```bash
cd /opt/sentra
cp .env.example .env
nano .env
```
Isi nilai utama di `.env` VPS:
- `APP_ENV=production`, `APP_DEBUG=false`
- `APP_URL=https://sentra.domainanda.me`
- `APP_DOMAIN=sentra.domainanda.me`
- `HTTP_PORT=80` dan `HTTPS_PORT=443` *(Caddy otomatis menerbitkan SSL HTTPS & WSS Let's Encrypt gratis!)*
- `DB_PASSWORD` (password kuat baru), `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_ALLOWED_CLIENT_IDS`, dan `MAIL_*` (Gmail App Password).

Jalankan stack:
```bash
docker compose up -d --build
docker compose exec app php artisan key:generate --force
docker compose exec app php artisan migrate --force
```

### 4. *(Opsional)* Pindahkan Data Database & Foto dari Laptop ke VPS
Dari PowerShell di laptop Anda:
```powershell
scp C:\Projects\Sentra\backup\laragon_import.sql root@<IP_VPS>:/opt/sentra/backup/
scp -r C:\Projects\Sentra\public\uploads\* root@<IP_VPS>:/tmp/sentra-uploads/
```
Lalu di SSH VPS:
```bash
cd /opt/sentra
docker compose exec -T db sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 sentra < /backups/laragon_import.sql'
docker cp /tmp/sentra-uploads/. sentra-app:/var/www/html/public/uploads/
docker compose exec app chown -R www-data:www-data /var/www/html/public/uploads
rm -rf /tmp/sentra-uploads /opt/sentra/backup/laragon_import.sql
```
Setelah website `https://sentra.domainanda.me` bisa dibuka dari HP, **Docker Desktop di laptop boleh dimatikan penuh!**

### 5. Aktifkan Auto-Deploy & Build APK Otomatis via GitHub Actions
1. Di repo GitHub **`sentra-website`** → **Settings → Secrets and variables → Actions**, tambahkan:
   - `VPS_HOST` (IP publik Droplet)
   - `VPS_USER` (`root` atau user sudo)
   - `VPS_SSH_KEY` (isi private key SSH deploy)
   - `VPS_APP_DIR` (`/opt/sentra`)
2. Di repo GitHub **`sentra-mobile`** → **Settings → Secrets and variables → Actions**, tambahkan:
   - `FIREBASE_OPTIONS_DART_B64` (Base64 dari `lib/firebase_options.dart`)
   - `GOOGLE_SERVICES_JSON_B64` (Base64 dari `android/app/google-services.json`)
   - `SENTRA_API_ORIGIN` (`https://sentra.domainanda.me`)
   - `SENTRA_WS_URL` (`wss://sentra.domainanda.me/ws`)
   - `MOBILE_ENV_FILE` *(opsional, isi `.env` mobile)*

---

## SOP Harian: Cara Memperbaiki Bug Saat Aplikasi Sudah Online

1. **Buat branch perbaikan di laptop (jangan edit langsung di server!)**:
   ```powershell
   git checkout -b fix/nama-bug
   ```
2. **Perbaiki kode & jalankan tes otomatis di lokal**:
   - Backend: `php artisan test`
   - Mobile: `flutter analyze --no-pub; flutter test`
3. **Push ke GitHub & Merge ke `main`**:
   - GitHub Actions otomatis menjalankan ulang seluruh tes (`ci-deploy.yml` / `flutter-ci-build.yml`).
   - **Backend/Web**: begitu merge ke `main` dan tes hijau, VPS otomatis menjalankan `scripts/deploy.sh` (backup DB → pull → rebuild container → migrate → clear cache). *User mobile langsung mendapat perbaikan API tanpa install ulang APK!*
   - **Mobile**: buka tab **Actions → Flutter CI & Release APK Build** → unduh file `app-release.apk` (atau unggah ke **GitHub Releases** / **Firebase App Distribution** untuk dibagikan ke penguji secara gratis).
4. **Rollback Darurat (jika update menimbulkan bug baru)**:
   ```bash
   cd /opt/sentra
   git log --oneline -n 5
   git checkout <commit_stabil_sebelumnya>
   docker compose up -d --build
   ```
   Untuk memulihkan database dari backup otomatis harian di folder `backup/`:
   ```bash
   gunzip -c backup/sentra_YYYYMMDD_HHMMSS.sql.gz | docker compose exec -T db mysql -uroot -p"$DB_PASSWORD" sentra
   ```
