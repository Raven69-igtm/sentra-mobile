<#
.SYNOPSIS
    Helper interaktif untuk menyalin nilai GitHub Actions Secrets ke clipboard
    agar Cloud APK Build berjalan dengan 0% RAM & 0% disk laptop (serta SHA-1 tetap untuk Login Google).

.NOTES
    Skrip ini TIDAK menyimpan rahasia apa pun; ia hanya membaca file lokal Anda
    (.env, lib/firebase_options.dart, android/app/google-services.json, dan debug.keystore)
    lalu menyalinnya satu per satu ke clipboard untuk ditempel ke:
    https://github.com/Raven69-igtm/sentra-mobile/settings/secrets/actions
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

function Copy-SecretStep {
    param(
        [string]$Name,
        [string]$Value,
        [string]$Note
    )
    Set-Clipboard -Value $Value
    Write-Host ""
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host "Secret: $Name" -ForegroundColor Yellow
    Write-Host "Status: SUDAH DISALIN KE CLIPBOARD (tinggal Ctrl+V di GitHub)" -ForegroundColor Green
    if ($Note) { Write-Host "Info  : $Note" -ForegroundColor Gray }
    Write-Host "============================================================" -ForegroundColor Cyan
    Read-Host "Tekan Enter setelah Anda menyimpan '$Name' di GitHub Secrets"
}

Write-Host "Buka halaman GitHub Secrets di browser Anda:" -ForegroundColor White
Write-Host "https://github.com/Raven69-igtm/sentra-mobile/settings/secrets/actions" -ForegroundColor Cyan

# 1. FIREBASE_OPTIONS_DART_B64
$fbDart = Join-Path $root 'lib\firebase_options.dart'
if (Test-Path $fbDart) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($fbDart))
    Copy-SecretStep -Name 'FIREBASE_OPTIONS_DART_B64' -Value $b64 -Note 'Base64 dari lib/firebase_options.dart'
}

# 2. GOOGLE_SERVICES_JSON_B64
$gsJson = Join-Path $root 'android\app\google-services.json'
if (Test-Path $gsJson) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($gsJson))
    Copy-SecretStep -Name 'GOOGLE_SERVICES_JSON_B64' -Value $b64 -Note 'Base64 dari android/app/google-services.json'
}

# 3. MOBILE_ENV_FILE
$envFile = Join-Path $root '.env'
if (Test-Path $envFile) {
    $raw = Get-Content -Raw $envFile
    Copy-SecretStep -Name 'MOBILE_ENV_FILE' -Value $raw -Note 'Isi file .env mobile (termasuk GOOGLE_WEB_CLIENT_ID & SENTRA_API_ORIGIN)'
}

# 4. ANDROID_KEYSTORE_B64 (memakai debug.keystore lokal yang SHA-1-nya sudah terdaftar di Google Cloud 935285758496)
$ks = Join-Path $env:USERPROFILE '.android\debug.keystore'
if (Test-Path $ks) {
    $b64 = [Convert]::ToBase64String([IO.File]::ReadAllBytes($ks))
    Copy-SecretStep -Name 'ANDROID_KEYSTORE_B64' -Value $b64 -Note 'Base64 keystore dengan SHA-1 10:10:52:AA:... agar Login Google jalan di APK cloud'

    $keyProps = @"
storePassword=android
keyPassword=android
keyAlias=androiddebugkey
storeFile=upload-keystore.jks
"@
    Copy-SecretStep -Name 'ANDROID_KEY_PROPERTIES' -Value $keyProps -Note 'Konfigurasi signing keystore untuk android/key.properties di GitHub Actions'
}

Write-Host ""
Write-Host "SELESAI! Semua GitHub Secrets sudah disalin." -ForegroundColor Green
Write-Host "Sekarang push branch lalu buka tab Actions -> Flutter CI & Release APK Build -> Run workflow." -ForegroundColor White
