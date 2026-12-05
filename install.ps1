$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$RepoRawBase = 'https://raw.githubusercontent.com/Ruphasa/custify/main'
$SpicetifyBinDir = Join-Path $env:LOCALAPPDATA 'spicetify'
$SpicetifyUserDir = Join-Path $env:APPDATA 'spicetify'
$SpotifyDir = Join-Path $env:APPDATA 'Spotify'
$SpotifyExe = Join-Path $SpotifyDir 'Spotify.exe'
$SpotifyPrefs = Join-Path $SpotifyDir 'prefs'

function Write-Step {
    param([string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "  [OK] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "  [!] $Message" -ForegroundColor Yellow
}

function Copy-Or-Download {
    param(
        [string]$RelativePath,
        [string]$DestinationPath
    )
    $destDir = Split-Path -Parent $DestinationPath
    if (-not (Test-Path $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    if ($PSScriptRoot) {
        $localCandidate = Join-Path $PSScriptRoot $RelativePath
        if (Test-Path -LiteralPath $localCandidate -PathType Leaf) {
            Copy-Item -LiteralPath $localCandidate -Destination $DestinationPath -Force
            return
        }
    }

    $urlPath = $RelativePath -replace '\\', '/'
    $uri = "$RepoRawBase/$urlPath"
    Invoke-WebRequest -Uri $uri -UseBasicParsing -OutFile $DestinationPath
}

Write-Host "===============================================" -ForegroundColor Magenta
Write-Host "  Custify - Spotify + Spicetify 1-Click Setup  " -ForegroundColor Magenta
Write-Host "===============================================" -ForegroundColor Magenta

# 1. Check PowerShell version and Admin warning
if ($PSVersionTable.PSVersion.Major -lt 5) {
    throw "PowerShell 5.1 atau lebih baru diperlukan."
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warn "Script dijalankan sebagai Administrator. Jika ada kendala path, jalankan ulang sebagai user biasa (tanpa Run as Administrator)."
}

# 2. Check Microsoft Store Spotify conflict
$storeSpotify = Get-AppxPackage -Name '*Spotify*' -ErrorAction SilentlyContinue
if ($storeSpotify) {
    Write-Warn "Terdeteksi Spotify versi Microsoft Store ($($storeSpotify.PackageFullName))."
    Write-Warn "Spicetify tidak kompatibel dengan versi Microsoft Store."
    Write-Host "  Silakan uninstall Spotify dari Microsoft Store terlebih dahulu, lalu jalankan ulang script ini." -ForegroundColor Red
    return
}

# 3. Install Official Spotify Desktop (Web Installer) if missing
Write-Step "Memeriksa aplikasi Spotify Desktop resmi..."
if (-not (Test-Path -LiteralPath $SpotifyExe -PathType Leaf)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host "  Menginstal Spotify resmi via winget..."
        & winget install --id Spotify.Spotify --exact --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0 -and -not (Test-Path -LiteralPath $SpotifyExe -PathType Leaf)) {
            throw "Gagal menginstal Spotify melalui winget."
        }
    } else {
        Write-Host "  winget tidak ditemukan. Mengunduh installer resmi Spotify..."
        $installerPath = Join-Path ([System.IO.Path]::GetTempPath()) 'SpotifyFullSetupX64.exe'
        Invoke-WebRequest -Uri 'https://download.scdn.co/SpotifyFullSetupX64.exe' -UseBasicParsing -OutFile $installerPath
        Start-Process -FilePath $installerPath -Wait
        Remove-Item -Path $installerPath -Force -ErrorAction SilentlyContinue
    }
}
if (-not (Test-Path -LiteralPath $SpotifyExe -PathType Leaf)) {
    throw "Spotify.exe tidak ditemukan di $SpotifyExe"
}
Write-Ok "Spotify resmi ditemukan di $SpotifyExe"

# 4. Ensure Spotify prefs file exists
if (-not (Test-Path -LiteralPath $SpotifyPrefs -PathType Leaf)) {
    Write-Step "Menginisialisasi file konfigurasi Spotify (prefs)..."
    Start-Process -FilePath $SpotifyExe
    $waited = 0
    while (-not (Test-Path -LiteralPath $SpotifyPrefs -PathType Leaf) -and $waited -lt 30) {
        Start-Sleep -Seconds 2
        $waited += 2
    }
    if (-not (Test-Path -LiteralPath $SpotifyPrefs -PathType Leaf)) {
        throw "File prefs belum terbentuk di $SpotifyPrefs. Silakan buka Spotify dan login sebentar, lalu jalankan ulang script ini."
    }
    Write-Ok "File prefs berhasil dibuat."
}

# Close Spotify cleanly before patching
Stop-Process -Name 'Spotify' -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

# 5. Install or locate Spicetify CLI
Write-Step "Memeriksa Spicetify CLI..."
$spicetifyExe = Join-Path $SpicetifyBinDir 'spicetify.exe'
if (-not (Test-Path -LiteralPath $spicetifyExe -PathType Leaf)) {
    $cmd = Get-Command 'spicetify' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) {
        $spicetifyExe = $cmd.Source
    }
}

if (-not (Test-Path -LiteralPath $spicetifyExe -PathType Leaf)) {
    $arch = switch ($env:PROCESSOR_ARCHITECTURE) {
        'AMD64' { 'x64' }
        'ARM64' { 'arm64' }
        default { 'x32' }
    }
    Write-Host "  Mengunduh Spicetify CLI terbaru ($arch)..."
    $latestRelease = Invoke-RestMethod -Uri 'https://api.github.com/repos/spicetify/cli/releases/latest'
    $version = $latestRelease.tag_name -replace '^v', ''
    $zipPath = Join-Path ([System.IO.Path]::GetTempPath()) 'spicetify.zip'
    Invoke-WebRequest -Uri "https://github.com/spicetify/cli/releases/download/v$version/spicetify-$version-windows-$arch.zip" -UseBasicParsing -OutFile $zipPath
    New-Item -ItemType Directory -Path $SpicetifyBinDir -Force | Out-Null
    Expand-Archive -Path $zipPath -DestinationPath $SpicetifyBinDir -Force
    Remove-Item -Path $zipPath -Force -ErrorAction SilentlyContinue

    $userPath = [Environment]::GetEnvironmentVariable('PATH', [EnvironmentVariableTarget]::User)
    if ($userPath -notlike "*$SpicetifyBinDir*") {
        $newPath = if ($userPath) { "$userPath;$SpicetifyBinDir" } else { $SpicetifyBinDir }
        [Environment]::SetEnvironmentVariable('PATH', $newPath, [EnvironmentVariableTarget]::User)
    }
    if (($env:PATH -split ';') -notcontains $SpicetifyBinDir) {
        $env:PATH = "$SpicetifyBinDir;$env:PATH"
    }
    $spicetifyExe = Join-Path $SpicetifyBinDir 'spicetify.exe'
}
Write-Ok "Spicetify CLI siap ($(& $spicetifyExe -v))"

# Initialize config-xpui.ini if missing
$configFile = Join-Path $SpicetifyUserDir 'config-xpui.ini'
if (-not (Test-Path -LiteralPath $configFile -PathType Leaf)) {
    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & $spicetifyExe path userdata *> $null
    $ErrorActionPreference = $prevPref
}

# 6. Install Spicetify Marketplace
Write-Step "Memasang Spicetify Marketplace..."
$marketAppPath = Join-Path $SpicetifyUserDir 'CustomApps\marketplace'
$marketThemePath = Join-Path $SpicetifyUserDir 'Themes\marketplace'
Remove-Item -Path $marketAppPath, $marketThemePath -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path $marketAppPath, $marketThemePath -Force | Out-Null

$marketZip = Join-Path $marketAppPath 'marketplace.zip'
$marketUnpacked = Join-Path $marketAppPath 'marketplace-dist'
Invoke-WebRequest -Uri 'https://github.com/spicetify/marketplace/releases/latest/download/marketplace.zip' -UseBasicParsing -OutFile $marketZip
Expand-Archive -Path $marketZip -DestinationPath $marketAppPath -Force
Move-Item -Path "$marketUnpacked\*" -Destination $marketAppPath -Force
Remove-Item -Path $marketZip, $marketUnpacked -Force -ErrorAction SilentlyContinue
Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/spicetify/marketplace/main/resources/color.ini' -UseBasicParsing -OutFile (Join-Path $marketThemePath 'color.ini')
Write-Ok "Spicetify Marketplace siap."

# 7. Install Theme (LiquidMusic) & Custom Extensions from custify
Write-Step "Memasang tema LiquidMusic dan ekstensi..."
$themeFiles = @(
    'Themes\LiquidMusic\color.ini',
    'Themes\LiquidMusic\user.css',
    'Themes\LiquidMusic\theme.js'
)
foreach ($file in $themeFiles) {
    Copy-Or-Download -RelativePath $file -DestinationPath (Join-Path $SpicetifyUserDir $file)
}

$customExtFiles = @(
    'Extensions\custify-shuffle+.js',
    'Extensions\spicy-lyrics.js',
    'Extensions\sleep-timer-updated.js',
    'Extensions\songstats.js'
)
foreach ($file in $customExtFiles) {
    Copy-Or-Download -RelativePath $file -DestinationPath (Join-Path $SpicetifyUserDir $file)
}
Write-Ok "Tema LiquidMusic dan ekstensi berhasil disalin."

# 8. Configure Spicetify
Write-Step "Mengatur konfigurasi Spicetify..."
& $spicetifyExe config spotify_path $SpotifyDir
& $spicetifyExe config prefs_path $SpotifyPrefs
& $spicetifyExe config inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1
& $spicetifyExe config current_theme LiquidMusic color_scheme auto
& $spicetifyExe config custom_apps spicetify-marketplace- -q
& $spicetifyExe config custom_apps marketplace
& $spicetifyExe config custom_apps new-releases
& $spicetifyExe config extensions shuffle+.js- -q

$extensionsToEnable = @(
    'custify-shuffle+.js',
    'spicy-lyrics.js',
    'sleep-timer-updated.js',
    'songstats.js',
    'fullAppDisplay.js',
    'keyboardShortcut.js',
    'trashbin.js'
)
foreach ($ext in $extensionsToEnable) {
    & $spicetifyExe config extensions $ext
}
Write-Ok "Konfigurasi selesai."

# 9. Backup & Apply
Write-Step "Menerapkan patch Spicetify ke Spotify..."
$prevPref = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
& $spicetifyExe backup
$ErrorActionPreference = $prevPref

& $spicetifyExe apply
if ($LASTEXITCODE -ne 0) {
    Write-Warn "spicetify apply gagal, mencoba restore backup lalu backup apply ulang..."
    & $spicetifyExe restore backup
    & $spicetifyExe backup apply
    if ($LASTEXITCODE -ne 0) {
        throw "Gagal menerapkan Spicetify. Pastikan Spotify tidak sedang berjalan dan coba lagi."
    }
}
Write-Ok "Spicetify berhasil diterapkan!"

# 10. Launch Spotify
Write-Step "Meluncurkan Spotify..."
Start-Process -FilePath $SpotifyExe

Write-Host "`n===============================================" -ForegroundColor Green
Write-Host "  Selesai! Custify sudah aktif di Spotify.     " -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Green
Write-Host "Tips setelah login di Spotify:" -ForegroundColor White
Write-Host "  1. Agar tombol lirik cuma 1: Foto Profil -> Spicy Lyrics Settings -> Interface -> aktifkan 'Hide Spotify's Lyrics Button'."
Write-Host "  2. Agar musik nyambung otomatis: Settings -> Autoplay -> aktifkan 'Autoplay similar songs when your music ends'."
Write-Host "  3. Agar jalan di background: Settings -> Startup and window behavior -> aktifkan minimize to tray."
Write-Host "  4. Atur gaya kaca/warna LiquidMusic: Klik ikon LiquidMusic di bar atas atau menu profil -> LiquidMusic."
