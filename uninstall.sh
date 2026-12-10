#!/usr/bin/env bash
# Custify - mengembalikan Spotify Linux ke tampilan standar.

set -euo pipefail

if ! command -v spicetify >/dev/null 2>&1; then
    printf 'Spicetify CLI tidak ditemukan. Tidak ada patch yang perlu di-restore.\n'
    exit 0
fi

SPOTIFY_PATH=""
for p in /opt/spotify /usr/share/spotify /usr/lib/spotify; do
    if [ -x "$p/spotify" ]; then SPOTIFY_PATH="$p"; break; fi
done

if pgrep -x spotify >/dev/null 2>&1; then
    printf 'Menutup Spotify...\n'
    pkill -x spotify 2>/dev/null || true
    sleep 2
fi

printf 'Mengembalikan Spotify ke tampilan standar...\n'
spicetify restore

if [ -n "$SPOTIFY_PATH" ]; then
    nohup "$SPOTIFY_PATH/spotify" >/dev/null 2>&1 &
    disown 2>/dev/null || true
fi

printf 'Selesai! Spotify sudah kembali ke bawaan.\n'
