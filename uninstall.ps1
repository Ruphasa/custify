$ErrorActionPreference = 'Stop'

$spicetifyExe = Join-Path $env:LOCALAPPDATA 'spicetify\spicetify.exe'
if (-not (Test-Path -LiteralPath $spicetifyExe -PathType Leaf)) {
    $cmd = Get-Command 'spicetify' -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $spicetifyExe = $cmd.Source }
}

if (-not (Test-Path -LiteralPath $spicetifyExe -PathType Leaf)) {
    Write-Host "Spicetify CLI tidak ditemukan. Tidak ada yang perlu di-restore." -ForegroundColor Yellow
    return
}

Stop-Process -Name 'Spotify' -ErrorAction SilentlyContinue
Start-Sleep -Seconds 1

Write-Host "Mengembalikan Spotify ke tampilan standar..." -ForegroundColor Cyan
& $spicetifyExe restore

$spotifyExe = Join-Path $env:APPDATA 'Spotify\Spotify.exe'
if (Test-Path -LiteralPath $spotifyExe -PathType Leaf) {
    Start-Process -FilePath $spotifyExe
}
Write-Host "Selesai! Spotify sudah kembali ke bawaan." -ForegroundColor Green
